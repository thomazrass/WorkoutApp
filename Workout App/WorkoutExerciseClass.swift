//
//  WorkoutClass.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2024-07-20.
//

import Foundation

class Exercise {
    
    var type: String
    var name : String
    var compound: Bool
    var muscles: [String]
    var joints: [String]
    var freeweight: Bool
    var sets: Int?
    var repRange: (min: Int, max: Int)?
    var rest: Int?
    
    init(type: String, name: String, compound: Bool, muscles: [String] = [], joints: [String] = [], freeweight: Bool) {
        
        self.type = type
        self.name = name
        self.compound = compound
        self.muscles = muscles
        self.joints = joints
        self.freeweight = freeweight
        self.sets = 0
        
    }
    
    static func == (lhs: Exercise, rhs: Exercise) -> Bool {
            return lhs.name == rhs.name &&
                   lhs.type == rhs.type &&
                   lhs.compound == rhs.compound &&
                   lhs.muscles == rhs.muscles &&
                   lhs.joints == rhs.joints &&
                   lhs.freeweight == rhs.freeweight
        }
    
    func generateSetsAndReps(intensity: String) {
        // Base values
        var sets: Int
        var minReps: Int
        var maxReps: Int
        var rest: Int

        // Default values for compound and isolation
        if self.compound {
            let weightedSets = [2, 2, 3, 3, 4]
            sets = weightedSets.randomElement()!
            minReps = 6
            maxReps = 10
            rest = 100 // Rest in seconds
        } else {
            let weightedSets = [2, 2, 3, 3, 4]
            sets = weightedSets.randomElement()!
            minReps = 8
            maxReps = 12
            rest = 70
        }

        // Adjust based on intensity
        switch intensity {
        case "Low":
            minReps += 2
            maxReps += 3
            sets -= 1
            rest += 15
        case "Medium":
            // No changes for medium intensity
            break
        case "High":
            minReps -= 1
            maxReps -= 2
        case "Kill me":
            minReps -= 2
            maxReps -= 4
            sets += Int.random(in:1...2)
            rest -= 30
        default:
            break
        }

        // Ensure reps and rest are within reasonable limits
        self.repRange = (max(4, minReps), max(minReps + 1, maxReps)) // Minimum 1 rep and ensure max is bigger than min
        self.rest = max(15, rest) // Minimum 15 seconds of rest
        self.sets = sets
    }
    
}

class Workout: ObservableObject {
    var type: String
    var duration: String
    var intensity: String
    @Published var exercises: [Exercise] = [] // Make exercises observable
    var total_sets: Int = 0

    init(type: String, duration: String, intensity: String) {
        self.type = type
        self.duration = duration
        self.intensity = intensity
    }

    func addExercise(_ exercise: Exercise) {
        exercises.append(exercise)
    }

    func clear() {
            exercises.removeAll()
            total_sets = 0
        }
    
    func replace(exercise: Exercise, filteredList: [Exercise]) {
        // Extract properties from the exercise to be replaced
        let tempcompound = exercise.compound
        let temptype = exercise.type
        // Filter the replacement list to match the compound type and exclude conflicting joints
        var templist = filteredList.filter { $0.compound == tempcompound && $0.type == temptype}
        templist.removeAll(where: { $0.name == exercise.name })
        // Find the index of the matching exercise in the current list and replace it
        for i in 0..<self.exercises.count {
            if self.exercises[i] == exercise { // Requires `Exercise` to conform to `Equatable`
                if let replacement = templist.randomElement() {
                    self.exercises[i] = replacement // Replace with a random matching exercise
                    self.exercises[i].sets = exercise.sets
                    self.exercises[i].repRange = exercise.repRange
                    self.exercises[i].rest = exercise.rest
                }
            }
        }
    }


    
}


let allExercises: [Exercise] = [
    
    //Chest
    Exercise(type: "Chest", name: "Bench Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Chest", name: "Dumbbell Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Chest", name: "Dumbbell Fly", compound: false, muscles: ["Chest"], joints: ["Front Delt"], freeweight: true),
    Exercise(type: "Chest", name: "Pec Deck", compound: false, muscles: ["Chest"], joints: ["Front Delt"], freeweight: false),
    Exercise(type: "Chest", name: "Machine Chest Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false),
    Exercise(type: "Chest", name: "Smith Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false),
    
    //Chest incline Variations
    Exercise(type: "Upper Chest", name: "Incline Bench Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Upper Chest", name: "Incline Dumbbell Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Upper Chest", name: "Incline Dumbbell Fly", compound: false, muscles: ["Upper Chest"], joints: ["Front Delt"], freeweight: true),
    Exercise(type: "Upper Chest", name: "Incline Machine Chest Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false),
    Exercise(type: "Upper Chest", name: "Incline Smith Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false),

    // Chest decline variations
    Exercise(type: "Lower Chest", name: "Decline Machine Chest Press", compound: true, muscles: ["Lower Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false),
    Exercise(type: "Lower Chest", name: "Decline Smith Press", compound: true, muscles: ["Lower Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false),
    Exercise(type: "Lower Chest", name: "Chest Dips", compound: true, muscles: ["Lower Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true),
    
    
    //Triceps
    Exercise(type: "Triceps", name: "Dips", compound: true, muscles: ["Lower Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow"], freeweight: true),
    Exercise(type: "Triceps", name: "Machine Dips", compound: false, muscles: ["Triceps", "Front Delt"], joints: ["Front Delt", "Elbow"], freeweight: false),
    Exercise(type: "Triceps", name: "Tricep Extension", compound: false, muscles: ["Triceps", "Core"], joints: ["Elbow"], freeweight: false),
    Exercise(type: "Triceps", name: "Skull Crushers", compound: false, muscles: ["Triceps"], joints: ["Elbow"], freeweight: true),
    Exercise(type: "Triceps", name: "Machine Skull Crushers", compound: false, muscles: ["Triceps"], joints: ["Elbow"], freeweight: false),
    Exercise(type: "Triceps", name: "Close Grip Bench Press", compound: true, muscles: ["Triceps", "Chest"], joints: ["Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Triceps", name: "Tricep Kick-Back", compound: false, muscles: ["Triceps"], joints: [], freeweight: true),
    
    //Shoulders
    Exercise(type: "Shoulders", name: "Barbbell Shoulder Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Shoulders", name: "Dumbbell Shoulder Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true),
    Exercise(type: "Shoulders", name: "Dumbbell Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: true),
    Exercise(type: "Shoulders", name: "Machine Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: false),
    Exercise(type: "Shoulders", name: "Cable Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: false),
    Exercise(type: "Rear Delt", name: "Rear Dumbbell Lateral Raise", compound: false, muscles: ["Rear Delt"], joints: ["Rear Delt"], freeweight: true),
    Exercise(type: "Rear Delt", name: "Reverse Pec Deck", compound: false, muscles: ["Rear Delt"], joints: ["Rear Delt"], freeweight: false),
    
    //Biceps
    Exercise(type: "Biceps", name: "Ez Bar Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true),
    Exercise(type: "Biceps", name: "Dumbbell Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true),
    Exercise(type: "Biceps", name: "Ez Bar Preacher Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true),
    Exercise(type: "Biceps", name: "Dumbbel Preacher Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true),
    Exercise(type: "Biceps", name: "Spider Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true),
    Exercise(type: "Biceps", name: "Incline Dumbbel Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true),
    
    //Back
    Exercise(type: "Lats", name: "Lateral Pulldown", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Rear Dealts", "Forearm"], joints: [], freeweight: false),
    Exercise(type: "Lats", name: "Pull-Ups", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Rear Dealts", "Forearm"], joints: [], freeweight: false),
    Exercise(type: "Lower Back", name: "Deadlifts", compound: true, muscles: ["Glutes", "Traps", "Rhomboid", "Forearm", "Quads", "Hamstrings"], joints: [], freeweight: true),
    Exercise(type: "Lower Back", name: "Back Extensions", compound: false, muscles: ["Lower Back"], joints: [], freeweight: true),
    Exercise(type: "Lats", name: "Chin-Ups", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Forearm", "Biceps"], joints: [], freeweight: false),
    Exercise(type: "Traps", name: "Barbell Row", compound: true, muscles: ["Traps", "Rear Dealts", "Forearm", "Lower Back"], joints: [], freeweight: true),
    Exercise(type: "Traps", name: "Dumbbell Row", compound: true, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: ["Knee"], freeweight: true),
    Exercise(type: "Traps", name: "Seated Row", compound: false, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: [], freeweight: false),
    Exercise(type: "Traps", name: "Machine Row", compound: false, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: [], freeweight: false),
    Exercise(type: "Traps", name: "T-Bar Row", compound: true, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: [], freeweight: false),
    Exercise(type: "Lats", name: "Lat Pushdown", compound: false, muscles: ["Lats"], joints: [], freeweight: false),
    Exercise(type: "Lats", name: "Machine Pulldown", compound: false, muscles: ["Lats", "Forearm"], joints: [], freeweight: false),
    
    //Quads
    Exercise(type: "Quads", name: "Barbell Squat", compound: true, muscles: ["Quads", "Glutes", "Hamstrings"], joints: ["Knee", "Ankle"], freeweight: true),
    Exercise(type: "Quads", name: "Dumbbell Goblet Squat", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true),
    Exercise(type: "Quads", name: "Front Squat", compound: true, muscles: ["Quads", "Core"], joints: ["Knee", "Ankle"], freeweight: true),
    Exercise(type: "Quads", name: "Leg Press", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: false),
    Exercise(type: "Quads", name: "Bulgarian Split Squat", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true),
    Exercise(type: "Quads", name: "Lunges", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true),
    Exercise(type: "Quads", name: "Step-Ups", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true),
    Exercise(type: "Quads", name: "Leg Extension", compound: false, muscles: ["Quads"], joints: ["Knee"], freeweight: false),

    //Hamstrings
    Exercise(type: "Hamstrings", name: "Romanian Deadlift", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true),
    Exercise(type: "Hamstrings", name: "Stiff-Leg Deadlift", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true),
    Exercise(type: "Hamstrings", name: "Seated Leg Curl", compound: false, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: false),
    Exercise(type: "Hamstrings", name: "Lying Leg Curl", compound: false, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: false),
    Exercise(type: "Hamstrings", name: "Nordic Hamstring Curl", compound: true, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: true),
    Exercise(type: "Hamstrings", name: "Good Mornings", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true),
    Exercise(type: "Hamstrings", name: "Cable Pull-Through", compound: true, muscles: ["Hamstrings", "Glutes"], joints: ["Hip"], freeweight: false),

    //Calves
    Exercise(type: "Calves", name: "Standing Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: true),
    Exercise(type: "Calves", name: "Seated Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: true),
    Exercise(type: "Calves", name: "Leg Press Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: false),
    
]

