


import SwiftUI

struct GenerateWorkout2: View {
    var workout: String
    var intensity: String
    var duration: String
    var translatedDuration: Int
    var muscleinjuries: [String]
    var jointinjuries: [String]
    var res_duration: Int

    @State private var showPopup = false
    @State private var workoutName: String = ""
    @StateObject var final_workout: Workout
    @Environment(\.dismiss) private var dismiss

    init(workout: String, intensity: String, duration: String, translatedDuration: Int, muscleinjuries: [String], jointinjuries: [String]) {
        self.workout = workout
        self.intensity = intensity
        self.duration = duration
        self.translatedDuration = translatedDuration
        self.muscleinjuries = muscleinjuries
        self.jointinjuries = jointinjuries
        self.res_duration = translatedDuration

        _final_workout = StateObject(wrappedValue: Workout(type: workout, duration: duration, intensity: intensity, res_duration: translatedDuration))
    }

    var body: some View {
            NavigationStack {
                ZStack {
                    // Background gradient in red tones
                    LinearGradient(gradient: Gradient(colors: [Color(red: 0.7, green: 0, blue: 0), Color(red: 0.4, green: 0, blue: 0)]),
                                   startPoint: .top,
                                   endPoint: .bottom)
                    .ignoresSafeArea()

                    VStack(spacing: 10) {
                        Text("Generated Workout")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.top, 30)

                        Text("Workout Type: \(workout)")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HStack {
                            Text("Intensity: \(intensity)")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Duration: \(duration)")
                                .font(.headline)
                                .foregroundColor(.white)
                        }

                        // Workout exercises list
                        List {
                            ForEach(final_workout.exercises.indices, id: \.self) { index in
                                HStack(alignment: .center, spacing: 10) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(final_workout.exercises[index].name)
                                            .font(.headline)
                                            .foregroundColor(.white)

                                        if let sets = final_workout.exercises[index].sets,
                                           let repRange = final_workout.exercises[index].repRange,
                                           let rest = final_workout.exercises[index].rest {
                                            Text("\(sets) sets of \(repRange.min)-\(repRange.max) reps, \(rest)s rest time")
                                                .font(.subheadline)
                                                .foregroundColor(Color.white.opacity(0.8))
                                        } else {
                                            Text("Sets and reps not available")
                                                .font(.subheadline)
                                                .foregroundColor(Color.red.opacity(0.8))
                                        }
                                    }
                                    Spacer()
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [Color.red.opacity(0.8), Color.orange.opacity(0.8)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .cornerRadius(15)
                                .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                                .padding(.bottom, 10)
                                .swipeActions(edge: .trailing) {
                                    Button(action: {
                                        replaceExercise(at: index)
                                    }) {
                                        Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                                    }
                                    .tint(.blue)
                                }
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                        }
                        .scrollContentBackground(.hidden)
                        .padding(.vertical)
                        .padding(.top, -10)


                        Text("Total sets: \(final_workout.total_sets)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.top, -20)

                        HStack(spacing: 10) {
                            // Regenerate Workout button
                            Button(action: {
                                final_workout.clear()
                                final_workout.res_duration = translatedDuration
                                generateWorkout()
                            }) {
                                Text("Regenerate")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .padding()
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
                                dismiss()
                            }) {
                                Text("New Workout")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .padding()
                                    .background(LinearGradient(
                                        gradient: Gradient(colors: [Color(red: 0.9, green: 0, blue: 0), Color(red: 0.7, green: 0, blue: 0)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ))
                                    .cornerRadius(15)
                                    .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                            }

                            // Save Workout button
                            Button(action: {
                                showPopup = true
                            }) {
                                Text("Save Workout")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .padding()
                                    .background(LinearGradient(
                                        gradient: Gradient(colors: [Color(red: 0.9, green: 0, blue: 0), Color(red: 0.7, green: 0, blue: 0)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ))
                                    .cornerRadius(15)
                                    .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                            }
                        }
                        .padding(.top)
                        .padding(.leading)
                        .padding(.trailing)
                    }
                    .padding(.bottom, 20)

                    // Show popup
                    if showPopup {
                        workoutPopup
                    }
                }
            }
            .onAppear {
                generateWorkout()
            }
        }

        // Popup block for saving workout
        private var workoutPopup: some View {
            ZStack {
                Color.black.opacity(0.6).ignoresSafeArea() // Dimmed background

                VStack(spacing: 5) {
                    ZStack {
                        Text("Workout Name")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .padding(.top)

                    TextField("Enter name", text: $workoutName)
                        .padding(10)
                        .background(Color.white)
                        .cornerRadius(8)
                        .frame(width: 350)

                    HStack(spacing: 15) {
                        Button(action: {
                            final_workout.name = workoutName
                            final_workout.saveToUserDefaults()
                            showPopup = false
                        }) {
                            Text("Save")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(Color.green)
                                .cornerRadius(8)
                        }

                        Button(action: {
                            showPopup = false
                        }) {
                            Text("Cancel")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(Color.red)
                                .cornerRadius(8)
                        }
                    }
                    .frame(width: 350)
                }
                .padding(15)
                .background(Color.white.opacity(0.3))
                .cornerRadius(10)
                .shadow(radius: 20)
            }
        }

    func calculateTotalTime(exercise: Exercise) -> Int {
        // Determine the average reps based on the `reps` property
        let averageReps: Int
        if let reps = exercise.repRange {
            averageReps = (reps.min + reps.max) / 2

        } else {
            // Default to 0 if reps is nil
            averageReps = 0
        }

        // Calculate total time per set and total time for all sets
        let repTimeOneSet = 4 * averageReps
        let totalSetTime = repTimeOneSet * (exercise.sets ?? 0)
        let totalRestTime = (exercise.rest ?? 0) * (exercise.sets ?? 0)

        // Add extra time (e.g., setup or transition time)
        let finalTime = totalSetTime + totalRestTime + 30
        return finalTime
    }
    
    func replaceExercise(at index: Int) {
        // Filter available exercises based on constraints
        var availableExercises = allExercises

        // Replace the exercise using the existing function
        let currentExercise = final_workout.exercises[index]
        final_workout.replace(exercise: currentExercise, filteredList: availableExercises)
    }


    func generateWorkout() {
        
        var filteredWorkoutList_type: [Exercise] = []

        // Filter by type and remove injury-prone exercises
        if workout == "Chest" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Chest" || $0.type == "Lower Chest" || $0.type == "Upper Chest" }
        } else if workout == "Arms" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Triceps" || $0.type == "Biceps" }
        } else if workout == "Back" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Lats" || $0.type == "Traps" || $0.type == "Lower Back" || $0.type == "Rear Delt" }
        } else if workout == "Legs" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Quads" || $0.type == "Hamstrings" || $0.type == "Calves" }
        } else if workout == "Push" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Triceps" || $0.type == "Chest" }
        } else {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Lats" || $0.type == "Biceps" || $0.type == "Traps" || $0.type == "Lower Back" || $0.type == "Rear Delt" }
        }

        // Remove exercises with injured joints or muscles
        for joint in jointinjuries {
            filteredWorkoutList_type = filteredWorkoutList_type.filter { !$0.joints.contains(joint) }
        }
        for muscle in muscleinjuries {
            filteredWorkoutList_type = filteredWorkoutList_type.filter { !$0.muscles.contains(muscle) }
        }

        let filteredWorkoutList_compound = filteredWorkoutList_type.filter { $0.compound }

        // Append a random compound exercise
        if let randomExercise = filteredWorkoutList_compound.randomElement() {
            randomExercise.generateSetsAndReps(intensity: intensity)
            randomExercise.sets = 3
            final_workout.addExercise(randomExercise)
            final_workout.total_sets += 3
            let ex_time = calculateTotalTime(exercise: randomExercise)
            final_workout.res_duration -= ex_time
//            print("--------------")
//            print("appended first compound exercise \(randomExercise.name)")
        }

        var num_sets: Int
        var availableExercises: [Exercise]

        if (intensity == "Low") {
            num_sets = Int.random(in: 9...11)
            availableExercises = filteredWorkoutList_type.filter { $0.intensity < 4 }
        } else if (intensity == "Medium") {
            num_sets = Int.random(in: 11...13)
            availableExercises = filteredWorkoutList_type.filter { $0.intensity < 5 }
        } else if (intensity == "High") {
            num_sets = Int.random(in: 15...17)
            availableExercises = filteredWorkoutList_type
        } else {
            num_sets = Int.random(in: 19...22)
            availableExercises = filteredWorkoutList_type.filter { $0.intensity >= 3 }
        }

//        print("outside loop")
//        print("res time is: \(final_workout.res_duration)")
        while final_workout.total_sets <= num_sets && final_workout.res_duration - 300 > 0 {
//            print("starting loop")
            if let randomExercise = availableExercises.randomElement() {
                if !final_workout.exercises.contains(where: { $0.name == randomExercise.name }) {
                    randomExercise.generateSetsAndReps(intensity: intensity)
                    final_workout.addExercise(randomExercise)
                    final_workout.total_sets += randomExercise.sets ?? 0
                    let ex_time = calculateTotalTime(exercise: randomExercise)
                    final_workout.res_duration -= ex_time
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
        final_workout.calcProportions()
    }
    
    
}

extension Workout {
    func saveToUserDefaults() {
        let encoder = JSONEncoder()
        var savedWorkouts = Workout.loadSavedWorkouts()
        savedWorkouts.append(self)

        if let encodedWorkouts = try? encoder.encode(savedWorkouts) {
            UserDefaults.standard.set(encodedWorkouts, forKey: "savedWorkouts")
            UserDefaults.standard.synchronize()
            print("Workout saved successfully: \(self.name), \(self.type), \(self.duration)")
        } else {
            print("Failed to encode and save workouts.")
        }
    }

    static func loadSavedWorkouts() -> [Workout] {
        let decoder = JSONDecoder()
        if let savedWorkoutsData = UserDefaults.standard.data(forKey: "savedWorkouts") {
            if let decodedWorkouts = try? decoder.decode([Workout].self, from: savedWorkoutsData) {
                print("Loaded workouts: \(decodedWorkouts.map { $0.name })")
                return decodedWorkouts
            } else {
                print("Failed to decode saved workouts.")
            }
        } else {
            print("No saved workouts found in UserDefaults.")
        }
        return []
    }

    static func deleteWorkout(at offsets: IndexSet) {
        var savedWorkouts = Workout.loadSavedWorkouts()
        savedWorkouts.remove(atOffsets: offsets)

        // Save updated array back to UserDefaults
        let encoder = JSONEncoder()
        if let encodedWorkouts = try? encoder.encode(savedWorkouts) {
            UserDefaults.standard.set(encodedWorkouts, forKey: "savedWorkouts")
            UserDefaults.standard.synchronize()
            print("Workout deleted successfully.")
        } else {
            print("Failed to encode and save workouts after deletion.")
        }
    }
}

#Preview {
    GenerateWorkout2(workout: "Chest", intensity: "Medium", duration: "1h", translatedDuration: 3600, muscleinjuries: [], jointinjuries: [])
}
