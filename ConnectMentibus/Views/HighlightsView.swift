//
//  HighlightsView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct HighlightsView: View {
    @EnvironmentObject var communityViewModel: CommunityViewModel
    @EnvironmentObject var postViewModel: PostViewModel
    
    let brandColor = Color(hex: "147B45")
    
    var highlightPosts: [Post] {
        communityViewModel.getHighlightPosts()
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "star.fill")
                                .font(.largeTitle)
                                .foregroundColor(.yellow)
                            
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Community Highlights")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(.primary)
                                
                                Text("Trending posts from your communities")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(white: 0.4))
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [brandColor.opacity(0.1), Color.clear]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    
                    // Highlights
                    if highlightPosts.isEmpty {
                        emptyStateView
                    } else {
                        VStack(spacing: 15) {
                            ForEach(highlightPosts) { post in
                                HighlightPostCard(post: post)
                                    .environmentObject(postViewModel)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Color.white)
            .navigationTitle("Highlights")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "star.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
                .padding(.top, 50)
            
            Text("No Highlights Yet")
                .font(.title2.weight(.semibold))
                .foregroundColor(.primary)
            
            Text("Trending posts from your communities will appear here")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct HighlightPostCard: View {
    let post: Post
    @EnvironmentObject var postViewModel: PostViewModel
    @State private var showComments = false
    @State private var showReportSheet = false
    
    let brandColor = Color(hex: "147B45")
    
    var totalReactions: Int {
        post.reactions.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Highlight badge
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.caption)
                
                Text("TRENDING")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.yellow)
                
                Spacer()
                
                Text(timeAgo(from: post.timestamp))
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Button(action: {
                    showReportSheet = true
                }) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.gray)
                        .font(.caption)
                }
            }
            
            // Author info
            HStack(spacing: 12) {
                Circle()
                    .fill(brandColor.opacity(0.2))
                    .frame(width: 45, height: 45)
                    .overlay(
                        Text(String(post.authorName.prefix(1)))
                            .font(.headline)
                            .foregroundColor(brandColor)
                    )
                
            VStack(alignment: .leading, spacing: 3) {
                Text(post.authorName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(post.communityName)
                    .font(.system(size: 14))
                    .foregroundColor(brandColor)
            }
                
                Spacer()
            }
            
            // Content
            Text(post.content)
                .font(.system(size: 16))
                .foregroundColor(Color(white: 0.1))
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
            
            // Stats
            HStack(spacing: 25) {
                HStack(spacing: 5) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .font(.system(size: 14))
                    Text("\(totalReactions)")
                        .font(.system(size: 14))
                        .foregroundColor(Color(white: 0.4))
                }
                
                HStack(spacing: 5) {
                    Image(systemName: "bubble.left.fill")
                        .foregroundColor(brandColor)
                        .font(.system(size: 14))
                    Text("\(post.commentCount)")
                        .font(.system(size: 14))
                        .foregroundColor(Color(white: 0.4))
                }
            }
            
            Divider()
            
            // Action buttons
            HStack(spacing: 0) {
                ForEach(Array(ReactionType.allCases.prefix(3)), id: \.self) { reactionType in
                    Button(action: {
                        postViewModel.addReaction(to: post.id, type: reactionType)
                    }) {
                        Text(reactionType.rawValue)
                            .font(.title2)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                }
                
                Button(action: {
                    showComments = true
                }) {
                    Image(systemName: "bubble.left")
                        .font(.title3)
                        .foregroundColor(brandColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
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
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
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
