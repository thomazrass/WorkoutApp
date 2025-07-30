//
//  WorkoutDetailView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-05-10.
//

import SwiftUI

struct WorkoutDetailView: View {
    @ObservedObject var workout: Workout // The selected workout
    @Binding var path: NavigationPath

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 10) {
                // Header
                Text("Workout Details")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 30)

                // Workout Name
                Text(workout.name)
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.bottom, 10)

                // Exercises List
                if workout.exercises.isEmpty {
                    Text("No exercises found for this workout.")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding()
                } else {
                    List {
                        ForEach(workout.exercises.indices, id: \.self) { index in
                            HStack(alignment: .center, spacing: 10) {
                                VStack(alignment: .leading, spacing: 8) {
                                    // Exercise Name
                                    Text(workout.exercises[index].name)
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    // Exercise Details (Sets, Reps, Rest)
                                    if let sets = workout.exercises[index].sets,
                                       let reps = workout.exercises[index].repRange,
                                       let rest = workout.exercises[index].rest {
                                        Text("\(sets) sets of \(reps.min)-\(reps.max) reps, \(rest)s rest")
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
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                    .scrollContentBackground(.hidden)
                    .padding(.vertical)
                }

                // Total Sets
                Text("Total sets: \(workout.total_sets)")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.top, -20)
                
                Button {
                    DispatchQueue.main.async {
                        path.append(AppRoute.logWorkout(workout))
                    }
                    print("WorkoutDetailView")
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
            .padding(.bottom, 20)
        }
    }
}
