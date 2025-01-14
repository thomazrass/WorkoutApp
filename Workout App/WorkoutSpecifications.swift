import SwiftUI

struct WorkoutSpecifications: View {
    var workout: String
    
    @State private var selectedDuration: String = "30min"
    @State private var selectedIntensity: String = "Low"
    @State private var showAlert = false
    @State private var shouldNavigate = false
    
    @State private var jointInjuries: [String] = []
    @State private var muscleInjuries: [String] = []
    
    var durations = ["30min", "45min", "1h", "1h30", "2h", "2h30"]
    var intensities = ["Low", "Medium", "High", "Kill me"]
    
    func translate_duration(time: String) -> Int {
        switch time {
        case "30min": return 1800
        case "45min": return 2700
        case "1h": return 3600
        case "1h30": return 5400
        case "2h": return 7200
        default: return 9000
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.9, green: 0, blue: 0.2), Color(red: 0.5, green: 0, blue: 0)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Title
                    Text("Customize Your \(workout) Workout")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 30)
                    
                    // Select Duration (Segmented Control)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Select Duration")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Picker("Select Duration", selection: $selectedDuration) {
                            ForEach(durations, id: \ .self) { duration in
                                Text(duration)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding()
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Select Intensity (Segmented Control)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Select Intensity")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Picker("Select Intensity", selection: $selectedIntensity) {
                            ForEach(intensities, id: \ .self) { intensity in
                                Text(intensity)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding()
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Selected Options Section
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Selected Duration: \(selectedDuration)")
                            .font(.subheadline)
                            .foregroundColor(.white)
                        Text("Selected Intensity: \(selectedIntensity)")
                            .font(.subheadline)
                            .foregroundColor(.white)
                        Text("Injuries: \(jointInjuries.isEmpty && muscleInjuries.isEmpty ? "None" : "\(jointInjuries.joined(separator: ", ")) \(muscleInjuries.joined(separator: ", "))")")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    // Generate Workout Button
                    Button(action: {
                        if selectedDuration.isEmpty || selectedIntensity.isEmpty {
                            showAlert = true
                        } else {
                            shouldNavigate = true
                        }
                    }) {
                        Text("Generate Workout")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(red: 0, green: 0.5, blue: 0))
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                            .padding(.leading)
                            .padding(.trailing)
                    }
                    .alert(isPresented: $showAlert) {
                        Alert(
                            title: Text("Incomplete Selection"),
                            message: Text("Please select both a duration and an intensity."),
                            dismissButton: .default(Text("OK"))
                        )
                    }
                    .navigationDestination(isPresented: $shouldNavigate) {
                        GenerateWorkout2(
                            workout: workout,
                            intensity: selectedIntensity,
                            duration: selectedDuration,
                            translatedDuration: translate_duration(time: selectedDuration),
                            muscleinjuries: muscleInjuries,
                            jointinjuries: jointInjuries
                        )
                    }
                }
                .padding(.bottom, 30)
                
                // Injury Button at Top-Right Corner
                VStack {
                    HStack {
                        Spacer()
                        NavigationLink(destination: InjuryScreen(
                            workout: workout,
                            jointInjuries: $jointInjuries,
                            muscleInjuries: $muscleInjuries
                        )) {
                            Text("Injury?")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.gray.opacity(0.8))
                                .cornerRadius(10)
                                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                                .padding(.trailing, 20)
                        }
                    }
                    .padding(.top, 20)
                    Spacer()
                }
            }
        }
    }
}

#Preview {
    WorkoutSpecifications(workout: "Arms")
}
