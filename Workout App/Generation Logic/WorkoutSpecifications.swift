import SwiftUI

struct WorkoutSpecifications: View {
    var workout: String

    @State private var selectedDuration: String = "30min"
    @State private var selectedIntensity: String = "Low"
    @State private var showAlert = false
    @State private var shouldNavigate = false
    @State private var shouldNavigateAI = false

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
                // Background Gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.1), Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {
                    Text("Customize Your \(workout) Workout")
                        .font(.headline)
                        .bold()
                        .foregroundColor(.white)
                        .padding(.top, 30)

                    // Duration Picker
                    optionPickerSection(title: "Select Duration", selection: $selectedDuration, options: durations)

                    // Intensity Picker
                    optionPickerSection(title: "Select Intensity", selection: $selectedIntensity, options: intensities)

                    // Summary of Selection
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Selected Duration: \(selectedDuration)").font(.subheadline).foregroundColor(.white)
                        Text("Selected Intensity: \(selectedIntensity)").font(.subheadline).foregroundColor(.white)
                        Text("Injuries: \(jointInjuries.isEmpty && muscleInjuries.isEmpty ? "None" : "\(jointInjuries.joined(separator: ", ")) \(muscleInjuries.joined(separator: ", "))")")
                            .font(.subheadline).foregroundColor(.white)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.15)))
                    .padding(.horizontal)

                    Button(action: {
                                            if selectedDuration.isEmpty || selectedIntensity.isEmpty {
                                                showAlert = true
                                            } else {
                                                shouldNavigate = true // Trigger navigation
                                                shouldNavigateAI = false
                                            }
                                        }) {
                                            Text("Generate Workout")
                                                .fontWeight(.bold)
                                                .foregroundColor(.white)
                                                .padding()
                                                .frame(maxWidth: .infinity)
                                                .background(LinearGradient(
                                                    gradient: Gradient(colors: [Color(red: 0.6, green: 0, blue: 0), Color(red: 0.8, green: 0, blue: 0)]),
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                ))
                                                .cornerRadius(15)
                                                .shadow(color: .black.opacity(0.5), radius: 5, x: 0, y: 3)
                                        }
                                        .padding(.horizontal)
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
                    
                    // Generate Workout with AI Button
                                       Button(action: {
                                           if selectedDuration.isEmpty || selectedIntensity.isEmpty {
                                               showAlert = true
                                           } else {
                                               shouldNavigateAI = true // Trigger AI navigation
                                               shouldNavigate = false
                                           }
                                       }) {
                                           Text("Generate Workout With AI")
                                               .fontWeight(.bold)
                                               .foregroundColor(.white)
                                               .padding()
                                               .frame(maxWidth: .infinity)
                                               .background(LinearGradient(
                                                   gradient: Gradient(colors: [Color(red: 0.6, green: 0, blue: 0), Color(red: 0.8, green: 0, blue: 0)]),
                                                   startPoint: .leading,
                                                   endPoint: .trailing
                                               ))
                                               .cornerRadius(15)
                                               .shadow(color: .black.opacity(0.5), radius: 5, x: 0, y: 3)
                                       }
                                       .padding(.horizontal)
                                       .alert(isPresented: $showAlert) {
                                           Alert(
                                               title: Text("Incomplete Selection"),
                                               message: Text("Please select both a duration and an intensity."),
                                               dismissButton: .default(Text("OK"))
                                           )
                                       }
                                       .navigationDestination(isPresented: $shouldNavigateAI) {
                                                               GenerateWorkoutWithAI(
                                                                   workout: workout,
                                                                   intensity: selectedIntensity,
                                                                   duration: selectedDuration,
                                                                   translatedDuration: translate_duration(time: selectedDuration),
                                                                   muscleinjuries: muscleInjuries,
                                                                   jointinjuries: jointInjuries
                                                               )
                                                           }

                    // Injury Button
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
                }
                .padding(.bottom, 30)
            }
        }
    }

    private func optionPickerSection(title: String, selection: Binding<String>, options: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).foregroundColor(.white)
            Picker(title, selection: selection) {
                ForEach(options, id: \.self) { option in
                    Text(option)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.15)))
            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
        }
        .padding(.horizontal)
    }
}

#Preview {
    WorkoutSpecifications(workout: "Arms")
}
