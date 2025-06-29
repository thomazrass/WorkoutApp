//
//  UserDefaaults.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-01-24.
//

import Foundation

extension UserDefaults {
    private static let workoutDatesKey = "workoutDates"
    private static let selectedDateKey = "selectedDate"

    // Save workout dates
    static func saveWorkoutDates(_ workoutDates: Set<Date>) {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(Array(workoutDates)) {
            UserDefaults.standard.set(encoded, forKey: workoutDatesKey)
        }
    }

    // Load workout dates
    static func loadWorkoutDates() -> Set<Date> {
        guard let data = UserDefaults.standard.data(forKey: workoutDatesKey) else { return [] }
        let decoder = JSONDecoder()
        if let decoded = try? decoder.decode([Date].self, from: data) {
            return Set(decoded)
        }
        return []
    }

    // Save selected date
    static func saveSelectedDate(_ selectedDate: Date) {
        UserDefaults.standard.set(selectedDate, forKey: selectedDateKey)
    }

    // Load selected date
    static func loadSelectedDate() -> Date {
        return UserDefaults.standard.object(forKey: selectedDateKey) as? Date ?? Date()
    }
}
