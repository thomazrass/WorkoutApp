import SwiftUI

struct GenerateWorkoutWithAI: View {
    var workout: String
    var intensity: String
    var duration: String
    var translatedDuration: Int
    var muscleinjuries: [String]
    var jointinjuries: [String]
    var res_duration: Int
    @Binding var path: NavigationPath

    
    @State private var dislikedExercises: [Exercise] = [] // Use @State for dynamic updates
    @State private var excludedMuscles: [Muscles] = []    // Use @State for dynamic updates
    
    var generatedExercises: [Exercise] = []
    @State private var proportions: [(String, Double)] = []
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false 
    @State private var showPopup = false
    @State private var workoutName: String = ""
    @StateObject var final_workout: Workout
    
    var injuries: [String] {
        return muscleinjuries + jointinjuries
    }
    
    
    init(
        workout: String,
        intensity: String,
        duration: String,
        translatedDuration: Int,
        muscleinjuries: [String],
        jointinjuries: [String],
        path: Binding<NavigationPath> = .constant(NavigationPath())
    ) {
        self.workout            = workout
        self.intensity          = intensity
        self.duration           = duration
        self.translatedDuration = translatedDuration
        self.muscleinjuries     = muscleinjuries
        self.jointinjuries      = jointinjuries
        self.res_duration       = translatedDuration          // keep yours

        // bind it
        self._path = path                                      // ← note underscore!

        // create the StateObject
        _final_workout = StateObject(
            wrappedValue: Workout(type: workout,
                                  duration: duration,
                                  intensity: intensity,
                                  res_duration: translatedDuration)
        )
    }

    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient in red tones
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 10) {
                    Text("AI Generated Workout")
                        .font(.largeTitle)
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
                    
                    VStack(spacing: 5) {
                        Text("Muscle Proportions")
                            .font(.headline)
                            .foregroundColor(.white)
                        muscleProportionView()
                            .padding(.top, 10)
                    }
                    .padding(.bottom, 22)
                    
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
                    .padding(.top, -50)
                    
                    
                    Text("Total sets: \(final_workout.total_sets)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.top, -20)
                    
                    VStack {
                        HStack(spacing: 10) {
                            
                            //New Workout button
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
                            
                            //Save Workout button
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
                        
                        Button {
                            DispatchQueue.main.async {
                                path.append(AppRoute.logWorkout(final_workout))
                            }
                            print("GenerateWorkoutWithAI")
                        } label: {
                            Text("Start Workout")
                              .fontWeight(.bold)
                              .foregroundColor(.white)
                              .frame(maxWidth: .infinity, minHeight: 50)
                              .background(Color.green)
                              .cornerRadius(15)
                        }
                        .padding(.horizontal)
                        
                    }
                }
                .padding(.bottom, 20)
                
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.3).ignoresSafeArea()
                        ProgressView("Generating workout...")
                            .font(.headline)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(10)
                            .shadow(radius: 10)
                    }
                }
                
                if showPopup {
                    workoutPopup
                }
            }
        }
        
        .onAppear {

            dislikedExercises = loadDislikedExercises()
            excludedMuscles = loadExcludedMuscles()

            // Print for debugging
            print("Disliked Exercises: \(dislikedExercises.map(\.name))")
            print("Excluded Muscles: \(excludedMuscles.map(\.name))")
            
            for ex in dislikedExercises {
                print("\(ex.name) : \(ex.id)")
            }

//            isLoading = true // Start loading
//            generateworkout()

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
    
    func generateworkout() {
        print("hello")
        ApiCaller.shared.sendRequest(
            workoutType: workout,
            intensity: intensity,
            duration: duration,
            dislikedExercises: dislikedExercises,
            injuries: injuries,
            excludedMuscles: excludedMuscles
        ) { result in
            DispatchQueue.main.async {
                            isLoading = false // Stop loading once the API call is complete
                        }
            switch result {
            case .success(let response):
//                print("Generated Workout Plan: \(response)")
                processResponse(response: response)
            case .failure(let error):
                print("Error: \(error.localizedDescription)")
            }
        }
        
    }
    
    private func muscleProportionView() -> some View {
        
        ScrollView(.horizontal, showsIndicators: false) {
            
            HStack(spacing: 15) {
                ForEach(proportions, id: \.0) { muscle, proportion in
                    if let temp = allMuscles.first(where: { $0.name == muscle }) {
                        VStack {
                            
                            Image(temp.image)
                                .resizable()
                                //.scaledToFit() // Keeps the aspect ratio intact
                                .frame(width: 70, height: 70) // Uniform size for all images
                                .clipped() // Ensures the image does not exceed the frame
                                .cornerRadius(15)
                            Text("\(Int(proportion * 100))%")
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                        .padding(.vertical, 5)
                        .cornerRadius(10)
                        .shadow(color: Color.black.opacity(0.7), radius: 3, x: 0, y: 3)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    func processResponse(response: String) {
        // Convert the response string into a dictionary
        if let data = response.data(using: .utf8) {
            do {
                if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let choices = jsonResponse["choices"] as? [[String: Any]],
                   let message = choices.first?["message"] as? [String: Any],
                   let content = message["content"] as? String {
                    
                    print("Raw Content: \(content)")

                    // Attempt to extract the JSON part from the content
                    if let jsonStartIndex = content.range(of: "{"),
                       let jsonEndIndex = content.range(of: "}", options: .backwards) {
                        let jsonWorkout = content[jsonStartIndex.lowerBound...jsonEndIndex.upperBound]
                        print("Extracted JSON Workout Plan: \(jsonWorkout)")
                        
                        // Parse the JSON workout plan
                        if let jsonData = jsonWorkout.data(using: .utf8),
                           let workoutPlan = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
                           let exercises = workoutPlan["exercises"] as? [[String: Any]] {
                            
                            print("Parsed JSON Workout Plan: \(workoutPlan)")
                            
                            for exerciseDict in exercises {
                                if let exerciseName = exerciseDict["name"] as? String,
                                   let sets = exerciseDict["sets"] as? Int, let minreps = exerciseDict["min reps"] as? Int, let maxreps = exerciseDict["max reps"] as? Int, let rest = exerciseDict["rest"] as? Int {
                                    print("Exercise: \(exerciseName), Sets: \(sets)")
                                    
                                    // Find the corresponding Exercise object in `allExercises`
                                    if let ex = allExercises.first(where: { $0.name == exerciseName }) {
                                        let exercise = ex
                                        let reprange = RepRange(min: minreps, max: maxreps)
                                        exercise.sets = sets
                                        final_workout.total_sets += sets
                                        exercise.repRange = reprange
                                        exercise.rest = rest
                                        
                                        // Add the exercise to the workout
                                        final_workout.addExercise(exercise)
                                        proportions = final_workout.calcProportions()
                                    } else {
                                        print("Exercise \(exerciseName) not found in allExercises.")
                                    }
                                }
                            }
                        }
                    }
                }
            } catch {
                print("Error parsing response: \(error.localizedDescription)")
            }
        }
    }
    
    func replaceExercise(at index: Int) {
        // Filter available exercises based on constraints
        let availableExercises = allExercises

        // Replace the exercise using the existing function
        let currentExercise = final_workout.exercises[index]
        final_workout.replace(exercise: currentExercise, filteredList: availableExercises)
        proportions = final_workout.calcProportions()
    }
    
}





#Preview {
    GenerateWorkoutWithAI(workout: "Chest", intensity: "Medium", duration: "30 min", translatedDuration: 1800, muscleinjuries: [], jointinjuries: [])
}
