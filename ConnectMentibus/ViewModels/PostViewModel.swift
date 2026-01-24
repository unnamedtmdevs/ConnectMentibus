//
//  PostViewModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation
import Combine

class PostViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var comments: [Comment] = []
    
    private var dataService = DataService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        dataService.$posts
            .assign(to: &$posts)
        
        dataService.$comments
            .assign(to: &$comments)
    }
    
    func createPost(communityId: UUID, communityName: String, content: String) -> ContentValidationResult {
        guard let user = dataService.currentUser else {
            return .invalid("User not found")
        }
        
        // Validate content
        let validation = ProfanityFilter.shared.validateContent(content)
        if !validation.isAllowed {
            return validation
        }
        
        let post = Post(
            authorId: user.id,
            authorName: user.displayName,
            communityId: communityId,
            communityName: communityName,
            content: content
        )
        
        dataService.posts.insert(post, at: 0)
        dataService.saveData()
        
        return .valid
    }
    
    func addReaction(to postId: UUID, type: ReactionType) {
        guard let userId = dataService.currentUser?.id,
              let index = dataService.posts.firstIndex(where: { $0.id == postId }) else { return }
        
        var post = dataService.posts[index]
        
        // Remove existing reaction from this user if any
        post.reactions.removeAll { $0.userId == userId }
        
        // Add new reaction
        let reaction = Reaction(userId: userId, type: type)
        post.reactions.append(reaction)
        
        dataService.posts[index] = post
        dataService.saveData()
    }
    
    func addComment(to postId: UUID, content: String) -> ContentValidationResult {
        guard let user = dataService.currentUser else {
            return .invalid("User not found")
        }
        
        // Validate content
        let validation = ProfanityFilter.shared.validateContent(content)
        if !validation.isAllowed {
            return validation
        }
        
        let comment = Comment(
            postId: postId,
            authorId: user.id,
            authorName: user.displayName,
            content: content
        )
        
        dataService.comments.append(comment)
        
        // Update comment count
        if let index = dataService.posts.firstIndex(where: { $0.id == postId }) {
            dataService.posts[index].commentCount += 1
        }
        
        dataService.saveData()
        
        return .valid
    }
    
    func getCommentsForPost(_ postId: UUID) -> [Comment] {
        comments.filter { $0.postId == postId }
            .sorted { $0.timestamp > $1.timestamp }
    }
}
