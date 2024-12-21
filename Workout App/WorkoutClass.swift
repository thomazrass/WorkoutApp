//
//  WorkoutClass.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2024-07-20.
//

import Foundation

class Workout {
    
    var type: String
    var duration: String
    var intensity: String
    var exercises: [Exercise]
    
    init(type: String, duration: String, intensity: String, exercises: [Exercise] = []) {
            self.type = type
            self.duration = duration
            self.intensity = intensity
            self.exercises = exercises
        }
    
}
