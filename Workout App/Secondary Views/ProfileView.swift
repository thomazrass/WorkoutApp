import SwiftUI
import FirebaseFirestore

struct ProfileView: View {
    @State private var name = ""
    @State private var username = ""

    @State private var email = ""
    @State private var followers = 0
    @State private var following = 0
    @Binding var showSignInView: Bool
    @Binding var path: NavigationPath

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0, blue: 0), .black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                
                // Top "Profile" Title
                Text("Profile")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .padding(.top, 20)
                
                HStack(alignment: .center, spacing: 12) {
                    // Profile Picture
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.white.opacity(0.85))

                    VStack{
                        // Username
                        Text(username)
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)
                        
                        Text(name)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                }
                .frame(maxWidth: .infinity, alignment: .leading) // Push HStack to the left
                .padding(.horizontal, 40)

                Text(email)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))


                // Stats + Social
                HStack(spacing: 30) {
                    statColumn(title: "Workouts", value: "42") { }

                    statColumn(title: "Total Weight", value: "12.3K kg") { }

                    statColumn(title: "Followers", value: "\(followers)") {
                        path.append(AppRoute.friendsView(startingTab: FriendsView.FollowTab.followers))
                    }

                    statColumn(title: "Following", value: "\(following)") {
                        path.append(AppRoute.friendsView(startingTab: FriendsView.FollowTab.following))

                    }
                }


                .padding(.top, 10)

                // Action Buttons
                VStack(spacing: 15) {
                    Button(action: {
                        // Edit profile
                    }) {
                        Text("Edit Profile")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    NavigationLink(destination: SettingsView(showSignInView: $showSignInView, path: $path)) {
                        Text("Settings")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }


                    Spacer()
                    
                }
                .padding(.top, 30)
                .padding(.horizontal, 40)

                Spacer()
            }
        }
        .onAppear {
            Task {
                do {
                    let user = try AuthenticationManager.shared.getAuthenticatedUser()
                    self.email = user.email ?? "No Email"

                    let doc = try await Firestore.firestore()
                        .collection("users")
                        .document(user.uid)
                        .getDocument()

                    if let data = doc.data() {
                        self.name = data["name"] as? String ?? "No Name"
                        self.username = data["username"] as? String ?? "No Username"
                        
                        let followersList = data["followers"] as? [String] ?? []
                        let followingList = data["following"] as? [String] ?? []
                        self.followers = followersList.count
                        self.following = followingList.count
                    }

                } catch {
                    print("Error loading profile info: \(error)")
                }
            }
        }

    }

    // Helper for stat blocks
    func statColumn(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack {
                Text(value)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
        }
    }

}

#Preview {
    ProfileView(showSignInView: .constant(false), path: .constant(NavigationPath()))

}
