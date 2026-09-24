import SwiftUI

struct CreateWorkout: View {
    var types = ["Chest", "Back", "Legs", "Arms", "Push", "Pull", "Upper Body", "Full Body", "Lower Body"]
    @State private var selectedType: String = "Chest"
    @State private var chosenName: String = ""
    @State private var exercises: [Exercise] = []
    @State private var searchQuery: String = ""
    @State private var showDropdown: Bool = false
    @Binding var path: NavigationPath
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            ScrollView {
                VStack {
                    Text("Create Workout")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                        .padding(.top, 10)
                        .padding(.bottom, 40)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Select Type")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())] // 3 items per row
                        
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(types, id: \.self) { type in
                                Text(type)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity)
                                    .background(selectedType == type ? Color.blue : Color.white.opacity(0.3))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                                    .onTapGesture {
                                        selectedType = type
                                    }
                            }
                        }
                        .padding()
                        
                        .pickerStyle(.segmented)
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.3)))
                        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                        
                        Text("Name")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        ZStack(alignment: .leading) {
                            if chosenName.isEmpty {
                                Text("Enter name")
                                    .foregroundColor(Color.white.opacity(0.7))
                                    .padding(.leading, 8)
                            }
                            TextField("", text: $chosenName)
                                .foregroundColor(.white)
                                .padding()
                        }
                        .background(Color.white.opacity(0.3))
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)

                    }
                    
                    HStack {
                        Text("Exercises")
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.top, 10)
                    
                    // Placeholder for the dropdown trigger
                    ZStack(alignment: .leading) {
                        if searchQuery.isEmpty {
                            Text("Search for exercises")
                                .foregroundColor(Color.white.opacity(0.7))
                                .padding(.leading, 8)
                        }
                        TextField("", text: $searchQuery)
                            .onChange(of: searchQuery) { newValue in
                                print("Search query changed to: \(newValue)")
                                let filtered = filteredExercises()
                                print("Filtered: \(filtered.map { $0.name })")
                                showDropdown = !newValue.isEmpty && !filtered.isEmpty
                            }
                        .foregroundColor(.white)
                        .padding()
                    }
                    .background(Color.white.opacity(0.3))
                    .cornerRadius(10)
                    
                    List {
                        ForEach($exercises.indices, id: \.self) { index in
                            ExerciseRow(exercise: $exercises[index])
                        }
                        .onDelete(perform: deleteRow)
                        .background(Color.white.opacity(0.5))
                    }
                    .scrollContentBackground(.hidden)
                    .cornerRadius(15)
                    .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                    .frame(height: 200)
                    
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
                    .disabled(chosenName.isEmpty || exercises.isEmpty)
                    .opacity((chosenName.isEmpty || exercises.isEmpty) ? 0.3 : 1)
                }
                .padding()
                .padding(.bottom, 80)
            }
            .scrollDismissesKeyboard(.interactively)
            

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
                .position(x: UIScreen.main.bounds.width / 2, y: 350) // Position below the search bar
            }
        }
        .alert(errorMessage, isPresented: $showError) {
                    Button("OK", role: .cancel) { }
                }
    }
    

    func filteredExercises() -> [Exercise] {
        let filtered = allExercises.filter { exercise in
            searchQuery.isEmpty || exercise.name.lowercased().contains(searchQuery.lowercased())
        }
        print("Filtered exercises: \(filtered.map { $0.name })")
        return filtered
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
            intensity: exercise.intensity,
            bodyweight: exercise.bodyweight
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
    
    @State private var showError = false
    @State private var errorMessage = ""

    func saveWorkout() {
        guard !chosenName.isEmpty else {
                errorMessage = "Please enter a workout name."
                showError = true
                return
        }
        guard !exercises.isEmpty else {
            errorMessage = "Add at least one exercise."
            showError = true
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
        Task {
            await workout.saveToFirestore()
            // Optional: only show success after the write completes
            await MainActor.run {
                errorMessage = "Workout “\(workout.name)” saved!"
                showError = true
            }
        }
        // give feedback
        errorMessage = "Workout “\(workout.name)” saved!"
        showError = true
    }
}

struct ExerciseRow: View {
    @Binding var exercise: Exercise

    var body: some View {
        VStack(alignment: .leading) {
            Text(exercise.name)
                .font(.headline)

            HStack(spacing: 12) {
                Spacer()

                // Compact Picker for Sets
                VStack {
                    Text("Sets")
                        .font(.subheadline)
                    Picker("Sets", selection: Binding(
                        get: { exercise.sets ?? 0 },
                        set: { exercise.sets = $0 }
                    )) {
                        ForEach(0..<21) { value in
                            Text("\(value)").tag(value)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 60, height: 80) // Smaller size
                    .clipped() // Ensures the wheel doesn't exceed its frame
                    .padding(.top, -20)
                }

                Text("x")
                    .font(.title)

                // Compact Pickers for Rep Range
                    VStack {
                        Text("Min")
                            .font(.subheadline)
                        Picker("Min", selection: Binding(
                            get: { exercise.repRange?.min ?? 0 },
                            set: {
                                let max = exercise.repRange?.max ?? $0
                                exercise.repRange = RepRange(min: $0, max: max)
                            }
                        )) {
                            ForEach(0..<101) { value in
                                Text("\(value)").tag(value)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 60, height: 80) // Smaller size
                        .clipped()
                        .padding(.top, -20)
                    }

                    VStack {
                        Text("Max")
                            .font(.subheadline)
                        Picker("Max", selection: Binding(
                            get: { exercise.repRange?.max ?? 0 },
                            set: {
                                let min = exercise.repRange?.min ?? $0
                                exercise.repRange = RepRange(min: min, max: $0)
                            }
                        )) {
                            ForEach(0..<101) { value in
                                Text("\(value)").tag(value)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 60, height: 80) // Smaller size
                        .clipped()
                        .padding(.top, -20)
                    }
            }
            .padding(.vertical, 3)
            .padding(.bottom, -5)
        }
    }
}



#Preview {
    CreateWorkout(path: .constant(NavigationPath()))
}
