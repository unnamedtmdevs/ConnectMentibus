//
//  ProfanityFilter.swift
//  ConnectMentibus
//
//  Created by Simon Bakhanets on 21.01.2026.
//

import Foundation

class ProfanityFilter {
    static let shared = ProfanityFilter()
    
    private let bannedWords: Set<String> = [
        // English profanity
        "fuck", "shit", "damn", "ass", "bitch", "bastard", "cunt", "dick", "piss",
        "cock", "pussy", "asshole", "motherfucker", "whore", "slut", "fag", "nigger",
        "retard", "crap", "hell",
        
        // Russian profanity
        "хуй", "пизда", "ебать", "блять", "сука", "мудак", "гандон", "хер", "пидор",
        "залупа", "член", "жопа", "говно", "дерьмо", "ублюдок", "шлюха", "мразь",
        
        // Variations and obfuscations
        "f**k", "s**t", "b***h", "a**", "wtf", "stfu", "bs",
        
        // Hate speech indicators
        "hate", "kill", "die", "kys", "suicide", "nazi", "terrorist",
        
        // Harassment terms
        "loser", "idiot", "stupid", "dumb", "ugly", "fat", "disgusting"
    ]
    
    private let suspiciousPatterns: [String] = [
        "http://", "https://", "www.", ".com", ".net", ".org",
        "click here", "buy now", "free money", "get rich"
    ]
    
    private init() {}
    
    // Check if content contains profanity
    func containsProfanity(_ text: String) -> Bool {
        let lowercased = text.lowercased()
        
        // Check for banned words
        for word in bannedWords {
            if lowercased.contains(word) {
                return true
            }
        }
        
        // Check for suspicious patterns (spam)
        for pattern in suspiciousPatterns {
            if lowercased.contains(pattern) {
                return true
            }
        }
        
        return false
    }
    
    // Filter content and return cleaned version
    func filterContent(_ text: String) -> String {
        var filtered = text
        let lowercased = text.lowercased()
        
        for word in bannedWords {
            if lowercased.contains(word) {
                let replacement = String(repeating: "*", count: word.count)
                filtered = filtered.replacingOccurrences(
                    of: word,
                    with: replacement,
                    options: .caseInsensitive
                )
            }
        }
        
        return filtered
    }
    
    // Validate content before posting
    func validateContent(_ text: String) -> ContentValidationResult {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Empty content
        if trimmed.isEmpty {
            return .invalid("Content cannot be empty")
        }
        
        // Too short
        if trimmed.count < 2 {
            return .invalid("Content is too short")
        }
        
        // Too long
        if trimmed.count > 5000 {
            return .invalid("Content is too long (max 5000 characters)")
        }
        
        // Check for profanity
        if containsProfanity(trimmed) {
            return .rejected("Your content contains inappropriate language and cannot be posted. Please review our Community Guidelines.")
        }
        
        // Check for spam (all caps, excessive punctuation)
        let uppercaseRatio = Double(trimmed.filter { $0.isUppercase }.count) / Double(trimmed.count)
        if uppercaseRatio > 0.7 && trimmed.count > 10 {
            return .warning("Please avoid excessive use of capital letters")
        }
        
        // Check for repetitive characters
        let pattern = try? NSRegularExpression(pattern: "(.)\\1{4,}", options: [])
        if let matches = pattern?.matches(in: trimmed, options: [], range: NSRange(trimmed.startIndex..., in: trimmed)),
           !matches.isEmpty {
            return .warning("Please avoid excessive repetition of characters")
        }
        
        return .valid
    }
}

enum ContentValidationResult {
    case valid
    case warning(String)
    case invalid(String)
    case rejected(String)
    
    var isAllowed: Bool {
        switch self {
        case .valid, .warning:
            return true
        case .invalid, .rejected:
            return false
        }
    }
    
    var message: String? {
        switch self {
        case .valid:
            return nil
        case .warning(let msg), .invalid(let msg), .rejected(let msg):
            return msg
        }
    }
}
