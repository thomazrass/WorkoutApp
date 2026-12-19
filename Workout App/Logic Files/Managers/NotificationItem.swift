//
//  NotificationManager.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2026-09-25.
//

import Foundation
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

class NotificationItem: Identifiable {
    var id: String?
    var msg: String
    var isRead: Bool
    var fromUserId: String
    var time: String

    init(id: String? = nil, msg: String, isRead: Bool, fromUserId: String, time: String) {
        self.id = id
        self.msg = msg
        self.isRead = isRead
        self.fromUserId = fromUserId
        self.time = time
    }
    
    func saveNotifToFirestore() async {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("No logged in user.")
            return
        }
        let db = Firestore.firestore()
        let coll = db.collection("users").document(uid).collection("notifications")
        
        let docRef: DocumentReference
        if let existingId = self.id, !existingId.isEmpty {
            docRef = coll.document(existingId)
        } else {
            docRef = coll.document() // auto-ID
            self.id = docRef.documentID
        }
        
        let data: [String: Any] = [
            "id": docRef.documentID,
            "desc": self.msg,
            "isRead": self.isRead,
            "fromUserId": self.fromUserId,
            "time": self.time
        ]
        
        do {
            try await docRef.setData(data)
            print("Notification saved with id: \(docRef.documentID)")
        } catch {
            print("Failed to save notification: \(error.localizedDescription)")
        }
    }
}


