import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import SDWebImageSwiftUI


struct AppUser: Identifiable, Hashable {
    let id: String
    let name: String
    let username: String
    let profilePhotoUrl: String?
}


struct FriendsView: View {
    let viewingUser: AppUser? // nil means current user
    @State private var searchText = ""
    @State private var followers: [AppUser] = []
    @State private var following: [AppUser] = []
    @State private var currentUserId: String? = nil
    @State private var searchResults: [AppUser] = []
    @State private var selectedTab: FollowTab = .following
    @State private var followRequests: [AppUser] = []
    @State private var pendingRequests: [AppUser] = []
    @Binding var path: NavigationPath
    
    var isOwnProfile: Bool {
        return viewingUser == nil
    }


    enum FollowTab: String, CaseIterable {
        case following = "Following"
        case followers = "Followers"
    }
    
    init(startingTab: FollowTab = .following, viewingUser: AppUser? = nil, path: Binding<NavigationPath>) {
        _selectedTab = State(initialValue: startingTab)
        self.viewingUser = viewingUser
        self._path = path
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                Picker("Follow Tab", selection: $selectedTab) {
                    ForEach(FollowTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .padding(.top, 50)


                TextField("", text: $searchText, prompt: Text("Search").foregroundColor(.white.opacity(0.7)))

                    .padding(10)
                    .background(Color.white.opacity(0.2))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .padding(.horizontal)
                    .onChange(of: searchText) { _ in
                        Task { await searchForNewUsers() }
                    }

                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        if selectedTab == .following {
                            
                            if !pendingRequests.isEmpty {
                                SectionHeader(title: "Pending Requests")
                                ForEach(filtered(pendingRequests), id: \.id) { user in
                                    FollowRow(
                                        user: user,
                                        rowType: .pending,
                                        onAccept: nil,
                                        onDeny: {
                                            Task {
                                                guard let currentUserId else { return }
                                                try? await FriendManager.shared.cancelFollowRequest(senderId: currentUserId, receiverId: user.id)
                                                await fetchFriendData()
                                            }
                                        },
                                        path: $path
                                    )
                                }
                            }
                            
                            SectionHeader(title: "Following", count: following.count)
                            ForEach(filtered(following), id: \.id) { user in
                                FollowRow(
                                    user: user,
                                    rowType: .following,
                                    onAccept: {
                                        print("🟩 Accept button tapped for \(user.id)")
                                        Task {
                                            guard let currentUserId else { return }
                                            try? await FriendManager.shared.unfollowUser(currentUserId: currentUserId, targetId: user.id)
                                            await fetchFriendData()
                                        }
                                    },
                                    path: $path
                                )
                            }
                        } else {
                            SectionHeader(title: "Followers", count: followers.count)

                            ForEach(filtered(followers), id: \.id) { user in
                                FollowRow(
                                    user: user,
                                    rowType: .follower,
                                    onAccept: nil,
                                    onDeny: {
                                        Task {
                                            guard let currentUserId else { return }
                                            try? await FriendManager.shared.removeFollower(currentUserId: currentUserId, followerId: user.id)
                                            await fetchFriendData()
                                        }
                                    },
                                    path: $path
                                )

                            }
                        }
                        
                        if !searchResults.isEmpty && !searchText.isEmpty {
                            SectionHeader(title: "Users You Can Follow")

                            ForEach(searchResults, id: \.id) { user in
                                
                                FollowRow(
                                    user: user,
                                    rowType: .searchResult,
                                    onAccept: {
                                        Task {
                                            guard let currentUserId else { return }
                                            try? await FriendManager.shared.sendFollowRequest(from: currentUserId, to: user.id)
                                            print("✅ Request sent from \(currentUserId) to \(user.id)")
                                            await fetchFriendData()
                                            self.searchText = ""
                                        }
                                    },
                                    path: $path

                                )
                            }

                        }
                        
                        if !followRequests.isEmpty {
                            SectionHeader(title: "Follow Requests")
                            ForEach(filtered(followRequests), id: \.id) { user in
                                FollowRow(
                                    user: user,
                                    rowType: .request,
                                    onAccept: {
                                        Task {
                                            guard let currentUserId else { return }
                                            try? await FriendManager.shared.acceptFollowRequest(currentUserId: currentUserId, senderId: user.id)
                                            await fetchFriendData()
                                        }
                                    },
                                    onDeny: {
                                        Task {
                                            guard let currentUserId else { return }
                                            try? await FriendManager.shared.denyFollowRequest(currentUserId: currentUserId, senderId: user.id)
                                            await fetchFriendData()
                                        }
                                    },
                                    path: $path
                                )
                            }
                        }


                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
        }

        .onAppear {
            Task {
                do {
                    let user = try AuthenticationManager.shared.getAuthenticatedUser()
                    self.currentUserId = user.uid
                    await fetchFriendData()
                } catch {
                    print("Failed to get current user: \(error)")
                }
            }
        }
    }

    func fetchFriendData() async {
        let targetUserId = viewingUser?.id ?? currentUserId
        guard let targetUserId else { return }

        let userRef = Firestore.firestore().collection("users").document(targetUserId)

        do {
            let snapshot = try await userRef.getDocument()
            guard let data = snapshot.data() else { return }

            let followingIds = data["following"] as? [String] ?? []
            let followerIds = data["followers"] as? [String] ?? []
            let requestIds = data["receivedRequests"] as? [String] ?? []
            let sentIds = data["sentRequests"] as? [String] ?? []

            let usersRef = Firestore.firestore().collection("users")

            async let followingUsers: [AppUser] = fetchUsers(ids: followingIds, usersRef: usersRef)
            async let followerUsers: [AppUser] = fetchUsers(ids: followerIds, usersRef: usersRef)

            self.following = try await followingUsers
            self.followers = try await followerUsers

            // Only load request-related data if it's *your* profile
            if viewingUser == nil {
                async let requestUsers: [AppUser] = fetchUsers(ids: requestIds, usersRef: usersRef)
                async let sentUsers: [AppUser] = fetchUsers(ids: sentIds, usersRef: usersRef)

                self.followRequests = try await requestUsers
                self.pendingRequests = try await sentUsers
            } else {
                self.followRequests = []
                self.pendingRequests = []
            }

        } catch {
            print("Error fetching friend data: \(error)")
        }
    }


    
    func searchForNewUsers() async {
        guard !searchText.isEmpty, let currentUserId else {
            searchResults = []
            return
        }

        let usersRef = Firestore.firestore().collection("users")

        do {
            let query = usersRef
                .whereField("name", isGreaterThanOrEqualTo: searchText)
                .whereField("name", isLessThanOrEqualTo: searchText + "\u{f8ff}")
                .limit(to: 10)

            let snapshot = try await query.getDocuments()
            let all = snapshot.documents.compactMap { doc -> AppUser? in
                guard let name = doc["name"] as? String,
                      let username = doc["username"] as? String else {
                    return nil
                }
                let profilePhotoUrl = doc["profilePhotoURL"] as? String
                return AppUser(id: doc.documentID, name: name, username: username, profilePhotoUrl: profilePhotoUrl)
            }


            // Remove people you're already connected with
            let currentDoc = try await usersRef.document(currentUserId).getDocument()
            let currentData = currentDoc.data() ?? [:]

            let following = currentData["following"] as? [String] ?? []
            let sent = currentData["sentRequests"] as? [String] ?? []
            let received = currentData["receivedRequests"] as? [String] ?? []

            let excludeIds = following + sent + received + [currentUserId]


            self.searchResults = all.filter { !excludeIds.contains($0.id) }

        } catch {
            print("Error searching users: \(error)")
        }
    }


    func fetchUsers(ids: [String], usersRef: CollectionReference) async throws -> [AppUser] {
        try await withThrowingTaskGroup(of: AppUser?.self) { group in
            for id in ids {
                group.addTask {
                    let doc = try await usersRef.document(id).getDocument()
                    guard doc.exists,
                          let userData = doc.data(),
                          let name = userData["name"] as? String,
                          let username = userData["username"] as? String else {
                        return nil
                    }
                    
                    let profilePhotoUrl = userData["profilePhotoURL"] as? String
                    return AppUser(id: id, name: name, username: username, profilePhotoUrl: profilePhotoUrl)

                }
            }

            return try await group.reduce(into: [AppUser]()) { result, user in
                if let user = user {
                    result.append(user)
                }
            }
        }
    }




    func filtered(_ list: [AppUser]) -> [AppUser] {
        if searchText.isEmpty { return list }
        return list.filter { $0.name.lowercased().contains(searchText.lowercased()) }
    }
}
    

struct SectionHeader: View {
    let title: String
    var count: Int? = nil

    var body: some View {
        Text(count != nil ? "\(title) (\(count!))" : title)
            .font(.title2.bold())
            .foregroundColor(.white)
            .padding(.top, 10)
    }
}


struct FollowRow: View {
    let user: AppUser
    let rowType: FollowRowType
    var onAccept: (() -> Void)?
    var onDeny: (() -> Void)?
    @Binding var path: NavigationPath
    var showButtons: Bool = true
    var isDarkBackground: Bool = true // NEW

    var body: some View {
        NavigationLink(destination: OtherUserProfileView(user: user, path: $path)) {
            HStack {
                // Profile image
                if let urlString = user.profilePhotoUrl, let url = URL(string: urlString) {
                    WebImage(url: url)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(isDarkBackground ? .white.opacity(0.85) : .secondary)
                }

                // Name text
                Text(user.name)
                    .foregroundColor(isDarkBackground ? .white : .primary)
                    .font(.headline)

                Spacer()

                // Buttons
                if showButtons {
                    switch rowType {
                    case .following:
                        Button("Unfollow", action: { onAccept?() })
                            .font(.subheadline)
                            .foregroundColor(isDarkBackground ? .white.opacity(0.8) : .primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(isDarkBackground ? Color.white.opacity(0.3) : Color.primary.opacity(0.3), lineWidth: 1)
                            )

                    case .follower:
                        Button("Remove", action: { onDeny?() })
                            .font(.subheadline)
                            .foregroundColor(isDarkBackground ? .white.opacity(0.8) : .primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(isDarkBackground ? Color.white.opacity(0.2) : Color.primary.opacity(0.3), lineWidth: 1)
                            )

                    case .searchResult:
                        Button("Add", action: { onAccept?() })
                            .font(.subheadline)
                            .foregroundColor(isDarkBackground ? .white.opacity(0.9) : .blue)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(isDarkBackground ? Color.white.opacity(0.25) : Color.blue.opacity(0.5), lineWidth: 1)
                            )

                    case .request:
                        HStack {
                            Button("Accept", action: { onAccept?() })
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.green.opacity(0.25))
                                .cornerRadius(8)

                            Button("Deny", action: { onDeny?() })
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.red.opacity(0.25))
                                .cornerRadius(8)
                        }

                    case .pending:
                        Button("Cancel", action: { onDeny?() })
                            .font(.subheadline)
                            .foregroundColor(isDarkBackground ? .white : .primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(isDarkBackground ? Color.white.opacity(0.15) : Color.primary.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
}



enum FollowRowType {
    case following
    case follower
    case searchResult
    case request
    case pending
}






#Preview {
    FriendsView(path: .constant(NavigationPath()))
}

