//
//  ConnectMentibusApp.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

@main
struct ConnectMentibusApp: App {
    @AppStorage("hasCompletedOnboarding_8173") private var hasCompletedOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainView()
            } else {
                OnboardingView()
            }
        }
    }
}
