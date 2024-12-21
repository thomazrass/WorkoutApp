import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color(red: 1.3, green: 0, blue: 0.2), Color(red: 0.4, green: 0, blue: 0)]),
                               startPoint: .top,
                               endPoint: .bottom)
                .ignoresSafeArea()
                
                VStack {
                    Image("barbell")
                        .renderingMode(.original)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 200, height: 200)

                    ScrollView {
                        ForEach(["Chest", "Back", "Legs", "Arms", "Push", "Pull"], id: \.self) { workout in
                            NavigationLink(destination: WorkoutSpecifications(workout: workout)) {
                                Text(workout)
                                    .foregroundColor(.black)
                                    .padding(20)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.white)
                                    .cornerRadius(15)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 15)
                                            .stroke(Color.black, lineWidth: 2)
                                    )
                            }
                        }
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    ContentView()
}
