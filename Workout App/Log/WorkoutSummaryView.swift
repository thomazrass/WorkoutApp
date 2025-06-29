import SwiftUI

struct WorkoutSummaryView: View {
    @ObservedObject var logManager: WorkoutLogManager
    @Environment(\.dismiss) private var dismiss
    @Binding var path: NavigationPath

    private var lastWorkout: WorkoutSessionLog? { logManager.sessions.last }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0, blue: 0), .black]),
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

                            // Trend chart
                            WeightTrendChart(logManager: logManager, showFullHistory: false)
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

                    Button {
                        dismiss()
                    } label: {
                        Text("Back to Home")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .padding(.top, 10)
                    }
                }
                .padding()
            }
        }
        .onDisappear {
            path = NavigationPath()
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
