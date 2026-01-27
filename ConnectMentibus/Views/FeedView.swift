//
//  FeedView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct FeedView: View {
    @EnvironmentObject var communityViewModel: CommunityViewModel
    @EnvironmentObject var postViewModel: PostViewModel
    @StateObject private var userViewModel = UserViewModel()
    
    let brandColor = Color(hex: "147B45")
    
    var userPosts: [Post] {
        guard let user = userViewModel.currentUser else { return [] }
        return postViewModel.posts.filter { post in
            user.joinedCommunities.contains(post.communityId)
        }
        .sorted { $0.timestamp > $1.timestamp }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 15) {
                    if userPosts.isEmpty {
                        emptyStateView
                    } else {
                        ForEach(userPosts) { post in
                            PostCard(post: post)
                                .environmentObject(postViewModel)
                        }
                    }
                }
                .padding()
            }
            .background(Color.white)
            .navigationTitle("Home Feed")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
                .padding(.top, 100)
            
            Text("No Posts Yet")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)
            
            Text("Join communities to see posts in your feed")
                .font(.system(size: 16))
                .foregroundColor(Color(white: 0.4))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct PostCard: View {
    let post: Post
    @EnvironmentObject var postViewModel: PostViewModel
    @State private var showComments = false
    @State private var selectedReaction: ReactionType?
    @State private var showReportSheet = false
    
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(spacing: 12) {
                Circle()
                    .fill(brandColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(String(post.authorName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(brandColor)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.authorName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 5) {
                        Text(post.communityName)
                            .font(.system(size: 14))
                            .foregroundColor(brandColor)
                        
                        Text("•")
                            .foregroundColor(Color(white: 0.5))
                        
                        Text(timeAgo(from: post.timestamp))
                            .font(.system(size: 14))
                            .foregroundColor(Color(white: 0.45))
                    }
                }
                
                Spacer()
                
                if post.isHighlight {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
                
                Button(action: {
                    showReportSheet = true
                }) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.gray)
                        .font(.title3)
                }
            }
            
            // Content
            Text(post.content)
                .font(.system(size: 16))
                .foregroundColor(Color(white: 0.1))
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
            
            // Reactions
            HStack(spacing: 15) {
                ForEach(ReactionType.allCases, id: \.self) { reactionType in
                    Button(action: {
                        postViewModel.addReaction(to: post.id, type: reactionType)
                        selectedReaction = reactionType
                    }) {
                        HStack(spacing: 4) {
                            Text(reactionType.rawValue)
                                .font(.title3)
                            
                            let count = post.reactionCount(type: reactionType)
                            if count > 0 {
                                Text("\(count)")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(white: 0.4))
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            selectedReaction == reactionType ?
                            brandColor.opacity(0.1) : Color.clear
                        )
                        .cornerRadius(8)
                    }
                }
            }
            
            // Comments button
            Button(action: {
                showComments = true
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "bubble.left")
                        .font(.system(size: 15))
                    Text("\(post.commentCount) Comments")
                        .font(.system(size: 15))
                }
                .foregroundColor(Color(white: 0.4))
            }
            .sheet(isPresented: $showComments) {
                CommentsView(post: post)
                    .environmentObject(postViewModel)
            }
            .sheet(isPresented: $showReportSheet) {
                ReportView(contentType: .post, contentId: post.id)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
    
    func timeAgo(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)m ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)h ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days)d ago"
        }
    }
}
