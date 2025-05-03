struct WorkoutSummaryView: View {
    @ObservedObject var logManager: WorkoutLogManager

    var body: some View {
        List {
            ForEach(logManager.sessions) { session in
                Section(session.date.formatted(date: .abbreviated, time: .omitted)) {
                    ForEach(session.exercises) { ex in
                        Text("\(ex.name): \(ex.sets)×\(ex.reps)  –  \(ex.weight, specifier: "%.0f") lb")
                    }
                }
            }
        }
        .navigationTitle("Past Workouts")
    }
}
