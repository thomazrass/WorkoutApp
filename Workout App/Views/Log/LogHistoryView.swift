import SwiftUI

struct LogHistoryView: View {
    @ObservedObject var logManager: WorkoutLogManager

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Past Workouts")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .padding(.top)
                    .padding(.leading)

                if logManager.sessions.isEmpty {
                    Spacer()
                    Text("No workouts logged yet.")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.6))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .center)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(logManager.sessions.sorted(by: { $0.date > $1.date })) { session in
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(session.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    ForEach(session.exercises) { ex in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(ex.name)
                                                    .font(.subheadline)
                                                    .bold()
                                                    .foregroundColor(.white)

                                                Text("\(ex.sets) × \(ex.reps)  –  \(ex.weight, specifier: "%.0f") lb")
                                                    .font(.caption)
                                                    .foregroundColor(.white.opacity(0.8))
                                            }
                                            Spacer()
                                        }
                                        .padding()
                                        .background(
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.red.opacity(0.7), Color.black.opacity(0.6)]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .cornerRadius(12)
                                        .shadow(color: Color.black.opacity(0.4), radius: 5, x: 0, y: 3)
                                    }
                                }
                                .padding()
                                .background(Color.white.opacity(0.05))
                                .cornerRadius(16)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 80) // for shared bottom bar
                    }
                }
            }
        }
    }
}
