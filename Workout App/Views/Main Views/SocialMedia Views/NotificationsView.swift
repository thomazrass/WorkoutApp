import SwiftUI

struct NotificationView: View {
    @State private var notifications: [NotificationItem] = [
        NotificationItem(message: "John followed you", isRead: false, time: "2h ago"),
        NotificationItem(message: "You hit a new PR!", isRead: false, time: "4h ago"),
        NotificationItem(message: "Alex liked your workout", isRead: true, time: "Yesterday"),
        NotificationItem(message: "Coach commented on your log", isRead: true, time: "2d ago")
    ]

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
                        ForEach($notifications) { $notification in
                            NotificationCard(notification: $notification)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
    }

    private func markAllAsRead() {
        for index in notifications.indices {
            notifications[index].isRead = true
        }
    }
}

// MARK: - Notification Model
struct NotificationItem: Identifiable {
    let id = UUID()
    var message: String
    var isRead: Bool
    var time: String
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
                Text(notification.message)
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
    NotificationView()
}
