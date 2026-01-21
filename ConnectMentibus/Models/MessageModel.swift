//
//  MessageModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation

struct Message: Identifiable, Codable, Hashable {
    let id: UUID
    let senderId: UUID
    let receiverId: UUID
    var content: String
    var timestamp: Date
    var isRead: Bool
    
    init(id: UUID = UUID(), senderId: UUID, receiverId: UUID, content: String, timestamp: Date = Date(), isRead: Bool = false) {
        self.id = id
        self.senderId = senderId
        self.receiverId = receiverId
        self.content = content
        self.timestamp = timestamp
        self.isRead = isRead
    }
}

struct Conversation: Identifiable, Codable, Hashable {
    let id: UUID
    let participantId: UUID
    var participantName: String
    var lastMessage: String
    var lastMessageTime: Date
    var unreadCount: Int
    var messageCount: Int
    var averageResponseTime: TimeInterval
    
    init(id: UUID = UUID(), participantId: UUID, participantName: String, lastMessage: String = "", lastMessageTime: Date = Date(), unreadCount: Int = 0, messageCount: Int = 0, averageResponseTime: TimeInterval = 0) {
        self.id = id
        self.participantId = participantId
        self.participantName = participantName
        self.lastMessage = lastMessage
        self.lastMessageTime = lastMessageTime
        self.unreadCount = unreadCount
        self.messageCount = messageCount
        self.averageResponseTime = averageResponseTime
    }
}
