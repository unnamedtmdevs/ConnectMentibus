//
//  CommunityDetailView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct CommunityDetailView: View {
    let community: Community
    @EnvironmentObject var postViewModel: PostViewModel
    @EnvironmentObject var communityViewModel: CommunityViewModel
    @StateObject private var userViewModel = UserViewModel()
    
    @State private var showCreatePost = false
    @State private var newPostContent = ""
    
    let brandColor = Color(hex: "147B45")
    
    var communityPosts: [Post] {
        communityViewModel.getPostsForCommunity(community.id)
    }
    
    var isJoined: Bool {
        guard let user = userViewModel.currentUser else { return false }
        return user.joinedCommunities.contains(community.id)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Community Header
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        RoundedRectangle(cornerRadius: 15)
                            .fill(brandColor.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Image(systemName: categoryIcon(for: community.category))
                                    .font(.largeTitle)
                                    .foregroundColor(brandColor)
                            )
                        
                        Spacer()
                        
                        Button(action: {
                            if isJoined {
                                userViewModel.leaveCommunity(community.id)
                            } else {
                                userViewModel.joinCommunity(community.id)
                            }
                        }) {
                            Text(isJoined ? "Joined" : "Join")
                                .font(.headline)
                                .foregroundColor(isJoined ? brandColor : .white)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 12)
                                .background(isJoined ? Color.clear : brandColor)
                                .cornerRadius(25)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(brandColor, lineWidth: 2)
                                )
                        }
                    }
                    
                    Text(community.name)
                        .font(.title.bold())
                        .foregroundColor(.primary)
                    
                    Text(community.description)
                        .font(.body)
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 20) {
                        Label("\(community.memberCount)", systemImage: "person.2.fill")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Label(community.category, systemImage: "tag.fill")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    // Tags
                    if !community.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(community.tags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption)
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
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15)
                
                // Create Post Button
                if isJoined {
                    Button(action: {
                        showCreatePost = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Create Post")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(brandColor)
                        .cornerRadius(12)
                    }
                    .sheet(isPresented: $showCreatePost) {
                        CreatePostSheet(
                            community: community,
                            isPresented: $showCreatePost,
                            postViewModel: postViewModel
                        )
                    }
                }
                
                // Posts
                Text("Recent Posts")
                    .font(.title2.bold())
                    .padding(.top, 10)
                
                if communityPosts.isEmpty {
                    VStack(spacing: 15) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                            .padding(.top, 30)
                        
                        Text("No posts yet")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Be the first to share something!")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(communityPosts) { post in
                        PostCard(post: post)
                            .environmentObject(postViewModel)
                    }
                }
            }
            .padding()
        }
        .background(Color.white)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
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

struct CreatePostSheet: View {
    let community: Community
    @Binding var isPresented: Bool
    @ObservedObject var postViewModel: PostViewModel
    
    @State private var postContent = ""
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Share with \(community.name)")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                TextEditor(text: $postContent)
                    .frame(minHeight: 200)
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                
                Spacer()
                
                Button(action: {
                    let result = postViewModel.createPost(
                        communityId: community.id,
                        communityName: community.name,
                        content: postContent
                    )
                    if result.isAllowed {
                        isPresented = false
                    }
                }) {
                    Text("Post")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(postContent.isEmpty ? Color.gray : brandColor)
                        .cornerRadius(12)
                }
                .disabled(postContent.isEmpty)
            }
            .padding()
            .navigationTitle("Create Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }
}
