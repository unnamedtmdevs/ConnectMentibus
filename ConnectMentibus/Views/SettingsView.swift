//
//  SettingsView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var userViewModel = UserViewModel()
    @AppStorage("hasCompletedOnboarding_8173") private var hasCompletedOnboarding = false
    
    @State private var showDeleteAlert = false
    @State private var bio = ""
    
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        NavigationView {
            Form {
                // Profile Section
                Section(header: Text("Profile")) {
                    if let user = userViewModel.currentUser {
                        HStack {
                            Text("Username")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(user.username)
                                .foregroundColor(.primary)
                        }
                        
                        HStack {
                            Text("Display Name")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(user.displayName)
                                .foregroundColor(.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Bio")
                                .foregroundColor(.gray)
                            
                            TextEditor(text: $bio)
                                .frame(height: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                                .onAppear {
                                    bio = user.bio
                                }
                                .onChange(of: bio) { newValue in
                                    userViewModel.updateUser(bio: newValue)
                                }
                        }
                    }
                }
                
                // Interests Section
                Section(header: Text("Interests")) {
                    if let user = userViewModel.currentUser {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(user.interests, id: \.self) { interest in
                                    Text(interest)
                                        .font(.subheadline)
                                        .foregroundColor(brandColor)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(brandColor.opacity(0.1))
                                        .cornerRadius(15)
                                }
                            }
                        }
                    }
                }
                
                // Communities Section
                Section(header: Text("Communities")) {
                    if let user = userViewModel.currentUser {
                        HStack {
                            Text("Joined Communities")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(user.joinedCommunities.count)")
                                .foregroundColor(.primary)
                                .font(.headline)
                        }
                    }
                }
                
                // App Info Section
                Section(header: Text("App Information")) {
                    HStack {
                        Text("Version")
                            .foregroundColor(.gray)
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.primary)
                    }
                    
                    HStack {
                        Text("Session ID")
                            .foregroundColor(.gray)
                        Spacer()
                        Text("8173")
                            .foregroundColor(.primary)
                            .font(.system(.body, design: .monospaced))
                    }
                }
                
                // About Section
                Section(header: Text("About")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("ConnectMentibus")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("An innovative social networking platform designed to enhance communication and content sharing within interest-based communities.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 5)
                }
                
                // Danger Zone
                Section(header: Text("Account")) {
                    Button(action: {
                        showDeleteAlert = true
                    }) {
                        HStack {
                            Spacer()
                            Text("Delete Account")
                                .font(.headline)
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert(isPresented: $showDeleteAlert) {
                Alert(
                    title: Text("Delete Account"),
                    message: Text("Are you sure you want to delete your account? This will reset all app data and you'll need to complete onboarding again."),
                    primaryButton: .destructive(Text("Delete")) {
                        deleteAccount()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }
    
    func deleteAccount() {
        userViewModel.deleteAccount()
        hasCompletedOnboarding = false
    }
}
