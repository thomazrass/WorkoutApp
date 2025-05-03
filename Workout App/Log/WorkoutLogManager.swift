//
//  WorkoutLogManager.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-04-01.
//

import SwiftUI

import Foundation

struct ExerciseLog: Codable {
    var weight: Double = 0
    var reps: Int = 0
}

class WorkoutLogManager: ObservableObject {
    @Published var logs: [UUID: ExerciseLog] = [:]

    init() {
        loadLogs()
    }

    func saveLog(for exercise: Exercise, weight: Double, reps: Int) {
        logs[exercise.id] = ExerciseLog(weight: weight, reps: reps)
        saveLogs()
    }

    func saveLogs() {
        if let encoded = try? JSONEncoder().encode(logs) {
            UserDefaults.standard.set(encoded, forKey: "workoutLogs")
        }
    }

    func loadLogs() {
        if let data = UserDefaults.standard.data(forKey: "workoutLogs"),
           let decoded = try? JSONDecoder().decode([UUID: ExerciseLog].self, from: data) {
            self.logs = decoded
        }
    }
}
