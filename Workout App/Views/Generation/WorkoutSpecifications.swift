import SwiftUI

struct WorkoutSpecifications: View {
    var workout: String
    @Binding var path: NavigationPath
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
        
            ZStack {
                // Background Gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    
                    VStack(spacing: 30) {
                        Text("Customize Your \(workout) Workout")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.white)
                            .padding(.top, 30)
                        
                        optionCardGroup(
                            title: "Select Duration",
                            selection: $selectedDuration,
                            options: [
                                ("30min", "⏱"), ("45min", "⏲"), ("1h", "🕐"),
                                ("1h30", "🕜"), ("2h", "🕑"), ("2h30", "🕝")
                            ]
                        )
                        
                        optionCardGroup(
                            title: "Select Intensity",
                            selection: $selectedIntensity,
                            options: [
                                ("Low", "💤"), ("Medium", "🔥"), ("High", "⚡️"), ("Kill me", "💀")
                            ]
                        )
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
                                    gradient: Gradient(colors: [Color(red: 0.1, green: 0, blue: 0), Color(red: 0.8, green: 0, blue: 0)]),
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
                                jointinjuries: jointInjuries,
                                path: $path
                                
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
                                    gradient: Gradient(colors: [Color(red: 0.8, green: 0, blue: 0), Color(red: 0.1, green: 0, blue: 0)]),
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
                                jointinjuries: jointInjuries,
                                path: $path
                                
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
                    .padding(.top, 1)
                    .background(Color.clear)
                }
                .background( // Important: make ScrollView background match your theme
                        LinearGradient(
                            gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    )
                    .toolbarBackground(.hidden, for: .navigationBar) // Hide default nav bar blur/white
                    .navigationBarTitleDisplayMode(.inline)
            }
        
    }

    func optionCardGroup(
        title: String,
        selection: Binding<String>,
        options: [(String, String?)] // (label, icon)
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3)
                .bold()
                .foregroundColor(.white)
                .padding(.horizontal)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 6)], spacing: 10) {
                ForEach(options, id: \.0) { option in
                    SelectableCard(
                        title: option.0,
                        isSelected: selection.wrappedValue == option.0,
                        onTap: { selection.wrappedValue = option.0 },
                        icon: option.1
                    )
                }
            }
            .padding(.horizontal)
        }
    }

}

struct SelectableCard: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    let icon: String? // Optional emoji/icon

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                if let icon = icon {
                    Text(icon)
                        .font(.title2)
                }

                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .frame(minWidth: 130, minHeight: 30)
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: isSelected
                        ? [Color.red, Color.black]
                        : [Color.white.opacity(0.1), Color.white.opacity(0.05)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isSelected ? Color.red : Color.clear, lineWidth: 1.5)
            )
            .cornerRadius(15)
            .shadow(color: .black.opacity(isSelected ? 0.6 : 0.2), radius: 5, x: 0, y: 3)
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}


#Preview {
    WorkoutSpecifications(workout: "Arms", path: .constant(NavigationPath()))
}
