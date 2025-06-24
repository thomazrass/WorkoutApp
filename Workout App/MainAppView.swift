import SwiftUI

enum AppScreen {
    case home
    case saved
    case create
    case history
    case settings
}

struct MainAppView: View {
    @State private var currentScreen: AppScreen = .home
    @State private var path = NavigationPath()
    @StateObject private var logManager = WorkoutLogManager()

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.1), Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // MAIN BODY (switches views)
                    Group {
                        switch currentScreen {
                        case .home:
                            ContentView(path: $path, logManager: logManager)
                        case .saved:
                            SavedWorkoutsView(path: $path)
                        case .create:
                            CreateWorkout(path: $path)
                        case .history:
                            LogHistoryView(logManager: logManager)
                        case .settings:
                            Preferences(path: $path)
                        }
                    }

                    // FIXED TOOLBAR
                    HStack {
                        Spacer()

                        Button {
                            currentScreen = .saved
                        } label: {
                            VStack {
                                Image(systemName: "folder")
                                Text("Saved")
                            }.foregroundColor(.white)
                        }

                        Spacer()

                        Button {
                            currentScreen = .create
                        } label: {
                            VStack {
                                Image(systemName: "plus.circle")
                                Text("Create")
                            }.foregroundColor(.white)
                        }

                        Spacer()
                        
                        Button {
                            currentScreen = .home
                        } label: {
                            VStack {
                                Image(systemName: "house")
                                Text("Home")
                            }.foregroundColor(.white)
                        }

                        Spacer()

                        Button {
                            currentScreen = .history
                        } label: {
                            VStack {
                                Image(systemName: "clock.arrow.circlepath")
                                Text("History")
                            }.foregroundColor(.white)
                        }

                        Spacer()

                        Button {
                            currentScreen = .settings
                        } label: {
                            VStack {
                                Image(systemName: "gear")
                                Text("Settings")
                            }.foregroundColor(.white)
                        }

                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.95))
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    HStack {
                        NavigationLink(destination: ProfileView()) {
                            Label("Profile", systemImage: "person.circle")
                                .foregroundColor(.white)
                        }

                        NavigationLink(destination: FriendsView()) {
                            Label("Friends", systemImage: "person.2")
                                .foregroundColor(.white)
                        }
                    }
                }

                ToolbarItem(placement: .principal) {
                    Text(titleForScreen(currentScreen))
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: NotificationView()) {
                        Label("Notifications", systemImage: "bell")
                            .foregroundColor(.white)
                    }
                }
            }
            .toolbarBackground(Color.black.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline) 

            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .logWorkout(let workout):
                    LogWorkoutView(workout: workout, path: $path)
                }
            }
        }
    }
    func titleForScreen(_ screen: AppScreen) -> String {
        switch screen {
        case .home: return "HOME"
        case .saved: return "SAVED WORKOUTS"
        case .create: return "CREATE"
        case .history: return "HISTORY"
        case .settings: return "SETTINGS"
        }
    }
}

#Preview {
    MainAppView()
}
