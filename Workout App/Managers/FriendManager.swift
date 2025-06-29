//
//  FriendManager.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-06-08.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

// SEND AND RECEIVED REQUESTS DOES NTO APPEAR IN FIREBASE

final class FriendManager {
    static let shared = FriendManager()
    private init() {}
    
    private let db = Firestore.firestore()

    func sendFollowRequest(from senderId: String, to receiverId: String) async throws {
        print("Sending follow request from \(senderId) to \(receiverId)...")

        let senderRef = db.collection("users").document(senderId)
        let receiverRef = db.collection("users").document(receiverId)

        try await db.runTransaction { transaction, errorPointer in
            do {
                let senderSnap = try transaction.getDocument(senderRef)
                let receiverSnap = try transaction.getDocument(receiverRef)

                var senderSent = senderSnap["sentRequests"] as? [String] ?? []
                var receiverReceived = receiverSnap["receivedRequests"] as? [String] ?? []

                // Avoid duplicates
                if receiverReceived.contains(senderId) || senderSent.contains(receiverId) {
                    print("❌ Already requested to follow")
                    return nil
                }

                senderSent.append(receiverId)
                receiverReceived.append(senderId)

                transaction.updateData(["sentRequests": senderSent], forDocument: senderRef)
                transaction.updateData(["receivedRequests": receiverReceived], forDocument: receiverRef)

                print("✅ Follow request sent successfully")
                return nil

            } catch {
                print("❌ Transaction failed: \(error)")
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }



    func acceptFollowRequest(currentUserId: String, senderId: String) async throws {
        let currentRef = db.collection("users").document(currentUserId)
        let senderRef = db.collection("users").document(senderId)

        try await db.runTransaction { transaction, errorPointer in
            do {
                let currentSnap = try transaction.getDocument(currentRef)
                let senderSnap = try transaction.getDocument(senderRef)

                var currentFollowers = currentSnap["followers"] as? [String] ?? []
                var currentReceived = currentSnap["receivedRequests"] as? [String] ?? []

                var senderFollowing = senderSnap["following"] as? [String] ?? []
                var senderSent = senderSnap["sentRequests"] as? [String] ?? []

                print("🧾 currentReceived: \(currentReceived)")
                print("📨 senderSent: \(senderSent)")
                print("🔍 checking: does currentReceived contain \(senderId)?")
                print("🔍 checking: does senderSent contain \(currentUserId)?")

                guard currentReceived.contains(senderId), senderSent.contains(currentUserId) else {
                    print("❌ Missing expected values in sent/received — not accepting request")
                    return nil
                }

                currentFollowers.append(senderId)
                senderFollowing.append(currentUserId)

                currentReceived.removeAll { $0 == senderId }
                senderSent.removeAll { $0 == currentUserId }

                transaction.updateData([
                    "followers": currentFollowers,
                    "receivedRequests": currentReceived
                ], forDocument: currentRef)

                transaction.updateData([
                    "following": senderFollowing,
                    "sentRequests": senderSent
                ], forDocument: senderRef)

                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }
    
    func cancelFollowRequest(senderId: String, receiverId: String) async throws {
        let senderRef = db.collection("users").document(senderId)
        let receiverRef = db.collection("users").document(receiverId)

        try await db.runTransaction { transaction, errorPointer in
            do {
                let senderSnap = try transaction.getDocument(senderRef)
                let receiverSnap = try transaction.getDocument(receiverRef)

                var sentRequests = senderSnap["sentRequests"] as? [String] ?? []
                var receivedRequests = receiverSnap["receivedRequests"] as? [String] ?? []

                sentRequests.removeAll { $0 == receiverId }
                receivedRequests.removeAll { $0 == senderId }

                transaction.updateData(["sentRequests": sentRequests], forDocument: senderRef)
                transaction.updateData(["receivedRequests": receivedRequests], forDocument: receiverRef)

                return nil
            } catch {
                print("❌ Cancel transaction failed: \(error)")
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }
    
    func removeFollower(currentUserId: String, followerId: String) async throws {
        let currentRef = db.collection("users").document(currentUserId)
        let followerRef = db.collection("users").document(followerId)

        try await db.runTransaction { transaction, errorPointer in
            do {
                let currentSnap = try transaction.getDocument(currentRef)
                let followerSnap = try transaction.getDocument(followerRef)

                var currentFollowers = currentSnap["followers"] as? [String] ?? []
                var followerFollowing = followerSnap["following"] as? [String] ?? []

                currentFollowers.removeAll { $0 == followerId }
                followerFollowing.removeAll { $0 == currentUserId }

                transaction.updateData(["followers": currentFollowers], forDocument: currentRef)
                transaction.updateData(["following": followerFollowing], forDocument: followerRef)

                return nil
            } catch {
                print("❌ Remove follower failed: \(error)")
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }



    func denyFollowRequest(currentUserId: String, senderId: String) async throws {
        let currentRef = db.collection("users").document(currentUserId)
        let senderRef = db.collection("users").document(senderId)

        try await db.runTransaction { transaction, errorPointer in
            do {
                let currentSnap = try transaction.getDocument(currentRef)
                let senderSnap = try transaction.getDocument(senderRef)

                var currentReceived = currentSnap["receivedRequests"] as? [String] ?? []
                var senderSent = senderSnap["sentRequests"] as? [String] ?? []

                currentReceived.removeAll { $0 == senderId }
                senderSent.removeAll { $0 == currentUserId }

                transaction.updateData(["receivedRequests": currentReceived], forDocument: currentRef)
                transaction.updateData(["sentRequests": senderSent], forDocument: senderRef)

                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }


    
    func createTestUser(id: String, name: String) async {
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(id)

        let userData: [String: Any] = [
            "name": name,
            "friends": [],
            "sentRequests": [],
            "receivedRequests": []
        ]

        do {
            try await userRef.setData(userData)
            print("✅ Test user \(name) created with ID: \(id)")
        } catch {
            print("❌ Failed to create test user: \(error)")
        }
    }
    
    func unfollowUser(currentUserId: String, targetId: String) async throws {
        let currentRef = db.collection("users").document(currentUserId)  // The person doing the unfollowing
        let targetRef = db.collection("users").document(targetId)        // The person being unfollowed

        try await db.runTransaction { transaction, errorPointer in
            do {
                let currentSnap = try transaction.getDocument(currentRef)
                let targetSnap = try transaction.getDocument(targetRef)

                let currentData = currentSnap.data() ?? [:]
                let targetData = targetSnap.data() ?? [:]

                var currentFollowing = currentData["following"] as? [String] ?? []
                var targetFollowers = targetData["followers"] as? [String] ?? []

                currentFollowing.removeAll { $0 == targetId }
                targetFollowers.removeAll { $0 == currentUserId }

                transaction.updateData(["following": currentFollowing], forDocument: currentRef)
                transaction.updateData(["followers": targetFollowers], forDocument: targetRef)

                print("✅ Unfollowed user")
                return nil

            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }


}
