import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct RepRange: Codable {
    var min: Int
    var max: Int
}

class Exercise: Codable, Hashable, Identifiable {
    let id : UUID
    var type: String
    var name: String
    var compound: Bool
    var muscles: [String]
    var joints: [String]
    var freeweight: Bool
    var sets: Int?
    var repRange: RepRange?
    var rest: Int?
    var imageName: String
    var intensity: Int
    var bodyweight: Bool

    init(type: String, name: String, compound: Bool, muscles: [String] = [], joints: [String] = [], freeweight: Bool, image: String, intensity: Int, bodyweight: Bool) {
        self.id = UUID()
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
        self.bodyweight = bodyweight
    }

    enum CodingKeys: CodingKey {
        case type, name, compound, muscles, joints, freeweight, sets, repRange, rest, imageName, intensity, id, bodyweight
    }
    
    convenience init(name: String, sets: Int, rest: Int, repRange: RepRange) {
            self.init(
                type: "",
                name: name,
                compound: false,
                muscles: [],
                joints: [],
                freeweight: false,
                image: "",
                intensity: 0,
                bodyweight: false
            )
            self.sets = sets
            self.rest = rest
            self.repRange = repRange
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
        repRange = try container.decodeIfPresent(RepRange.self, forKey: .repRange)
        rest = try container.decodeIfPresent(Int.self, forKey: .rest)
        imageName = try container.decode(String.self, forKey: .imageName)
        intensity = try container.decode(Int.self, forKey: .intensity)
        id = try container.decode(UUID.self, forKey: .id)
        bodyweight = try container.decode(Bool.self, forKey: .bodyweight)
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
        try container.encodeIfPresent(repRange, forKey: .repRange)
        try container.encodeIfPresent(rest, forKey: .rest)
        try container.encode(imageName, forKey: .imageName)
        try container.encode(intensity, forKey: .intensity)
        try container.encode(id, forKey: .id)
        try container.encode(bodyweight, forKey: .bodyweight)
    }

    // Equatable conformance (required for Hashable)
    static func == (lhs: Exercise, rhs: Exercise) -> Bool {
        return lhs.id == rhs.id
    }

    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
    
    func generateSetsAndReps(intensity: String, extraRest: Int = 0) {
        // Base values
        var sets: Int
        var minReps: Int
        var maxReps: Int
        var rest: Int

        // Default values for compound and isolation
        if self.compound {
            let weightedSets = [2, 3, 3, 4]
            sets = weightedSets.randomElement()!
            let weightedminreps = [5, 6]
            minReps = weightedminreps.randomElement()!
            maxReps = 10
            rest = 180 + extraRest // Rest in seconds
        } else {
            let weightedSets = [2, 3, 3, 4]
            sets = weightedSets.randomElement()!
            minReps = 8
            maxReps = 12
            rest = 120 + extraRest
        }

        // Adjust based on intensity
        switch intensity {
        case "Low":
            minReps += [1,2].randomElement()!
            maxReps += [2,3].randomElement()!
            sets -= 1
            rest += 30
        case "Medium":
            // No changes for medium intensity
            break
        case "High":
            minReps -= [0,1].randomElement()!
            maxReps -= [1,2].randomElement()!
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
            min: max(3, minReps),               // Ensure minReps is at least 4
            max: max(minReps + 1, maxReps)      // Ensure maxReps is at least 1 more than minReps
        )

        self.rest = max(20, rest) // Minimum 15 seconds of rest
        self.sets = sets
    }
    
}

class Workout: ObservableObject, Codable {
    var id: String?
    var type: String
    var firestoreId: String?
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
    
    static func fromFirestore(doc: DocumentSnapshot) -> Workout? {
            guard let data = doc.data() else { return nil }

            let name = data["name"] as? String ?? "Unnamed"
            let type = data["type"] as? String ?? "Unknown"
            let intensity = data["intensity"] as? String ?? "Medium"
            let duration = data["duration"] as? String ?? "30min"

            let exerciseDicts = data["exercises"] as? [[String: Any]] ?? []
            let exercises: [Exercise] = exerciseDicts.compactMap { dict in
                if let name = dict["name"] as? String,
                   let sets = dict["sets"] as? Int,
                   let rest = dict["rest"] as? Int,
                   let repRange = dict["repRange"] as? [String: Any],
                   let minReps = repRange["min"] as? Int,
                   let maxReps = repRange["max"] as? Int {
                    
                    let rep = RepRange(min: minReps, max: maxReps)
                    let ex = Exercise(name: name, sets: sets, rest: rest, repRange: rep)
                    return ex
                } else {
                    return nil
                }
            }


            let workout = Workout(type: type, duration: duration, intensity: intensity, res_duration: 0)
            workout.id = doc.documentID
            workout.name = name
            workout.exercises = exercises
            workout.total_sets = exercises.reduce(0) { $0 + ($1.sets ?? 0) }
            return workout
        }

    func clear() {
            exercises.removeAll()
            total_sets = 0
        }
    
    func replace(exercise: Exercise, filteredList: [Exercise]) {
        // Extract properties from the exercise to be replaced
        let tempcompound = exercise.compound
        let temptype = exercise.type
        var templist : [Exercise]
        
        if temptype != "Lower Back" {
            // Filter the replacement list to match the compound type and exclude conflicting joints
            templist = filteredList.filter { $0.compound == tempcompound && $0.type == temptype}
            templist.removeAll(where: { $0.name == exercise.name })
        }
        else {
            templist = filteredList.filter { $0.compound == tempcompound && $0.type == "Traps"}
            templist.removeAll(where: { $0.name == exercise.name })
        }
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
    
    func calcProportions() -> [(String, Double)] {
        var usedMuscles: [String: Double] = [:]
        var weight : Double
        
        // Count muscle usage
        for exercise in exercises {
            for muscle in exercise.muscles {
                weight = 1.0
                if exercise.compound {
                    if muscle == "Triceps" {
                        weight = 0.4
                    }
                    else if muscle == "Front Delt" {
                        weight = 0.2
                    }
                }
                
                if muscle == "Upper Chest" || muscle == "Lower Chest" {
                    usedMuscles["Chest", default: 0.0] += Double(exercise.sets ?? 1) * weight
                }
                
                else if muscle == "Rear Delt" || muscle == "Side Delt" || muscle == "Front Delt" {
                    usedMuscles["Delts", default: 0.0] += Double(exercise.sets ?? 1) * weight
                }
                
                else if muscle == "Forearm" && exercise.type != "Forearm" {
                    weight = 0.3
                    usedMuscles[muscle, default: 0.0] += Double(exercise.sets ?? 1) * weight

                }
                
                else {
                    usedMuscles[muscle, default: 0.0] += Double(exercise.sets ?? 1) * weight
                }
            }
        }

        // Debug: Print muscle usage counts
        print("Used muscles and counts: \(usedMuscles)")

        // Ensure total_sets is non-zero to avoid division by zero
        guard self.total_sets > 0 else {
            print("Error: Total sets is zero.")
            return []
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
        
        return sortedProportions
    }

}

extension Workout {
    private func exerciseToDict(_ ex: Exercise) -> [String: Any] {
        var dict: [String: Any] = [
            "id": ex.id.uuidString,
            "type": ex.type,
            "name": ex.name,
            "compound": ex.compound,
            "muscles": ex.muscles,
            "joints": ex.joints,
            "freeweight": ex.freeweight,
            "imageName": ex.imageName,
            "intensity": ex.intensity,
            "bodyweight": ex.bodyweight
        ]
        if let sets = ex.sets { dict["sets"] = sets }
        if let rest = ex.rest { dict["rest"] = rest }
        if let rep = ex.repRange { dict["repRange"] = ["min": rep.min, "max": rep.max] }
        return dict
    }

    private func toFirestoreDict(docId: String) -> [String: Any] {
        let exArray = exercises.map { exerciseToDict($0) }
        return [
            "id": docId,
            "name": name,
            "type": type,
            "intensity": intensity,
            "duration": duration,
            "total_sets": total_sets,
            "exercises": exArray,
            "createdAt": FieldValue.serverTimestamp(),
            "date": Timestamp(date: Date())
        ]
    }

    func saveToFirestore() async {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("No logged in user.")
            return
        }
        let db = Firestore.firestore()
        let coll = db.collection("users").document(uid).collection("workouts")

        let docRef: DocumentReference
        if let wid = self.id, !wid.isEmpty {
            docRef = coll.document(wid)
        } else {
            docRef = coll.document()
            self.id = docRef.documentID
        }

        let data = toFirestoreDict(docId: docRef.documentID)
        do {
            try await docRef.setData(data)
            print("✅ Workout saved with id: \(docRef.documentID)")
        } catch {
            print("🔥 Failed to save workout: \(error.localizedDescription)")
        }
    }
}


let allExercises: [Exercise] = [
    
    //Chest
    Exercise(type: "Chest", name: "Bench Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "Pic_BarbellBenchpress", intensity: 5, bodyweight: false),
    Exercise(type: "Chest", name: "Dumbbell Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "Pic_DumbbellPress", intensity: 4, bodyweight: false),
    Exercise(type: "Chest", name: "Dumbbell Flyes", compound: false, muscles: ["Chest"], joints: ["Front Delt"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Chest", name: "Pec Deck", compound: false, muscles: ["Chest"], joints: ["Front Delt"], freeweight: false, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Chest", name: "Machine Chest Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Chest", name: "Smith Press", compound: true, muscles: ["Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Chest", name: "Push-Ups", compound: true, muscles: ["Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: true),
    Exercise(type: "Chest", name: "Cable Flyes", compound: true, muscles: ["Chest"], joints: [], freeweight: false, image: "", intensity: 3, bodyweight: false),

    // Chest incline Variations
    Exercise(type: "Upper Chest", name: "Incline Barbell Bench Press", compound: true, muscles: ["Upper Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Upper Chest", name: "Incline Dumbbell Press", compound: true, muscles: ["Upper Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Upper Chest", name: "Incline Dumbbell Flyes", compound: false, muscles: ["Upper Chest", "Front Delt"], joints: ["Front Delt"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Upper Chest", name: "Incline Machine Chest Press", compound: true, muscles: ["Upper Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Upper Chest", name: "Incline Smith Press", compound: true, muscles: ["Upper Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: false),


    // Chest decline variations
    Exercise(type: "Lower Chest", name: "Decline Machine Chest Press", compound: true, muscles: ["Lower Chest", "Triceps"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Lower Chest", name: "Chest Dips", compound: true, muscles: ["Lower Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4, bodyweight: true),

    //Triceps
    Exercise(type: "Triceps", name: "Tricep Dips", compound: true, muscles: ["Lower Chest", "Triceps", "Front Delt"], joints: ["Front Delt", "Elbow"], freeweight: true, image: "", intensity: 4, bodyweight: true),
    Exercise(type: "Triceps", name: "Machine Dips", compound: false, muscles: ["Triceps", "Front Delt"], joints: ["Front Delt", "Elbow"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Triceps", name: "Cable Tricep Extensions", compound: false, muscles: ["Triceps", "Core"], joints: ["Elbow"], freeweight: false, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Triceps", name: "Skull Crushers", compound: false, muscles: ["Triceps"], joints: ["Elbow"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Triceps", name: "Close Grip Bench Press", compound: true, muscles: ["Triceps", "Chest"], joints: ["Elbow", "Wrist"], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Triceps", name: "Tricep Kick-Backs", compound: false, muscles: ["Triceps"], joints: [], freeweight: true, image: "", intensity: 2, bodyweight: false),
    
    //Shoulders
    Exercise(type: "Shoulders", name: "Barbell Shoulder Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Shoulders", name: "Dumbbell Shoulder Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Shoulders", name: "Standing Overhead Press", compound: true, muscles: ["Triceps", "Front Delt", "Side Delt"], joints: ["Front Delt", "Side Delt", "Elbow", "Wrist"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Shoulders", name: "Lateral Raises", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Shoulders", name: "Machine Lateral Raise", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: false, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Shoulders", name: "Cable Lateral Raises", compound: false, muscles: ["Side Delt"], joints: ["Side Delt"], freeweight: false, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Rear Delt", name: "Rear Lateral Raise", compound: false, muscles: ["Rear Delt"], joints: ["Rear Delt"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Rear Delt", name: "Reverse Pec Deck", compound: false, muscles: ["Rear Delt"], joints: ["Rear Delt"], freeweight: false, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Front Delt", name: "Arnold Press", compound: true, muscles: ["Side Delt", "Triceps"], joints: ["Side Delt", "Elbow"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Rear Delts", name: "Face Pulls", compound: false, muscles: ["Rear Delt"], joints: ["Read Delt"], freeweight: false, image: "", intensity: 3, bodyweight: false),

    // Biceps
    Exercise(type: "Biceps", name: "Ez Bar Curls", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Biceps", name: "Bicep Curls", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Biceps", name: "Preacher Curls", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Biceps", name: "Spider Curls", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Biceps", name: "Incline Dumbbell Curls", compound: false, muscles: ["Biceps"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Biceps", name: "Hammer Curls", compound: false, muscles: ["Forearm", "Biceps"], joints: ["Wrist", "Elbow"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Biceps", name: "Cable Curls", compound: false, muscles: ["Forearm", "Biceps"], joints: ["Wrist"], freeweight: false, image: "", intensity: 3, bodyweight: false),

    
    // Forearms
    Exercise(type: "Forearm", name: "Wrist Curls", compound: false, muscles: ["Forearm"], joints: ["Wrist"], freeweight: true, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Forearm", name: "Reverse Wrist Curls", compound: false, muscles: ["Forearm"], joints: ["Wrist"], freeweight: true, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Forearm", name: "Farmer's Walk", compound: true, muscles: ["Forearm", "Grip"], joints: [], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Forearm", name: "Dead Hangs", compound: true, muscles: ["Forearm", "Grip"], joints: [], freeweight: false, image: "", intensity: 4, bodyweight: true),
    Exercise(type: "Forearm", name: "Wrist Roller", compound: false, muscles: ["Forearm"], joints: ["Wrist"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    
    //Back
    Exercise(type: "Lats", name: "Lat Pulldowns", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Rear Dealt", "Forearm"], joints: [], freeweight: false, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Lats", name: "Pull-Ups", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Rear Dealt", "Forearm"], joints: [], freeweight: false, image: "Pic_pullup", intensity: 5, bodyweight: true),
    Exercise(type: "Lower Back", name: "Deadlifts", compound: true, muscles: ["Glutes", "Traps", "Rhomboid", "Forearm", "Quads", "Hamstrings"], joints: [], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Lower Back", name: "Back Extensions", compound: false, muscles: ["Lower Back"], joints: [], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Lats", name: "Chin-Ups", compound: true, muscles: ["Lat", "Traps", "Rhomboid", "Forearm", "Biceps"], joints: [], freeweight: false, image: "", intensity: 4, bodyweight: true),
    Exercise(type: "Traps", name: "Barbell Rows", compound: true, muscles: ["Traps", "Rear Dealt", "Forearm", "Lower Back"], joints: [], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Traps", name: "Dumbbell Rows", compound: true, muscles: ["Traps", "Rear Dealt", "Forearm"], joints: ["Knee"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Traps", name: "Seated Cable Rows", compound: false, muscles: ["Traps", "Rear Dealt", "Forearm"], joints: [], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Traps", name: "Machine Rows", compound: false, muscles: ["Traps", "Rear Dealt", "Forearm"], joints: [], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Traps", name: "T-Bar Rows", compound: true, muscles: ["Traps", "Rear Dealt", "Forearm"], joints: [], freeweight: false, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Lats", name: "Lat Pushdowns", compound: false, muscles: ["Lats"], joints: [], freeweight: false, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Lats", name: "Machine Pulldowns", compound: false, muscles: ["Lats", "Forearm"], joints: [], freeweight: false, image: "", intensity: 3, bodyweight: false),
    
    //Quads
    Exercise(type: "Quads", name: "Barbell Squat", compound: true, muscles: ["Quads", "Glutes", "Hamstrings"], joints: ["Knee", "Ankle"], freeweight: true, image: "Pic_BarbellSquat", intensity: 5, bodyweight: true),
    Exercise(type: "Quads", name: "Goblet Squat", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Quads", name: "Front Squat", compound: true, muscles: ["Quads", "Core"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Quads", name: "Leg Press", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: false, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Quads", name: "Bulgarian Split Squat", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Quads", name: "Lunges", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Quads", name: "Step-Ups", compound: true, muscles: ["Quads", "Glutes"], joints: ["Knee", "Ankle"], freeweight: true, image: "", intensity: 3, bodyweight: true),
    Exercise(type: "Quads", name: "Leg Extension", compound: false, muscles: ["Quads"], joints: ["Knee"], freeweight: false, image: "", intensity: 2, bodyweight: false),

    //Hamstrings
    Exercise(type: "Hamstrings", name: "Romanian Deadlift", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Hamstrings", name: "Stiff-Leg Deadlift", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true, image: "", intensity: 5, bodyweight: false),
    Exercise(type: "Hamstrings", name: "Seated Leg Curl", compound: false, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Hamstrings", name: "Lying Leg Curl", compound: false, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Hamstrings", name: "Nordic Hamstring Curl", compound: true, muscles: ["Hamstrings"], joints: ["Knee"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Hamstrings", name: "Good Mornings", compound: true, muscles: ["Hamstrings", "Glutes", "Lower Back"], joints: ["Hip"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Hamstrings", name: "Hip Thrusts", compound: true, muscles: ["Hamstrings", "Glutes"], joints: ["Hip", "Knee"], freeweight: false, image: "", intensity: 4, bodyweight: false),

    //Calves
    Exercise(type: "Calves", name: "Standing Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: true, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Calves", name: "Seated Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: true, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Calves", name: "Leg Press Calf Raise", compound: false, muscles: ["Calves"], joints: ["Ankle"], freeweight: false, image: "", intensity: 2, bodyweight: false),
    
    //Core
    Exercise(type: "Core", name: "Plank", compound: false, muscles: ["Core"], joints: ["Elbow", "Shoulders"], freeweight: false, image: "", intensity: 2, bodyweight: true),
    Exercise(type: "Core", name: "Side Plank", compound: false, muscles: ["Obliques", "Core"], joints: ["Elbow", "Shoulders"], freeweight: false, image: "", intensity: 2, bodyweight: true),
    Exercise(type: "Core", name: "Leg Raises", compound: false, muscles: ["Core", "Lower Abs"], joints: ["Hip"], freeweight: false, image: "", intensity: 3, bodyweight: true),
    Exercise(type: "Core", name: "Hanging Leg Raises", compound: false, muscles: ["Core", "Lower Abs"], joints: ["Hip", "Shoulders"], freeweight: false, image: "", intensity: 4, bodyweight: true),
    Exercise(type: "Core", name: "Cable Crunches", compound: false, muscles: ["Core", "Upper Abs"], joints: ["Hip"], freeweight: false, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Core", name: "Russian Twists", compound: false, muscles: ["Obliques", "Core"], joints: ["Spine"], freeweight: true, image: "", intensity: 2, bodyweight: false),
    Exercise(type: "Core", name: "Bicycle Crunches", compound: false, muscles: ["Obliques", "Core"], joints: ["Hip"], freeweight: false, image: "", intensity: 2, bodyweight: true),
    Exercise(type: "Core", name: "Ab Wheel Rollouts", compound: true, muscles: ["Core", "Lower Back"], joints: ["Shoulders", "Hip"], freeweight: true, image: "", intensity: 4, bodyweight: false),
    Exercise(type: "Core", name: "Weighted Sit-Ups", compound: false, muscles: ["Core"], joints: ["Hip"], freeweight: true, image: "", intensity: 3, bodyweight: false),
    Exercise(type: "Core", name: "Mountain Climbers", compound: true, muscles: ["Core", "Hip Flexors"], joints: ["Shoulders", "Hip", "Knee"], freeweight: false, image: "", intensity: 3, bodyweight: true),

]

let allExerciseNames: [String] = [
    "Bench Press",
    "Dumbbell Press",
    "Dumbbell Flyes",
    "Pec Deck",
    "Machine Chest Press",
    "Smith Press",
    "Push-Ups",
    "Cable Flyes",
    "Incline Barbell Bench Press",
    "Incline Dumbbell Press",
    "Incline Dumbbell Flyes",
    "Incline Machine Chest Press",
    "Incline Smith Press",
    "Decline Machine Chest Press",
    "Chest Dips",
    
    "Tricep Dips",
    "Machine Dips",
    "Cable Tricep Extensions",
    "Skull Crushers",
    "Close Grip Bench Press",
    "Tricep Kick-Backs",
    
    "Barbell Shoulder Press",
    "Dumbbell Shoulder Press",
    "Standing Overhead Press",
    "Lateral Raises",
    "Machine Lateral Raise",
    "Cable Lateral Raises",
    "Rear Lateral Raise",
    "Reverse Pec Deck",
    "Arnold Press",
    "Face Pulls",
    
    "Ez Bar Curls",
    "Bicep Curls",
    "Preacher Curls",
    "Spider Curls",
    "Incline Dumbbell Curls",
    "Hammer Curls",
    "Cable Curls",
    
    "Wrist Curls",
    "Reverse Wrist Curls",
    "Farmer's Walk",
    "Dead Hangs",
    "Wrist Roller",
    
    "Lat Pulldowns",
    "Pull-Ups",
    "Deadlifts",
    "Back Extensions",
    "Chin-Ups",
    "Barbell Rows",
    "Dumbbell Rows",
    "Seated Cable Rows",
    "Machine Rows",
    "T-Bar Rows",
    "Lat Pushdowns",
    "Machine Pulldowns",
    
    "Barbell Squat",
    "Goblet Squat",
    "Front Squat",
    "Leg Press",
    "Bulgarian Split Squat",
    "Lunges",
    "Step-Ups",
    "Leg Extension",
    "Romanian Deadlift",
    "Stiff-Leg Deadlift",
    "Seated Leg Curl",
    "Lying Leg Curl",
    "Nordic Hamstring Curl",
    "Good Mornings",
    "Standing Calf Raise",
    "Seated Calf Raise",
    "Leg Press Calf Raise",
    
    "Plank",
    "Side Plank",
    "Leg Raises",
    "Hanging Leg Raises",
    "Cable Crunches",
    "Russian Twists",
    "Bicycle Crunches",
    "Ab Wheel Rollouts",
    "Weighted Sit-Ups",
    "Mountain Climbers"
]

let ChestExerciseNames: [String] = [
    "Bench Press",
    "Dumbbell Press",
    "Dumbbell Flyes",
    "Pec Deck",
    "Machine Chest Press",
    "Smith Press",
    "Push-Ups",
    "Cable Flyes",
    "Incline Barbell Bench Press",
    "Incline Dumbbell Press",
    "Incline Dumbbell Flyes",
    "Incline Machine Chest Press",
    "Incline Smith Press",
    "Decline Machine Chest Press",
    "Chest Dips",
]

let TricepsExerciseNames: [String] = [
    "Tricep Dips",
    "Machine Dips",
    "Cable Tricep Extensions",
    "Skull Crushers",
    "Close Grip Bench Press",
    "Tricep Kick-Backs",
]

let ForearmsExerciseNames: [String] = [
    "Wrist Curls",
    "Reverse Wrist Curls",
    "Farmer's Walk",
    "Dead Hangs",
    "Wrist Roller",
]

let ShouldersExerciseNames: [String] = [
    "Barbell Shoulder Press",
    "Dumbbell Shoulder Press",
    "Standing Overhead Press",
    "Lateral Raises",
    "Machine Lateral Raise",
    "Cable Lateral Raises",
    "Rear Lateral Raise",
    "Reverse Pec Deck",
    "Arnold Press",
    "Face Pulls",
]

let BicepsExerciseNames: [String] = [
    "Ez Bar Curls",
    "Bicep Curls",
    "Preacher Curls",
    "Spider Curls",
    "Incline Dumbbell Curls",
    "Hammer Curls",
    "Cable Curls",
]

let BackExerciseNames: [String] = [
    "Lat Pulldowns",
    "Pull-Ups",
    "Deadlifts",
    "Back Extensions",
    "Chin-Ups",
    "Barbell Rows",
    "Dumbbell Rows",
    "Seated Cable Rows",
    "Machine Rows",
    "T-Bar Rows",
    "Lat Pushdowns",
    "Machine Pulldowns",
]

let LegExerciseNames: [String] = [
    "Barbell Squat",
    "Goblet Squat",
    "Front Squat",
    "Leg Press",
    "Bulgarian Split Squat",
    "Lunges",
    "Step-Ups",
    "Leg Extension",
    "Romanian Deadlift",
    "Stiff-Leg Deadlift",
    "Seated Leg Curl",
    "Lying Leg Curl",
    "Nordic Hamstring Curl",
    "Good Mornings",
    "Standing Calf Raise",
    "Seated Calf Raise",
    "Leg Press Calf Raise"
]

let CoreExerciseNames: [String] = [
    "Bench Press",
    "Dumbbell Press",
    "Dumbbell Flyes",
    "Pec Deck",
    "Machine Chest Press",
    "Smith Press",
    "Push-Ups",
    "Cable Flyes",
    "Incline Barbell Bench Press",
    "Incline Dumbbell Press",
    "Incline Dumbbell Flyes",
    "Incline Machine Chest Press",
    "Incline Smith Press",
    "Decline Machine Chest Press",
    "Chest Dips",
]


class Muscles: Codable, Hashable {
    var name: String
    var image: String
    var id: UUID
    
    init(name: String, image: String) {
        self.name = name
        self.image = image
        self.id = UUID(uuidString: String(name.hashValue)) ?? UUID()
    }
    
    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(image)
    }
    
    // Equatable conformance (required for Hashable)
    static func == (lhs: Muscles, rhs: Muscles) -> Bool {
        return lhs.name == rhs.name && lhs.image == rhs.image
    }
}


let allMuscles : [Muscles] = [
    Muscles(name: "Biceps", image: "biceps"),
    Muscles(name: "Triceps", image: "triceps"),
    Muscles(name: "Chest", image: "chest"),
    Muscles(name: "Upper Chest", image: "chest"),
    Muscles(name: "Lower Chest", image: "chest"),
    Muscles(name: "Quads", image: "quads"),
    Muscles(name: "Hamstrings", image: "hamstrings"),
    Muscles(name: "Rear Delt", image: "delts"),
    Muscles(name: "Calves", image: "calves"),
    Muscles(name: "Glutes", image: "glutes"),
    Muscles(name: "Lat", image: "lats"),
    Muscles(name: "Traps", image: "traps"),
    Muscles(name: "Lower Back", image: "erector"),
    Muscles(name: "Forearm", image: "forearms"),
    Muscles(name: "Rhomboids", image: "traps"),
    Muscles(name: "Side Delt", image: "delts"),
    Muscles(name: "Front Delt", image: "delts"),
    Muscles(name: "Delts", image: "delts"),
    Muscles(name: "Core", image: "core"),
]

