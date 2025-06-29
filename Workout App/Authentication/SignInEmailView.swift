//
//  AuthenticationView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-05-28.
//

import SwiftUI
import FirebaseAuth

@MainActor
final class SignInEmailViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var password = ""
    
    @Published var fullName = ""
    @Published var username = ""
    
    @Published var errorMessage: String?

    
    

    // TODO MAKE IT SO THAT WHEN SIGNING UP IT ALSO SIGN IN
    func signUp() async throws {
        guard !email.isEmpty, !password.isEmpty, !fullName.isEmpty, !username.isEmpty else {
            errorMessage = "All fields are required."
            return
        }

        let user = try await AuthenticationManager.shared.createUser(
            email: email,
            password: password,
            fullName: fullName,
            username: username
        )

        do {
            // Send verification email
            try await Auth.auth().currentUser?.reload()
            try await Auth.auth().currentUser?.sendEmailVerification()
            
            // Optional: Show a message to the user
            errorMessage = "Verification email sent to \(email.lowercased()). Please check your inbox before logging in."
        } catch {
            print("Verification error: \(error)")
            errorMessage = "Failed to send verification email."
        }
    }


    
    func signIn() async {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter your email and password."
            return
        }

        do {
            try await AuthenticationManager.shared.signInUser(email: email, password: password)
            
            let isVerified = Auth.auth().currentUser?.isEmailVerified ?? false
            if !isVerified {
                errorMessage = "Please verify your email before signing in."
                try await AuthenticationManager.shared.signOut()
                return
            }

            errorMessage = nil  // Success

        } catch {
            if let authError = error as? NSError {
                switch AuthErrorCode(rawValue: authError.code) {
                case .userNotFound:
                    errorMessage = "No account found with this email."
                case .wrongPassword:
                    errorMessage = "Incorrect password."
                default:
                    errorMessage = "The email or password you entered is incorrect. Please try again."
                }
            } else {
                errorMessage = "Unknown error occurred. Please try again."
            }
        }
    }

    
    func resetPassword() async throws {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email to reset password."
            return
        }

        do {
            try await AuthenticationManager.shared.resetPassword(email: email)
            errorMessage = "If an account exists for \(email), a password reset link has been sent."
        } catch {
            await MainActor.run {
                if let authError = error as? NSError {
                    switch AuthErrorCode(rawValue: authError.code) {
                    case .invalidRecipientEmail, .invalidSender, .invalidMessagePayload:
                        errorMessage = "Invalid email address. Please try again."
                    default:
                        errorMessage = authError.localizedDescription
                    }
                } else {
                    errorMessage = "Failed to send reset link. Try again later."
                }
            }
        }
    }


        
}
    


struct SignInEmailView: View {
    
    @StateObject private var viewModel = SignInEmailViewModel()
    @Binding var showSignInView: Bool
    @State private var isSignUpMode = true


    
    var body: some View {
        VStack {
            // Toggle between Sign In and Sign Up
            Picker(selection: $isSignUpMode, label: Text("")) {
                Text("Sign In").tag(false)
                Text("Sign Up").tag(true)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            if isSignUpMode {
                TextField("Full Name...", text: $viewModel.fullName)
                    .padding()
                    .background(Color.gray.opacity(0.4))
                    .cornerRadius(10)

                TextField("Username...", text: $viewModel.username)
                    .padding()
                    .background(Color.gray.opacity(0.4))
                    .cornerRadius(10)
            }

            TextField("Email...", text: $viewModel.email)
                .padding()
                .background(Color.gray.opacity(0.4))
                .cornerRadius(10)

            SecureField("Password...", text: $viewModel.password)
                .padding()
                .background(Color.gray.opacity(0.4))
                .cornerRadius(10)

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 5)
            }

            
            Button {
                Task {
                    do {
                        if isSignUpMode {
                            try await viewModel.signUp()
                        } else {
                            try await viewModel.signIn()
                        }

                        // ✅ Only hide sign-in if there is no error
                        if viewModel.errorMessage == nil {
                            showSignInView = false
                        }
                    } catch {
                        print(error)
                    }
                }
            } label: {
                Text(isSignUpMode ? "Sign Up" : "Sign In")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(height: 55)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            
            if !isSignUpMode {
                Button {
                    Task {
                        do {
                            try await viewModel.resetPassword()
                        } catch {
                            print(error)
                        }
                    }
                } label: {
                    Text("Forgot Password?")
                }
            }

            Spacer()
        }
        .padding()
        .navigationTitle(isSignUpMode ? "Sign Up" : "Sign In")

    }
    
}

struct SignInEmailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SignInEmailView(showSignInView: .constant(false))
        }
    }
}

