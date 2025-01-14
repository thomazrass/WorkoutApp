import Foundation
import SwiftUI

struct RepRange: Codable {
    var min: Int
    var max: Int
}

class Exercise: Codable {
    
    var type: String
    var name : String
    var compound: Bool
    var muscles: [String]
    var joints: [String]
    var freeweight: Bool
    var sets: Int?
    var repRange: RepRange?
    var rest: Int?
    var imageName: String
    var intensity: Int
    
    init(type: String, name: String, compound: Bool, muscles: [String] = [], joints: [String] = [], freeweight: Bool, image: String, intensity: Int) {
        
        self.type = type
        self.name = name
        self.compound = compound
        self.muscles = muscles
        self.joints = joints
        self.freeweight = freeweight
        self.sets = 0
        self.repRange = RepRange(min: 0, max: 0)
        self.imageName = image
        self.intensity = intensity
        
    }
    
    enum CodingKeys: CodingKey {
         case type, name, compound, muscles, joints, freeweight, sets, repRange, rest, imageName, intensity
     }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(String.self, forKey: .type)
        name = try container.decode(String.self, forKey: .name)
        compound = try container.decode(Bool.self, forKey: .compound)
        muscles = try container.decode([String].self, forKey: .muscles)
        joints = try container.decode([String].self, forKey: .joints)
        freeweight = try container.decode(Bool.self, forKey: .freeweight)
        sets = try container.decodeIfPresent(Int.self, forKey: .sets)
        repRange = try container.decodeIfPresent(RepRange.self, forKey: .repRange) // Decode as RepRange
        rest = try container.decodeIfPresent(Int.self, forKey: .rest)
        imageName = try container.decode(String.self, forKey: .imageName)
        intensity = try container.decode(Int.self, forKey: .intensity)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        try container.encode(name, forKey: .name)
        try container.encode(compound, forKey: .compound)
        try container.encode(muscles, forKey: .muscles)
        try container.encode(joints, forKey: .joints)
        try container.encode(freeweight, forKey: .freeweight)
        try container.encodeIfPresent(sets, forKey: .sets)
        try container.encodeIfPresent(repRange, forKey: .repRange) // Encode as RepRange
        try container.encodeIfPresent(rest, forKey: .rest)
        try container.encode(imageName, forKey: .imageName)
        try container.encode(intensity, forKey: .intensity)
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
            let weightedSets = [2, 3, 3, 4]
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
        self.repRange = RepRange(
            min: max(4, minReps),               // Ensure minReps is at least 4
            max: max(minReps + 1, maxReps)      // Ensure maxReps is at least 1 more than minReps
        )

        self.rest = max(15, rest) // Minimum 15 seconds of rest
        self.sets = sets
    }
    
}

class Workout: ObservableObject, Codable {
    var type: String
    var duration: String
    var intensity: String
    @Published var exercises: [Exercise] = [] // Make exercises observable
    var total_sets: Int = 0
    var res_duration: Int
    var name: String

    init(type: String, duration: String, intensity: String, res_duration: Int, name: String = "") {
        self.type = type
        self.duration = duration
        self.intensity = intensity
        self.res_duration = res_duration
        self.name = name
    }
    
    enum CodingKeys: String, CodingKey {
        case type, duration, intensity, exercises, total_sets, res_duration, name
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(String.self, forKey: .type)
        duration = try container.decode(String.self, forKey: .duration)
        intensity = try container.decode(String.self, forKey: .intensity)
        exercises = try container.decode([Exercise].self, forKey: .exercises)
        total_sets = try container.decode(Int.self, forKey: .total_sets)
        res_duration = try container.decode(Int.self, forKey: .res_duration)
        name = try container.decode(String.self, forKey: .name)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        try container.encode(duration, forKey: .duration)
        try container.encode(intensity, forKey: .intensity)
        try container.encode(exercises, forKey: .exercises)
        try container.encode(total_sets, forKey: .total_sets)
        try container.encode(res_duration, forKey: .res_duration)
        try container.encode(name, forKey: .name)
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
            if self.exercises[i] == exercise { // Requires Exercise to conform to Equatable
                if let replacement = templist.randomElement() {
                    self.exercises[i] = replacement // Replace with a random matching exercise
                    self.exercises[i].sets = exercise.sets
                    self.exercises[i].repRange = exercise.repRange
                    self.exercises[i].rest = exercise.rest
                }
            }
        }
    }
    
    func calcProportions() {
        var usedMuscles: [String: Double] = [:]

        // Count muscle usage
        for exercise in exercises {
            let weight = exercise.compound ? 0.5 : 1.0 // Weight for compound vs isolation
            for muscle in exercise.muscles {
                usedMuscles[muscle, default: 0.0] += Double(exercise.sets ?? 1) * weight
            }
        }

        // Debug: Print muscle usage counts
        print("Used muscles and counts: \(usedMuscles)")

        // Ensure total_sets is non-zero to avoid division by zero
        guard self.total_sets > 0 else {
            print("Error: Total sets is zero.")
            return
        }

        // Calculate proportions
        var proportions: [String: Double] = [:]
        for (muscle, count) in usedMuscles {
            proportions[muscle] = Double(count) / Double(self.total_sets)
        }

        // Sort proportions from highest to lowest
        let sortedProportions = proportions.sorted { $0.value > $1.value }

        // Debug: Print sorted proportions
        print("Proportions sorted: \(sortedProportions)")

        // Output for debugging
        for (muscle, proportion) in sortedProportions {
            print("\(muscle): \(proportion * 100)%")
        }
    }

    
    


    
}


let allExercises: [Exercise] = [
    
    //Chest
    Exercise(type: "Chest", name: "Bench Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "Pic_BarbellBenchpress", intensity: 5),
    Exercise(type: "Chest", name: "Dumbbell Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "Pic_DumbbellPress", intensity: 4),
    Exercise(type: "Chest", name: "Dumbbell Fly", compound: false, muscles: ["Chest"], joints: ["Front Delt"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Chest", name: "Pec Deck", compound: false, muscles: ["Chest"], joints: ["Front Delt"], freeweight: false, image: "", intensity: 2),
    Exercise(type: "Chest", name: "Machine Chest Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Chest", name: "Smith Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3),

    // Chest incline Variations
    Exercise(type: "Upper Chest", name: "Incline Bench Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Upper Chest", name: "Incline Dumbbell Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Upper Chest", name: "Incline Dumbbell Fly", compound: false, muscles: ["Upper Chest"], joints: ["Front Delt"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Upper Chest", name: "Incline Machine Chest Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Upper Chest", name: "Incline Smith Press", compound: true, muscles: ["Upper Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3),

    // Chest decline variations
    Exercise(type: "Lower Chest", name: "Decline Machine Chest Press", compound: true, muscles: ["Lower Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Lower Chest", name: "Chest Dips", compound: true, muscles: ["Lower Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4),

    //Triceps
    Exercise(type: "Triceps", name: "Dips", compound: true, muscles: ["Lower Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow"], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Triceps", name: "Machine Dips", compound: false, muscles: ["Triceps", "Front Delt"], joints: ["Front Delt", "Elbow"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Triceps", name: "Tricep Extension", compound: false, muscles: ["Triceps", "Core"], joints: ["Elbow"], freeweight: false, image: "", intensity: 2),
    Exercise(type: "Triceps", name: "Skull Crushers", compound: false, muscles: ["Triceps"], joints: ["Elbow"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Triceps", name: "Machine Skull Crushers", compound: false, muscles: ["Triceps"], joints: ["Elbow"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Triceps", name: "Close Grip Bench Press", compound: true, muscles: ["Triceps", "Chest"], joints: ["Elbow", "Wrist"], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Triceps", name: "Tricep Kick-Back", compound: false, muscles: ["Triceps"], joints: [], freeweight: true, image: "", intensity: 2),
    
    //Shoulders
    Exercise(type: "Shoulders", name: "Barbbell Shoulder Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Shoulders", name: "Dumbbell Shoulder Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Shoulders", name: "Dumbbell Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Shoulders", name: "Machine Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: false, image: "", intensity: 2),
    Exercise(type: "Shoulders", name: "Cable Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: false, image: "", intensity: 2),
    Exercise(type: "Rear Delt", name: "Rear Dumbbell Lateral Raise", compound: false, muscles: ["Rear Delt"], joints: ["Rear Delt"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Rear Delt", name: "Reverse Pec Deck", compound: false, muscles: ["Rear Delt"], joints: ["Rear Delt"], freeweight: false, image: "", intensity: 2),
    
    //Biceps
    Exercise(type: "Biceps", name: "Ez Bar Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Biceps", name: "Dumbbell Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Biceps", name: "Ez Bar Preacher Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Biceps", name: "Dumbbel Preacher Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Biceps", name: "Spider Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Biceps", name: "Incline Dumbbel Curl", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3),
    
    //Back
    Exercise(type: "Lats", name: "Lateral Pulldown", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Rear Dealts", "Forearm"], joints: [], freeweight: false, image: "", intensity: 4),
    Exercise(type: "Lats", name: "Pull-Ups", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Rear Dealts", "Forearm"], joints: [], freeweight: false, image: "Pic_pullup", intensity: 5),
    Exercise(type: "Lower Back", name: "Deadlifts", compound: true, muscles: ["Glutes", "Traps", "Rhomboid", "Forearm", "Quads", "Hamstrings"], joints: [], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Lower Back", name: "Back Extensions", compound: false, muscles: ["Lower Back"], joints: [], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Lats", name: "Chin-Ups", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Forearm", "Biceps"], joints: [], freeweight: false, image: "", intensity: 4),
    Exercise(type: "Traps", name: "Barbell Row", compound: true, muscles: ["Traps", "Rear Dealts", "Forearm", "Lower Back"], joints: [], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Traps", name: "Dumbbell Row", compound: true, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: ["Knee"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Traps", name: "Seated Row", compound: false, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: [], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Traps", name: "Machine Row", compound: false, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: [], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Traps", name: "T-Bar Row", compound: true, muscles: ["Traps", "Rear Dealts", "Forearm"], joints: [], freeweight: false, image: "", intensity: 4),
    Exercise(type: "Lats", name: "Lat Pushdown", compound: false, muscles: ["Lats"], joints: [], freeweight: false, image: "", intensity: 2),
    Exercise(type: "Lats", name: "Machine Pulldown", compound: false, muscles: ["Lats", "Forearm"], joints: [], freeweight: false, image: "", intensity: 3),

    
    //Quads
    Exercise(type: "Quads", name: "Barbell Squat", compound: true, muscles: ["Quads", "Glutes", "Hamstrings"], joints: ["Knee", "Ankle"], freeweight: true, image: "Pic_BarbellSquat", intensity: 5),
    Exercise(type: "Quads", name: "Dumbbell Goblet Squat", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Quads", name: "Front Squat", compound: true, muscles: ["Quads", "Core"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Quads", name: "Leg Press", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: false, image: "", intensity: 4),
    Exercise(type: "Quads", name: "Bulgarian Split Squat", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Quads", name: "Lunges", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Quads", name: "Step-Ups", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 3),
    Exercise(type: "Quads", name: "Leg Extension", compound: false, muscles: ["Quads"], joints: ["Knee"], freeweight: false, image: "", intensity: 2),

    //Hamstrings
    Exercise(type: "Hamstrings", name: "Romanian Deadlift", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Hamstrings", name: "Stiff-Leg Deadlift", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true, image: "", intensity: 5),
    Exercise(type: "Hamstrings", name: "Seated Leg Curl", compound: false, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Hamstrings", name: "Lying Leg Curl", compound: false, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: false, image: "", intensity: 3),
    Exercise(type: "Hamstrings", name: "Nordic Hamstring Curl", compound: true, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: true, image: "", intensity: 4),
    Exercise(type: "Hamstrings", name: "Good Mornings", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true, image: "", intensity: 4),


    //Calves
    Exercise(type: "Calves", name: "Standing Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: true, image: "", intensity: 2),
    Exercise(type: "Calves", name: "Seated Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: true, image: "", intensity: 2),
    Exercise(type: "Calves", name: "Leg Press Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: false, image: "", intensity: 2),

    
]

class Muscles {
    var name: String
    var image: String
    
    init(name: String, image: String) {
        self.name = name
        self.image = image
    }
    
}

let biceps = Muscles(name: "Biceps", image: "biceps.jpg")
let triceps = Muscles(name: "Triceps", image: "triceps.jpg")
let chest = Muscles(name: "Chest", image: "chest.png")
let upperchest = Muscles(name: "Upper Chest", image: "chest.png")
let lowerchest = Muscles(name: "Lower Chest", image: "chest.png")
let quads = Muscles(name: "Quads", image: "quads.webp")
let hamstrings = Muscles(name: "Hamstrings", image: "hamstrings.jpg")
let reardelts = Muscles(name: "Rear Delts", image: "delts.jpg")
let calves = Muscles(name: "Calves", image: "calves.jpg")
let glutes = Muscles(name: "Glutes", image: "glutes.webp")
let lats = Muscles(name: "Lat", image: "lats.jpg")
let traps = Muscles(name: "Traps", image: "traps.jpeg")
let lowerback = Muscles(name: "Lower Back", image: "erector.avif")
let forearm = Muscles(name: "Forearm", image: "forearms.jpg")
let rhomboids = Muscles(name: "Rhomboids", image: "traps.jpeg")
let sidedelts = Muscles(name: "Side Delt", image: "delts.jpg")
let frontdelts = Muscles(name: "Front Delt", image: "delts.jpg")



