//
//  PostModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation

struct Post: Identifiable, Codable, Hashable {
    let id: UUID
    let authorId: UUID
    var authorName: String
    let communityId: UUID
    var communityName: String
    var content: String
    var timestamp: Date
    var reactions: [Reaction]
    var commentCount: Int
    var isHighlight: Bool
    
    init(id: UUID = UUID(), authorId: UUID, authorName: String, communityId: UUID, communityName: String, content: String, timestamp: Date = Date(), reactions: [Reaction] = [], commentCount: Int = 0, isHighlight: Bool = false) {
        self.id = id
        self.authorId = authorId
        self.authorName = authorName
        self.communityId = communityId
        self.communityName = communityName
        self.content = content
        self.timestamp = timestamp
        self.reactions = reactions
        self.commentCount = commentCount
        self.isHighlight = isHighlight
    }
    
    func reactionCount(type: ReactionType) -> Int {
        reactions.filter { $0.type == type }.count
    }
}

struct Reaction: Identifiable, Codable, Hashable {
    let id: UUID
    let userId: UUID
    let type: ReactionType
    let timestamp: Date
    
    init(id: UUID = UUID(), userId: UUID, type: ReactionType, timestamp: Date = Date()) {
        self.id = id
        self.userId = userId
        self.type = type
        self.timestamp = timestamp
    }
}

enum ReactionType: String, Codable, CaseIterable {
    case like = "👍"
    case love = "❤️"
    case insightful = "💡"
    case celebrate = "🎉"
    case thinking = "🤔"
}

struct Comment: Identifiable, Codable, Hashable {
    let id: UUID
    let postId: UUID
    let authorId: UUID
    var authorName: String
    var content: String
    var timestamp: Date
    
    init(id: UUID = UUID(), postId: UUID, authorId: UUID, authorName: String, content: String, timestamp: Date = Date()) {
        self.id = id
        self.postId = postId
        self.authorId = authorId
        self.authorName = authorName
        self.content = content
        self.timestamp = timestamp
    }
}
