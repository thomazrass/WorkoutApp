import SwiftUI

struct CreateWorkout: View {
    var types = ["Chest", "Back", "Legs", "Arms", "Push", "Pull"]
    @State private var selectedType: String = "Chest"
    @State private var chosenName: String = ""
    @State private var exercises: [Exercise] = []
    @State private var searchQuery: String = ""
    @State private var showDropdown: Bool = false

    var body: some View {
        ZStack {
            VStack {
                Text("Create Workout")
                    .font(.headline)
                    .fontWeight(.bold)
                    .padding(.top, 30)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Select Type")
                        .font(.headline)
                        .foregroundColor(.black)

                    Picker("Select Type", selection: $selectedType) {
                        ForEach(types, id: \.self) { type in
                            Text(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    Text("Name")
                        .font(.headline)
                        .foregroundColor(.black)

                    TextField("Enter name", text: $chosenName)
                        .padding(10)
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(8)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Text("Exercises")
                    .font(.headline)
                    .padding(.top, 10)

                // Placeholder for the dropdown trigger
                ZStack {
                    TextField("Search for exercises", text: $searchQuery, onEditingChanged: { isEditing in
                        showDropdown = !searchQuery.isEmpty
                    })
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(10)
                        .padding(.horizontal)
                        .onChange(of: searchQuery) { newValue in
                            showDropdown = !newValue.isEmpty
                        }
                }

                List {
                    ForEach($exercises.indices, id: \.self) { index in
                        ExerciseRow(exercise: $exercises[index])
                    }
                    .onDelete(perform: deleteRow)
                }
                .frame(height: 200)
                .cornerRadius(15)

                Button(action: saveWorkout) {
                    Text("Save Workout")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 200)
                        .background(Color.green)
                        .cornerRadius(10)
                }
                .padding(.top, 10)
            }
            .padding()

            // Dropdown overlay
            if showDropdown {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(filteredExercises(), id: \.name) { exercise in
                            HStack {
                                Text(exercise.name)
                                    .font(.subheadline)
                                    .foregroundColor(.black)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal)

                                Spacer()

                                Button(action: {
                                    addExercise(exercise)
                                    searchQuery = "" // Clear search query
                                    showDropdown = false // Hide dropdown
                                }) {
                                    Text("Add")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(5)
                                        .background(Color.blue)
                                        .cornerRadius(5)
                                }
                                .padding(.trailing)
                            }
                            .background(Color.white)
                            .onTapGesture {
                                addExercise(exercise)
                                searchQuery = "" // Clear search query
                                showDropdown = false // Hide dropdown
                            }

                            Divider() // Separator between dropdown items
                        }
                    }
                    .padding(.vertical, 5)
                }
                .background(Color.white)
                .cornerRadius(10)
                .shadow(radius: 5)
                .frame(maxHeight: 200)
                .padding(.horizontal, 20)
                .position(x: UIScreen.main.bounds.width / 2, y: 250) // Position below the search bar
            }
        }
    }

    func filteredExercises() -> [Exercise] {
        allExercises.filter { exercise in
            searchQuery.isEmpty || exercise.name.lowercased().contains(searchQuery.lowercased())
        }
    }

    func addExercise(_ exercise: Exercise) {
        let newExercise = Exercise(
            type: exercise.type,
            name: exercise.name,
            compound: exercise.compound,
            muscles: exercise.muscles,
            joints: exercise.joints,
            freeweight: exercise.freeweight,
            image: exercise.imageName,
            intensity: exercise.intensity
        )
        exercises.append(newExercise)
    }

    func deleteRow(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
    }

    func updateSetsReps() {
        for i in exercises.indices {
            // Ensure sets is initialized
            exercises[i].sets = exercises[i].sets ?? 0

            // Ensure repRange is initialized and valid
            if exercises[i].repRange == nil {
                exercises[i].repRange = RepRange(min: 8, max: 12) // Default range
            } else {
                let minReps = max(1, exercises[i].repRange?.min ?? 8) // Ensure minimum reps is at least 1
                let maxReps = max(minReps + 1, exercises[i].repRange?.max ?? 12) // Ensure maxReps > minReps
                exercises[i].repRange = RepRange(min: minReps, max: maxReps)
            }

            // Optionally set a default rest value if needed
            exercises[i].rest = exercises[i].rest ?? 60 // Default to 60 seconds if not set
        }
    }

    func saveWorkout() {
        guard !chosenName.isEmpty else {
            print("Workout name cannot be empty.")
            return
        }
        guard !exercises.isEmpty else {
            print("Workout must have at least one exercise.")
            return
        }
        
        updateSetsReps()

        let workout = Workout(
            type: selectedType,
            duration: "1h",
            intensity: "Medium",
            res_duration: 3600,
            name: chosenName
        )

        workout.exercises = exercises
        workout.saveToUserDefaults()
        print("Workout saved successfully: \(workout.name)")
        for exercise in workout.exercises {
            print("Exercise: \(exercise.name), Sets: \(exercise.sets ?? 0)")
        }
    }
}

struct ExerciseRow: View {
    @Binding var exercise: Exercise

    // A shared formatter for the number inputs
    private var numberFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none // No decimals
        formatter.maximumFractionDigits = 0
        formatter.allowsFloats = false
        formatter.zeroSymbol = "0"
        return formatter
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text(exercise.name)
                .font(.headline)

            HStack(spacing: 8) {
                Spacer()

                // Sets input
                TextField("Sets", value: Binding(
                    get: { exercise.sets ?? 0 },
                    set: { exercise.sets = $0 }
                ), formatter: numberFormatter)
                    .keyboardType(.numberPad)
                    .frame(width: 40)
                    .padding(5)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(5)

                Text("x")

                // Rep range input
                VStack(spacing: 4) {
                    HStack {
                        Text("min:")
                        TextField("Min Reps", value: Binding(
                            get: { exercise.repRange?.min ?? 0 },
                            set: {
                                let max = exercise.repRange?.max ?? $0
                                exercise.repRange = RepRange(min: $0, max: max)
                            }
                        ), formatter: numberFormatter)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                            .padding(5)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(5)
                    }
                    HStack {
                        Text("max:")
                        TextField("Max Reps", value: Binding(
                            get: { exercise.repRange?.max ?? 0 },
                            set: {
                                let min = exercise.repRange?.min ?? $0
                                exercise.repRange = RepRange(min: min, max: $0)
                            }
                        ), formatter: numberFormatter)
                            .keyboardType(.numberPad)
                            .frame(width: 60)
                            .padding(5)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(5)
                    }
                }
            }
        }
    }
}

#Preview {
    CreateWorkout()
}
