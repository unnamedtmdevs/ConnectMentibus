//
//  ModerationModel.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation

// MARK: - Report Model

struct Report: Identifiable, Codable, Hashable {
    let id: UUID
    let reporterId: UUID
    let reporterName: String
    let contentType: ReportContentType
    let contentId: UUID
    let reason: ReportReason
    let description: String
    let timestamp: Date
    var status: ReportStatus
    
    init(id: UUID = UUID(), reporterId: UUID, reporterName: String, contentType: ReportContentType, contentId: UUID, reason: ReportReason, description: String = "", timestamp: Date = Date(), status: ReportStatus = .pending) {
        self.id = id
        self.reporterId = reporterId
        self.reporterName = reporterName
        self.contentType = contentType
        self.contentId = contentId
        self.reason = reason
        self.description = description
        self.timestamp = timestamp
        self.status = status
    }
}

enum ReportContentType: String, Codable {
    case post = "Post"
    case comment = "Comment"
    case message = "Message"
    case user = "User"
}

enum ReportReason: String, Codable, CaseIterable {
    case hateSpeech = "Hate Speech"
    case harassment = "Harassment or Bullying"
    case violence = "Violence or Threats"
    case spam = "Spam or Misleading"
    case adultContent = "Adult or Sexual Content"
    case misinformation = "False Information"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .hateSpeech: return "exclamationmark.triangle.fill"
        case .harassment: return "hand.raised.fill"
        case .violence: return "shield.fill"
        case .spam: return "envelope.badge.fill"
        case .adultContent: return "eye.slash.fill"
        case .misinformation: return "questionmark.circle.fill"
        case .other: return "flag.fill"
        }
    }
}

enum ReportStatus: String, Codable {
    case pending = "Pending"
    case reviewed = "Reviewed"
    case actionTaken = "Action Taken"
    case dismissed = "Dismissed"
}

// MARK: - Block Model

struct BlockedUser: Identifiable, Codable, Hashable {
    let id: UUID
    let blockerId: UUID
    let blockedUserId: UUID
    let blockedUserName: String
    let timestamp: Date
    let reason: String
    
    init(id: UUID = UUID(), blockerId: UUID, blockedUserId: UUID, blockedUserName: String, timestamp: Date = Date(), reason: String = "") {
        self.id = id
        self.blockerId = blockerId
        self.blockedUserId = blockedUserId
        self.blockedUserName = blockedUserName
        self.timestamp = timestamp
        self.reason = reason
    }
}
