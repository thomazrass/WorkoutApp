//
//  AuthenticationManager.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-05-28.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore


struct AuthDataResultModel {
    let uid: String
    let email: String?
    let profilePhotoUrl: String?
    
    init(user: User) {
        self.uid = user.uid
        self.email = user.email
        self.profilePhotoUrl = user.photoURL?.absoluteString
    }
}

final class AuthenticationManager {
    
    static let shared = AuthenticationManager()
    private init() { }
    
    func getAuthenticatedUser() throws -> AuthDataResultModel{
        guard let user = Auth.auth().currentUser else {
            throw URLError(.badServerResponse)
        }
        
        return AuthDataResultModel(user: user)
    }
    
    @discardableResult
    func createUser(email: String, password: String, fullName: String, username: String) async throws -> AuthDataResultModel {
        let authDataResult = try await Auth.auth().createUser(withEmail: email, password: password)
        let user = authDataResult.user

        let userData: [String: Any] = [
            "uid": user.uid,
            "email": user.email ?? "",
            "name": fullName,
            "username": username,
            "createdAt": Timestamp(),
            "followers": [],
            "following": [],
            "followRequests": [],
            "receivedRequests": [],
            "numberOfWorkouts": 0,
            "totalWeightLifted": 0.0,
            "profilePhotoURL": ""
        ]

        try await Firestore.firestore()
            .collection("users")
            .document(user.uid)
            .setData(userData)

        return AuthDataResultModel(user: user)
    }


    
    @discardableResult
    func signInUser(email: String, password: String) async throws -> AuthDataResultModel {
        let authDataResult = try await Auth.auth().signIn(withEmail: email, password: password)
        return AuthDataResultModel(user: authDataResult.user)

    }
    
    func resetPassword(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }
    
    func updatePassword(password: String) async throws{
        guard let user = Auth.auth().currentUser else {
            throw URLError(.badServerResponse)
        }
        try await user.updatePassword(to: password)
    }
    
    func updateEmail(email: String) async throws{
        guard let user = Auth.auth().currentUser else {
            throw URLError(.badServerResponse)
        }
        try await user.updateEmail(to: email)
    }
    
    func signOut() throws {
        try Auth.auth().signOut()
    }
    
}
