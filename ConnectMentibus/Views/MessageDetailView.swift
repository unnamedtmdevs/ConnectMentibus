//
//  MessageDetailView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct MessageDetailView: View {
    let conversation: Conversation
    @EnvironmentObject var messagingViewModel: MessagingViewModel
    
    @State private var messageText = ""
    @State private var showInsights = false
    @State private var showBlockAlert = false
    @State private var showReportSheet = false
    @Environment(\.presentationMode) var presentationMode
    
    let brandColor = Color(hex: "147B45")
    let dataService = DataService.shared
    
    var messages: [Message] {
        messagingViewModel.getMessagesForConversation(conversation.participantId)
    }
    
    var insights: ConversationInsights {
        messagingViewModel.getConversationInsights(conversation)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Messages list
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { message in
                        MessageBubble(message: message, isCurrentUser: isCurrentUserMessage(message))
                    }
                }
                .padding()
            }
            
            Divider()
            
            // Input area
            VStack(spacing: 0) {
                // Insights banner
                if showInsights {
                    InsightsBanner(insights: insights)
                        .transition(.move(edge: .bottom))
                }
                
                HStack(spacing: 12) {
                    // Insights button
                    Button(action: {
                        withAnimation {
                            showInsights.toggle()
                        }
                    }) {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(showInsights ? brandColor : .gray)
                            .font(.title3)
                    }
                    
                    // Message input
                    TextField("Message", text: $messageText)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                    
                    // Send button
                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(messageText.isEmpty ? .gray : brandColor)
                            .font(.title3)
                    }
                    .disabled(messageText.isEmpty)
                }
                .padding()
            }
            .background(Color.white)
        }
        .background(Color(hex: "F5F5F5"))
        .navigationTitle(conversation.participantName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        showReportSheet = true
                    }) {
                        Label("Report User", systemImage: "flag")
                    }
                    
                    Button(role: .destructive, action: {
                        showBlockAlert = true
                    }) {
                        Label("Block User", systemImage: "hand.raised.fill")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(brandColor)
                }
            }
        }
        .onAppear {
            messagingViewModel.markAsRead(conversationId: conversation.id)
        }
        .alert(isPresented: $showBlockAlert) {
            Alert(
                title: Text("Block \(conversation.participantName)?"),
                message: Text("You won't receive messages from this user and their content will be removed from your feed. This action will notify the developer."),
                primaryButton: .destructive(Text("Block")) {
                    blockUser()
                },
                secondaryButton: .cancel()
            )
        }
        .sheet(isPresented: $showReportSheet) {
            ReportView(contentType: .user, contentId: conversation.participantId)
        }
    }
    
    func blockUser() {
        dataService.blockUser(
            userId: conversation.participantId,
            userName: conversation.participantName,
            reason: "Blocked from messages"
        )
        presentationMode.wrappedValue.dismiss()
    }
    
    func isCurrentUserMessage(_ message: Message) -> Bool {
        // In a real app, compare with current user ID
        // For now, we'll use a simple heuristic
        return message.receiverId == conversation.participantId
    }
    
    func sendMessage() {
        messagingViewModel.sendMessage(to: conversation.participantId, content: messageText)
        messageText = ""
    }
}

struct MessageBubble: View {
    let message: Message
    let isCurrentUser: Bool
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        HStack {
            if isCurrentUser {
                Spacer()
            }
            
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.system(size: 16))
                    .foregroundColor(isCurrentUser ? .white : Color(white: 0.1))
                    .padding(.horizontal, 15)
                    .padding(.vertical, 10)
                    .background(isCurrentUser ? brandColor : Color.white)
                    .cornerRadius(18)
                
                Text(formatTime(message.timestamp))
                    .font(.system(size: 12))
                    .foregroundColor(Color(white: 0.45))
                    .padding(.horizontal, 5)
            }
            .frame(maxWidth: 260, alignment: isCurrentUser ? .trailing : .leading)
            
            if !isCurrentUser {
                Spacer()
            }
        }
    }
    
    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct InsightsBanner: View {
    let insights: ConversationInsights
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        VStack(spacing: 15) {
            Text("Conversation Insights")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack(spacing: 20) {
                InsightItem(
                    icon: "clock.fill",
                    title: "Avg Response",
                    value: "\(insights.averageResponseTime)min"
                )
                
                InsightItem(
                    icon: "message.fill",
                    title: "Total Messages",
                    value: "\(insights.totalMessages)"
                )
                
                InsightItem(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Per Day",
                    value: String(format: "%.1f", insights.messagesPerDay)
                )
            }
        }
        .padding()
        .background(brandColor.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.bottom, 10)
    }
}

struct InsightItem: View {
    let icon: String
    let title: String
    let value: String
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundColor(brandColor)
                .font(.title3)
            
            Text(value)
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}
