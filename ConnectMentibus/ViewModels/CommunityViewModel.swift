//
//  CommunityViewModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation
import Combine

class CommunityViewModel: ObservableObject {
    @Published var communities: [Community] = []
    @Published var posts: [Post] = []
    @Published var filteredCommunities: [Community] = []
    @Published var searchText: String = ""
    
    private var dataService = DataService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        dataService.$communities
            .assign(to: &$communities)
        
        dataService.$posts
            .assign(to: &$posts)
        
        $searchText
            .combineLatest($communities)
            .map { searchText, communities in
                if searchText.isEmpty {
                    return communities
                } else {
                    return communities.filter { community in
                        community.name.localizedCaseInsensitiveContains(searchText) ||
                        community.description.localizedCaseInsensitiveContains(searchText) ||
                        community.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
                    }
                }
            }
            .assign(to: &$filteredCommunities)
    }
    
    func createCommunity(name: String, description: String, category: String, tags: [String], isPrivate: Bool = false) {
        guard let userId = dataService.currentUser?.id else { return }
        
        let community = Community(
            name: name,
            description: description,
            category: category,
            createdBy: userId,
            tags: tags,
            isPrivate: isPrivate
        )
        
        dataService.communities.append(community)
        dataService.saveData()
    }
    
    func getPostsForCommunity(_ communityId: UUID) -> [Post] {
        posts.filter { $0.communityId == communityId }
            .sorted { $0.timestamp > $1.timestamp }
    }
    
    func getHighlightPosts() -> [Post] {
        posts.filter { $0.isHighlight }
            .sorted { $0.timestamp > $1.timestamp }
    }
    
    func getUserCommunities(userId: UUID) -> [Community] {
        guard let user = dataService.currentUser else { return [] }
        return communities.filter { user.joinedCommunities.contains($0.id) }
    }
}
