import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct SavedWorkoutsView: View {
    @State private var savedWorkouts: [Workout] = []
    @Binding var path: NavigationPath
    @StateObject private var logManager = WorkoutLogManager()

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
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
                        ForEach(savedWorkouts, id: \.id) { workout in
                            NavigationLink(destination: WorkoutDetailView(workout: workout, path: $path)) {
                                VStack(alignment: .leading) {
                                    Text(workout.name)
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.7))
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
                            .padding(.vertical, 6)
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
            Task {
                await fetchWorkoutsFromFirestore()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    func fetchWorkoutsFromFirestore() async {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("No logged in user.")
            return
        }

        do {
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(uid)
                .collection("workouts")
                .order(by: "date", descending: true)
                .getDocuments()

            let workouts: [Workout] = snapshot.documents.compactMap { doc in
                Workout.fromFirestore(doc: doc)
            }

            savedWorkouts = workouts
            print("savedWorkouts set")
        } catch {
            print("Error fetching workouts: \(error.localizedDescription)")
        }
    }

    func deleteWorkout(at offsets: IndexSet) {
        print("attempting to delete with firestore")
        guard let uid = Auth.auth().currentUser?.uid else { return }

        for index in offsets {
            if let workoutID = savedWorkouts[index].id {
                Firestore.firestore()
                    .collection("users")
                    .document(uid)
                    .collection("workouts")
                    .document(workoutID)
                    .delete { error in
                        if let error = error {
                            print("Error deleting workout: \(error)")
                        }
                    }
            }
        }

        savedWorkouts.remove(atOffsets: offsets)
    }
}
