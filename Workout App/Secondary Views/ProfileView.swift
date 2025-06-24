import SwiftUI

struct ProfileView: View {
    @State private var username = "John Doe"
    @State private var email = "johndoe@example.com"
    @State private var followers = 128
    @State private var following = 97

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
                    .padding(.top, 40)

                // Profile Picture
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 120, height: 120)
                    .foregroundColor(.white.opacity(0.85))

                // User Info
                Text(username)
                    .font(.title2)
                    .foregroundColor(.white)
                    .bold()

                Text(email)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))

                // Stats + Social
                HStack(spacing: 30) {
                    statColumn(title: "Workouts", value: "42")
                    statColumn(title: "Total Weight", value: "12.3K kg")
                    statColumn(title: "Followers", value: "\(followers)")
                    statColumn(title: "Following", value: "\(following)")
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

                    Button(action: {
                        // Settings
                    }) {
                        Text("Settings")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    Button(action: {
                        // Log out
                    }) {
                        Text("Log Out")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .padding(.top, 30)
                .padding(.horizontal, 40)

                Spacer()
            }
        }
    }

    // Helper for stat blocks
    func statColumn(title: String, value: String) -> some View {
        VStack {
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

#Preview {
    ProfileView()
}
