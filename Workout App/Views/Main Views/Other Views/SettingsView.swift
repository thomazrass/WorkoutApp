//
//  AuthenticationView.swift
//  Workout App
//
//  Created by Thomaz Rassier on 2025-05-28.
//

import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
    func signOut() throws {
        try AuthenticationManager.shared.signOut()
    }

    func resetPassword() async throws {
        let authUser = try AuthenticationManager.shared.getAuthenticatedUser()
        guard let email = authUser.email else {
            throw URLError(.fileDoesNotExist)
        }
        try await AuthenticationManager.shared.resetPassword(email: email)
    }

    func updateEmail(to email: String) async throws {
        try await AuthenticationManager.shared.updateEmail(email: email)
    }

    func updatePassword(to password: String) async throws {
        try await AuthenticationManager.shared.updatePassword(password: password)
    }
}


import SwiftUI

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @Binding var showSignInView: Bool
    @Binding var path: NavigationPath
    
    @State private var showEmailField = false
    @State private var showPasswordField = false
    @State private var newEmail: String = ""
    @State private var newPassword: String = ""

    var body: some View {
        ZStack {
            // 🔥 Gradient background (dark theme)
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.3, green: 0.0, blue: 0.05), Color.black]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                
                Text("Settings")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                
                // 🔧 Preferences Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Preferences")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal)

                    NavigationLink(destination: Preferences(path: $path)) {
                        HStack {
                            Image(systemName: "slider.horizontal.3")
                            Text("Exercise Preferences")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }

                Divider().background(Color.white.opacity(0.2))

                // 🔐 Security Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Security")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal)

                    if showEmailField {
                        VStack(spacing: 8) {
                            TextField("New Email", text: $newEmail)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(10)
                                .foregroundColor(.white)

                            Button {
                                Task {
                                    do {
                                        try await viewModel.updateEmail(to: newEmail)
                                        withAnimation { showEmailField = false }
                                    } catch {
                                        print(error)
                                    }
                                }
                            } label: {
                                Text("Confirm Email Update")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        Button {
                            withAnimation { showEmailField = true }
                        } label: {
                            HStack {
                                Image(systemName: "envelope")
                                Text("Update Email")
                            }
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    if showPasswordField {
                        VStack(spacing: 8) {
                            SecureField("New Password", text: $newPassword)
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(10)
                                .foregroundColor(.white)

                            Button {
                                Task {
                                    do {
                                        try await viewModel.updatePassword(to: newPassword)
                                        withAnimation { showPasswordField = false }
                                    } catch {
                                        print(error)
                                    }
                                }
                            } label: {
                                Text("Confirm Password Update")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        Button {
                            withAnimation { showPasswordField = true }
                        } label: {
                            HStack {
                                Image(systemName: "key")
                                Text("Update Password")
                            }
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    Button(role: .destructive) {
                        Task {
                            do {
                                try viewModel.signOut()
                                showSignInView = true
                            } catch {
                                print(error)
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.backward.square")
                            Text("Log Out")
                        }
                        .foregroundColor(.red)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }

                Spacer()
            }
            .padding(.top)
        }

    }
}



struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SettingsView(showSignInView: .constant(false), path: .constant(NavigationPath()))
        }
    }
}

