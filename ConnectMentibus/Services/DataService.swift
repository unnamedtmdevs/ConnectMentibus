//
//  DataService.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation
import Combine

class DataService: ObservableObject {
    static let shared = DataService()
    
    @Published var currentUser: User?
    @Published var communities: [Community] = []
    @Published var posts: [Post] = []
    @Published var messages: [Message] = []
    @Published var comments: [Comment] = []
    @Published var conversations: [Conversation] = []
    @Published var reports: [Report] = []
    @Published var blockedUsers: [BlockedUser] = []
    
    private let userKey = "connectmentibus_user_8173"
    private let communitiesKey = "connectmentibus_communities_8173"
    private let postsKey = "connectmentibus_posts_8173"
    private let messagesKey = "connectmentibus_messages_8173"
    private let commentsKey = "connectmentibus_comments_8173"
    private let conversationsKey = "connectmentibus_conversations_8173"
    private let reportsKey = "connectmentibus_reports_8173"
    private let blockedUsersKey = "connectmentibus_blocked_8173"
    
    private init() {
        loadData()
        setupSampleData()
    }
    
    // MARK: - Data Persistence
    
    func saveData() {
        if let user = currentUser {
            if let encoded = try? JSONEncoder().encode(user) {
                UserDefaults.standard.set(encoded, forKey: userKey)
            }
        }
        
        if let encoded = try? JSONEncoder().encode(communities) {
            UserDefaults.standard.set(encoded, forKey: communitiesKey)
        }
        
        if let encoded = try? JSONEncoder().encode(posts) {
            UserDefaults.standard.set(encoded, forKey: postsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(messages) {
            UserDefaults.standard.set(encoded, forKey: messagesKey)
        }
        
        if let encoded = try? JSONEncoder().encode(comments) {
            UserDefaults.standard.set(encoded, forKey: commentsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(conversations) {
            UserDefaults.standard.set(encoded, forKey: conversationsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(reports) {
            UserDefaults.standard.set(encoded, forKey: reportsKey)
        }
        
        if let encoded = try? JSONEncoder().encode(blockedUsers) {
            UserDefaults.standard.set(encoded, forKey: blockedUsersKey)
        }
    }
    
    func loadData() {
        if let data = UserDefaults.standard.data(forKey: userKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
        }
        
        if let data = UserDefaults.standard.data(forKey: communitiesKey),
           let decoded = try? JSONDecoder().decode([Community].self, from: data) {
            communities = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: postsKey),
           let decoded = try? JSONDecoder().decode([Post].self, from: data) {
            posts = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: messagesKey),
           let decoded = try? JSONDecoder().decode([Message].self, from: data) {
            messages = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: commentsKey),
           let decoded = try? JSONDecoder().decode([Comment].self, from: data) {
            comments = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: conversationsKey),
           let decoded = try? JSONDecoder().decode([Conversation].self, from: data) {
            conversations = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: reportsKey),
           let decoded = try? JSONDecoder().decode([Report].self, from: data) {
            reports = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: blockedUsersKey),
           let decoded = try? JSONDecoder().decode([BlockedUser].self, from: data) {
            blockedUsers = decoded
        }
    }
    
    func resetAllData() {
        UserDefaults.standard.removeObject(forKey: userKey)
        UserDefaults.standard.removeObject(forKey: communitiesKey)
        UserDefaults.standard.removeObject(forKey: postsKey)
        UserDefaults.standard.removeObject(forKey: messagesKey)
        UserDefaults.standard.removeObject(forKey: commentsKey)
        UserDefaults.standard.removeObject(forKey: conversationsKey)
        UserDefaults.standard.removeObject(forKey: reportsKey)
        UserDefaults.standard.removeObject(forKey: blockedUsersKey)
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding_8173")
        UserDefaults.standard.removeObject(forKey: "hasAcceptedTerms_8173")
        
        currentUser = nil
        communities = []
        posts = []
        messages = []
        comments = []
        conversations = []
        reports = []
        blockedUsers = []
    }
    
    // MARK: - Moderation Functions
    
    func reportContent(contentType: ReportContentType, contentId: UUID, reason: ReportReason, description: String) {
        guard let user = currentUser else { return }
        
        let report = Report(
            reporterId: user.id,
            reporterName: user.displayName,
            contentType: contentType,
            contentId: contentId,
            reason: reason,
            description: description
        )
        
        reports.append(report)
        saveData()
        
        // Simulate moderation - auto-remove content with multiple reports
        let contentReports = reports.filter { $0.contentId == contentId && $0.status == .pending }
        if contentReports.count >= 3 {
            autoModerateContent(contentId: contentId, contentType: contentType)
        }
    }
    
    func blockUser(userId: UUID, userName: String, reason: String = "") {
        guard let currentUser = currentUser else { return }
        
        let block = BlockedUser(
            blockerId: currentUser.id,
            blockedUserId: userId,
            blockedUserName: userName,
            reason: reason
        )
        
        blockedUsers.append(block)
        
        // Remove all content from blocked user from feeds
        posts.removeAll { $0.authorId == userId }
        comments.removeAll { $0.authorId == userId }
        messages.removeAll { $0.senderId == userId || $0.receiverId == userId }
        conversations.removeAll { $0.participantId == userId }
        
        saveData()
    }
    
    func isUserBlocked(userId: UUID) -> Bool {
        guard let currentUser = currentUser else { return false }
        return blockedUsers.contains { $0.blockerId == currentUser.id && $0.blockedUserId == userId }
    }
    
    private func autoModerateContent(contentId: UUID, contentType: ReportContentType) {
        switch contentType {
        case .post:
            posts.removeAll { $0.id == contentId }
        case .comment:
            comments.removeAll { $0.id == contentId }
        case .message:
            messages.removeAll { $0.id == contentId }
        case .user:
            // Ban user - remove all their content
            if let userId = reports.first(where: { $0.contentId == contentId })?.contentId {
                posts.removeAll { $0.authorId == userId }
                comments.removeAll { $0.authorId == userId }
            }
        }
        
        // Mark reports as action taken
        for i in reports.indices {
            if reports[i].contentId == contentId {
                reports[i].status = .actionTaken
            }
        }
        
        saveData()
    }
    
    // MARK: - Sample Data
    
    private func setupSampleData() {
        guard communities.isEmpty else { return }
        
        // Create sample communities
        let techCommunity = Community(
            name: "Tech Innovators",
            description: "Discuss the latest in technology, AI, and innovation",
            category: "Technology",
            memberCount: 1247,
            createdBy: UUID(),
            tags: ["AI", "Tech", "Innovation"]
        )
        
        let artCommunity = Community(
            name: "Digital Artists",
            description: "Share and appreciate digital art and design",
            category: "Art & Design",
            memberCount: 856,
            createdBy: UUID(),
            tags: ["Art", "Design", "Creative"]
        )
        
        let gamingCommunity = Community(
            name: "Gaming Hub",
            description: "Connect with gamers and discuss your favorite games",
            category: "Gaming",
            memberCount: 2134,
            createdBy: UUID(),
            tags: ["Gaming", "Esports", "Community"]
        )
        
        let scienceCommunity = Community(
            name: "Science Explorers",
            description: "Explore scientific discoveries and research",
            category: "Science",
            memberCount: 945,
            createdBy: UUID(),
            tags: ["Science", "Research", "Discovery"]
        )
        
        let cookingCommunity = Community(
            name: "Culinary Masters",
            description: "Share recipes and cooking techniques",
            category: "Cooking",
            memberCount: 1523,
            createdBy: UUID(),
            tags: ["Cooking", "Recipes", "Food"]
        )
        
        communities = [techCommunity, artCommunity, gamingCommunity, scienceCommunity, cookingCommunity]
        
        // Create sample posts
        let samplePosts = [
            Post(
                authorId: UUID(),
                authorName: "Alex Chen",
                communityId: techCommunity.id,
                communityName: techCommunity.name,
                content: "Just discovered an amazing new framework for building reactive UIs. The performance improvements are incredible! Has anyone else tried it?",
                timestamp: Date().addingTimeInterval(-3600),
                reactions: [
                    Reaction(userId: UUID(), type: .insightful),
                    Reaction(userId: UUID(), type: .like)
                ],
                commentCount: 12,
                isHighlight: true
            ),
            Post(
                authorId: UUID(),
                authorName: "Sarah Martinez",
                communityId: artCommunity.id,
                communityName: artCommunity.name,
                content: "Completed my first digital portrait using a new technique! The blending tools make such a difference. Would love to hear your feedback!",
                timestamp: Date().addingTimeInterval(-7200),
                reactions: [
                    Reaction(userId: UUID(), type: .love),
                    Reaction(userId: UUID(), type: .celebrate)
                ],
                commentCount: 8,
                isHighlight: true
            ),
            Post(
                authorId: UUID(),
                authorName: "Michael Wong",
                communityId: gamingCommunity.id,
                communityName: gamingCommunity.name,
                content: "Epic gaming session last night! Finally reached level 100. The grind was real but totally worth it. Who else is grinding this weekend?",
                timestamp: Date().addingTimeInterval(-10800),
                reactions: [
                    Reaction(userId: UUID(), type: .celebrate),
                    Reaction(userId: UUID(), type: .like),
                    Reaction(userId: UUID(), type: .like)
                ],
                commentCount: 15
            ),
            Post(
                authorId: UUID(),
                authorName: "Dr. Emily Johnson",
                communityId: scienceCommunity.id,
                communityName: scienceCommunity.name,
                content: "Fascinating new research on quantum computing published today. The implications for cryptography are mind-blowing. Link to paper in comments!",
                timestamp: Date().addingTimeInterval(-14400),
                reactions: [
                    Reaction(userId: UUID(), type: .insightful),
                    Reaction(userId: UUID(), type: .thinking)
                ],
                commentCount: 23,
                isHighlight: true
            ),
            Post(
                authorId: UUID(),
                authorName: "Chef Roberto",
                communityId: cookingCommunity.id,
                communityName: cookingCommunity.name,
                content: "Perfected my grandmother's secret pasta recipe! The key is in the sauce preparation. Sharing the full recipe with the community today!",
                timestamp: Date().addingTimeInterval(-18000),
                reactions: [
                    Reaction(userId: UUID(), type: .love),
                    Reaction(userId: UUID(), type: .celebrate),
                    Reaction(userId: UUID(), type: .like)
                ],
                commentCount: 34
            )
        ]
        
        posts = samplePosts
        
        // Create sample conversations
        let sampleConversations = [
            Conversation(
                participantId: UUID(),
                participantName: "Alex Chen",
                lastMessage: "Thanks for the recommendation!",
                lastMessageTime: Date().addingTimeInterval(-1800),
                unreadCount: 2,
                messageCount: 15,
                averageResponseTime: 180
            ),
            Conversation(
                participantId: UUID(),
                participantName: "Sarah Martinez",
                lastMessage: "I'd love to collaborate on this project",
                lastMessageTime: Date().addingTimeInterval(-5400),
                unreadCount: 0,
                messageCount: 8,
                averageResponseTime: 300
            ),
            Conversation(
                participantId: UUID(),
                participantName: "Michael Wong",
                lastMessage: "See you in the game tonight!",
                lastMessageTime: Date().addingTimeInterval(-9000),
                unreadCount: 1,
                messageCount: 23,
                averageResponseTime: 120
            )
        ]
        
        conversations = sampleConversations
        
        saveData()
    }
}
