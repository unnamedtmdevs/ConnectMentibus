//
//  MessagesView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct MessagesView: View {
    @EnvironmentObject var messagingViewModel: MessagingViewModel
    @State private var searchText = ""
    
    let brandColor = Color(hex: "147B45")
    
    var filteredConversations: [Conversation] {
        if searchText.isEmpty {
            return messagingViewModel.conversations.sorted { $0.lastMessageTime > $1.lastMessageTime }
        } else {
            return messagingViewModel.conversations.filter {
                $0.participantName.localizedCaseInsensitiveContains(searchText)
            }.sorted { $0.lastMessageTime > $1.lastMessageTime }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search messages", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding()
                
                if filteredConversations.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(filteredConversations) { conversation in
                                NavigationLink(destination: MessageDetailView(conversation: conversation)
                                    .environmentObject(messagingViewModel)) {
                                    ConversationRow(conversation: conversation)
                                }
                                .buttonStyle(.plain)
                                
                                Divider()
                                    .padding(.leading, 80)
                            }
                        }
                    }
                }
            }
            .background(Color.white)
            .navigationTitle("Messages")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "message")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
                .padding(.top, 100)
            
            Text("No Messages")
                .font(.title2.weight(.semibold))
                .foregroundColor(.primary)
            
            Text("Start a conversation from community profiles")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct ConversationRow: View {
    let conversation: Conversation
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        HStack(spacing: 15) {
            // Avatar
            Circle()
                .fill(brandColor.opacity(0.2))
                .frame(width: 55, height: 55)
                .overlay(
                    Text(String(conversation.participantName.prefix(1)))
                        .font(.title3)
                        .foregroundColor(brandColor)
                )
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(conversation.participantName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(timeAgo(from: conversation.lastMessageTime))
                        .font(.system(size: 14))
                        .foregroundColor(Color(white: 0.45))
                }
                
                HStack {
                    Text(conversation.lastMessage)
                        .font(.system(size: 15))
                        .foregroundColor(Color(white: 0.35))
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if conversation.unreadCount > 0 {
                        Circle()
                            .fill(brandColor)
                            .frame(width: 20, height: 20)
                            .overlay(
                                Text("\(conversation.unreadCount)")
                                    .font(.caption2.bold())
                                    .foregroundColor(.white)
                            )
                    }
                }
            }
        }
        .padding()
        .background(conversation.unreadCount > 0 ? brandColor.opacity(0.05) : Color.clear)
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
        } else if interval < 604800 {
            let days = Int(interval / 86400)
            return "\(days)d"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
    }
}
