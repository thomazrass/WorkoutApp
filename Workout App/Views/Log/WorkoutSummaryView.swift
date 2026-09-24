import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct WorkoutSummaryView: View {
    @ObservedObject var logManager: WorkoutLogManager
    @Environment(\.dismiss) private var dismiss
    @Binding var path: NavigationPath
    @State private var numberOfWorkouts = 0
    @State private var totalWeightLifted = 0.0
    @State private var showingPostSheet = false
    @State private var postTitle = ""
    @State private var postDescription = ""

    private var lastWorkout: WorkoutSessionLog? { logManager.sessions.last }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {

                    Text("WORKOUT COMPLETE!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    if let workout = lastWorkout {
                        VStack(spacing: 12) {
                            Text("\(workout.type) Workout")
                                .font(.title2)
                                .foregroundColor(.white)

                            Text(workout.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))

                            // Exercises Summary
                            exerciseSummary(for: workout)
                            
                            .padding(.vertical)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)

                            // Duration
                            let duration = workout.end.timeIntervalSince(workout.start)
                            let total    = Int(duration)
                            let hours    = total / 3600
                            let minutes  = (total % 3600) / 60
                            let seconds  = total % 60

                            Text(String(format: "Duration: %02d h %02d m %02d s", hours, minutes, seconds))
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.85))
                                .padding(.top, 8)

                            // Total Weight
                            if let total = workout.total_weight {
                                Text("Total Weight Moved: \(total, specifier: "%.0f") lb")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                                    .padding(.top, 4)
                            }
                            
                            if (numberOfWorkouts == 1) {
                                Text("You completed your first workout!")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.top, 8)
                            }
                            else if (numberOfWorkouts == 2) {
                                Text("You completed your 2nd workout!")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.top, 8)
                            }
                            else if (numberOfWorkouts == 3) {
                                Text("You completed your 3rd workout!")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.top, 8)
                            }
                            else {
                                Text("Congratulations on your \(numberOfWorkouts)th workout!")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.top, 8)
                            }

                            // Trend chart
                            WeightTrendChart(logManager: logManager, showFullHistory: false)
                            
                            Text("You have lifted a total of \(formatWeight(totalWeightLifted)) lbs!")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.85))
                                .padding(.top, 8)
                        }
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 5)
                    } else {
                        Text("No workouts logged yet.")
                            .foregroundColor(.white.opacity(0.6))
                    }

                    Spacer()
                    if let workout = lastWorkout {
                        Button {
                            postTitle = "\(workout.type) Workout"
                            postDescription = ""
                            showingPostSheet = true
                        } label: {
                            Text("Post Workout to Feed")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(LinearGradient(
                                  gradient: Gradient(colors: [Color(red: 0, green: 0.1, blue: 0), Color(red: 0, green: 0.7, blue: 0)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }

                    
                    Button {
                        dismiss()
                    } label: {
                        Text("Back to Home")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(LinearGradient(
                                gradient: Gradient(colors: [Color(red: 0, green: 0, blue: 0.3), Color(red: 0, green: 0, blue: 0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .padding(.top, 10)
                    }
                }
                .padding()
            }
        }
        .onAppear {
            fetchUserStats()
        }
        .onDisappear {
            path = NavigationPath()
        }
        .sheet(isPresented: $showingPostSheet) {
            if let workout = lastWorkout {
                postWorkoutSheet(for: workout)
            }
        }


    }
    
    @ViewBuilder
    private func postWorkoutSheet(for workout: WorkoutSessionLog) -> some View {
        NavigationView {
            Form {
                Section(header: Text("Title")) {
                    TextField("Enter workout title", text: $postTitle)
                }
                
                Section(header: Text("Description")) {
                    TextField("Enter description", text: $postDescription, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section(header: Text("Details")) {
                    HStack {
                        Text("Intensity")
                        Spacer()
                        Text(workout.intensity)
                            .foregroundColor(.secondary)
                    }
                    
                    let duration = workout.end.timeIntervalSince(workout.start)
                    let minutes = Int(duration / 60)
                    let seconds = Int(duration.truncatingRemainder(dividingBy: 60))
                    HStack {
                        Text("Duration")
                        Spacer()
                        Text("\(minutes)m \(seconds)s")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Post to Feed")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        handlePost(workout: workout)
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingPostSheet = false
                    }
                }
            }
        }
    }


    private func handlePost(workout: WorkoutSessionLog) {
        Task {
            do {
                let duration = workout.end.timeIntervalSince(workout.start)
                let minutes = Int(duration / 60)
                let seconds = Int(duration.truncatingRemainder(dividingBy: 60))
                
                let workoutModel = Workout(
                    type: workout.type,
                    duration: "\(minutes)m \(seconds)s",
                    intensity: workout.intensity,
                    res_duration: 0
                )
                workoutModel.exercises = workout.exercises.map { ex in
                    var newEx = Exercise(
                        type: "",
                        name: ex.name,
                        compound: false,
                        muscles: [],
                        joints: [],
                        freeweight: false,
                        image: "",
                        intensity: 0,
                        bodyweight: false
                    )
                    newEx.sets = ex.sets
                    newEx.repRange = RepRange(min: ex.reps, max: ex.reps)
                    newEx.rest = 0
                    return newEx
                }
                
                try await postWorkoutToFeed(
                    workout: workoutModel,
                    title: postTitle,
                    description: postDescription.isEmpty ? "No description" : postDescription
                )
                
                print("✅ Workout posted to feed!")
                showingPostSheet = false
                
                // Wait until the sheet is fully closed before navigating
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    path = NavigationPath() // Go back to Home
                }
            } catch {
                print("🔥 Error posting workout: \(error.localizedDescription)")
            }
        }
    }

    
    func formatWeight(_ value: Double) -> String {
        let absValue = abs(value)
        let suffix: String
        let scaled: Double

        switch absValue {
        case 1_000_000_000...:
            scaled = value / 1_000_000_000
            suffix = "B"
        case 1_000_000...:
            scaled = value / 1_000_000
            suffix = "M"
        case 1_000...:
            scaled = value / 1_000
            suffix = "K"
        default:
            return String(format: "%.0f", value)
        }

        if scaled.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(scaled))\(suffix)"
        } else {
            return String(format: "%.1f%@", scaled, suffix)
        }
    }

    
    func fetchUserStats() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let userRef = Firestore.firestore().collection("users").document(uid)
        userRef.getDocument { docSnapshot, error in
            if let error = error {
                print("Error fetching stats: \(error)")
                return
            }

            if let data = docSnapshot?.data() {
                numberOfWorkouts = data["numberOfWorkouts"] as? Int ?? 0
                totalWeightLifted = data["totalWeightLifted"] as? Double ?? 0.0
            }
        }
    }
}


@ViewBuilder
private func exerciseSummary(for workout: WorkoutSessionLog) -> some View {
    VStack(alignment: .leading, spacing: 10) {
        ForEach(workout.exercises) { ex in
            HStack {
                Text(ex.name)
                    .fontWeight(.semibold)
                Spacer()
                Text("\(ex.sets)×\(ex.reps)  –  \(ex.weight, specifier: "%.0f") lb")
                    .foregroundColor(.white.opacity(0.8))
            }
            .foregroundColor(.white)
            .padding(.horizontal)
        }
    }
    .padding(.vertical)
    .background(Color.white.opacity(0.1))
    .cornerRadius(12)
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
