import SwiftUI
import FirebaseFirestore
import SDWebImageSwiftUI


struct OtherUserProfileView: View {
    let user: AppUser
    @State private var followersCount = 0
    @State private var followingCount = 0
    @State private var numberOfWorkouts = 0
    @State private var totalWeightLifted = 0.0
    @Binding var path: NavigationPath
    @State private var photoUrl: String? = nil


    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0, blue: 0), .black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Profile")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .padding(.top, 20)

                HStack(alignment: .center, spacing: 12) {
                    if let urlString = photoUrl, let url = URL(string: urlString) {
                        WebImage(url: url)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.white.opacity(0.85))
                    }


                    VStack(alignment: .leading) {
                        Text(user.username)
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)

                        Text(user.name)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 40)

                HStack(spacing: 30) {
                    statColumn(title: "Workouts", value: "\(numberOfWorkouts)") {}
                    statColumn(title: "Total Weight (LBS)", value: formatWeight(totalWeightLifted)) { }

                    statColumn(title: "Followers", value: "\(followersCount)") {
                        path.append(AppRoute.friendsView(user: user, tab: .followers))
                    }

                    statColumn(title: "Following", value: "\(followingCount)") {
                        path.append(AppRoute.friendsView(user: user, tab: .followers))
                    }
                }

                .padding(.top, 10)

                Spacer()
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await fetchCounts()
            }
        }
    }

    func fetchCounts() async {
        do {
            let doc = try await Firestore.firestore().collection("users").document(user.id).getDocument()
            let data = doc.data() ?? [:]
            followersCount = (data["followers"] as? [String])?.count ?? 0
            followingCount = (data["following"] as? [String])?.count ?? 0
            numberOfWorkouts = data["numberOfWorkouts"] as? Int ?? 0
            totalWeightLifted = data["totalWeightLifted"] as? Double ?? 0.0
            photoUrl = data["profilePhotoURL"] as? String

        } catch {
            print("Failed to fetch follower/following count for \(user.id): \(error)")
        }
    }
    
    func formatWeight(_ value: Double) -> String {
        switch value {
        case 1_000_000_000...:
            return String(format: "%.1fB", value / 1_000_000_000)
        case 1_000_000...:
            return String(format: "%.1fM", value / 1_000_000)
        case 1_000...:
            return String(format: "%.1fK", value / 1_000)
        default:
            return String(format: "%.0f", value)
        }
    }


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
