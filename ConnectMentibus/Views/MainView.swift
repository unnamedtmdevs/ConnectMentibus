//
//  MainView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct MainView: View {
    @StateObject private var communityViewModel = CommunityViewModel()
    @StateObject private var messagingViewModel = MessagingViewModel()
    @StateObject private var postViewModel = PostViewModel()
    
    @State private var selectedTab = 0
    
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        TabView(selection: $selectedTab) {
            FeedView()
                .environmentObject(communityViewModel)
                .environmentObject(postViewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
            
            CommunitiesView()
                .environmentObject(communityViewModel)
                .environmentObject(postViewModel)
                .tabItem {
                    Image(systemName: "person.3.fill")
                    Text("Communities")
                }
                .tag(1)
            
            HighlightsView()
                .environmentObject(communityViewModel)
                .environmentObject(postViewModel)
                .tabItem {
                    Image(systemName: "star.fill")
                    Text("Highlights")
                }
                .tag(2)
            
            MessagesView()
                .environmentObject(messagingViewModel)
                .tabItem {
                    Image(systemName: "message.fill")
                    Text("Messages")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(4)
        }
        .accentColor(brandColor)
    }
}
