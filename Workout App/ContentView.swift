import SwiftUI

struct ContentView: View {
    @State private var showSidePanel = false // State to track if the side panel is visible

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(gradient: Gradient(colors: [Color(red: 1.3, green: 0, blue: 0.2), Color(red: 0.4, green: 0, blue: 0)]),
                               startPoint: .top,
                               endPoint: .bottom)
                .ignoresSafeArea()
                
                VStack {
                    // Barbell Image
                    Image("barbell")
                        .renderingMode(.original)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 200, height: 200)

                    // Workout List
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                        }
                    }
                }
                .padding()

                // Side Panel
                if showSidePanel {
                    HStack {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Menu")
                                .font(.title)
                                .bold()
                            Divider()
                            
                            // Navigate to Saved Workouts View
                            NavigationLink(destination: SavedWorkoutsView()) {
                                Text("Saved Workouts")
                                    .foregroundColor(.black)
                                    .bold()
                            }
                            .padding(.top)
                            
                            // Navigate to Create Workout View
                            NavigationLink(destination: CreateWorkout()) {
                                Text("Create Workout")
                                    .foregroundColor(.black)
                                    .bold()
                            }
                            
                            Button("Settings") {
                                //print("Settings tapped")
                            }
                            .foregroundColor(.black)
                            .bold()
                            
                            Button("About") {
                                //print("About tapped")
                            }
                            .foregroundColor(.black)
                            .bold()
                            
                            Spacer()
                        }
                        .padding()
                        .frame(width: 250)
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(15)
                        .shadow(radius: 10)

                        Spacer()
                    }
                    .transition(.move(edge: .leading))
                    .zIndex(1)

                    // Transparent background overlay
                    Color.black.opacity(0.001) // Invisible but tappable
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                showSidePanel = false // Close the side panel
                            }
                        }
                }
            }
            .toolbar {
                // Settings Icon in the Navigation Bar
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        withAnimation {
                            showSidePanel.toggle() // Toggle the side panel
                        }
                    }) {
                        Image(systemName: "gearshape")
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
}


struct SavedWorkoutsView: View {
    @State private var savedWorkouts: [Workout] = Workout.loadSavedWorkouts()

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(gradient: Gradient(colors: [Color(red: 1.3, green: 0, blue: 0.2), Color(red: 0.4, green: 0, blue: 0)]),
                               startPoint: .top,
                               endPoint: .bottom)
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
                                if workout.name.isEmpty || workout.type.isEmpty {
                                    Text("Invalid workout entry")
                                        .foregroundColor(.red)
                                } else {
                                    NavigationLink(destination: WorkoutDetailView(workout: workout)) {
                                        VStack(alignment: .leading) {
                                            Text(workout.name)
                                                .font(.headline)
                                                .foregroundColor(.black)
                                            Text(workout.type)
                                                .font(.subheadline)
                                                .foregroundColor(.black.opacity(0.8))
                                        }
                                    }
                                }
                            }
                            .onDelete(perform: deleteWorkout)
                        }
                        .scrollContentBackground(.hidden)
                    }
                }
                .padding()
            }
        }
        .onAppear {
            savedWorkouts = Workout.loadSavedWorkouts()
            //print("Saved workouts on appear: \(savedWorkouts.map { $0.name })")
        }
    }

    func deleteWorkout(at offsets: IndexSet) {
        Workout.deleteWorkout(at: offsets)
        savedWorkouts = Workout.loadSavedWorkouts()
    }
}





struct WorkoutDetailView: View {
    @ObservedObject var workout: Workout // The selected workout

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 1.3, green: 0, blue: 0.2), Color(red: 0.4, green: 0, blue: 0)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // Workout Name
                Text(workout.name)
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .padding()

                // Exercises List
                if workout.exercises.isEmpty {
                    Text("No exercises found for this workout.")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding()
                } else {
                    List {
                        ForEach($workout.exercises, id: \.name) { exercise in
                            VStack(alignment: .leading, spacing: 5) {
                                // Exercise Name
                                Text(exercise.name.wrappedValue)
                                    .font(.headline)

                                // Exercise Details (Sets, Reps, Rest)
                                if let sets = exercise.sets.wrappedValue,
                                           let reps = exercise.repRange.wrappedValue,
                                           let rest = exercise.rest.wrappedValue {
                                        
                                    Text("\(sets) sets of \(reps.min)-\(reps.max) reps, \(rest)s rest")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)

                                } else {
                                    Text("Sets and reps not available")
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .listStyle(PlainListStyle()) // Use plain styling for the list
                    .scrollContentBackground(.hidden) // Ensure gradient background shows
                    .cornerRadius(15)
                }

            }
            .padding()

        }
        .navigationTitle("Workout Details")
    }
}




#Preview {
    ContentView()
}
