//
//  UserViewModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation
import Combine

class UserViewModel: ObservableObject {
    @Published var currentUser: User?
    
    private var dataService = DataService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        dataService.$currentUser
            .assign(to: &$currentUser)
    }
    
    func createUser(username: String, displayName: String, interests: [String]) {
        let user = User(
            username: username,
            displayName: displayName,
            interests: interests
        )
        dataService.currentUser = user
        dataService.saveData()
    }
    
    func updateUser(bio: String) {
        guard var user = currentUser else { return }
        user.bio = bio
        dataService.currentUser = user
        dataService.saveData()
    }
    
    func joinCommunity(_ communityId: UUID) {
        guard var user = currentUser else { return }
        if !user.joinedCommunities.contains(communityId) {
            user.joinedCommunities.append(communityId)
            dataService.currentUser = user
            dataService.saveData()
        }
    }
    
    func leaveCommunity(_ communityId: UUID) {
        guard var user = currentUser else { return }
        user.joinedCommunities.removeAll { $0 == communityId }
        dataService.currentUser = user
        dataService.saveData()
    }
    
    func deleteAccount() {
        dataService.resetAllData()
    }
}
