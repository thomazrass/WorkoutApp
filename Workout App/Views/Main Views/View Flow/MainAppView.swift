import SwiftUI
import FirebaseAuth
import Firebase

enum AppScreen {
    case home
    case saved
    case create
    case history
}

struct MainAppView: View {
    @State private var currentScreen: AppScreen = .home
    @State private var path = NavigationPath()
    @StateObject private var logManager = WorkoutLogManager()
    @Binding var showSignInView: Bool
    @State private var hasFollowRequests = false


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
                    // MAIN BODY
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
                        }
                    }

                    // BOTTOM NAV BAR
                    bottomNavBar
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    profileAndFriendsLinks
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

                case .friendsView(let user, let tab):
                    FriendsView(startingTab: tab, viewingUser: user, path: $path)

                case .otherUserProfile(let user):
                    OtherUserProfileView(user: user, path: $path)
                }
            }

        }
        .onAppear{
            Task{
                await checkForFollowRequests()
            }
        }
    }
    
    func checkForFollowRequests() async {
        do {
            let user = try AuthenticationManager.shared.getAuthenticatedUser()
            let snapshot = try await Firestore.firestore()
                .collection("users")
                .document(user.uid)
                .getDocument()
            let data = snapshot.data()
            let requests = data?["receivedRequests"] as? [String] ?? []
            hasFollowRequests = !requests.isEmpty
        } catch {
            print("Error checking for follow requests: \(error)")
        }
    }


    private var bottomNavBar: some View {
        HStack {
            navButton(for: .saved, icon: "folder", label: "Saved")
            navButton(for: .create, icon: "plus.circle", label: "Create")
            navButton(for: .home, icon: "house", label: "Home")
            navButton(for: .history, icon: "clock.arrow.circlepath", label: "History")
        }
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.95))
    }

    private func navButton(for screen: AppScreen, icon: String, label: String) -> some View {
        Button {
            currentScreen = screen
        } label: {
            VStack {
                Image(systemName: icon)
                Text(label)
            }
            .foregroundColor(currentScreen == screen ? Color.red : Color.white)
        }
        .frame(maxWidth: .infinity)
    }

    private var profileAndFriendsLinks: some View {
        HStack {
            NavigationLink(destination: ProfileView(showSignInView: $showSignInView, path: $path)) {
                Label("Profile", systemImage: "person.circle")
                    .foregroundColor(.white)
            }

            NavigationLink(destination: FriendsView(startingTab: .following, viewingUser: nil, path: $path)) {
                ZStack(alignment: .topTrailing) {
                    Label("Friends", systemImage: "person.2")
                        .foregroundColor(.white)

                    if hasFollowRequests {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 10, height: 10)
                            .offset(x: 6, y: -6)
                    }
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
        }
    }
}


#Preview {
    MainAppView(showSignInView: .constant(false))
}
