import SwiftUI

struct GenerateWorkout2: View {
    var workout: String
    var intensity: String
    var duration: String
    var translatedDuration: String
    var muscleinjuries: [String]
    var jointinjuries: [String]
    
    @StateObject var final_workout: Workout
    @Environment(\.dismiss) private var dismiss

    init(workout: String, intensity: String, duration: String, translatedDuration: String, muscleinjuries: [String], jointinjuries: [String]) {
        self.workout = workout
        self.intensity = intensity
        self.duration = duration
        self.translatedDuration = translatedDuration
        self.muscleinjuries = muscleinjuries
        self.jointinjuries = jointinjuries
        
        _final_workout = StateObject(wrappedValue: Workout(type: workout, duration: duration, intensity: intensity))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient in red tones
                LinearGradient(gradient: Gradient(colors: [Color(red: 0.7, green: 0, blue: 0), Color(red: 0.4, green: 0, blue: 0)]),
                               startPoint: .top,
                               endPoint: .bottom)
                .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Your Generated Workout")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 30)
                    
                    Text("Workout Type: \(workout)")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Intensity: \(intensity)")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Duration: \(duration)")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    // Workout exercises list
                    List {
                        ForEach(final_workout.exercises, id: \.name) { exercise in
                            VStack(alignment: .leading, spacing: 8) { // Add vertical spacing within the card
                                Text(exercise.name)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                if let sets = exercise.sets, let repRange = exercise.repRange {
                                    Text("\(sets) sets of \(repRange.min)-\(repRange.max) reps")
                                        .font(.subheadline)
                                        .foregroundColor(Color.white.opacity(0.8))
                                } else {
                                    Text("Sets and reps not available")
                                        .font(.subheadline)
                                        .foregroundColor(Color.red.opacity(0.8))
                                }
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading) // Ensure full width and left alignment
                            .background(LinearGradient(
                                gradient: Gradient(colors: [Color.red.opacity(0.8), Color.orange.opacity(0.8)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .cornerRadius(15)
                            .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(action: {
                                    final_workout.replace(exercise: exercise, filteredList: allExercises)
                                }) {
                                    Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                                }
                                .tint(Color(red: 0.6, green: 0.0, blue: 0.2))                            }
                            .padding(.bottom, 10) // Add spacing between each list item
                        }
                        .listRowInsets(EdgeInsets()) // Remove default padding from rows
                        .listRowBackground(Color.clear) // Keep custom background
                    }
                    .scrollContentBackground(.hidden) // Hides default list background
                    .padding(.vertical)

                    
                    Text("Total sets: \(final_workout.total_sets)")
                        .font(.headline)
                        .foregroundColor(.white)
//                        .background(Color.black.opacity(0.3))

                        .cornerRadius(10)
                    
                    HStack(spacing: 10) {
                        // Regenerate Workout button
                        Button(action: {
                            final_workout.clear()
                            generateWorkout()
                        }) {
                            Text("Regenerate")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0.9, green: 0, blue: 0), Color(red: 0.7, green: 0, blue: 0)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .cornerRadius(15)
                                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                        
                        // New Workout button
                        Button(action: {
                            dismiss() // Pops the view to go back to ContentView
                        }) {
                            Text("New Workout")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0.9, green: 0, blue: 0), Color(red: 0.7, green: 0, blue: 0)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .cornerRadius(15)
                                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                        }
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            
            generateWorkout()
        }
    }
        
        func generateWorkout() {
                var filteredWorkoutList_type: [Exercise] = []
                
                //filter by type and remove injury prone exercises
                
                if workout == "Chest" {
                    filteredWorkoutList_type = allExercises.filter { $0.type == "Chest" || $0.type == "Lower Chest" || $0.type == "Upper Chest" }
                    for joint in jointinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.joints.contains(joint)}
                    }
                    for muscle in muscleinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.muscles.contains(muscle)}
                    }
                    
                }
                
                else if workout == "Arms" {
                    filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Triceps" || $0.type == "Biceps" }
                    for joint in jointinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.joints.contains(joint)}
                    }
                    for muscle in muscleinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.muscles.contains(muscle)}
                    }
                }
                
                else if workout == "Back" {
                    filteredWorkoutList_type = allExercises.filter { $0.type == "Lats" || $0.type == "Traps" || $0.type == "Lower Back" || $0.type == "Rear Delt" }
                    for joint in jointinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.joints.contains(joint)}
                    }
                    for muscle in muscleinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.muscles.contains(muscle)}
                    }
                }
                
                else if workout == "Legs" {
                    filteredWorkoutList_type = allExercises.filter { $0.type == "Quads" || $0.type == "Hamstrings" || $0.type == "Calfs" }
                    for joint in jointinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.joints.contains(joint)}
                    }
                    for muscle in muscleinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.muscles.contains(muscle)}
                    }
                }
                
                else if workout == "Push" {
                    filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Triceps" || $0.type == "Chest" }
                    for joint in jointinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.joints.contains(joint)}
                    }
                    for muscle in muscleinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.muscles.contains(muscle)}
                    }
                }
                
                else {
                    filteredWorkoutList_type = allExercises.filter { $0.type == "Lats" || $0.type == "Biceps" || $0.type == "Traps" || $0.type == "Lower Back" || $0.type == "Rear Delt" }
                    for joint in jointinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.joints.contains(joint)}
                    }
                    for muscle in muscleinjuries {
                        filteredWorkoutList_type = filteredWorkoutList_type.filter {!$0.muscles.contains(muscle)}
                    }
                }
                
                let filteredWorkoutList_compound = filteredWorkoutList_type.filter { $0.compound }
                
                // Append a random compound exercise
                if let randomExercise = filteredWorkoutList_compound.randomElement() {
                    randomExercise.generateSetsAndReps(intensity: intensity)
                    randomExercise.sets = 3
                    final_workout.addExercise(randomExercise)
                    final_workout.total_sets += 3
                    
                }
                
                var num_sets: Int
                
                if (intensity == "Low") { num_sets = Int.random(in:9...10)}
                else if (intensity == "Medium") {num_sets = Int.random(in: 11...12)}
                else if (intensity == "High") {num_sets = Int.random(in: 15...16)}
                else {num_sets = Int.random(in: 19...21)}
                
                var availableExercises = filteredWorkoutList_type
                
                while final_workout.total_sets <= num_sets {
                    if let randomExercise = availableExercises.randomElement() {
                        if !final_workout.exercises.contains(where: { $0.name == randomExercise.name }) {
                            randomExercise.generateSetsAndReps(intensity: intensity)
                            final_workout.addExercise(randomExercise)
                            final_workout.total_sets += randomExercise.sets ?? 0
                        }
                        
                        // Remove the exercise from the available list
                        availableExercises.removeAll { $0.name == randomExercise.name }
                    }
                    
                    // Break if there are no more available exercises
                    if availableExercises.isEmpty {
                        break
                    }
                }
                
                if final_workout.total_sets > num_sets {
                    let excessSets = final_workout.total_sets - num_sets
                    for _ in 1...excessSets {
                        if let randomExerciseIndex = final_workout.exercises.indices.randomElement() {
                            let randomExercise = final_workout.exercises[randomExerciseIndex]
                            if let currentSets = randomExercise.sets, currentSets > 1 {
                                randomExercise.sets = currentSets - 1
                                final_workout.total_sets -= 1
                            }
                        }
                    }
                }
                
            }
            
        }
    


#Preview {
    GenerateWorkout2(workout: "Chest", intensity: "Medium", duration: "1h", translatedDuration: "60", muscleinjuries: [], jointinjuries: [])
}
