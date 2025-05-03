//
//  LogWorkoutView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-04-01.
//

import SwiftUI

struct LogWorkoutView: View {
    var workout: Workout
    @ObservedObject var logManager = WorkoutLogManager()
    
    @State private var currentExerciseIndex: Int = 0
    @State private var restTimeRemaining: Int = 0
    @State private var restTimerRunning: Bool = false
    var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack {
            ForEach(Array(workout.exercises.enumerated()), id: \.offset) { index, exercise in
                VStack(alignment: .leading, spacing: 10) {
                    Text(exercise.name)
                        .font(index == currentExerciseIndex ? .title2.bold() : .headline)
                        .padding(.top, index == currentExerciseIndex ? 10 : 0)
                    
                    if index == currentExerciseIndex {
                        // Rest Timer Section
                        HStack {
                            if restTimerRunning {
                                Text("Rest: \(restTimeRemaining)s")
                                    .font(.title3)
                                    .foregroundColor(.red)
                            }
                            
                            Button(action: {
                                restTimeRemaining = exercise.rest ?? 60
                                restTimerRunning = true
                            }) {
                                Text(restTimerRunning ? "Reset Timer" : "Start Rest")
                                    .font(.subheadline)
                                    .padding(8)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.bottom, 5)

                        
                        // Logging Section
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Log your set")
                                .font(.subheadline)
                                .fontWeight(.bold)

                            HStack {
                                Text("Weight:")
                                TextField("kg", value: $logManager.logs[exercise.id, default: ExerciseLog()].weight, formatter: NumberFormatter())
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }

                            HStack {
                                Text("Reps:")
                                TextField("reps", value: $logManager.logs[exercise.id, default: ExerciseLog()].reps, formatter: NumberFormatter())
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }

                            Button("Save Set") {
                                logManager.saveLog(for: exercise)
                            }
                            .font(.subheadline)
                            .padding(8)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .padding(.vertical)
                        
                        // Navigation
                        if currentExerciseIndex != workout.exercises.count - 1 && currentExerciseIndex != 0{
                            
                            HStack {
                                
                                Button("Previous") {
                                    if currentExerciseIndex < workout.exercises.count + 1 {
                                        currentExerciseIndex -= 1
                                        restTimerRunning = false
                                    }
                                }
                                .padding(.top, 5)
                                .font(.subheadline)
                                
                                Button("Next") {
                                    if currentExerciseIndex < workout.exercises.count - 1 {
                                        currentExerciseIndex += 1
                                        restTimerRunning = false
                                    }
                                }
                                .padding(.top, 5)
                                .font(.subheadline)
                            }
                        } else if currentExerciseIndex != workout.exercises.count - 1 {
                            Button("Next") {
                                if currentExerciseIndex < workout.exercises.count - 1 {
                                    currentExerciseIndex += 1
                                    restTimerRunning = false
                                }
                            }
                            .padding(.top, 5)
                            .font(.subheadline)
                        } else {
                            HStack {
                                
                                Button("Previous") {
                                    if currentExerciseIndex < workout.exercises.count + 1 {
                                        currentExerciseIndex -= 1
                                        restTimerRunning = false
                                    }
                                }
                                .padding(.top, 5)
                                .font(.subheadline)
                                
                                Text("FINISH")
                            }
                        }
                            
                        
                    }
                    
                    Divider()
                }
                .padding(index == currentExerciseIndex ? 20 : 12)
                .scaleEffect(index == currentExerciseIndex ? 1.05 : 1.0)
                .background(index == currentExerciseIndex ? Color.white.opacity(0.15) : Color.clear)
                .cornerRadius(16)
                .shadow(color: .black.opacity(index == currentExerciseIndex ? 0.4 : 0), radius: 8, x: 0, y: 4)
                .animation(.spring(), value: currentExerciseIndex)
            }
        }
        .onReceive(timer) { _ in
            if restTimerRunning && restTimeRemaining > 0 {
                restTimeRemaining -= 1
            } else {
                restTimerRunning = false
            }
        }
    }
    
}
    
    
    
    
#Preview {
    let dummyExercise1 = Exercise(
        type: "Chest",
        name: "Bench Press",
        compound: true,
        muscles: ["Chest", "Triceps"],
        joints: ["Elbow"],
        freeweight: true,
        image: "",
        intensity: 4,
        bodyweight: false
    )
    dummyExercise1.sets = 3
    dummyExercise1.repRange = RepRange(min: 8, max: 12)
    dummyExercise1.rest = 90
    
    let dummyExercise2 = Exercise(
        type: "Back",
        name: "Lat Pulldown",
        compound: true,
        muscles: ["Lats", "Forearm"],
        joints: ["Elbow"],
        freeweight: false,
        image: "",
        intensity: 3,
        bodyweight: false
    )
    dummyExercise2.sets = 4
    dummyExercise2.repRange = RepRange(min: 10, max: 12)
    dummyExercise2.rest = 60
    
    let dummyExercise3 = Exercise(
        type: "Back",
        name: "Lat Pulldown",
        compound: true,
        muscles: ["Lats", "Forearm"],
        joints: ["Elbow"],
        freeweight: false,
        image: "",
        intensity: 3,
        bodyweight: false
    )
    dummyExercise3.sets = 4
    dummyExercise3.repRange = RepRange(min: 10, max: 12)
    dummyExercise3.rest = 600
    
    let dummyExercise4 = Exercise(
        type: "Back",
        name: "Lat Pulldown",
        compound: true,
        muscles: ["Lats", "Forearm"],
        joints: ["Elbow"],
        freeweight: false,
        image: "",
        intensity: 3,
        bodyweight: false
    )
    dummyExercise4.sets = 4
    dummyExercise4.repRange = RepRange(min: 10, max: 12)
    dummyExercise4.rest = 100
    
    let dummyExercise5 = Exercise(
        type: "Back",
        name: "Lat Pulldown",
        compound: true,
        muscles: ["Lats", "Forearm"],
        joints: ["Elbow"],
        freeweight: false,
        image: "",
        intensity: 3,
        bodyweight: false
    )
    dummyExercise5.sets = 4
    dummyExercise5.repRange = RepRange(min: 10, max: 12)
    dummyExercise5.rest = 15
    
    let workout = Workout(type: "Upper Body", duration: "45min", intensity: "Medium", res_duration: 2000)
    workout.exercises = [dummyExercise1, dummyExercise2, dummyExercise3, dummyExercise4, dummyExercise5]
    workout.total_sets = 7
    
    return NavigationStack {
        LogWorkoutView(workout: workout)
    }
}


