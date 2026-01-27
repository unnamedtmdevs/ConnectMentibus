//
//  TermsOfUseView.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import SwiftUI

struct TermsOfUseView: View {
    @AppStorage("hasAcceptedTerms_8173") private var hasAcceptedTerms = false
    @State private var hasScrolledToBottom = false
    
    let brandColor = Color(hex: "147B45")
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.white.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 10) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: min(50, geometry.size.width * 0.1)))
                            .foregroundColor(brandColor)
                            .padding(.top, max(20, geometry.safeAreaInsets.top + 10))
                        
                        Text("Terms of Use & Community Guidelines")
                            .font(.system(size: min(22, geometry.size.width * 0.045), weight: .bold))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Text("Please read and accept to continue")
                            .font(.system(size: min(16, geometry.size.width * 0.035)))
                            .foregroundColor(Color(white: 0.4))
                    }
                    .padding(.bottom, 15)
                
                    // Terms Content
                    ScrollView {
                        VStack(alignment: .leading, spacing: geometry.size.height > 800 ? 20 : 15) {
                        termsSection(
                            title: "1. Acceptance of Terms",
                            content: "By using ConnectMentibus, you agree to these Terms of Use. If you do not agree, please do not use the app."
                        )
                        
                        termsSection(
                            title: "2. Zero Tolerance Policy",
                            content: "ConnectMentibus has ZERO TOLERANCE for objectionable content and abusive behavior. Any violation will result in immediate account suspension or termination."
                        )
                        
                        termsSection(
                            title: "3. Prohibited Content",
                            content: """
                            The following types of content are strictly prohibited:
                            • Hate speech, harassment, or discrimination
                            • Violent, graphic, or disturbing content
                            • Sexual or adult content
                            • Spam or misleading information
                            • Illegal activities or regulated goods
                            • Bullying or threats
                            • Personal information of others without consent
                            """
                        )
                        
                        termsSection(
                            title: "4. Content Moderation",
                            content: """
                            • All user-generated content is subject to automated filtering
                            • Reported content will be reviewed within 24 hours
                            • Users who violate guidelines will be removed
                            • We reserve the right to remove any content at our discretion
                            """
                        )
                        
                        termsSection(
                            title: "5. User Responsibilities",
                            content: """
                            You agree to:
                            • Treat other users with respect
                            • Report inappropriate content immediately
                            • Use the block feature to protect yourself
                            • Not create multiple accounts to evade bans
                            • Verify information before sharing
                            """
                        )
                        
                        termsSection(
                            title: "6. Reporting & Blocking",
                            content: """
                            • You can report any post, comment, or message
                            • You can block users at any time
                            • Blocking immediately removes their content from your feed
                            • Developers are notified of all reports and blocks
                            • Multiple reports trigger automatic review
                            """
                        )
                        
                        termsSection(
                            title: "7. Enforcement",
                            content: """
                            Violations will result in:
                            • First offense: Warning and content removal
                            • Second offense: Temporary suspension (7 days)
                            • Third offense: Permanent account termination
                            • Severe violations: Immediate permanent ban
                            """
                        )
                        
                        termsSection(
                            title: "8. Privacy & Data",
                            content: "Your data is stored locally on your device. We do not collect or share your personal information with third parties."
                        )
                        
                        termsSection(
                            title: "9. Changes to Terms",
                            content: "We may update these terms at any time. Continued use of the app constitutes acceptance of updated terms."
                        )
                        
                        termsSection(
                            title: "10. Contact",
                            content: "For questions or to report issues, you can use the in-app reporting features or contact moderation through the settings."
                        )
                        
                            Text("Last Updated: January 24, 2026")
                                .font(.system(size: min(14, geometry.size.width * 0.03)))
                                .foregroundColor(Color(white: 0.4))
                                .padding(.top, 20)
                            
                            // Bottom detector
                            GeometryReader { geo in
                                Color.clear
                                    .onChange(of: geo.frame(in: .named("scroll")).maxY) { maxY in
                                        // When this view becomes visible, user has scrolled to bottom
                                        if maxY > 0 {
                                            hasScrolledToBottom = true
                                        }
                                    }
                            }
                            .frame(height: 50)
                        }
                        .padding(geometry.size.width > 600 ? 30 : 15)
                    }
                    .coordinateSpace(name: "scroll")
                    .background(Color(white: 0.97))
                
                    // Accept Button
                    VStack(spacing: 15) {
                        if !hasScrolledToBottom {
                            HStack {
                                Image(systemName: "arrow.down")
                                    .foregroundColor(brandColor)
                                    .font(.system(size: min(14, geometry.size.width * 0.03)))
                                Text("Please scroll to the bottom to continue")
                                    .font(.system(size: min(14, geometry.size.width * 0.03)))
                                    .foregroundColor(Color(white: 0.4))
                            }
                            .padding(.top, 10)
                        }
                        
                        Button(action: {
                            hasAcceptedTerms = true
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: min(20, geometry.size.width * 0.04)))
                                Text("I Agree to Terms of Use")
                                    .font(.system(size: min(17, geometry.size.width * 0.035), weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: min(500, geometry.size.width - 40))
                            .padding()
                            .background(hasScrolledToBottom ? brandColor : Color(white: 0.6))
                            .cornerRadius(12)
                        }
                        .disabled(!hasScrolledToBottom)
                        .padding(.horizontal)
                        .padding(.bottom, max(20, geometry.safeAreaInsets.bottom + 10))
                    }
                    .background(Color.white)
                }
            }
        }
    }
    
    func termsSection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(brandColor)
            
            Text(content)
                .font(.system(size: 16))
                .foregroundColor(Color(white: 0.15))
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(4)
        }
    }
}
