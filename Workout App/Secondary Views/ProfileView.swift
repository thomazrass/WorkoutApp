import SwiftUI
import FirebaseFirestore
import PhotosUI
import FirebaseStorage
import SDWebImageSwiftUI

struct ProfileView: View {
    @State private var name = ""
    @State private var username = ""

    @State private var email = ""
    @State private var followers = 0
    @State private var following = 0
    @Binding var showSignInView: Bool
    @Binding var path: NavigationPath
    @State private var numberOfWorkouts = 0
    @State private var totalWeightLifted = 0.0
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImage: UIImage? = nil
    @State private var photoUrl: String? = nil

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
                    
                    VStack {
                        // Profile Picture
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            if let urlString = photoUrl, let url = URL(string: urlString) {
                                WebImage(url: url, options: [.refreshCached])
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } else if let profileImage = profileImage {
                                Image(uiImage: profileImage)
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
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        
                        Text("Edit")
                            .foregroundColor(.white.opacity(0.4))
                    }

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(username)
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)

                            Text(name)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }

                        Spacer()

                        NavigationLink(destination: SettingsView(showSignInView: $showSignInView, path: $path)) {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(.white.opacity(0.8))
                                .font(.title2)
                        }
                    }

                    
                }
                .frame(maxWidth: .infinity, alignment: .leading) // Push HStack to the left
                .padding(.horizontal, 40)

                Text(email)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))

                let stats: [(title: String, value: String, action: () -> Void)] = [
                    ("Workouts", "\(numberOfWorkouts)", {}),
                    ("Total Weight", formatWeight(totalWeightLifted), {}),
                    ("Followers", "\(followers)", {
                        path.append(AppRoute.friendsView(user: nil, tab: .followers))
                    }),
                    ("Following", "\(following)", {
                        path.append(AppRoute.friendsView(user: nil, tab: .following))
                    })
                ]

                VStack (spacing: -10){
                    // Stats + Social
                    HStack {
                        ForEach(stats, id: \.title) { stat in
                            statColumn(title: stat.title, value: stat.value, action: stat.action)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal)
                    
                    HStack {
                        Text("(LBS)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                            .frame(height: 16)
                        Spacer().frame(width: 95)
                        
                    }
                }

                .padding(.top, 10)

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
                        self.numberOfWorkouts = data["numberOfWorkouts"] as? Int ?? 0
                        self.totalWeightLifted = data["totalWeightLifted"] as? Double ?? 0.0
                        
                        self.photoUrl = data["profilePhotoURL"] as? String


                    }

                } catch {
                    print("Error loading profile info: \(error)")
                }
            }
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data),
                   let user = try? AuthenticationManager.shared.getAuthenticatedUser() {
                    
                    self.profileImage = uiImage
                    
                    let storageRef = Storage.storage().reference().child("profilePics/\(user.uid)")

                    do {
                        let _ = try await storageRef.putDataAsync(data)
                    } catch {
                        print("🔥 Error uploading to Firebase Storage: \(error.localizedDescription)")
                    }

                    let downloadURL = try await storageRef.downloadURL()
                    
                    try await Firestore.firestore().collection("users").document(user.uid)
                        .updateData(["profilePhotoURL": downloadURL.absoluteString])
                    
                    self.photoUrl = downloadURL.absoluteString
                }
            }
        }


    }

    // Helper for stat blocks
    func statColumn(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .frame(height: 24) // fixes vertical baseline drift

                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .frame(height: 16)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 60) // Ensures each block is same height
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


}

#Preview {
    ProfileView(showSignInView: .constant(false), path: .constant(NavigationPath()))

}
