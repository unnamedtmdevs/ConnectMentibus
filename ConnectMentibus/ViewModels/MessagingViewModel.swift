//
//  MessagingViewModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation
import Combine

class MessagingViewModel: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var messages: [Message] = []
    @Published var currentConversation: Conversation?
    
    private var dataService = DataService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        dataService.$conversations
            .assign(to: &$conversations)
        
        dataService.$messages
            .assign(to: &$messages)
    }
    
    func getMessagesForConversation(_ participantId: UUID) -> [Message] {
        guard let currentUserId = dataService.currentUser?.id else { return [] }
        
        return messages.filter {
            ($0.senderId == currentUserId && $0.receiverId == participantId) ||
            ($0.senderId == participantId && $0.receiverId == currentUserId)
        }.sorted { $0.timestamp < $1.timestamp }
    }
    
    func sendMessage(to receiverId: UUID, content: String) {
        guard let currentUserId = dataService.currentUser?.id else { return }
        
        let message = Message(
            senderId: currentUserId,
            receiverId: receiverId,
            content: content
        )
        
        dataService.messages.append(message)
        
        // Update or create conversation
        if let index = dataService.conversations.firstIndex(where: { $0.participantId == receiverId }) {
            var conversation = dataService.conversations[index]
            conversation.lastMessage = content
            conversation.lastMessageTime = Date()
            conversation.messageCount += 1
            dataService.conversations[index] = conversation
        }
        
        dataService.saveData()
    }
    
    func markAsRead(conversationId: UUID) {
        if let index = dataService.conversations.firstIndex(where: { $0.id == conversationId }) {
            dataService.conversations[index].unreadCount = 0
            dataService.saveData()
        }
    }
    
    func getConversationInsights(_ conversation: Conversation) -> ConversationInsights {
        let avgResponseMinutes = Int(conversation.averageResponseTime / 60)
        let messagesPerDay = Double(conversation.messageCount) / max(1, Date().timeIntervalSince(Date().addingTimeInterval(-7 * 24 * 3600)) / (24 * 3600))
        
        return ConversationInsights(
            averageResponseTime: avgResponseMinutes,
            totalMessages: conversation.messageCount,
            messagesPerDay: messagesPerDay,
            lastActiveDate: conversation.lastMessageTime
        )
    }
}

struct ConversationInsights {
    let averageResponseTime: Int // in minutes
    let totalMessages: Int
    let messagesPerDay: Double
    let lastActiveDate: Date
}
