//
//  FeedView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-07-18.
//

import SwiftUI
import FirebaseFirestore
import SDWebImageSwiftUI

// MARK: - View

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @Binding var path: NavigationPath

    // For comments
    private struct PresentedPost: Identifiable { let id: String }
    @State private var presentedPost: PresentedPost? = nil

    // For likes
    private struct PresentedLikesPost: Identifiable { let id: String }
    @State private var presentedLikesPost: PresentedLikesPost? = nil

    var body: some View {
        VStack {
//            postButton
            feedList
        }
        .onAppear {
            Task { await viewModel.loadInitialFeed() }
        }
        // Comments sheet
        .sheet(item: $presentedPost) { item in
            let pid = item.id
            let comments = viewModel.commentsByPost[pid] ?? []
            CommentsSheet(
                postTitle: viewModel.posts.first(where: { $0.id == pid })?.title ?? "Comments",
                comments: comments,
                onSend: { text, parentId in
                    DispatchQueue.main.async {
                        Task {
                            if let parentId = parentId {
                                await viewModel.addReply(to: pid, parentCommentId: parentId, text: text)
                            } else {
                                await viewModel.addComment(to: pid, text: text)
                            }
                        }
                    }
                },
                onClose: {
                    DispatchQueue.main.async {
                        viewModel.stopCommentsListener(for: pid)
                    }
                },
                path: $path
            )
            .task {
                DispatchQueue.main.async {
                    viewModel.startCommentsListener(for: pid)
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        // Likes sheet
        .sheet(item: $presentedLikesPost) { item in
            LikesSheet(
                title: "Likes",
                likes: viewModel.likesList,
                onClose: { presentedLikesPost = nil },
                path: $path
            )

            .task {
                DispatchQueue.main.async {
                    Task { await viewModel.fetchLikes(for: item.id) }
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }

    }


    // MARK: Post button (for manual test add)
//    private var postButton: some View {
//        Button("Post Workout to Feed") {
//            Task {
//                let workout = Workout(
//                    type: "Push",
//                    duration: "45min",
//                    intensity: "High",
//                    res_duration: 60,
//                    name: "Chest Day 💪"
//                )
//
//                workout.addExercise(Exercise(
//                    name: "Bench Press",
//                    sets: 4,
//                    rest: 90,
//                    repRange: RepRange(min: 6, max: 10)
//                ))
//                workout.addExercise(Exercise(
//                    name: "Incline Dumbbell Press",
//                    sets: 3,
//                    rest: 90,
//                    repRange: RepRange(min: 8, max: 12)
//                ))
//                workout.addExercise(Exercise(
//                    name: "Dips",
//                    sets: 3,
//                    rest: 60,
//                    repRange: RepRange(min: 12, max: 15)
//                ))
//                workout.addExercise(Exercise(
//                    name: "Cable Flyes",
//                    sets: 3,
//                    rest: 60,
//                    repRange: RepRange(min: 12, max: 15)
//                ))
//                workout.addExercise(Exercise(
//                    name: "Squats",
//                    sets: 3,
//                    rest: 60,
//                    repRange: RepRange(min: 12, max: 15)
//                ))
//                
//
//                do {
//                    try await postWorkoutToFeed(workout: workout, title: "dummy title", description: "dummy description")
//                    print("✅ Workout posted!")
//                } catch {
//                    print("🔥 Error posting workout: \(error.localizedDescription)")
//                }
//            }
//        }
//        .padding()
//    }

    // MARK: Feed list
    private var feedList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if viewModel.isLoading && viewModel.posts.isEmpty {
                    ProgressView("Loading feed...")
                        .padding()
                } else if let error = viewModel.errorMessage {
                    Text("Failed to load feed: \(error)")
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                } else if viewModel.posts.isEmpty {
                    Text("No workouts yet. Follow people to see their posts!")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    ForEach(viewModel.posts.indices, id: \.self) { index in
                        let post = viewModel.posts[index]

                        FeedWorkoutCardView(
                            post: post,
                            isLiked: viewModel.isPostLiked(post),
                            likeCount: post.likes.count,
                            onToggleLike: {
                                Task { await viewModel.toggleLike(for: post.id) }
                            },
                            onOpenLikes: {
                                presentedLikesPost = PresentedLikesPost(id: post.id)
                            },
                            commentCount: post.commentCount,
                            onOpenComments: {
                                // Open the comments sheet and start listening
                                DispatchQueue.main.async {
                                    presentedPost = PresentedPost(id: post.id)
                                }
                            }
                            
                        )
                        .padding(.horizontal,5)
                        .onAppear {
                            if index == viewModel.posts.count - 1 {
                                Task { await viewModel.loadNextPage() }
                            }
                        }
                    }

                    if viewModel.isFetching {
                        ProgressView().padding(.vertical)
                    } else if !viewModel.hasMore {
                        Text("End of feed")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    }
                }
            }
            .padding(.top)
        }
    }
}


// MARK: - Card

struct FeedWorkoutCardView: View {
    let post: FeedWorkoutPost
    let isLiked: Bool
    let likeCount: Int
    let onToggleLike: () -> Void
    let onOpenLikes: () -> Void

    let commentCount: Int
    let onOpenComments: () -> Void

    @State private var showAllExercises = false

    private var shownExercises: [Exercise] {
        let list = post.workout.exercises
        return showAllExercises ? list : Array(list.prefix(4))
    }

    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack(spacing: 12) {
                AvatarView(url: post.user.profilePictureURL, size: 35)

                VStack(alignment: .leading, spacing: 2) {
                    Text(post.user.username).font(.headline)
                    Text(post.timestamp, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            HStack {
                // Title + description
                VStack(alignment: .leading, spacing: 6) {
                    Text(post.title).font(.title2).bold()
                    if !post.description.isEmpty {
                        Text(post.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            Spacer()
            }

            // Meta chips
            HStack(spacing: 8) {
                Chip(text: post.workout.type, systemImage: "bolt.fill")
                Chip(text: post.workout.duration, systemImage: "clock")
                Chip(text: post.workout.intensity, systemImage: "flame.fill")
                Spacer()
            }

            Divider()

            // Exercises
            VStack(spacing: 0) {
                ForEach(shownExercises, id: \.id) { ex in
                    ExerciseRowPost(exercise: ex)
                }

                if post.workout.exercises.count > 4 {
                    Button {
                        withAnimation(.easeInOut) { showAllExercises.toggle() }
                    } label: {
                        HStack(spacing: 6) {
                            Text(showAllExercises ? "Hide exercises"
                                 : "Show all \(post.workout.exercises.count) exercises")
                            Image(systemName: showAllExercises ? "chevron.up" : "chevron.down")
                        }
                        .font(.subheadline).bold()
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider()

            // Footer actions
            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    Button {
                        onToggleLike()
                    } label: {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .foregroundColor(isLiked ? .red : .secondary)
                            .font(.system(size: 18))
                    }
                    Button {
                        onOpenLikes()
                    } label: {
                        Text("\(likeCount)")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 8)

                Button {
                    onOpenComments()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 18))
                        Text("\(commentCount)")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 8)
                }
                .buttonStyle(.plain)

                Spacer()

                if let totalSets = totalSets(post.workout.exercises), totalSets > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "sum")
                        Text("\(totalSets) sets")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color(.separator).opacity(0.2))
                )
        )
        .padding(.vertical, 4)
    }

    private func totalSets(_ list: [Exercise]) -> Int? {
        let s = list.compactMap { $0.sets }.reduce(0, +)
        return s == 0 ? nil : s
    }
}

// Small UI helpers
private struct Chip: View {
    let text: String
    let systemImage: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage).font(.caption)
            Text(text).font(.caption).bold()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule(style: .continuous).fill(Color.blue.opacity(0.10)))
    }
}

private struct Pill: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.caption).bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule(style: .continuous).fill(Color.secondary.opacity(0.12)))
    }
}

private struct ExerciseRowPost: View {
    let exercise: Exercise
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(exercise.name)
                .font(.subheadline)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let sets = exercise.sets, let rr = exercise.repRange {
                Pill(text: "\(sets) × \(rr.min)–\(rr.max)")
            } else if let sets = exercise.sets {
                Pill(text: "\(sets) sets")
            } else if let rr = exercise.repRange {
                Pill(text: "\(rr.min)–\(rr.max) reps")
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Post to feed helper

func postWorkoutToFeed(workout: Workout, title: String, description: String) async throws {
    guard let user = try? AuthenticationManager.shared.getAuthenticatedUser() else {
        throw NSError(
            domain: "auth",
            code: 401,
            userInfo: [NSLocalizedDescriptionKey: "User not logged in"]
        )
    }

    let db = Firestore.firestore()
    let feedRef = db.collection("WorkoutFeed").document() // generate postId once
    let userPostRef = db.collection("users")
        .document(user.uid)
        .collection("posts")
        .document(feedRef.documentID)

    let workoutData: [String: Any] = [
        "userId": user.uid,
        "name": title,
        "description": description,
        "type": workout.type,
        "duration": workout.duration,
        "intensity": workout.intensity,
        "likes": [],
        "commentCount": 0, // subcollection approach uses a counter
        "timestamp": FieldValue.serverTimestamp(),
        "exercises": workout.exercises.map { ex in
            [
                "name": ex.name,
                "sets": ex.sets ?? 0,
                "rest": ex.rest ?? 0,
                "repRange": [
                    "min": ex.repRange?.min ?? 0,
                    "max": ex.repRange?.max ?? 0
                ]
            ]
        }
    ]

    try await db.runTransaction { tx, _ in
        // Add the main post to WorkoutFeed
        tx.setData(workoutData, forDocument: feedRef)

        // Add a lightweight reference in the user’s posts subcollection
        tx.setData([
            "postId": feedRef.documentID,
            "timestamp": FieldValue.serverTimestamp()
        ], forDocument: userPostRef)

        return nil
    }
}


// MARK: - Models

struct FeedWorkoutPost: Identifiable, Codable {
    let id: String                // Firestore doc ID
    let description: String
    let workout: Workout
    let title: String
    let user: UserProfile
    var likes: [String]           // user IDs who liked
    var commentCount: Int         // counter, not full comments array
    let timestamp: Date
}

struct UserProfile: Identifiable, Codable {
    let id: String                // Firebase UID
    let username: String
    let profilePictureURL: URL?
}

struct FeedComment: Identifiable, Codable {
    let id: String
    let userId: String
    let text: String
    let timestamp: Date
    var userDisplayName: String? = nil
    var userPhotoURL: URL? = nil
    var replies: [FeedComment] = []

}

struct LikesSheet: View {
    let title: String
    let likes: [UserProfile]
    let onClose: () -> Void
    @Binding var path: NavigationPath

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List(likes) { user in
            Button {
                dismiss()
                onClose()

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    let appUser = AppUser(
                        id: user.id,
                        name: user.username,
                        username: user.username,
                        profilePhotoUrl: user.profilePictureURL?.absoluteString
                    )
                    path.append(AppRoute.otherUserProfile(appUser))
                }
            } label: {
                HStack {
                    AvatarView(url: user.profilePictureURL, size: 40)
                    Text(user.username)
                        .foregroundColor(.primary)
                        .font(.body)
                    Spacer()
                }
                .padding(.vertical, 6)
            }
        }
        .listStyle(.plain)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}





// MARK: - Comments sheet

struct CommentsSheet: View {
    let postTitle: String
    let comments: [FeedComment]
    let onSend: (String, String?) -> Void
    let onClose: () -> Void
    @Binding var path: NavigationPath // <-- main navigation path binding

    @Environment(\.dismiss) private var dismiss
    @State private var draft = ""
    @State private var replyDrafts: [String: String] = [:]
    @State private var replyingTo: String? = nil

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if comments.isEmpty {
                    Text("Be the first to comment!")
                        .foregroundStyle(.secondary)
                        .padding()
                } else {
                    List {
                        ForEach(comments) { c in
                            VStack(alignment: .leading, spacing: 8) {
                                commentRow(c)

                                // Replies
                                if !c.replies.isEmpty {
                                    ForEach(c.replies) { reply in
                                        HStack {
                                            Spacer().frame(width: 36)
                                            commentRow(reply)
                                        }
                                    }
                                }

                                // Inline reply field
                                if replyingTo == c.id {
                                    HStack {
                                        TextField("Write a reply…",
                                                  text: Binding(
                                                    get: { replyDrafts[c.id] ?? "" },
                                                    set: { replyDrafts[c.id] = $0 }
                                                  )
                                        )
                                        .textFieldStyle(.roundedBorder)

                                        Button("Send") {
                                            let text = (replyDrafts[c.id] ?? "")
                                                .trimmingCharacters(in: .whitespacesAndNewlines)
                                            guard !text.isEmpty else { return }
                                            onSend(text, c.id)
                                            replyDrafts[c.id] = ""
                                            replyingTo = nil
                                        }
                                    }
                                    .padding(.leading, 36)
                                }

                                // Reply button
                                Button("Reply") {
                                    replyingTo = (replyingTo == c.id ? nil : c.id)
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                                .padding(.leading, 36)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                }

                Divider()

                // Top-level comment field
                HStack {
                    TextField("Add a comment…", text: $draft, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...4)

                    Button("Post") {
                        let t = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }
                        onSend(t, nil)
                        draft = ""
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
            }
            .navigationTitle(postTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { onClose(); dismiss() }
                }
            }
        }
        .onDisappear { onClose() }
    }

    private func commentRow(_ c: FeedComment) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                navigateToProfile(c)
            } label: {
                if let url = c.userPhotoURL {
                    AvatarView(url: url, size: 34)
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .foregroundColor(.secondary)
                        .frame(width: 34, height: 34)
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Button {
                        navigateToProfile(c)
                    } label: {
                        Text(c.userDisplayName ?? c.userId)
                            .font(.subheadline).bold()
                            .foregroundColor(.primary)
                    }
                    .buttonStyle(.plain)

                    Spacer()
                    Text(c.timestamp, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text(c.text)
                    .font(.body)
            }
        }
    }

    private func navigateToProfile(_ comment: FeedComment) {
        dismiss()
        onClose()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            let appUser = AppUser(
                id: comment.userId,
                name: comment.userDisplayName ?? comment.userId,
                username: comment.userDisplayName ?? comment.userId,
                profilePhotoUrl: comment.userPhotoURL?.absoluteString
            )
            path.append(AppRoute.otherUserProfile(appUser))
        }
    }
}




struct AvatarView: View {
    let url: URL?
    var size: CGFloat = 44
    @State private var didLoad = false

    var body: some View {
        ZStack {
            // Placeholder circle (stays visible until the image has loaded)
            Circle()
                .fill(Color.secondary.opacity(0.2))
                .opacity(didLoad ? 0 : 1)

            if let url {
                WebImage(url: url, options: [.retryFailed, .refreshCached])
                    .onSuccess { _, _, _ in
                        // Hide the placeholder once the image has decoded
                        withAnimation(.easeOut(duration: 0.15)) { didLoad = true }
                    }
                    .resizable()
                    .scaledToFill()
            } else {
                // No URL? Show a system avatar (or keep the plain circle)
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFill()
                    .foregroundColor(.secondary.opacity(0.6))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .contentShape(Circle())
    }
}


#Preview {
    FeedView(path: .constant(NavigationPath()))
}
