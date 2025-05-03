//
//  LogHistoryView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-04-01.
//

import SwiftUI

struct LogHistoryView: View {
    @ObservedObject var logManager = WorkoutLogManager()
    
    var body: some View {
        NavigationStack {
            List {
                let grouped = Dictionary(grouping: logManager.logs) { log in
                    let formatter = DateFormatter()
                    formatter.dateStyle = .medium
                    return formatter.string(from: log.timestamp)
                }
                
                let sortedKeys = grouped.keys.sorted(by: { $0 > $1 })
                
                ForEach(sortedKeys, id: \.self) { date in
                    Section(header: Text(date).font(.headline)) {
                        ForEach(grouped[date] ?? []) { log in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(log.exerciseName)
                                    .font(.headline)
                                Text("Weight: \(log.weight, specifier: "%.1f") kg")
                                Text("Sets: \(log.sets), Reps: \(log.reps)")
                                    .foregroundColor(.gray)
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Workout History")
        }
    }
}
