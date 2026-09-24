import Foundation
import FirebaseFirestore
import SDWebImage // <- for SDWebImagePrefetcher

@MainActor
class FeedViewModel: ObservableObject {
    @Published var posts: [FeedWorkoutPost] = []
    @Published var isLoading: Bool = false
    @Published var hasLoaded: Bool = false
    @Published var errorMessage: String? = nil

    @Published var commentsByPost: [String: [FeedComment]] = [:]
    private var commentListeners: [String: ListenerRegistration] = [:]
    
    @Published var likesList: [UserProfile] = []
    @Published var isLikesLoading = false
    @Published var likesError: String? = nil

    private var lastDocument: DocumentSnapshot?
    public var isFetching = false
    public var hasMore = true

    private var userCache: [String: UserProfile] = [:] // <-- cache user docs by uid

    let pageSize = 10

    // MARK: - Initial Load
    func loadInitialFeed() async {
        self.posts = []
        self.lastDocument = nil
        self.hasMore = true
        self.hasLoaded = false
        self.isLoading = true
        self.errorMessage = nil

        await loadNextPage()

        self.isLoading = false
        self.hasLoaded = true
    }

    // MARK: - Comments Listener
    func startCommentsListener(for postId: String) {
        if commentListeners[postId] != nil { return }

        let handle = Firestore.firestore()
            .collection("WorkoutFeed").document(postId)
            .collection("comments")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] snap, error in
                guard let self else { return }
                guard let docs = snap?.documents else { return }

                var commentList: [FeedComment] = []

                for doc in docs {
                    let data = doc.data()
                    guard
                        let id = data["id"] as? String,
                        let userId = data["userId"] as? String,
                        let text = data["text"] as? String,
                        let ts = data["timestamp"] as? Timestamp
                    else { continue }

                    let name = data["userDisplayName"] as? String
                    let photoStr = data["userPhotoURL"] as? String
                    let photo = (photoStr?.isEmpty == false) ? URL(string: photoStr!) : nil

                    var comment = FeedComment(
                        id: id,
                        userId: userId,
                        text: text,
                        timestamp: ts.dateValue(),
                        userDisplayName: name ?? userId,
                        userPhotoURL: photo
                    )

                    // Listen for replies to this comment
                    Firestore.firestore()
                        .collection("WorkoutFeed").document(postId)
                        .collection("comments").document(id)
                        .collection("replies")
                        .order(by: "timestamp", descending: false)
                        .addSnapshotListener { replySnap, _ in
                            var replies: [FeedComment] = []
                            for rDoc in replySnap?.documents ?? [] {
                                let rData = rDoc.data()
                                guard
                                    let rId = rData["id"] as? String,
                                    let rUserId = rData["userId"] as? String,
                                    let rText = rData["text"] as? String,
                                    let rTs = rData["timestamp"] as? Timestamp
                                else { continue }

                                let rName = rData["userDisplayName"] as? String
                                let rPhotoStr = rData["userPhotoURL"] as? String
                                let rPhoto = (rPhotoStr?.isEmpty == false) ? URL(string: rPhotoStr!) : nil

                                replies.append(FeedComment(
                                    id: rId,
                                    userId: rUserId,
                                    text: rText,
                                    timestamp: rTs.dateValue(),
                                    userDisplayName: rName ?? rUserId,
                                    userPhotoURL: rPhoto
                                ))
                            }

                            // Update replies for this comment
                            if let idx = commentList.firstIndex(where: { $0.id == id }) {
                                commentList[idx].replies = replies
                                Task { @MainActor in
                                    self.commentsByPost[postId] = commentList
                                }
                            }
                        }

                    commentList.append(comment)
                }

                Task { @MainActor in
                    DispatchQueue.main.async {
                        self.commentsByPost[postId] = commentList
                    }
                }
            }

        commentListeners[postId] = handle
    }



    func stopCommentsListener(for postId: String) {
        commentListeners[postId]?.remove()
        commentListeners[postId] = nil
    }

    // MARK: - Add Comment + bump commentCount
    func addComment(to postId: String, text: String) async {
        guard let uid = try? AuthenticationManager.shared.getAuthenticatedUser().uid else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 500 else { return }

        let db = Firestore.firestore()
        let postRef = db.collection("WorkoutFeed").document(postId)
        let commentRef = postRef.collection("comments").document() // auto-id

        // Fetch current user's display info once
        var displayName = uid
        var photoURLString = ""
        do {
            let userSnap = try await db.collection("users").document(uid).getDocument()
            if let u = userSnap.data() {
                if let uname = u["username"] as? String, !uname.isEmpty {
                    displayName = uname
                }
                if let p = u["profilePhotoURL"] as? String {
                    photoURLString = p
                }
            }
        } catch {
            // If profile fetch fails, we still proceed with uid as fallback
            print("⚠️ Could not fetch profile for commenter: \(error.localizedDescription)")
        }

        do {
            try await db.runTransaction({ (tx, errorPointer) -> Any? in
                // read current post
                let postSnap: DocumentSnapshot
                do {
                    postSnap = try tx.getDocument(postRef)
                } catch {
                    errorPointer?.pointee = error as NSError
                    return nil
                }
                let currentCount = (postSnap.data()?["commentCount"] as? Int) ?? 0

                // write comment with denormalized fields
                tx.setData([
                    "id": commentRef.documentID,
                    "userId": uid,
                    "userDisplayName": displayName,
                    "userPhotoURL": photoURLString, // may be empty if none
                    "text": trimmed,
                    "timestamp": FieldValue.serverTimestamp()
                ], forDocument: commentRef)

                // bump count
                tx.updateData(["commentCount": currentCount + 1], forDocument: postRef)
                return nil
            })

            // Optional optimistic bump for UI
            if let idx = posts.firstIndex(where: { $0.id == postId }) {
                posts[idx].commentCount += 1
            }

            // Prefetch the commenter's avatar so it appears instantly in the list
            if !photoURLString.isEmpty, let url = URL(string: photoURLString) {
                SDWebImagePrefetcher.shared.prefetchURLs([url])
            }
        } catch {
            await MainActor.run { self.errorMessage = error.localizedDescription }
            print("🔥 addComment failed: \(error.localizedDescription)")
        }
    }
    
    func addReply(to postId: String, parentCommentId: String, text: String) async {
        guard let uid = try? AuthenticationManager.shared.getAuthenticatedUser().uid else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 500 else { return }

        let db = Firestore.firestore()
        let postRef = db.collection("WorkoutFeed").document(postId)
        let replyRef = postRef
            .collection("comments")
            .document(parentCommentId)
            .collection("replies")
            .document()

        var displayName = uid
        var photoURLString = ""
        do {
            let userSnap = try await db.collection("users").document(uid).getDocument()
            if let u = userSnap.data() {
                if let uname = u["username"] as? String, !uname.isEmpty {
                    displayName = uname
                }
                if let p = u["profilePhotoURL"] as? String {
                    photoURLString = p
                }
            }
        } catch {
            print("⚠️ Could not fetch profile for replier: \(error.localizedDescription)")
        }

        do {
            try await db.runTransaction({ (tx, errorPointer) -> Any? in
                do {
                    let postSnap = try tx.getDocument(postRef)
                    let currentCount = (postSnap.data()?["commentCount"] as? Int) ?? 0

                    tx.setData([
                        "id": replyRef.documentID,
                        "userId": uid,
                        "userDisplayName": displayName,
                        "userPhotoURL": photoURLString,
                        "text": trimmed,
                        "timestamp": FieldValue.serverTimestamp()
                    ], forDocument: replyRef)

                    tx.updateData(["commentCount": currentCount + 1], forDocument: postRef)
                } catch {
                    errorPointer?.pointee = error as NSError
                    return nil
                }
                return nil
            })
        } catch {
            await MainActor.run { self.errorMessage = error.localizedDescription }
            print("🔥 addReply failed: \(error.localizedDescription)")
        }
    }

    func fetchLikes(for postId: String) async {
        guard let post = posts.first(where: { $0.id == postId }) else { return }
        let userIds = post.likes
        guard !userIds.isEmpty else {
            await MainActor.run { self.likesList = [] }
            return
        }

        await MainActor.run {
            self.isLikesLoading = true
            self.likesError = nil
        }

        let usersRef = Firestore.firestore().collection("users")

        do {
            var fetchedUsers: [UserProfile] = []
            for uid in userIds {
                let snap = try await usersRef.document(uid).getDocument()
                if let data = snap.data() {
                    let profileURLString = data["profilePhotoURL"] as? String ?? ""
                    fetchedUsers.append(UserProfile(
                        id: uid,
                        username: data["username"] as? String ?? "Unknown",
                        profilePictureURL: URL(string: profileURLString)
                    ))
                }
            }
            await MainActor.run {
                self.likesList = fetchedUsers
                self.isLikesLoading = false
            }
        } catch {
            await MainActor.run {
                self.likesError = error.localizedDescription
                self.isLikesLoading = false
            }
        }
    }



    // MARK: - Pagination
    func loadNextPage() async {
        guard !isFetching, hasMore else { return }
        isFetching = true

        do {
            guard let currentUser = try? AuthenticationManager.shared.getAuthenticatedUser() else { return }

            let userDoc = try await Firestore.firestore()
                .collection("users")
                .document(currentUser.uid)
                .getDocument()

            guard var following = userDoc.data()?["following"] as? [String] else {
                self.posts = []
                self.isFetching = false
                return
            }

            // ✅ Always include the current user's own UID
            following.append(currentUser.uid)

            // ✅ Remove duplicates
            following = Array(Set(following))

            // ✅ If there are no users at all, exit early
            if following.isEmpty {
                self.posts = []
                self.isFetching = false
                return
            }

            let chunks = following.chunkedFeed(into: 10)
            var newPostsAcrossChunks: [FeedWorkoutPost] = []

            for chunk in chunks {
                var query = Firestore.firestore()
                    .collection("WorkoutFeed")
                    .whereField("userId", in: Array(chunk)) // ensure it's an Array, not ArraySlice
                    .order(by: "timestamp", descending: true)
                    .limit(to: pageSize)

                if let lastDoc = lastDocument {
                    query = query.start(afterDocument: lastDoc)
                }

                let snapshot = try await query.getDocuments()
                if snapshot.documents.isEmpty {
                    self.hasMore = false
                    break
                }

                var newPostsThisChunk: [FeedWorkoutPost] = []

                for doc in snapshot.documents {
                    let data = doc.data()
                    guard
                        let userId = data["userId"] as? String,
                        let workout = Workout.fromFirestore(doc: doc)
                    else { continue }

                    // Use cache first
                    let user: UserProfile
                    if let cached = userCache[userId] {
                        user = cached
                    } else {
                        let userSnapshot = try await Firestore.firestore()
                            .collection("users")
                            .document(userId)
                            .getDocument()

                        if let u = userSnapshot.data() {
                            let profileURLString =
                                (u["profilePhotoThumbURL"] as? String)
                                ?? (u["profilePhotoURL"] as? String)
                                ?? ""

                            let newUser = UserProfile(
                                id: userId,
                                username: u["username"] as? String ?? "Unknown",
                                profilePictureURL: URL(string: profileURLString)
                            )
                            userCache[userId] = newUser
                            user = newUser
                        } else {
                            user = UserProfile(
                                id: userId,
                                username: "Unknown",
                                profilePictureURL: nil
                            )
                            userCache[userId] = user
                        }
                    }

                    let description = data["description"] as? String ?? ""
                    let count = data["commentCount"] as? Int ?? 0

                    let post = FeedWorkoutPost(
                        id: doc.documentID,
                        description: description,
                        workout: workout,
                        title: workout.name,
                        user: user,
                        likes: data["likes"] as? [String] ?? [],
                        commentCount: count,
                        timestamp: (data["timestamp"] as? Timestamp)?.dateValue() ?? Date()
                    )

                    newPostsThisChunk.append(post)
                }

                if let last = snapshot.documents.last {
                    self.lastDocument = last
                }

                let avatarURLs = newPostsThisChunk.compactMap { $0.user.profilePictureURL }
                if !avatarURLs.isEmpty {
                    SDWebImagePrefetcher.shared.prefetchURLs(avatarURLs)
                }

                newPostsAcrossChunks.append(contentsOf: newPostsThisChunk)
            }

            self.posts += newPostsAcrossChunks

        } catch {
            print("🔥 Pagination error: \(error.localizedDescription)")
            self.errorMessage = error.localizedDescription
            self.isLoading = false
        }

        isFetching = false
    }


    // MARK: - Likes
    func isPostLiked(_ post: FeedWorkoutPost) -> Bool {
        guard let uid = try? AuthenticationManager.shared.getAuthenticatedUser().uid else { return false }
        return post.likes.contains(uid)
    }

    func toggleLike(for postId: String) async {
        guard let uid = try? AuthenticationManager.shared.getAuthenticatedUser().uid else { return }

        // find the post in local array
        guard let idx = posts.firstIndex(where: { $0.id == postId }) else { return }

        // optimistic UI update
        var post = posts[idx]
        let wasLiked = post.likes.contains(uid)
        if wasLiked {
            post.likes.removeAll { $0 == uid }
        } else {
            post.likes.append(uid)
        }
        posts[idx] = post

        // persist to Firestore
        let ref = Firestore.firestore().collection("WorkoutFeed").document(postId)
        do {
            if wasLiked {
                try await ref.updateData(["likes": FieldValue.arrayRemove([uid])])
            } else {
                try await ref.updateData(["likes": FieldValue.arrayUnion([uid])])
            }
        } catch {
            // rollback if write fails
            print("🔥 Like toggle failed: \(error.localizedDescription)")
            if wasLiked {
                posts[idx].likes.append(uid)
            } else {
                posts[idx].likes.removeAll { $0 == uid }
            }
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Small helper to chunk an array
extension Array {
    func chunkedFeed(into size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        var result: [[Element]] = []
        result.reserveCapacity((count + size - 1) / size)
        var start = 0
        while start < count {
            let end = Swift.min(start + size, count)
            result.append(Array(self[start..<end]))  // <-- materialize Array
            start = end
        }
        return result
    }
}


