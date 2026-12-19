import SwiftUI
import FirebaseAuth
import Firebase

enum AppScreen {
    case home
    case saved
    case history
    case recordworkout
    case profile
}

struct MainAppView: View {
    @State private var currentScreen: AppScreen = .home
    @State private var path = NavigationPath()
    @StateObject private var logManager = WorkoutLogManager()
    @Binding var showSignInView: Bool
    @State private var hasFollowRequests = false
    @State private var profilePhotoURL: String? = nil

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
                                FeedView(path: $path)
                            case .recordworkout:
                                ContentView(path: $path, logManager: logManager)
                            case .saved:
                                SavedWorkoutsView(path: $path)
                            case .history:
                                LogHistoryView(logManager: logManager)
                            case .profile:
                                ProfileView(showSignInView: $showSignInView, path: $path)
                            }
                    }

                    // BOTTOM NAV BAR
                    bottomNavBar
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    friendsLink
                }

                ToolbarItem(placement: .principal) {
                    Text(titleForScreen(currentScreen))
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    if let uid = Auth.auth().currentUser?.uid {
                        NavigationLink(destination: NotificationView(userId: uid)) {
                            Label("Notifications", systemImage: "bell")
                                .foregroundColor(.white)
                        }
                    } else {
                        Label("Notifications", systemImage: "bell")
                            .foregroundColor(.white.opacity(0.5))
                            .accessibilityHidden(true)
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
            navButton(for: .history, icon: "clock.arrow.circlepath", label: "History")
            navButton(for: .saved, icon: "folder", label: "Saved")
            navButton(for: .home, icon: "house", label: "Home")
            navButton(for: .recordworkout, icon: "dumbbell", label: "Workout")
            navButton(for: .profile, icon: "person.circle", label: "Profile") // NEW
        }
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.95))
    }

    private func navButton(for screen: AppScreen, icon: String, label: String) -> some View {
        Button {
            currentScreen = screen
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20) // Uniform icon size
                    .padding(.top, 2) // Optional: balance vertical offset

                Text(label)
                    .font(.caption)
            }
            .foregroundColor(currentScreen == screen ? Color.red : Color.white)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var friendsLink: some View {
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

    func titleForScreen(_ screen: AppScreen) -> String {
        switch screen {
            case .home: return "HOME"
            case .saved: return "SAVED WORKOUTS"
            case .history: return "HISTORY"
            case .recordworkout: return "RECORD"
            case .profile: return "PROFILE"
        }
    }
}


#Preview {
    MainAppView(showSignInView: .constant(false))
}
