import SwiftUI

struct GenerateWorkout: View {
    var workout: String
    var intensity: String
    var duration: String
    var translatedDuration: String
    
    @State var selectedExercises: [String] = []

    // Custom initializer to set the selected exercises
    init(workout: String, intensity: String, duration: String, translatedDuration: String) {
        self.workout = workout
        self.intensity = intensity
        self.duration = duration
        self.translatedDuration = translatedDuration
        
        // Filter exercises directly within init without using `self`
        let filteredWorkoutList_type = allExercises.filter { $0.type == workout }
        let filteredWorkoutList_compound = filteredWorkoutList_type.filter { $0.compound }
        
        // Set selectedExercises by picking a random compound exercise
        if let exercise = filteredWorkoutList_compound.randomElement() {
            self._selectedExercises = State(initialValue: [exercise.name])
        } else {
            self._selectedExercises = State(initialValue: [])
        }
    }
    
    var body: some View {
        VStack {
            Text("Workout: \(workout)")
            Text("Intensity: \(intensity)")
            Text("Duration: \(duration)")
            
            List(selectedExercises, id: \.self) { exercise in
                Text(exercise)
            }
        }
        .padding()
        // Use onAppear to modify @State after the view is initialized
        .onAppear {
            var filteredWorkoutList_type = allExercises.filter { $0.type == workout }
            
            var i: Int
            
            if (intensity == "Low") { i = 4}
            else if (intensity == "Medium") {i = 6}
            else if (intensity == "High") {i = 8}
            else {i = 10}
            
            while selectedExercises.count < i {
                if let exercise = filteredWorkoutList_type.randomElement() {
                    if !selectedExercises.contains(exercise.name) { // Check if the exercise is not already in the list
                        selectedExercises.append(exercise.name)
                    }
                }
                
                // Remove already selected exercises to ensure uniqueness
                filteredWorkoutList_type.removeAll { exercise in
                    selectedExercises.contains(exercise.name)
                }
                
                // Break if no more exercises are left to avoid infinite loop
                if filteredWorkoutList_type.isEmpty {
                    break
                }
            }
        }
    }
}

#Preview {
    GenerateWorkout(workout: "Back", intensity: "High", duration: "1h", translatedDuration: "60")
}
