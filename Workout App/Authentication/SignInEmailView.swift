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

        do {
            let user = try await AuthenticationManager.shared.createUser(
                email: email,
                password: password,
                fullName: fullName,
                username: username
            )

            do {
                try await Auth.auth().currentUser?.reload()
                try await Auth.auth().currentUser?.sendEmailVerification()
                errorMessage = "Verification email sent to \(email.lowercased()). Please check your inbox before logging in."
            } catch {
                print("Verification error: \(error)")
                errorMessage = "Failed to send verification email."
            }
            
        } catch {
            if let authError = error as? NSError {
                if let code = AuthErrorCode(rawValue: authError.code) {
                    switch code {
                    case .emailAlreadyInUse:
                        errorMessage = "This email is already in use."
                    case .weakPassword:
                        errorMessage = "Password must be at least 6 characters."
                    default:
                        errorMessage = authError.localizedDescription
                    }
                } else {
                    errorMessage = "An unknown error occurred."
                }
            }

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
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0, blue: 0), .black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // Sign In / Sign Up Toggle
                Picker(selection: $isSignUpMode, label: Text("")) {
                    Text("Sign In").tag(false)
                    Text("Sign Up").tag(true)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)

                if isSignUpMode {
                    styledTextField("Full Name...", text: $viewModel.fullName)
                    styledTextField("Username...", text: $viewModel.username)
                }

                styledTextField("Email...", text: $viewModel.email)
                styledSecureField("Password...", text: $viewModel.password)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button {
                    Task {
                        do {
                            if isSignUpMode {
                                try await viewModel.signUp()
                            } else {
                                try await viewModel.signIn()
                            }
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
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        )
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
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.7))
                            .underline()
                    }
                    .padding(.top, -10)
                }

                Spacer()
            }
            .padding()
            .navigationTitle(isSignUpMode ? "Sign Up" : "Sign In")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func styledTextField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField("", text: text, prompt: Text(placeholder).foregroundColor(.white.opacity(0.8)))
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .autocapitalization(.none)

    }

    private func styledSecureField(_ placeholder: String, text: Binding<String>) -> some View {
        SecureField("", text: text, prompt: Text(placeholder).foregroundColor(.white.opacity(0.8)))
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .autocapitalization(.none)
    }
}


struct SignInEmailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SignInEmailView(showSignInView: .constant(false))
        }
    }
}

