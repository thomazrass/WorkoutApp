import SwiftUI

struct LogWorkoutView: View {
    var workout: Workout
    @ObservedObject var logManager = WorkoutLogManager()
    @State var logInputs: [Int: (weight: String, reps: String, sets: String)] = [:]
    @Binding var path: NavigationPath
    @State var currentExerciseIndex: Int = 0
    @State var restTimeRemaining: Int = 0
    @State var restTimerRunning: Bool = false
    @Environment(\.dismiss) private var dismiss
    
    @State private var showHistory = false         // ← NEW
    
    private let sessionStart = Date()

    
    var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(
            workout: Workout,
            path: Binding<NavigationPath>          // ← new parameter
        ) {
            self.workout = workout
            self._path   = path                    // note the underscore
        }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 25) {
                    ForEach(Array(workout.exercises.enumerated()), id: \.offset) { index, exercise in
                        ExerciseCardView(
                            index: index,
                            exercise: exercise,
                            isCurrent: index == currentExerciseIndex,
                            currentExerciseIndex: $currentExerciseIndex,
                            restTimeRemaining: $restTimeRemaining,
                            restTimerRunning: $restTimerRunning,
                            logManager: logManager,
                            totalExercises: workout.exercises.count,
                            logInputs: $logInputs,
                            saveCurrentLog: saveCurrentLog
                        )
                    }

                    Button(action: {
                        
                        // TODO in logManager, add 1 workout to total and total weight
                        
                        saveCurrentLog()
                        logManager.finishSession(type: workout.type,
                                                 sessionStart: sessionStart, intensity: workout.intensity)
                        showHistory = true
                    }) {
                        Text("FINISH")
                            .fontWeight(.bold)                  // optional
                            .frame(maxWidth: .infinity)         // 🔸 label stretches horizontally
                            .padding()                          // vertical padding
                            .background(LinearGradient(
                                gradient: Gradient(colors: [Color(red: 0.1, green: 0, blue: 0), Color(red: 0.8, green: 0, blue: 0)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)

                    .fullScreenCover(
                        isPresented: $showHistory,
                        onDismiss: {                       // ← runs *after* the user leaves the summary
                            path  = NavigationPath()       // 1. go back to ContentView
                            dismiss()                      // 2. remove LogWorkoutView itself
                        }
                    ) {
                        WorkoutSummaryView(
                            logManager: logManager,
                            path: $path
                        )
                    }
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .background(Color(red: 0.5, green: 0, blue: 0))
//                    .foregroundColor(.white)
//                    .cornerRadius(10)
//                    .padding(.horizontal)
                }
                .padding()
            }
            .padding(.top, 50)
        }
        .onAppear {
            restTimeRemaining = workout.exercises[currentExerciseIndex].rest ?? 60
        }
        .onChange(of: currentExerciseIndex) { newIndex in
            restTimeRemaining = workout.exercises[newIndex].rest ?? 60
            restTimerRunning = false
        }
        .onReceive(timer) { _ in
            if restTimerRunning && restTimeRemaining > 0 {
                restTimeRemaining -= 1
            } else {
                restTimerRunning = false
            }
        }
        .fullScreenCover(isPresented: $showHistory) {
            WorkoutSummaryView(logManager: logManager, path: $path)
            }
    }

    private func saveCurrentLog() {
        let inputs = logInputs[currentExerciseIndex] ?? (weight: "0", reps: "0", sets: "0")

        let w = Double(inputs.weight) ?? 0
        let r = Int(inputs.reps) ?? 0
        let s = Int(inputs.sets) ?? 0

        let log = ExerciseLog(
            id: UUID(),
            name: workout.exercises[currentExerciseIndex].name,
            sets: s, reps: r, weight: w,
            total_weight: Double(s)*Double(r)*w
        )
        logManager.setExerciseLog(for: currentExerciseIndex, log: log)

    }

    // MARK: – Exercise Card
    struct ExerciseCardView: View {
        var index: Int
        var exercise: Exercise
        var isCurrent: Bool
        @Binding var currentExerciseIndex: Int
        @Binding var restTimeRemaining: Int
        @Binding var restTimerRunning: Bool
        @ObservedObject var logManager: WorkoutLogManager
        var totalExercises: Int
        @Binding var logInputs: [Int: (weight: String, reps: String, sets: String)]
        var saveCurrentLog: () -> Void

        private var setsDescription: String {
            let sets = exercise.sets ?? 3
            let minReps = exercise.repRange?.min ?? 8
            let maxReps = exercise.repRange?.max ?? 12
            return "\(sets) sets of \(minReps) – \(maxReps)"
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                if isCurrent {
                    VStack(spacing: 15) {
                        header
                        content
                        NavigationButtonsView(
                            currentExerciseIndex: $currentExerciseIndex,
                            totalExercises: totalExercises,
                            resetRestTimer: {
                                restTimerRunning = false
                                restTimeRemaining = 0
                            },
                            saveCurrentLog: saveCurrentLog   // FIX #2
                        )
                    }
                } else {
                    Text(exercise.name)
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.leading)
                }

                Divider().background(Color.white.opacity(0.2))
            }
            .padding(isCurrent ? 20 : 15)
            .background(isCurrent ? Color.white.opacity(0.3) : Color.white.opacity(0.1))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(isCurrent ? 0.5 : 0.1),
                    radius: 8, x: 0, y: 4)
            .animation(.spring(), value: currentExerciseIndex)
        }

        // Extracted small views keep `body` light
        private var header: some View {
            HStack(spacing: 8) {

                // 1️⃣ put the flames in a fixed width so THEY get truncated first
                Text("🔥")
                    .font(.system(size: 45, weight: .bold))
                    .frame(width: 50)                // ← never grows

                Spacer(minLength: 0)
            
                // 2️⃣ the name can now shrink freely
                VStack(spacing: 2) {

                    Text(exercise.name)
                        .font(.system(size: 36, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)     // ← will shrink to 40 %
                        .allowsTightening(true)

                    Text(setsDescription)
                        .font(.system(size: 20, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .multilineTextAlignment(.center)

                Spacer(minLength: 0)
                
                // 3️⃣ match the left flame column
                Text("🔥")
                    .font(.system(size: 45, weight: .bold))
                    .frame(width: 50)
            }
        }
            


        private var content: some View {
            HStack(alignment: .top, spacing: 10) {
                Spacer()
                RestTimerView(
                    exercise: exercise,
                    restTimeRemaining: $restTimeRemaining,
                    restTimerRunning: $restTimerRunning
                )
                Spacer()
                LogFormView(                     // FIX #3
                    exercise: exercise,
                    logManager: logManager,      //  <- added
                    weight: Binding(
                            get: { logInputs[index]?.weight ?? "" },
                            set: { newValue in
                                var entry = logInputs[index] ?? (weight: "", reps: "", sets: "")
                                entry.weight = newValue
                                logInputs[index] = entry
                            }
                        ),

                        reps: Binding(
                            get: { logInputs[index]?.reps ?? "" },
                            set: { newValue in
                                var entry = logInputs[index] ?? (weight: "", reps: "", sets: "")
                                entry.reps = newValue
                                logInputs[index] = entry
                            }
                        ),

                        sets: Binding(
                            get: { logInputs[index]?.sets ?? "" },
                            set: { newValue in
                                var entry = logInputs[index] ?? (weight: "", reps: "", sets: "")
                                entry.sets = newValue
                                logInputs[index] = entry
                            }
                        )
                )
            }
        }
    }

    // MARK: – Rest Timer
    struct RestTimerView: View {
        var exercise: Exercise
        @Binding var restTimeRemaining: Int
        @Binding var restTimerRunning: Bool

        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                Text("Rest: \(restTimeRemaining)s")
                    .foregroundColor(restTimerRunning ? .red : .white.opacity(0.7))
                    .font(.system(size: 36, weight: .bold, design: .rounded))

                Button(action: {
                    restTimeRemaining = exercise.rest ?? 60
                    restTimerRunning = true
                }) {
                    Text(restTimerRunning ? "Reset" : "Start")
                        .frame(maxWidth: .infinity)     // ← stretches the label
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .contentShape(Rectangle())      // ensures full-area hit testing
                }
                .padding(.horizontal, 12)
            }
        }
    }

    // MARK: – Log Form
    struct LogFormView: View {
        var exercise: Exercise
        @ObservedObject var logManager: WorkoutLogManager
        @Binding var weight: String
        @Binding var reps: String
        @Binding var sets: String

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {

                TextField("lbs", text: $weight)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 80)


                HStack(spacing: 10) {
                    // Scrollable Picker for Reps
                    VStack {
                        Text("Reps")
                            .foregroundColor(.white)
                            .font(.caption)
                        Picker("Reps", selection: Binding(
                            get: { Int(reps) ?? 0 },
                            set: { reps = "\($0)" }
                        )) {
                            ForEach(0..<51, id: \.self) { val in
                                Text("\(val)").tag(val)
                            }
                        }
                        .frame(width: 70, height: 60)
                        .clipped()
                        .pickerStyle(.wheel)
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(10)
                    }

                    Text("x")
                        .foregroundColor(.white)
                        .font(.title3)
                        .frame(minWidth: 10)

                    // Scrollable Picker for Sets
                    VStack {
                        Text("Sets")
                            .frame(minWidth: 50)
                            .foregroundColor(.white)
                            .font(.caption)
                        Picker("Sets", selection: Binding(
                            get: { Int(sets) ?? 0 },
                            set: { sets = "\($0)" }
                        )) {
                            ForEach(0..<21, id: \.self) { val in
                                Text("\(val)").tag(val)
                            }
                        }
                        .frame(width: 70, height: 60)
                        .clipped()
                        .pickerStyle(.wheel)
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(10)
                    }
                }
            }
            .padding(8)
            .background(Color.white.opacity(0))
            .cornerRadius(10)
        }
    }


    // MARK: – Navigation Buttons
    struct NavigationButtonsView: View {
        @Binding var currentExerciseIndex: Int
        var totalExercises: Int
        var resetRestTimer: () -> Void
        var saveCurrentLog: () -> Void

        var body: some View {
            HStack {
                if currentExerciseIndex > 0 {
                    Button(action: {
                        resetRestTimer()
                        currentExerciseIndex -= 1
                    }) {
                        Text("Previous")
                            .frame(maxWidth: .infinity)          // label stretches
                            .padding()
                            .background(LinearGradient(
                                gradient: Gradient(colors: [Color(red: 0.8, green: 0, blue: 0), Color(red: 0.1, green: 0, blue: 0)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }

                // ── NEXT ───────────────────────────────────────────────────
                if currentExerciseIndex < totalExercises - 1 {
                    Button(action: {
                        saveCurrentLog()
                        resetRestTimer()
                        currentExerciseIndex += 1
                    }) {
                        Text("Next")
                            .frame(maxWidth: .infinity)          // label stretches
                            .padding()
                            .background(LinearGradient(
                                gradient: Gradient(colors: [Color(red: 0, green: 0, blue: 0.1), Color(red: 0, green: 0, blue: 0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.top, 10)
            .frame(width: 300)
        }
    }
}

// 1️⃣ Put sample data in a helper (struct-scoped or file-private).
private var sampleWorkout: Workout {
    var e1 = Exercise(type: "Chest",
                      name: "Bench Press",
                      compound: true,
                      muscles: ["Chest","Triceps"],
                      joints: ["Elbow"],
                      freeweight: true,
                      image: "",
                      intensity: 4,
                      bodyweight: false)
    e1.sets      = 3
    e1.repRange  = RepRange(min: 8, max: 12)
    e1.rest      = 90

    var e2 = Exercise(type: "Back",
                      name: "Lat Pulldown",
                      compound: true,
                      muscles: ["Lats","Forearm"],
                      joints: ["Elbow"],
                      freeweight: false,
                      image: "",
                      intensity: 3,
                      bodyweight: false)
    e2.sets      = 4
    e2.repRange  = RepRange(min: 10, max: 12)
    e2.rest      = 60

    var e3 = Exercise(
        type: "Back",
        name: "Lat Pulldown",
        compound: true,
        muscles: ["Lats", "Forearm"],
        joints: ["Elbow"],
        freeweight: false,
        image: "",
        intensity: 3,
        bodyweight: false
    )
    e3.sets = 4
    e3.repRange = RepRange(min: 10, max: 12)
    e3.rest = 600
    

    var w = Workout(type: "Upper Body",
                    duration: "45 min",
                    intensity: "Medium",
                    res_duration: 2000)
    w.exercises   = [e1, e2, e3]
    w.total_sets  = 7
    return w
}

#Preview {
    NavigationStack {
        LogWorkoutView(workout: sampleWorkout, path: .constant(NavigationPath()))
    }
}
