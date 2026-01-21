//
//  UserModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation

struct User: Identifiable, Codable, Hashable {
    let id: UUID
    var username: String
    var displayName: String
    var bio: String
    var interests: [String]
    var joinedCommunities: [UUID]
    var avatarColor: String
    var createdAt: Date
    
    init(id: UUID = UUID(), username: String, displayName: String, bio: String = "", interests: [String] = [], joinedCommunities: [UUID] = [], avatarColor: String = "#147B45") {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.bio = bio
        self.interests = interests
        self.joinedCommunities = joinedCommunities
        self.avatarColor = avatarColor
        self.createdAt = Date()
    }
}
