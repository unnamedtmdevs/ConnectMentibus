//
//  CommentsView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct CommentsView: View {
    let post: Post
    @EnvironmentObject var postViewModel: PostViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var newComment = ""
    
    let brandColor = Color(hex: "147B45")
    
    var comments: [Comment] {
        postViewModel.getCommentsForPost(post.id)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Post preview
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(brandColor.opacity(0.2))
                            .frame(width: 35, height: 35)
                            .overlay(
                                Text(String(post.authorName.prefix(1)))
                                    .font(.subheadline)
                                    .foregroundColor(brandColor)
                            )
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(post.authorName)
                                .font(.subheadline.weight(.semibold))
                            Text(post.communityName)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Text(post.content)
                        .font(.body)
                        .foregroundColor(.primary)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                
                Divider()
                
                // Comments list
                ScrollView {
                    if comments.isEmpty {
                        VStack(spacing: 15) {
                            Image(systemName: "bubble.left")
                                .font(.system(size: 50))
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(.top, 50)
                            
                            Text("No comments yet")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            Text("Be the first to comment!")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVStack(alignment: .leading, spacing: 15) {
                            ForEach(comments) { comment in
                                CommentRow(comment: comment)
                            }
                        }
                        .padding()
                    }
                }
                
                Divider()
                
                // Comment input
                HStack(spacing: 12) {
                    TextField("Write a comment...", text: $newComment)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                    
                    Button(action: addComment) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(newComment.isEmpty ? .gray : brandColor)
                            .font(.title3)
                    }
                    .disabled(newComment.isEmpty)
                }
                .padding()
                .background(Color.white)
            }
            .navigationTitle("Comments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    func addComment() {
        let result = postViewModel.addComment(to: post.id, content: newComment)
        if result.isAllowed {
            newComment = ""
        }
    }
}

struct CommentRow: View {
    let comment: Comment
    @State private var showReportSheet = false
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(brandColor.opacity(0.2))
                .frame(width: 35, height: 35)
                .overlay(
                    Text(String(comment.authorName.prefix(1)))
                        .font(.subheadline)
                        .foregroundColor(brandColor)
                )
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(comment.authorName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(timeAgo(from: comment.timestamp))
                        .font(.system(size: 13))
                        .foregroundColor(Color(white: 0.45))
                    
                    Button(action: {
                        showReportSheet = true
                    }) {
                        Image(systemName: "ellipsis")
                            .foregroundColor(Color(white: 0.5))
                            .font(.system(size: 13))
                    }
                }
                
                Text(comment.content)
                    .font(.system(size: 15))
                    .foregroundColor(Color(white: 0.1))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }
        }
        .sheet(isPresented: $showReportSheet) {
            ReportView(contentType: .comment, contentId: comment.id)
        }
    }
    
    func timeAgo(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)m"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)h"
        } else {
            let days = Int(interval / 86400)
            return "\(days)d"
        }
    }
}
