//
//  LogEntryFormView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-04-01.
//
import SwiftUI

struct LogEntryFormView: View {
    let exerciseName: String
    @ObservedObject var logManager: WorkoutLogManager

    @State private var weight: String = ""
    @State private var reps: String = ""
    @State private var sets: String = ""
    @Environment(\.dismiss) var dismiss

    var body: some View {
        Form {
            Section(header: Text("Log for \(exerciseName)")) {
                TextField("Weight (kg)", text: $weight)
                    .keyboardType(.decimalPad)
                TextField("Reps", text: $reps)
                    .keyboardType(.numberPad)
                TextField("Sets", text: $sets)
                    .keyboardType(.numberPad)

                Button("Save Log") {
                    guard let w = Double(weight),
                          let r = Int(reps),
                          let s = Int(sets) else { return }

                    let log = WorkoutLogEntry(exerciseName: exerciseName, sets: s, reps: r, weight: w)
                    logManager.addLog(log)
                    dismiss()
                }
            }
        }
        .navigationTitle("Log Exercise")
    }
}
