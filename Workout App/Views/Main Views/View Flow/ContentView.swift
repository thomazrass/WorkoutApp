import SwiftUI

enum AppRoute {
    case logWorkout(Workout)
    case friendsView(user: AppUser?, tab: FriendsView.FollowTab)
    case otherUserProfile(AppUser)
}

extension AppRoute: Equatable {
    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case (.logWorkout(let l), .logWorkout(let r)):
            return ObjectIdentifier(l) == ObjectIdentifier(r)
        case (.friendsView(let l), .friendsView(let r)):
            return l == r
        case (.otherUserProfile(let l), .otherUserProfile(let r)):
            return l.id == r.id
        default:
            return false
        }
    }
}

extension AppRoute: Hashable {
    func hash(into hasher: inout Hasher) {
        switch self {
        case .logWorkout(let workout):
            hasher.combine("logWorkout")
            hasher.combine(ObjectIdentifier(workout))

        case .friendsView(let user, let tab):
            hasher.combine("friendsView")
            hasher.combine(user?.id ?? "self")
            hasher.combine(tab)

        case .otherUserProfile(let user):
            hasher.combine("otherUserProfile")
            hasher.combine(user.id)
        }
    }
}






struct ContentView: View {
    @State private var showSidePanel = false // State to track if the side panel is visible
    @State private var workoutDates: Set<Date> = UserDefaults.loadWorkoutDates() // Load saved workout dates
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: Date())
    @State private var showFullHistory = false

    
    @Binding var path: NavigationPath
    @ObservedObject var logManager: WorkoutLogManager



    var body: some View {
            ZStack {
                // Background gradient (Darker theme)
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    
                    VStack(spacing: 5) {
                        // Barbell Image
                        HStack {
                            Image("VivoLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 130, height: 130)
                                .shadow(color: Color.black.opacity(0.8), radius: 10, x: 0, y: 5)
                                .padding(.top, -40)
                                .padding(.bottom, -20)
                            VStack{
                                Text("Choose")
                                    .font(.largeTitle)
                                    .bold()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundColor(.white)
                                    .padding(.leading, -15)

                                Text("Your Workout")
                                    .font(.largeTitle)
                                    .bold()
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                    .foregroundColor(.white)
                                    .padding(.bottom, 20)
                                    .padding(.trailing, 20)
                            }
                            //                                .padding(.top, -10)
                        }
                        
                        WorkoutGridView(path: $path)
                        
                        Spacer()
                        
                        NavigationLink(destination: CreateWorkout(path: $path)) {
                            Text("Create Custom Workout")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red: 0.05, green: 0, blue: 0.05), Color(red: 0.8, green: 0.05, blue: 0)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(10)
                                .padding(.horizontal, 20)
                        }
                        
                        Spacer()
                        
                        HStack {
                            Text("Workout Calendar")
                                .font(.headline)
                                .bold()
                                .foregroundColor(.white)
                                .padding(.top, 10)
                                .padding(.leading, 20)
                            
                            Spacer()
                            
                        }
                        
                        CustomCalendarView(workoutDates: $workoutDates, selectedDate: $selectedDate)
                            .onChange(of: workoutDates) { newValue in
                                UserDefaults.saveWorkoutDates(newValue) // Save dates on change
                            }
                            .onChange(of: selectedDate) { newValue in
                                UserDefaults.saveSelectedDate(newValue) // Save selected date whenever it changes
                            }

                        
                        // Display the number of days since the last workout
                        if let daysSinceLastWorkout = daysSinceLastWorkout() {
                            Text("Days since last workout: \(daysSinceLastWorkout)")
                                .font(.headline)
                                .padding()
                                .foregroundColor(.white)
                        } else {
                            Text("No workouts recorded yet.")
                                .font(.headline)
                                .padding()
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack{
                            HStack {
                                Text("Total Weight Over Time")
                                    .font(.headline)
                                    .bold()
                                    .foregroundColor(.white)
                                    .padding(.top, 10)
                                    .padding(.leading, 20)
                                Spacer()
                            }
                            WeightTrendChart(logManager: logManager, showFullHistory: showFullHistory)
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.3))
                                    .frame(height: 35)

                                Picker("History Range", selection: $showFullHistory) {
                                    Text("30 Days").tag(false)
                                    Text("Full History").tag(true)
                                }
                                .pickerStyle(.segmented)
                                .padding(.horizontal)
                            }
                            .padding(.horizontal)

                            
                        }
                        
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                        
                    }
                    
                }
                .padding(.top, 30)
                
            }
            
    }
    
    private func daysSinceLastWorkout() -> Int? {
        // 1. latest date the user marked
        guard let last = workoutDates.max() else { return nil }

        // 2. difference in calendar days between that date and today
        return Calendar.current.dateComponents([.day], from: last, to: Date()).day
    }
        
}

struct WorkoutGridView: View {
    @Binding var path: NavigationPath

    let workouts = [
        ("Chest", "chest workout"),
        ("Back", "back workout"),
        ("Legs", "leg workout"),
        ("Arms", "arm workout"),
        ("Push", "push workout"),
        ("Pull", "pull workout"),
        ("Upper Body", "upper workout"),
        ("Full Body", "full workout"),
        ("Lower Body", "lower workout"),
    ]

    var body: some View {
        let workoutPages: [[(String, String)]] = workouts.chunked(into: 9) // 2x3

        TabView {
            ForEach(workoutPages.indices, id: \.self) { pageIndex in
                LazyVGrid(
                    columns: [GridItem(.fixed(110)), GridItem(.fixed(110)), GridItem(.fixed(110))],
                    spacing: 20
                ) {
                    ForEach(workoutPages[pageIndex], id: \.0) { workout, img in
                        NavigationLink(destination: WorkoutSpecifications(workout: workout, path: $path)) {
                            VStack(spacing: 3) {
                                Image(img)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 65, height: 65)
                                    .cornerRadius(10)
                                Text(workout)
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                            }
                            .frame(width: 110, height: 100)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color(red: 0.05, green: 0, blue: 0.05), Color(red: 0.8, green: 0.05, blue: 0)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(37)
                            .shadow(color: .black.opacity(0.5), radius: 5, x: 0, y: 3)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal)
            }
        }
        .frame(height: 350)
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
    }
}


// Helper Extension to Chunk Array
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}


#Preview {
    ContentView(
        path: .constant(NavigationPath()),
        logManager: WorkoutLogManager()
    )
}
