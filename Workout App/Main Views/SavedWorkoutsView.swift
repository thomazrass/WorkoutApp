//
//  SavedWorkoutsView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-05-10.
//
import SwiftUI

struct SavedWorkoutsView: View {
    @State private var savedWorkouts: [Workout] = Workout.loadSavedWorkouts()
    @Binding var path: NavigationPath
    @StateObject private var logManager = WorkoutLogManager()
    

    var body: some View {
        
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.1), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Saved Workouts")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)

                if savedWorkouts.isEmpty {
                    Text("No saved workouts.")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding()
                } else {
                    List {
                        ForEach(savedWorkouts, id: \.name) { workout in
                            NavigationLink(destination: WorkoutDetailView(workout: workout, path: $path)) {
                                VStack(alignment: .leading) {
                                    Text(workout.name)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text(workout.type)
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.red.opacity(0.7), Color.black.opacity(0.6)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.5), radius: 5, x: 0, y: 3)
                            }
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                        }
                        .onDelete(perform: deleteWorkout)
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(PlainListStyle())
                }
            }
            .padding()
        }
        .onAppear {
            savedWorkouts = Workout.loadSavedWorkouts()
        }
        .navigationBarTitleDisplayMode(.inline)
        
    }


    func deleteWorkout(at offsets: IndexSet) {
        Workout.deleteWorkout(at: offsets)
        savedWorkouts = Workout.loadSavedWorkouts()
    }
    
}
