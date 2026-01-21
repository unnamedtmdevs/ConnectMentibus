//
//  CommunityModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation

struct Community: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var description: String
    var category: String
    var memberCount: Int
    var createdBy: UUID
    var createdAt: Date
    var tags: [String]
    var isPrivate: Bool
    
    init(id: UUID = UUID(), name: String, description: String, category: String, memberCount: Int = 1, createdBy: UUID, tags: [String] = [], isPrivate: Bool = false) {
        self.id = id
        self.name = name
        self.description = description
        self.category = category
        self.memberCount = memberCount
        self.createdBy = createdBy
        self.createdAt = Date()
        self.tags = tags
        self.isPrivate = isPrivate
    }
}

enum CommunityCategory: String, CaseIterable, Codable {
    case technology = "Technology"
    case art = "Art & Design"
    case music = "Music"
    case sports = "Sports"
    case gaming = "Gaming"
    case cooking = "Cooking"
    case books = "Books"
    case travel = "Travel"
    case fitness = "Fitness"
    case science = "Science"
}
