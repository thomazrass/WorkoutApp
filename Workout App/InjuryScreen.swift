import SwiftUI

struct InjuryScreen: View {
    var workout: String
    
    @Binding var jointInjuries: [String]
    @Binding var muscleInjuries: [String]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(gradient: Gradient(colors: [Color(red: 0.9, green: 0, blue: 0.2), Color(red: 0.6, green: 0, blue: 0)]),
                           startPoint: .top,
                           endPoint: .bottom)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Select Injured Body Parts")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 20)
                
                VStack(alignment: .leading, spacing: 20) {
                    // Muscle Section
                    Text("Muscles")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 15) {
                        let muscleOptions: [String] = {
                            switch workout {
                            case "Chest": return ["Upper Chest", "Lower Chest", "Tricep", "Core"]
                            case "Back": return ["Lat", "Traps", "Rhomboid", "Rear Dealts", "Forearm", "Glutes", "Quads", "Hamstrings"]
                            case "Arms": return ["Triceps", "Front Delt", "Side Delt", "Rear Delt", "Bicep", "Forearm"]
                            case "Pull": return ["Lat", "Traps", "Rhomboid", "Rear Dealts", "Forearm", "Lower Back", "Biceps", "Hamstring", "Quads"]
                            case "Push": return ["Upper Chest", "Lower Chest", "Tricep", "Core", "Triceps", "Rear Delt", "Side Delt"]
                            case "Legs": return ["Quads", "Hamstrings", "Calves", "Glutes", "Core"]
                            default: return []
                            }
                        }()
                        
                        ForEach(muscleOptions, id: \.self) { injury in
                            Button(action: {
                                if muscleInjuries.contains(injury) {
                                    muscleInjuries.removeAll { $0 == injury }
                                } else {
                                    muscleInjuries.append(injury)
                                }
                            }) {
                                Text(injury)
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(muscleInjuries.contains(injury) ? Color.blue : Color.gray)
                                    .cornerRadius(12)
                                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                            }
                        }
                    }
                }
                .padding()
                .background(Color.white.opacity(0.2))
                .cornerRadius(15)
                .padding(.horizontal)
                
                // Joint Section
                VStack(alignment: .leading, spacing: 20) {
                    Text("Joints")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 15) {
                        let jointOptions: [String] = {
                            switch workout {
                            case "Chest": return ["Wrist", "Elbow", "Front Delt"]
                            case "Back": return ["Knee"]
                            case "Arms": return ["Rear Delt", "Side Delt", "Front Delt", "Wrist", "Elbow"]
                            case "Pull": return ["Knee", "Wrist"]
                            case "Push": return ["Elbow", "Wrist", "Front Delt", "Side Delt"]
                            case "Legs": return ["Knee", "Ankle", "Hip"]
                            default: return []
                            }
                        }()
                        
                        ForEach(jointOptions, id: \.self) { injury in
                            Button(action: {
                                if jointInjuries.contains(injury) {
                                    jointInjuries.removeAll { $0 == injury }
                                } else {
                                    jointInjuries.append(injury)
                                }
                            }) {
                                Text(injury)
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(jointInjuries.contains(injury) ? Color.blue : Color.gray)
                                    .cornerRadius(12)
                                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                            }
                        }
                    }
                }
                .padding()
                .background(Color.white.opacity(0.2))
                .cornerRadius(15)
                .padding(.horizontal)
            }
            .padding(.bottom, 30)
        }
    }
}

#Preview {
    InjuryScreen(workout: "Back", jointInjuries: .constant([]), muscleInjuries: .constant([]))
}
