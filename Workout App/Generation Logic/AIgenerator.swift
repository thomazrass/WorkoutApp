//
//  AIgenerator.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-01-20.
//

import Foundation

let API_KEY = ProcessInfo.processInfo.environment["API_KEY"] ?? ""

let apikey2 = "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"

class ApiCaller {
    static let shared = ApiCaller() // Singleton instance for reuse
    
    private let baseUrl = "https://api.openai.com/v1/chat/completions"

    private let apiKey = API_KEY
    

    // Enum to define API errors
    enum ApiError: Error {
        case invalidResponse
        case invalidData
        case failedRequest(String)
    }
    
    func processResponse(response: String) {
        // Convert the response string into a dictionary
        if let data = response.data(using: .utf8) {
            do {
                if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let choices = jsonResponse["choices"] as? [[String: Any]],
                   let message = choices.first?["message"] as? [String: Any],
                   let content = message["content"] as? String {
                    
                    print("Raw Content: \(content)")

                    // Attempt to extract the JSON part from the content
                    if let jsonStartIndex = content.range(of: "{"),
                       let jsonEndIndex = content.range(of: "}", options: .backwards) {
                        let jsonWorkout = content[jsonStartIndex.lowerBound...jsonEndIndex.upperBound]
                        print("Extracted JSON Workout Plan: \(jsonWorkout)")
                        
                        // Parse the JSON workout plan
                        if let jsonData = jsonWorkout.data(using: .utf8),
                           let workoutPlan = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                            print("Parsed JSON Workout Plan: \(workoutPlan)")
                            // Do something with the workout plan
                        }
                    }
                }
            } catch {
                print("Error parsing response: \(error.localizedDescription)")
            }
        }
    }

    
    // Method to send a request
    func sendRequest(workoutType: String, intensity: String, duration : String, dislikedExercises: [Exercise], injuries: [String], excludedMuscles : [Muscles], completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: baseUrl) else {
            completion(.failure(ApiError.invalidResponse))
            return
        }
        
        var exset : [String]
        if workoutType == "Chest" {
            exset = ChestExerciseNames
        }
        else if workoutType == "Back" {
            exset = BackExerciseNames
        }
        else if workoutType == "Legs" {
            exset = LegExerciseNames
        }
        else if workoutType == "Arms" {
            exset = BicepsExerciseNames + TricepsExerciseNames + ForearmsExerciseNames + ShouldersExerciseNames
        }
        else if workoutType == "Push" {
            exset = ChestExerciseNames + ShouldersExerciseNames + TricepsExerciseNames
        }
        else if workoutType == "Upper Body" {
            exset = ChestExerciseNames + ShouldersExerciseNames + TricepsExerciseNames + BackExerciseNames
        }
        else if workoutType == "Lower Body" {
            exset = LegExerciseNames + CoreExerciseNames
        }
        else if workoutType == "Full Body" {
            exset = ChestExerciseNames + BackExerciseNames + LegExerciseNames + CoreExerciseNames + BicepsExerciseNames + TricepsExerciseNames + ShouldersExerciseNames
        }
        else {
            exset = BackExerciseNames + BicepsExerciseNames
        }
        
        print("API_KEY: \(apiKey)")
        print("API_KEY: \(apikey2)")

        let excludeExercises = dislikedExercises.isEmpty ? "No specific exercises to exclude." : "Exclude exercises: \(dislikedExercises.map { $0.name }.joined(separator: ", "))"
        let avoidInjuries = injuries.isEmpty ? "No injuries." : "No exercises that may aggravate the injuries: \(injuries.joined(separator: ", "))"
        let avoidMuscles = excludedMuscles.isEmpty ? "No muscles to avoid." : "Avoid targeting these muscles: \(excludedMuscles.map { $0.name }.joined(separator: ", "))"

        let prompt = """
        Generate a JSON workout plan for a \(workoutType) workout plan with parameters:
        - Intensity: \(intensity)
        - Duration: \(duration)
        \(excludeExercises)
        \(avoidInjuries)
        \(avoidMuscles)

        The JSON should follow structure:
        {
            "exercises": [
                { "name": "Name", "sets": 3, "min reps": 8, "max reps": 12, "rest": 60}
            ],
            "totalDuration": "1h",
            "intensity": "Hard"
        }
        
        Include only exercises from the list \(exset). Not necessarily in this order.
        """
        
//        let test_prompt = " Generate a push workout in JSON format"

        print("preparing request")
        
        // Prepare request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        // Payload for the OpenAI API
        let payload: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                    ["role": "system", "content": "Fitness assistant specializing in generating tailored workout plans."],
                    ["role": "user", "content": prompt]
                ],
            "max_tokens": 500,
            "temperature": 0.7
        ]
        
        print("Payload: \(payload)")

        // Serialize payload to JSON
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        } catch {
            completion(.failure(ApiError.invalidData))
            return
        }
        
        print("performing API requesst")

        // Perform the API request
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Network Error: \(error.localizedDescription)")
                completion(.failure(ApiError.failedRequest(error.localizedDescription)))
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("Response Status Code: \(httpResponse.statusCode)")
                print("Headers: \(request.allHTTPHeaderFields ?? [:])")
                if !(200...299).contains(httpResponse.statusCode) {
                    print("Non-2xx Status Code: \(httpResponse.statusCode)")
                    if let data = data, let errorDetails = String(data: data, encoding: .utf8) {
                        print("Error Response Body: \(errorDetails)")
                    }
                    completion(.failure(ApiError.invalidResponse))
                    return
                }
            } else {
                print("Response is not an HTTPURLResponse")
                completion(.failure(ApiError.invalidResponse))
                return
            }

            guard let data = data else {
                print("No data received")
                completion(.failure(ApiError.invalidData))
                return
            }

            if let responseString = String(data: data, encoding: .utf8) {
                print("Response Data: \(responseString)")
            }

            completion(.success(String(data: data, encoding: .utf8) ?? ""))
        }.resume()

    }
}



