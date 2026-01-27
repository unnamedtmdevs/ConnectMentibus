//
//  CommunitiesView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct CommunitiesView: View {
    @EnvironmentObject var communityViewModel: CommunityViewModel
    @EnvironmentObject var postViewModel: PostViewModel
    @StateObject private var userViewModel = UserViewModel()
    
    @State private var showCreateCommunity = false
    @State private var selectedSegment = 0
    
    let brandColor = Color(hex: "147B45")
    
    var myCommunities: [Community] {
        guard let user = userViewModel.currentUser else { return [] }
        return communityViewModel.communities.filter { user.joinedCommunities.contains($0.id) }
    }
    
    var discoverCommunities: [Community] {
        guard let user = userViewModel.currentUser else { return communityViewModel.filteredCommunities }
        return communityViewModel.filteredCommunities.filter { !user.joinedCommunities.contains($0.id) }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search communities", text: $communityViewModel.searchText)
                        .textFieldStyle(.plain)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding()
                
                // Segment control
                Picker("", selection: $selectedSegment) {
                    Text("My Communities").tag(0)
                    Text("Discover").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                // Communities list
                ScrollView {
                    LazyVStack(spacing: 15) {
                        if selectedSegment == 0 {
                            if myCommunities.isEmpty {
                                emptyMyCommunitiesView
                            } else {
                                ForEach(myCommunities) { community in
                                    NavigationLink(destination: CommunityDetailView(community: community)
                                        .environmentObject(postViewModel)
                                        .environmentObject(communityViewModel)) {
                                        CommunityCard(community: community, isJoined: true)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        } else {
                            ForEach(discoverCommunities) { community in
                                CommunityCard(community: community, isJoined: false)
                                    .onTapGesture {
                                        userViewModel.joinCommunity(community.id)
                                    }
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(Color.white)
            .navigationTitle("Communities")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCreateCommunity = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(brandColor)
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showCreateCommunity) {
                CreateCommunityView()
                    .environmentObject(communityViewModel)
            }
        }
    }
    
    var emptyMyCommunitiesView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
                .padding(.top, 100)
            
            Text("No Communities Yet")
                .font(.title2.weight(.semibold))
                .foregroundColor(.primary)
            
            Text("Join communities to connect with others")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct CommunityCard: View {
    let community: Community
    let isJoined: Bool
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        HStack(spacing: 15) {
            // Icon
            RoundedRectangle(cornerRadius: 12)
                .fill(brandColor.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: categoryIcon(for: community.category))
                        .font(.title2)
                        .foregroundColor(brandColor)
                )
            
            VStack(alignment: .leading, spacing: 5) {
                Text(community.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(community.description)
                    .font(.system(size: 14))
                    .foregroundColor(Color(white: 0.35))
                    .lineLimit(2)
                
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 12))
                    Text("\(community.memberCount) members")
                        .font(.system(size: 12))
                }
                .foregroundColor(Color(white: 0.45))
            }
            
            Spacer()
            
            if isJoined {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(brandColor)
                    .font(.title3)
            } else {
                Image(systemName: "plus.circle")
                    .foregroundColor(brandColor)
                    .font(.title3)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
    
    func categoryIcon(for category: String) -> String {
        switch category {
        case "Technology": return "cpu"
        case "Art & Design": return "paintpalette"
        case "Gaming": return "gamecontroller"
        case "Science": return "atom"
        case "Cooking": return "fork.knife"
        case "Books": return "book"
        case "Travel": return "airplane"
        case "Fitness": return "figure.run"
        case "Music": return "music.note"
        case "Sports": return "sportscourt"
        default: return "star"
        }
    }
}
