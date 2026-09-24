import Foundation
import SwiftUI           // only needed if you use @Published in SwiftUI views
import FirebaseAuth
import FirebaseFirestore

// MARK: – Models
struct ExerciseLog: Identifiable, Codable {
    var id = UUID()
    var name: String
    var sets: Int
    var reps: Int
    var weight: Double
    var total_weight: Double
}

struct WorkoutSessionLog: Identifiable, Codable {
    var id = UUID()
    var date = Date()
    var start : Date            // NEW
    var end : Date            // NEW
    var notes: String?
    var type: String
    var exercises: [ExerciseLog]
    var total_weight: Double?
    var intensity: String
}

// MARK: – Manager
final class WorkoutLogManager: ObservableObject {
    /// Every completed workout session.
    @Published private(set) var sessions: [WorkoutSessionLog] = []

    /// Exercises being logged *right now* (cleared when user finishes).
    private var currentExercises: [Int: ExerciseLog] = [:]

    private let storageKey = "workoutSessions"

    // Load past sessions as soon as the manager is created.
    init() { loadSessions() }

    // ---------- Public API ----------

    /// Call each time the user goes to **Next** exercise.
    func setExerciseLog(for index: Int, log: ExerciseLog) {
        currentExercises[index] = log
    }

    /// Call once when the user taps **FINISH**.
    func finishSession(notes: String? = nil, type: String? = nil, sessionStart: Date, intensity: String) {
        guard !currentExercises.isEmpty else { return }

        let exercises = currentExercises
            .sorted { $0.key < $1.key }
            .map { $0.value }

        let total = exercises.reduce(0.0) { $0 + $1.total_weight }

        let session = WorkoutSessionLog(
            start: sessionStart,
            end: Date(),
            notes: notes,
            type: type ?? "Full Body",
            exercises: exercises,
            total_weight: total,
            intensity: intensity
        )

        sessions.append(session)
        currentExercises.removeAll()
        saveSessions()
        incrementWorkoutCount()
        updateTotalWeightLifted(by: total)
    }
    
    func incrementWorkoutCount() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let userRef = Firestore.firestore().collection("users").document(uid)

        userRef.updateData([
            "numberOfWorkouts": FieldValue.increment(Int64(1))
        ]) { error in
            if let error = error {
                print("Failed to increment workout count: \(error)")
            } else {
                print("Workout count incremented.")
            }
        }
    }
    
    func updateTotalWeightLifted(by amount: Double) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let userRef = Firestore.firestore().collection("users").document(uid)

        userRef.updateData([
            "totalWeightLifted": FieldValue.increment(amount)
        ]) { error in
            if let error = error {
                print("Failed to update totalWeightLifted: \(error)")
            } else {
                print("totalWeightLifted incremented by \(amount)")
            }
        }
    }




    // ---------- Persistence ----------

    private func saveSessions() {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([WorkoutSessionLog].self, from: data) {
            sessions = decoded
        }
    }
}
