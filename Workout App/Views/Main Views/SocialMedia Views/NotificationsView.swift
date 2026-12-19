import SwiftUI
import FirebaseFirestore
import FirebaseAuth

protocol NotificationsRepository {
    func fetchNotifications(for userId: String) async throws -> [NotificationItem]
}

struct DefaultNotificationsRepository: NotificationsRepository {
    func fetchNotifications(for userId: String) async throws -> [NotificationItem] {
        // Mirror the saved workouts fetch: users/{uid}/notifications ordered by date desc
        let uid = userId
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("notifications")
            .order(by: "date", descending: true)
            .getDocuments()

        // Map Firestore documents to NotificationItem. Adjust keys to your schema.
        let items: [NotificationItem] = snapshot.documents.compactMap { doc in
            // If you have a factory like Workout.fromFirestore, consider adding NotificationItem.fromFirestore
            let data = doc.data()
            let msg = data["msg"] as? String ?? data["message"] as? String ?? ""
            let isRead = data["isRead"] as? Bool ?? false
            let fromUserId = data["fromUserId"] as? String ?? ""

            // Derive a display time string; if you store a Timestamp, convert it.
            var timeString = ""
            if let ts = data["date"] as? Timestamp {
                let date = ts.dateValue()
                timeString = Self.relativeTimeString(since: date)
            } else if let createdAt = data["createdAt"] as? Timestamp {
                let date = createdAt.dateValue()
                timeString = Self.relativeTimeString(since: date)
            }

            return NotificationItem(msg: msg, isRead: isRead, fromUserId: fromUserId, time: timeString)
        }

        return items
    }

    private static func relativeTimeString(since date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

@MainActor
final class NotificationsViewModel: ObservableObject {
    private let repository: NotificationsRepository

    init(repository: NotificationsRepository = DefaultNotificationsRepository()) {
        self.repository = repository
    }

    @Published var notifications: [NotificationItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load(for userId: String) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            let fetched = try await repository.fetchNotifications(for: userId)
            self.notifications = fetched
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

struct NotificationView: View {
    @StateObject private var viewModel = NotificationsViewModel()
    let userId: String

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // Top Title
                Text("Notifications")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .padding(.top, 60)

                // Mark All as Read Button
                Button(action: markAllAsRead) {
                    Text("Mark All as Read")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.25))
                        .cornerRadius(10)
                }

                ScrollView {
                    VStack(spacing: 15) {
                        ForEach($viewModel.notifications) { $notification in
                            NotificationCard(notification: $notification)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
        .task {
            await viewModel.load(for: userId)
        }
    }

    private func markAllAsRead() {
        for index in viewModel.notifications.indices {
            viewModel.notifications[index].isRead = true
        }
    }
}

// MARK: - Notification Card
struct NotificationCard: View {
    @Binding var notification: NotificationItem

    var body: some View {
        HStack(alignment: .center, spacing: 15) {
            Circle()
                .fill(notification.isRead ? Color.gray.opacity(0.4) : Color.red)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(notification.msg)
                    .foregroundColor(.white)
                    .font(.body.weight(notification.isRead ? .regular : .bold))

                Text(notification.time)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            if !notification.isRead {
                Image(systemName: "bell.badge.fill")
                    .foregroundColor(.yellow)
            } else {
                Image(systemName: "bell.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.05))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
    }
}

#Preview {
    NotificationView(userId: "preview_user")
}
