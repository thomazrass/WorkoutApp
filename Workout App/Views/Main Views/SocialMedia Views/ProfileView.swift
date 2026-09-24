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
    
    @State private var userPosts: [FeedWorkoutPost] = []
    @State private var isLoadingPosts = false
    @State private var errorMessage: String? = nil
    
    // Pagination state
    @State private var lastDocument: DocumentSnapshot?
    @State private var isLoadingMore = false
    @State private var hasMorePosts = true
    
    // For comments
    private struct PresentedPost: Identifiable { let id: String }
    @State private var presentedPost: PresentedPost? = nil
    
    // For likes
    private struct PresentedLikesPost: Identifiable { let id: String }
    @State private var presentedLikesPost: PresentedLikesPost? = nil
    
    @StateObject private var feedViewModel = FeedViewModel()
    
    // MARK: - Load initial posts
    func loadUserPosts(for userId: String) {
        isLoadingPosts = true
        errorMessage = nil
        lastDocument = nil
        hasMorePosts = true
        userPosts.removeAll()
        
        Firestore.firestore()
            .collection("WorkoutFeed")
            .whereField("userId", isEqualTo: userId)
            .order(by: "timestamp", descending: true)
            .limit(to: 10)
            .getDocuments { snapshot, error in
                DispatchQueue.main.async {
                    isLoadingPosts = false
                    if let error = error {
                        self.errorMessage = error.localizedDescription
                        return
                    }
                    guard let docs = snapshot?.documents else { return }
                    if docs.isEmpty { hasMorePosts = false }
                    lastDocument = docs.last
                    self.userPosts = docs.compactMap { self.mapDocumentToPost($0) }
                }
            }
    }
    
    // MARK: - Load next page
    func loadNextUserPosts(for userId: String) {
        guard !isLoadingMore, hasMorePosts, let lastDoc = lastDocument else { return }
        isLoadingMore = true
        
        Firestore.firestore()
            .collection("WorkoutFeed")
            .whereField("userId", isEqualTo: userId)
            .order(by: "timestamp", descending: true)
            .start(afterDocument: lastDoc)
            .limit(to: 10)
            .getDocuments { snapshot, error in
                DispatchQueue.main.async {
                    isLoadingMore = false
                    if let error = error {
                        self.errorMessage = error.localizedDescription
                        return
                    }
                    guard let docs = snapshot?.documents else { return }
                    if docs.isEmpty { hasMorePosts = false }
                    lastDocument = docs.last
                    self.userPosts.append(contentsOf: docs.compactMap { self.mapDocumentToPost($0) })
                }
            }
    }
    
    // MARK: - Map Firestore document to FeedWorkoutPost
    func mapDocumentToPost(_ doc: QueryDocumentSnapshot) -> FeedWorkoutPost? {
        let data = doc.data()
        guard
            let type = data["type"] as? String,
            let duration = data["duration"] as? String,
            let intensity = data["intensity"] as? String,
            let timestamp = (data["timestamp"] as? Timestamp)?.dateValue(),
            let userId = data["userId"] as? String
        else { return nil }
        
        let exercisesData = (data["exercises"] as? [[String: Any]]) ?? []
        let exercises = exercisesData.map { exData -> Exercise in
            var ex = Exercise(
                type: "",
                name: exData["name"] as? String ?? "",
                compound: false,
                muscles: [],
                joints: [],
                freeweight: false,
                image: "",
                intensity: 0,
                bodyweight: false
            )
            ex.sets = exData["sets"] as? Int
            if let repDict = exData["repRange"] as? [String: Any] {
                let min = repDict["min"] as? Int ?? 0
                let max = repDict["max"] as? Int ?? 0
                ex.repRange = RepRange(min: min, max: max)
            }
            ex.rest = exData["rest"] as? Int
            return ex
        }
        
        let workout = Workout(
            type: type,
            duration: duration,
            intensity: intensity,
            res_duration: 0
        )
        workout.exercises = exercises
        
        let userProfile = UserProfile(
            id: userId,
            username: self.username,
            profilePictureURL: self.photoUrl != nil ? URL(string: self.photoUrl!) : nil
        )
        
        return FeedWorkoutPost(
            id: doc.documentID,
            description: data["description"] as? String ?? "",
            workout: workout,
            title: data["name"] as? String ?? "",
            user: userProfile,
            likes: data["likes"] as? [String] ?? [],
            commentCount: data["commentCount"] as? Int ?? 0,
            timestamp: timestamp
        )
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    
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
                    .frame(maxWidth: .infinity, alignment: .leading)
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
                    
                    Text("Your Posts")
                        .foregroundColor(.white)
                    
                    // MARK: User Posts
                    LazyVStack(spacing: 0) {
                        if isLoadingPosts {
                            ProgressView("Loading posts...")
                                .padding()
                        } else if let errorMessage = errorMessage {
                            Text("Failed to load posts: \(errorMessage)")
                                .foregroundColor(.red)
                                .padding()
                        } else if userPosts.isEmpty {
                            Text("No workouts posted yet.")
                                .foregroundColor(.gray)
                                .padding()
                        } else {
                            ForEach(userPosts.indices, id: \.self) { index in
                                let post = userPosts[index]
                                FeedWorkoutCardView(
                                    post: post,
                                    isLiked: feedViewModel.isPostLiked(post),
                                    likeCount: post.likes.count,
                                    onToggleLike: {
                                        Task { await feedViewModel.toggleLike(for: post.id) }
                                    },
                                    onOpenLikes: {
                                        presentedLikesPost = PresentedLikesPost(id: post.id)
                                    },
                                    commentCount: post.commentCount,
                                    onOpenComments: {
                                        presentedPost = PresentedPost(id: post.id)
                                    }
                                )
                                .padding(.horizontal, 5)
                                .onAppear {
                                    if index == userPosts.count - 1 {
                                        if let user = try? AuthenticationManager.shared.getAuthenticatedUser() {
                                            loadNextUserPosts(for: user.uid)
                                        }
                                    }
                                }
                            }
                            if isLoadingMore {
                                ProgressView().padding()
                            }
                        }
                    }
                }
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
                        
                        self.loadUserPosts(for: user.uid)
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
        // Comments sheet
        .sheet(item: $presentedPost) { item in
            let pid = item.id
            let comments = feedViewModel.commentsByPost[pid] ?? []
            CommentsSheet(
                postTitle: userPosts.first(where: { $0.id == pid })?.title ?? "Comments",
                comments: comments,
                onSend: { text, parentId in
                    Task {
                        if let parentId = parentId {
                            await feedViewModel.addReply(to: pid, parentCommentId: parentId, text: text)
                        } else {
                            await feedViewModel.addComment(to: pid, text: text)
                        }
                    }
                },
                onClose: {
                    feedViewModel.stopCommentsListener(for: pid)
                },
                path: $path
            )
            .task {
                feedViewModel.startCommentsListener(for: pid)
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        // Likes sheet
        .sheet(item: $presentedLikesPost) { item in
            LikesSheet(
                title: "Likes",
                likes: feedViewModel.likesList,
                onClose: { presentedLikesPost = nil },
                path: $path
            )
            .task {
                await feedViewModel.fetchLikes(for: item.id)
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
    
    // Helper for stat blocks
    func statColumn(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .frame(height: 24)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .frame(height: 16)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 60)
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
