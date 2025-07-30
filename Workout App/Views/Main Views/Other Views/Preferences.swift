import SwiftUI

struct Preferences: View {
    @State private var dislikedExercises: [Exercise] = []
    @State private var excludedMuscles: [Muscles] = []
    @State private var prefersMoreRest: Bool = false
    @State private var extraRestTime: String = ""
    @Binding var path: NavigationPath

    var body: some View {
        NavigationView {
            ZStack {
                    // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 5) {
                        Text("Preferences")
                            .font(.largeTitle)
                            .bold()
                            .padding(.bottom)
                            .padding(.top)
                            .foregroundColor(Color.white)
                        
                        // Disliked Exercises Section
                        Section {
                            ScrollView {
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 8) {
                                    ForEach(allExercises, id: \.id) { exercise in
                                        exerciseRow(for: exercise)
                                    }
                                }
                            }
                            .padding(.horizontal, 10)
                            .frame(height: 250)
                        } header: {
                            headerView(title: "Disliked Exercises", clearAction: clearDislikedExercises)
                                .foregroundColor(Color.white)
                        }
                        
                        .padding(.bottom)
                        
                        //Excluded Muscles Section
                        Section {
                            ScrollView {
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 8) {
                                    ForEach(allMuscles, id: \.id) { muscle in
                                        muscleRow(for: muscle)
                                    }
                                }
                            }
                            .padding(.horizontal, 10)
                            .frame(height: 150)
                        } header: {
                            headerView(title: "Excluded Muscles", clearAction: clearExcludedMuscles)
                                .foregroundColor(Color.white)
                        }
                        .padding(.bottom, 10)
                        
                        // Rest Time Preference Section
                        Section {
                            VStack(alignment: .leading, spacing: 10) {
                                Toggle("Prefer More Rest Time", isOn: $prefersMoreRest)
                                    .onChange(of: prefersMoreRest) { _ in savePreferences() }
                                    .foregroundColor(.white)
                                
                                if prefersMoreRest {
                                    HStack {
                                        Text("Extra Rest Time (s):")
                                            .foregroundColor(.white)
                                        Spacer()
                                        TextField("Seconds", text: $extraRestTime)
                                            .keyboardType(.numberPad)
                                            .padding(8)
                                            .background(Color.white.opacity(0.2))
                                            .cornerRadius(8)
                                            .frame(width: 81)
                                            .foregroundColor(.white)
                                            .onChange(of: extraRestTime) {
                                                extraRestTime = extraRestTime.filter { $0.isNumber }
                                                savePreferences()
                                            }
                                    }
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                            .padding(.horizontal)
                        } header: {
                            headerView(title: "Rest Time")
                                .padding(.top, 10)
                        }
                        .foregroundColor(Color.white)
                        
                        
                        Spacer()
                        
                        // Save Button
                        Button(action: {
                            savePreferences()
                            printSavedPreferences()
                        }) {
                            Text("Save Preferences")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0, green: 0, blue: 0.1), Color(red: 0, green: 0, blue: 0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .cornerRadius(10)
                                .padding(.horizontal)
                        }
                        
                    }
                    .padding()
                    .onAppear {
                        loadPreferences()
                    }
                }
            }
        }
    }

    private func headerView(title: String, clearAction: (() -> Void)? = nil) -> some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            if let action = clearAction {
                Button(action: action) {
                    Text("Clear")
                        .font(.subheadline)
                        .foregroundColor(.red.opacity(0.8))
                }
            }
        }
        .padding(.horizontal)
    }


    private func exerciseRow(for exercise: Exercise) -> some View {
        HStack {
            Text(exercise.name)
                .font(.caption)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundColor(.white)

            Spacer()

            CheckboxView(
                isChecked: Binding(
                    get: { dislikedExercises.contains { $0.id == exercise.id } },
                    set: { isChecked in
                        if isChecked {
                            dislikedExercises.append(exercise)
                        } else {
                            dislikedExercises.removeAll { $0.id == exercise.id }
                        }
                    }
                )
            )
        }
        .padding(8)
        .background(Color.white.opacity(0.05)) // darker card feel
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
        )
    }



    private func muscleRow(for muscle: Muscles) -> some View {
        HStack {
            Text(muscle.name)
                .font(.caption)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundColor(.white)

            Spacer()

            CheckboxView(
                isChecked: Binding(
                    get: {
                        excludedMuscles.contains { $0.name == muscle.name }
                    },
                    set: { isChecked in
                        if isChecked {
                            if !excludedMuscles.contains(where: { $0.name == muscle.name }) {
                                excludedMuscles.append(muscle)
                            }
                        } else {
                            excludedMuscles.removeAll { $0.name == muscle.name }
                        }
                    }
                )
            )
        }
        .padding(8)
        .background(Color.white.opacity(0.05)) // subtle dark card background
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
        )
    }


    func clearDislikedExercises() {
        dislikedExercises.removeAll()
        savePreferences()
    }
    
    func clearExcludedMuscles() {
        excludedMuscles.removeAll()
        savePreferences()
    }

    func savePreferences() {
        // Remove duplicates based on the `id` or `name`
        dislikedExercises = Array(Set(dislikedExercises))
        excludedMuscles = Array(Set(excludedMuscles))

        let defaults = UserDefaults.standard
        let encoder = JSONEncoder()

        do {
            // Save disliked exercises
            let dislikedExercisesData = try encoder.encode(dislikedExercises)
            defaults.set(dislikedExercisesData, forKey: "DislikedExercises")

            // Save excluded muscles
            let excludedMusclesData = try encoder.encode(excludedMuscles)
            defaults.set(excludedMusclesData, forKey: "ExcludedMuscles")

            // Save rest preferences
            defaults.set(prefersMoreRest, forKey: "PrefersMoreRest")
            
            if !prefersMoreRest {
                extraRestTime = "0"
            }

            if let extraRestTimeValue = Int(extraRestTime) {
                defaults.set(extraRestTimeValue, forKey: "ExtraRestTime")
            }

            print("Preferences saved successfully!")
        } catch {
            print("Failed to save preferences: \(error)")
        }
    }

    func clearSavedPreferences() {
        let defaults = UserDefaults.standard
        
        // Remove keys associated with preferences
        defaults.removeObject(forKey: "DislikedExercises")
        defaults.removeObject(forKey: "ExcludedMuscles")
        defaults.removeObject(forKey: "PrefersMoreRest")
        defaults.removeObject(forKey: "ExtraRestTime")
        
        print("All saved preferences have been cleared.")
    }

    func loadPreferences() {
        let defaults = UserDefaults.standard
        let decoder = JSONDecoder()

        // Load disliked exercises
        if let exerciseData = defaults.data(forKey: "DislikedExercises") {
            do {
                dislikedExercises = try decoder.decode([Exercise].self, from: exerciseData)
            } catch {
                print("Failed to load disliked exercises: \(error)")
            }
        }

        // Load excluded muscles
        if let muscleData = defaults.data(forKey: "ExcludedMuscles") {
            do {
                excludedMuscles = try decoder.decode([Muscles].self, from: muscleData)
            } catch {
                print("Failed to load excluded muscles: \(error)")
            }
        }

        // Load rest preferences
        prefersMoreRest = defaults.bool(forKey: "PrefersMoreRest")
        if let savedRestTime = defaults.object(forKey: "ExtraRestTime") as? Int {
            extraRestTime = String(savedRestTime)
        }

        print("Preferences loaded successfully!")
        
        printSavedPreferences()
    }
}

struct CheckboxView: View {
    @Binding var isChecked: Bool

    var body: some View {
        Button(action: {
            isChecked.toggle()
        }) {
            Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                .foregroundColor(isChecked ? Color.green : Color.white.opacity(0.7))
                .font(.system(size: 22, weight: .medium))
        }
        .buttonStyle(BorderlessButtonStyle())
    }
}


func loadDislikedExercises() -> [Exercise] {
    print("Starting load disliked exercises")
    let defaults = UserDefaults.standard
    let decoder = JSONDecoder()

    if let exerciseData = defaults.data(forKey: "DislikedExercises") {
        do {
            let exercises = try decoder.decode([Exercise].self, from: exerciseData)
            let uniqueExercises = Array(Set(exercises)) // Remove duplicates based on `Hashable`
            print("Loaded unique disliked exercises: \(uniqueExercises.map(\.name))")
            return uniqueExercises
        } catch {
            print("Failed to load disliked exercises: \(error)")
        }
    }
    return [] // Return an empty array if no data is found
}

func printSavedPreferences() {
    let defaults = UserDefaults.standard
    let decoder = JSONDecoder()

    // Disliked Exercises
    if let dislikedExercisesData = defaults.data(forKey: "DislikedExercises") {
        do {
            let dislikedExercises = try decoder.decode([Exercise].self, from: dislikedExercisesData)
            print("Disliked Exercises:")
            for exercise in dislikedExercises {
                print("- \(exercise.name) : \(exercise.id)")
            }
        } catch {
            print("Failed to decode disliked exercises: \(error)")
        }
    } else {
        print("No disliked exercises saved.")
    }

    // Excluded Muscles
    if let excludedMusclesData = defaults.data(forKey: "ExcludedMuscles") {
        do {
            let excludedMuscles = try decoder.decode([Muscles].self, from: excludedMusclesData)
            print("Excluded Muscles:")
            for muscle in excludedMuscles {
                print("- \(muscle.name) : \(muscle.id)")
            }
        } catch {
            print("Failed to decode excluded muscles: \(error)")
        }
    } else {
        print("No excluded muscles saved.")
    }

    // Rest Preferences
    let prefersMoreRest = defaults.bool(forKey: "PrefersMoreRest")
    print("Prefers More Rest: \(prefersMoreRest)")

    if let extraRestTime = defaults.object(forKey: "ExtraRestTime") as? Int {
        print("Extra Rest Time: \(extraRestTime) seconds")
    } else {
        print("No extra rest time saved.")
    }
}

func loadExtraRestTime() -> Int {
    let defaults = UserDefaults.standard
    
    // Fetch the saved extra rest time (default to 0 if not present)
    if let savedRestTime = defaults.object(forKey: "ExtraRestTime") as? Int {
        print("Loaded extra time: \(savedRestTime)")
        return savedRestTime
    }
    
    return 0 // Return an empty string if no value is saved
}

func loadExcludedMuscles() -> [Muscles] {
    print("Starting load excluded muscles")
    let defaults = UserDefaults.standard
    let decoder = JSONDecoder()

    if let muscleData = defaults.data(forKey: "ExcludedMuscles") {
        do {
            let muscles = try decoder.decode([Muscles].self, from: muscleData)
            let uniqueMuscles = Array(Set(muscles)) // Remove duplicates
            print("Loaded excluded muscles: \(uniqueMuscles.map(\.name))")
            return uniqueMuscles
        } catch {
            print("Failed to load excluded muscles: \(error)")
        }
    }
    return [] // Return an empty array if no data is found
}



#Preview {
    Preferences(path: .constant(NavigationPath()))
}
