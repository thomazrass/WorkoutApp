


import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Firebase


struct GenerateWorkout2: View {
    var workout: String
    var intensity: String
    var duration: String
    var translatedDuration: Int
    var muscleinjuries: [String]
    var jointinjuries: [String]
    var res_duration: Int
    var extratime: Int = loadExtraRestTime()
    @State private var didAppear = false
    let db = Firestore.firestore()


    @Binding var path: NavigationPath
    
    @State private var dislikedExercises: [Exercise] = [] // Use @State for dynamic updates
    @State private var excludedMuscles: [Muscles] = []    // Use @State for dynamic updates

    @State private var showPopup = false
    @State private var workoutName: String = ""
    @StateObject var final_workout: Workout
    @Environment(\.dismiss) private var dismiss
    @State private var proportions: [(String, Double)] = []

    init(
        workout: String,
        intensity: String,
        duration: String,
        translatedDuration: Int,
        muscleinjuries: [String],
        jointinjuries: [String],
        // 🔸 NEW — add a binding for the path
        path: Binding<NavigationPath> = .constant(NavigationPath())   // default for previews
    ) {
        self.workout           = workout
        self.intensity         = intensity
        self.duration          = duration
        self.translatedDuration = translatedDuration
        self.muscleinjuries    = muscleinjuries
        self.jointinjuries     = jointinjuries
        self.res_duration      = translatedDuration

        // assign the binding
        self._path = path                //  ⬅️ note the leading underscore

        // create the StateObject
        _final_workout = StateObject(
            wrappedValue: Workout(type: workout,
                                  duration: duration,
                                  intensity: intensity,
                                  res_duration: translatedDuration)
        )
    }


    var body: some View {

                ZStack {
                    // Background gradient in red tones
                    LinearGradient(
                        gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()


                    VStack(spacing: 10) {
                        Text("Generated Workout")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.top, 15)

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
                        
                        .padding(.top, -30)


                        Text("Total sets: \(final_workout.total_sets)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.bottom, -20)
                        VStack (spacing: 5) {
                            HStack(spacing: 10) {
                                // Regenerate Workout button
                                Button(action: {
                                    final_workout.clear()
                                    final_workout.res_duration = translatedDuration
                                    generateWorkout()
                                    proportions = final_workout.calcProportions()
                                }) {
                                    Text("Regenerate")
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity, minHeight: 50)
                                        .padding()
                                        .background(LinearGradient(
                                            gradient: Gradient(colors: [Color(red: 0.8, green: 0, blue: 0), Color(red: 0.1, green: 0, blue: 0)]),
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
                                            gradient: Gradient(colors: [Color(red: 0.8, green: 0, blue: 0), Color(red: 0.1, green: 0, blue: 0)]),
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
                                            gradient: Gradient(colors: [Color(red: 0.8, green: 0, blue: 0), Color(red: 0.1, green: 0, blue: 0)]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ))
                                        .cornerRadius(15)
                                        .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
                                }
                            }
                            Button {

                                path.append(AppRoute.logWorkout(final_workout))
                                
                                print("GenerateWorkout2")
                            } label: {
                                Text("Start Workout")
                                  .fontWeight(.bold)
                                  .foregroundColor(.white)
                                  .frame(maxWidth: .infinity, minHeight: 50)
                                  .background(LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0, green: 0.1, blue: 0), Color(red: 0, green: 0.7, blue: 0)]),
                                      startPoint: .leading,
                                      endPoint: .trailing
                                  ))
                                  .cornerRadius(15)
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
            
                .onAppear {
                    guard !didAppear else { return }
                    didAppear = true

                    dislikedExercises = loadDislikedExercises()
                    excludedMuscles = loadExcludedMuscles()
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
                            final_workout.saveToFirestore()
                            print("saved to Firebase")
                            showPopup = false
                        }) {
                            Text("Save")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0, green: 0.1, blue: 0), Color(red: 0, green: 0.8, blue: 0)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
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
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0.8, green: 0, blue: 0), Color(red: 0.1, green: 0, blue: 0)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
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
        let availableExercises = allExercises

        // Replace the exercise using the existing function
        let currentExercise = final_workout.exercises[index]
        final_workout.replace(exercise: currentExercise, filteredList: availableExercises)
        proportions = final_workout.calcProportions()
    }


    func generateWorkout() {
        var filteredWorkoutList_type: [Exercise] = []

        // Filter by type and remove injury-prone exercises
        if workout == "Chest" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Chest" || $0.type == "Lower Chest" || $0.type == "Upper Chest" }
            
        } else if workout == "Arms" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Triceps" || $0.type == "Biceps" || $0.type == "Forearm" }
            
        } else if workout == "Back" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Lats" || $0.type == "Traps" || $0.type == "Lower Back" || $0.type == "Rear Delt" }
            
        } else if workout == "Legs" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Quads" || $0.type == "Hamstrings" || $0.type == "Glutes" || $0.type == "Calves" }
            
        } else if workout == "Push" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Triceps" || $0.type == "Chest" }
            
        } else if workout == "Upper Body" {
            filteredWorkoutList_type = allExercises.filter { $0.type == "Shoulders" || $0.type == "Chest" || $0.type == "Lower Chest" || $0.type == "Upper Chest" || $0.type == "Lats" || $0.type == "Traps" || $0.type == "Rear Delt" || $0.type == "Triceps" || $0.type == "Biceps"}
        } else if workout == "Full Body" {
            filteredWorkoutList_type = allExercises
        } else if workout == "Lower Body" {
            filteredWorkoutList_type = allExercises.filter {
                    $0.type == "Quads" || $0.type == "Hamstrings" || $0.type == "Glutes" || $0.type == "Calves" || $0.type == "Lower Back" || $0.type == "Core"
                }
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
        
        for ex in dislikedExercises {
            filteredWorkoutList_type = filteredWorkoutList_type.filter { $0.name != ex.name }
        }
        
        for mus in excludedMuscles {
            filteredWorkoutList_type = filteredWorkoutList_type.filter { workout in
                !workout.muscles.contains(mus.name)
            }
        }

       

        let filteredWorkoutList_compound = filteredWorkoutList_type.filter { $0.compound }

        if workout != "Upper Body" && workout != "Full Body" && workout != "Lower Body"{
            // Append a random compound exercise
            if let randomExercise = filteredWorkoutList_compound.randomElement() {
                randomExercise.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                randomExercise.sets = 3
                final_workout.addExercise(randomExercise)
                final_workout.total_sets += 3
                let ex_time = calculateTotalTime(exercise: randomExercise)
                final_workout.res_duration -= ex_time
            }
        }

        var num_sets: Int
        var availableExercises: [Exercise]

        if intensity == "Low" {
            num_sets = Int.random(in: 9...11)
            if workout != "Upper Body" {
                availableExercises = filteredWorkoutList_type.filter { $0.intensity < 4 }
            }
            else {
                availableExercises = filteredWorkoutList_type
            }
        } else if intensity == "Medium" {
            num_sets = Int.random(in: 11...13)
            if workout != "Upper Body" {
                availableExercises = filteredWorkoutList_type.filter { $0.intensity < 5 }
            }
            else {
                availableExercises = filteredWorkoutList_type
            }
        } else if intensity == "High" {
            num_sets = Int.random(in: 15...17)
            if workout != "Upper Body" {
                availableExercises = filteredWorkoutList_type
            }
            else {
                availableExercises = filteredWorkoutList_type
            }
        } else {
            num_sets = Int.random(in: 19...22)
            if workout != "Upper Body" {
                availableExercises = filteredWorkoutList_type.filter { $0.intensity >= 3 }
            }
            else {
                availableExercises = filteredWorkoutList_type
            }
        }

        // Track counts for specific muscle groups
        var bicepsCount = 0
        var tricepsCount = 0
        var shouldersCount = 0
        var quadsCount = 0
        var hamstringsCount = 0
        var glutesCount = 0
        var calvesCount = 0
        var latsCount = 0
        var rowsCount = 0
        var pushCount = 0
        var pullCount = 0
        var maxArmCount = 0
        
        let isolationExercises = availableExercises.filter { !$0.compound }
        
        if (workout == "Upper Body" && duration != "30min" && duration != "45min") {
            let compoundExercises = availableExercises.filter { $0.compound }

            availableExercises = compoundExercises + isolationExercises.prefix(2) // Allow at most 2 isolation moves
        }
        else if (workout == "Lower Body" && duration != "30min" && duration != "45min") {
            let compoundExercises = availableExercises.filter { $0.compound }

            availableExercises = compoundExercises + isolationExercises.prefix(3) // Allow at most 2 isolation moves
        }
        
        else if workout == "Upper Body" {
            availableExercises = availableExercises.filter { $0.compound }
        }
        
        else if workout == "Lower Body" {
            availableExercises = availableExercises.filter { $0.compound }
        }


        while final_workout.total_sets <= num_sets && final_workout.res_duration - 300 > 0 {
            if let randomExercise = availableExercises.randomElement() {
                // Handle Pull workout constraints
                if workout == "Pull" {
                    if randomExercise.type == "Biceps" {
                        let maxBicepsCount = num_sets / 3
                        if bicepsCount >= maxBicepsCount {
                            availableExercises.removeAll { $0.name == randomExercise.name }
                            continue
                        }
                    } else if randomExercise.type == "Lats" {
                        latsCount += 1
                    } else if randomExercise.type.contains("Row") {
                        rowsCount += 1
                    }
                }

                // Handle Push workout constraints
                if workout == "Push" {
                    let maxCount = num_sets / 2
                    if randomExercise.type == "Triceps" && tricepsCount >= maxCount {
                        availableExercises.removeAll { $0.name == randomExercise.name }
                        continue
                    } else if randomExercise.type == "Shoulders" && shouldersCount >= maxCount {
                        availableExercises.removeAll { $0.name == randomExercise.name }
                        continue
                    }
                }

                // Handle Legs workout constraints
                if workout == "Legs" {
                    let maxCalvesCount = num_sets / 3
                    if randomExercise.type == "Calves" && calvesCount >= maxCalvesCount {
                        availableExercises.removeAll { $0.name == randomExercise.name }
                        continue
                    }
                }
                
                if workout == "Lower Body" {
                    let maxCalvesCount = num_sets / 3
                    var anteriorChainSets = quadsCount
                    var posteriorChainSets = hamstringsCount + glutesCount + (final_workout.exercises.contains(where: { $0.muscles.contains("Lower Back") }) ? 1 : 0)

                    // If no compound lift has been added yet, prioritize adding one
                    if final_workout.exercises.allSatisfy({ !$0.name.contains("Squat") && !$0.name.contains("Deadlift") }),
                       let majorLift = filteredWorkoutList_compound.first(where: { $0.name.contains("Squat") || $0.name.contains("Deadlift") }),
                       !final_workout.exercises.contains(where: { $0.name == majorLift.name }) {
                        majorLift.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                        final_workout.addExercise(majorLift)
                        final_workout.total_sets += majorLift.sets ?? 3
                        let ex_time = calculateTotalTime(exercise: majorLift)
                        final_workout.res_duration -= ex_time

                        if majorLift.muscles.contains("Quads") {
                            anteriorChainSets += majorLift.sets ?? 1
                            quadsCount += majorLift.sets ?? 1
                        }
                        if majorLift.muscles.contains(where: { ["Hamstrings", "Glutes", "Lower Back"].contains($0) }) {
                            posteriorChainSets += majorLift.sets ?? 1
                            hamstringsCount += majorLift.sets ?? 1
                            glutesCount += majorLift.sets ?? 1
                        }
                        if majorLift.muscles.contains("Calves") {
                            calvesCount += majorLift.sets ?? 1
                        }

                        availableExercises.removeAll { $0.name == majorLift.name }
                    }

                    // Constraint-based filtering before adding a new exercise
                    if randomExercise.type == "Calves" && calvesCount >= maxCalvesCount {
                        availableExercises.removeAll { $0.name == randomExercise.name }
                        continue
                    }

                    if randomExercise.muscles.contains("Quads") && anteriorChainSets >= num_sets / 2 {
                        availableExercises.removeAll { $0.name == randomExercise.name }
                        continue
                    }

                    if randomExercise.muscles.contains(where: { ["Hamstrings", "Glutes", "Lower Back"].contains($0) }) &&
                       posteriorChainSets >= num_sets / 2 {
                        availableExercises.removeAll { $0.name == randomExercise.name }
                        continue
                    }
                }
                
                if workout == "Full Body" {
                    let targetLowerSets = num_sets / 2
                    let targetUpperSets = num_sets - targetLowerSets

                    var lowerBodySets = 0
                    var upperBodySets = 0

                    var lowerBodyExercises = availableExercises.filter {
                        $0.muscles.contains(where: { ["Quads", "Hamstrings", "Glutes", "Calves"].contains($0) })
                    }

                    var upperBodyExercises = availableExercises.filter {
                        $0.muscles.contains(where: { ["Chest", "Upper Chest", "Lower Chest", "Lats", "Traps", "Rear Delt", "Back", "Row"].contains($0) })
                    }
                    
                    let smallMuscleGroups = ["Calves", "Forearm", "Biceps", "Triceps", "Delts"]
                    let smallExerciseNames = ["Calf Raise", "Bicep Curl", "Lateral Raise", "Tricep Kickback"]

                    let bigLiftsFirst = (lowerBodyExercises + upperBodyExercises).filter {
                        ex in
                        !smallMuscleGroups.contains(where: { ex.muscles.contains($0) }) &&
                        !smallExerciseNames.contains(where: { ex.name.localizedCaseInsensitiveContains($0) })
                    }

                    if let firstExercise = bigLiftsFirst.randomElement() {
                        firstExercise.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                        let sets = firstExercise.sets ?? 0
                        let time = calculateTotalTime(exercise: firstExercise)

                        final_workout.addExercise(firstExercise)
                        final_workout.total_sets += sets
                        final_workout.res_duration -= time

                        if lowerBodyExercises.contains(where: { $0.name == firstExercise.name }) {
                            lowerBodySets += sets
                            lowerBodyExercises.removeAll { $0.name == firstExercise.name }
                        } else {
                            upperBodySets += sets
                            upperBodyExercises.removeAll { $0.name == firstExercise.name }
                        }
                    }


                    let preferLowerFirst = Bool.random()  // true or false randomly

                    while (lowerBodySets < targetLowerSets || upperBodySets < targetUpperSets) &&
                          final_workout.res_duration > 300 &&
                          (!lowerBodyExercises.isEmpty || !upperBodyExercises.isEmpty) {

                        let lowerNeeded = lowerBodySets < targetLowerSets && !lowerBodyExercises.isEmpty
                        let upperNeeded = upperBodySets < targetUpperSets && !upperBodyExercises.isEmpty

                        let chooseLower = preferLowerFirst ? lowerNeeded : upperNeeded == false && lowerNeeded
                        let chooseUpper = !preferLowerFirst ? upperNeeded : lowerNeeded == false && upperNeeded

                        let selectedExercise: Exercise?

                        if chooseLower {
                            selectedExercise = lowerBodyExercises.randomElement()
                        } else if chooseUpper {
                            selectedExercise = upperBodyExercises.randomElement()
                        } else {
                            break
                        }

                        guard let ex = selectedExercise,
                              !final_workout.exercises.contains(where: { $0.name == ex.name }) else {
                            continue
                        }

                        ex.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                        let sets = ex.sets ?? 0
                        let time = calculateTotalTime(exercise: ex)

                        if final_workout.res_duration - time < 300 {
                            break // avoid going under target time
                        }

                        final_workout.addExercise(ex)
                        final_workout.total_sets += sets
                        final_workout.res_duration -= time

                        if lowerBodyExercises.contains(where: { $0.name == ex.name }) {
                            lowerBodySets += sets
                            lowerBodyExercises.removeAll { $0.name == ex.name }
                        } else {
                            upperBodySets += sets
                            upperBodyExercises.removeAll { $0.name == ex.name }
                        }
                    }

                    proportions = final_workout.calcProportions()
                    return
                }


                
                if workout == "Upper Body" {
                    // Separate push and pull exercises
                    var pushExercises = availableExercises.filter { ["Chest", "Triceps", "Shoulders"].contains($0.type) }
                    var pullExercises = availableExercises.filter { ["Lats", "Traps", "Rear Delt", "Biceps"].contains($0.type) }

                    let targetPushSets = num_sets / 2
                    let targetPullSets = num_sets / 2

                    var currentPushSets = 0
                    var currentPullSets = 0

                    // Alternate adding push and pull exercises until desired sets are met
                    while (currentPushSets < targetPushSets || currentPullSets < targetPullSets) &&
                          final_workout.res_duration - 300 > 0 &&
                          (!pushExercises.isEmpty || !pullExercises.isEmpty) {

                        var selectedExercise: Exercise?

                        if currentPushSets < targetPushSets, let ex = pushExercises.randomElement() {
                            selectedExercise = ex
                        } else if currentPullSets < targetPullSets, let ex = pullExercises.randomElement() {
                            selectedExercise = ex
                        }

                        if let exercise = selectedExercise,
                           !final_workout.exercises.contains(where: { $0.name == exercise.name }) {

                            exercise.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                            final_workout.addExercise(exercise)
                            final_workout.total_sets += exercise.sets ?? 0

                            if ["Chest", "Triceps", "Shoulders"].contains(exercise.type) {
                                currentPushSets += exercise.sets ?? 1
                            } else {
                                currentPullSets += exercise.sets ?? 1
                            }

                            let ex_time = calculateTotalTime(exercise: exercise)
                            final_workout.res_duration -= ex_time

                            // Remove from respective pool
                            if ["Chest", "Triceps", "Shoulders"].contains(exercise.type) {
                                pushExercises.removeAll { $0.name == exercise.name }
                            } else {
                                pullExercises.removeAll { $0.name == exercise.name }
                            }
                        }
                    }

                    // Top-up if needed (any type), while respecting total sets
                    var remainingExercises = isolationExercises
                    while final_workout.total_sets < num_sets && final_workout.res_duration - 300 > 0 && !remainingExercises.isEmpty {
                        if let ex = remainingExercises.randomElement(),
                           !final_workout.exercises.contains(where: { $0.name == ex.name }) {

                            ex.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                            final_workout.addExercise(ex)
                            final_workout.total_sets += ex.sets ?? 0

                            let ex_time = calculateTotalTime(exercise: ex)
                            final_workout.res_duration -= ex_time

                            remainingExercises.removeAll { $0.name == ex.name }
                        } else {
                            break
                        }
                    }

                }
                

                // Add exercise and track counts
                if !final_workout.exercises.contains(where: { $0.name == randomExercise.name }) {
                    randomExercise.generateSetsAndReps(intensity: intensity, extraRest: extratime)
                    final_workout.addExercise(randomExercise)
                    final_workout.total_sets += randomExercise.sets ?? 0

                    // Update counts based on type
                    switch randomExercise.type {
                    case "Biceps":
                        bicepsCount += randomExercise.sets ?? 1
                        maxArmCount += randomExercise.sets ?? 1
                    case "Triceps":
                        tricepsCount += randomExercise.sets ?? 1
                        maxArmCount += randomExercise.sets ?? 1
                    case "Shoulders":
                        shouldersCount += randomExercise.sets ?? 1
                        maxArmCount += randomExercise.sets ?? 1
                    case "Quads":
                        quadsCount += randomExercise.sets ?? 1
                    case "Hamstrings":
                        hamstringsCount += randomExercise.sets ?? 1
                    case "Glutes":
                        glutesCount += randomExercise.sets ?? 1
                    case "Calves":
                        calvesCount += randomExercise.sets ?? 1
                    case "Lats":
                        latsCount += randomExercise.sets ?? 1
                    case "Row":
                        rowsCount += randomExercise.sets ?? 1
                    default:
                        break
                    }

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

        proportions = final_workout.calcProportions()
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


    
    
}

struct GradientRedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.bold())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: configuration.isPressed
                                       ? [Color(red: 0.6, green: 0, blue: 0),
                                          Color(red: 0.4, green: 0, blue: 0)]
                                       : [Color(red: 0.8, green: 0, blue: 0),
                                          Color(red: 0.6, green: 0, blue: 0)]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 3)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}


extension Workout {
    
    func saveToFirestore() {
            guard let uid = Auth.auth().currentUser?.uid else {
                print("User not logged in.")
                return
            }

            let db = Firestore.firestore()
            let workoutData: [String: Any] = [
                "name": self.name,
                "type": self.type,
                "intensity": self.intensity,
                "duration": self.duration,
                "date": Timestamp(date: Date()),
                "exercises": self.exercises.map { ex in
                    return [
                        "name": ex.name,
                        "sets": ex.sets ?? 0,
                        "repRange": [
                            "min": ex.repRange?.min ?? 0,
                            "max": ex.repRange?.max ?? 0
                        ],
                        "rest": ex.rest ?? 0
                    ]
                }
            ]

            db.collection("users")
                .document(uid)
                .collection("workouts")
                .addDocument(data: workoutData) { error in
                    if let error = error {
                        print("Error saving workout: \(error.localizedDescription)")
                    } else {
                        print("Workout saved to Firestore!")
                    }
                }
        }
    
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
    NavigationStack {
        GenerateWorkout2(workout: "Full Body",
                         intensity: "Low",
                         duration: "1h",
                         translatedDuration: 3600,
                         muscleinjuries: [],
                         jointinjuries: [],
                         path: .constant(NavigationPath()))   // dummy binding
    }
}



