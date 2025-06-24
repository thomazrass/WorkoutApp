import SwiftUI

struct FriendsView: View {
    @State private var searchText = ""
    @State private var followers = ["Alice", "Bob", "Charlie"]
    @State private var following = ["David", "Ella"]
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0, blue: 0), .black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                Text("Friends")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .padding(.top, 50)
                    .padding(.leading)

                // Search
                TextField("Search", text: $searchText)
                    .padding(10)
                    .background(Color.white.opacity(0.2))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .padding(.horizontal)

                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        // Following section
                        if !filtered(following).isEmpty {
                            SectionHeader(title: "Following")

                            ForEach(filtered(following), id: \.self) { name in
                                FriendRow(name: name, isFollowing: true)
                            }
                        }

                        // Followers section
                        if !filtered(followers).isEmpty {
                            SectionHeader(title: "Followers")

                            ForEach(filtered(followers), id: \.self) { name in
                                FriendRow(name: name, isFollowing: false)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
        }
    }

    // Filter function based on search
    func filtered(_ list: [String]) -> [String] {
        if searchText.isEmpty {
            return list
        }
        return list.filter { $0.lowercased().contains(searchText.lowercased()) }
    }
}

// MARK: - Components

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title2.bold())
            .foregroundColor(.white)
            .padding(.top, 10)
    }
}

struct FriendRow: View {
    let name: String
    var isFollowing: Bool

    var body: some View {
        HStack {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .frame(width: 40, height: 40)
                .foregroundColor(.white)

            Text(name)
                .foregroundColor(.white)
                .font(.headline)

            Spacer()

            Button(action: {
                // Follow/unfollow action
            }) {
                Text(isFollowing ? "Unfollow" : "Follow")
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    FriendsView()
}

