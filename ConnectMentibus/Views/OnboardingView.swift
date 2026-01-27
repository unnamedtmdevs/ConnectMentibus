//
//  OnboardingView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding_8173") private var hasCompletedOnboarding = false
    @StateObject private var userViewModel = UserViewModel()
    
    @State private var currentPage = 0
    @State private var username = ""
    @State private var displayName = ""
    @State private var selectedInterests: Set<String> = []
    
    let brandColor = Color(hex: "147B45")
    
    let availableInterests = [
        "Technology", "Art & Design", "Gaming", "Science",
        "Cooking", "Books", "Travel", "Fitness",
        "Music", "Sports", "Photography", "Business"
    ]
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                HStack(spacing: 8) {
                    ForEach(0..<4) { index in
                        Capsule()
                            .fill(index <= currentPage ? brandColor : Color.gray.opacity(0.3))
                            .frame(height: 4)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 50)
                
                TabView(selection: $currentPage) {
                    // Welcome Page
                    ScrollView {
                        welcomePage
                    }
                    .tag(0)
                    
                    // Features Page
                    ScrollView {
                        featuresPage
                    }
                    .tag(1)
                    
                    // Username Page
                    ScrollView {
                        usernamePage
                    }
                    .tag(2)
                    
                    // Interests Page
                    ScrollView {
                        interestsPage
                    }
                    .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
            }
        }
    }
    
    // MARK: - Welcome Page
    
    var welcomePage: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "person.3.fill")
                .font(.system(size: 80))
                .foregroundColor(brandColor)
            
            Text("Welcome to")
                .font(.system(size: 20))
                .foregroundColor(Color(white: 0.4))
            
            Text("ConnectMentibus")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(brandColor)
            
            Text("Join communities that match your interests and connect with like-minded people")
                .font(.system(size: 16))
                .foregroundColor(Color(white: 0.3))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    currentPage = 1
                }
            }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(brandColor)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Features Page
    
    var featuresPage: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("What Makes Us Different")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(brandColor)
                .padding(.bottom, 20)
            
            VStack(alignment: .leading, spacing: 25) {
                FeatureRow(
                    icon: "person.2.circle.fill",
                    title: "Interest-Based Communities",
                    description: "Discover and join communities tailored to your passions"
                )
                
                FeatureRow(
                    icon: "chart.bar.fill",
                    title: "Messaging Insights",
                    description: "Track conversation patterns with built-in analytics"
                )
                
                FeatureRow(
                    icon: "star.fill",
                    title: "Community Highlights",
                    description: "Never miss trending topics in your communities"
                )
                
                FeatureRow(
                    icon: "heart.circle.fill",
                    title: "Rich Interactions",
                    description: "Express yourself with reactions and meaningful comments"
                )
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    currentPage = 2
                }
            }) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(brandColor)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Username Page
    
    var usernamePage: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(brandColor)
            
            Text("Create Your Profile")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(brandColor)
            
            VStack(alignment: .leading, spacing: 15) {
                Text("Username")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(white: 0.4))
                
                TextField("Enter username", text: $username)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                    .autocapitalization(.none)
                
                Text("Display Name")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(white: 0.4))
                    .padding(.top, 10)
                
                TextField("Enter display name", text: $displayName)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Button(action: {
                if !username.isEmpty && !displayName.isEmpty {
                    withAnimation {
                        currentPage = 3
                    }
                }
            }) {
                Text("Next")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(username.isEmpty || displayName.isEmpty ? Color.gray : brandColor)
                    .cornerRadius(12)
            }
            .disabled(username.isEmpty || displayName.isEmpty)
            .padding(.horizontal, 40)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Interests Page
    
    var interestsPage: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "heart.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(brandColor)
            
            Text("Choose Your Interests")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(brandColor)
            
            Text("Select at least 3 topics you're passionate about")
                .font(.system(size: 15))
                .foregroundColor(Color(white: 0.35))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(availableInterests, id: \.self) { interest in
                    InterestTag(
                        title: interest,
                        isSelected: selectedInterests.contains(interest),
                        brandColor: brandColor
                    ) {
                        if selectedInterests.contains(interest) {
                            selectedInterests.remove(interest)
                        } else {
                            selectedInterests.insert(interest)
                        }
                    }
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Button(action: {
                completeOnboarding()
            }) {
                Text("Start Exploring")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedInterests.count >= 3 ? brandColor : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(selectedInterests.count < 3)
            .padding(.horizontal, 40)
            .padding(.bottom, 50)
        }
    }
    
    // MARK: - Helper Methods
    
    func completeOnboarding() {
        userViewModel.createUser(
            username: username,
            displayName: displayName,
            interests: Array(selectedInterests)
        )
        hasCompletedOnboarding = true
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(brandColor)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(Color(white: 0.35))
            }
        }
    }
}

struct InterestTag: View {
    let title: String
    let isSelected: Bool
    let brandColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(isSelected ? .white : brandColor)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(isSelected ? brandColor : Color.gray.opacity(0.1))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(brandColor, lineWidth: isSelected ? 0 : 1)
                )
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
