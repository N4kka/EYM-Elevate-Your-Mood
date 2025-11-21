import Foundation
import SwiftUI

enum Emotion: String, Codable, CaseIterable, Identifiable {
    // Keys should be lowercased to match localization keys
    case joy
    case anger
    case fear
    case sadness
    case surprise
    case disgust
    case anticipation
    case trust
    
    var id: String { self.rawValue }
    
    // Localization Key for the main emotion name
    var localizationKey: String {
        return "emotion.\(self.rawValue)"
    }
    
    // Localized Display Name
    var localizedName: String {
        return self.localizationKey.localized.capitalized
    }
    
    var emoji: String {
        switch self {
        case .joy: return "😊"
        case .anger: return "😠"
        case .fear: return "😨"
        case .sadness: return "😢"
        case .surprise: return "😮"
        case .disgust: return "🤢"
        case .anticipation: return "🤗"
        case .trust: return "🤝"
        }
    }
    
    var color: Color {
        switch self {
        case .joy:
            return Color(red: 1.0, green: 0.85, blue: 0.2)
        case .anger:
            return Color(red: 1.0, green: 0.45, blue: 0.35)
        case .fear:
            return Color(red: 0.4, green: 0.6, blue: 0.85)
        case .sadness:
            return Color(red: 0.5, green: 0.7, blue: 0.8)
        case .surprise:
            return Color(red: 1.0, green: 0.7, blue: 0.4)
        case .disgust:
            return Color(red: 0.4, green: 0.7, blue: 0.65)
        case .anticipation:
            return Color(red: 1.0, green: 0.85, blue: 0.3)
        case .trust:
            return Color(red: 0.5, green: 0.75, blue: 0.6)
        }
    }
    
    // --- Sub-emotions (8 per emotion, matching localization keys) ---
    var subEmotions: [String] {
        switch self {
        case .joy:
            return ["serenity", "contentment", "pleasure", "cheerfulness", "pride", "ecstasy", "gratification", "optimism"]
        case .anger:
            return ["irritation", "frustration", "annoyance", "rage", "resentment", "exasperation", "bitterness", "hostility"]
        case .fear:
            return ["anxiety", "apprehension", "nervousness", "terror", "panic", "worry", "dread", "alarm"]
        case .sadness:
            return ["disappointment", "sorrow", "gloom", "grief", "hopelessness", "loneliness", "regret", "emptiness"]
        case .surprise:
            return ["amazement", "astonishment", "shock", "bewilderment", "confusion", "wonder", "startlement", "incredulity"]
        case .disgust:
            return ["aversion", "contempt", "revulsion", "disdain", "loathing", "distaste", "abhorrence", "sickness"]
        case .anticipation:
            return ["interest", "vigilance", "curiosity", "expectancy", "eagerness", "hope", "readiness", "optimism"]
        case .trust:
            return ["acceptance", "affection", "admiration", "kindness", "love", "appreciation", "reliance", "security"]
        }
    }
}

extension Emotion {
    // Maps a main emotion to one or more Quotable API tags.
    var quotableTags: [String] {
        switch self {
        case .joy, .trust:
            return ["happiness", "positive", "life"]
        case .anger, .disgust:
            return ["anger", "failure", "motivational"]
        case .fear, .sadness:
            return ["sadness", "anxiety", "hope"]
        case .surprise, .anticipation:
            return ["inspirational", "excitement", "future"]
        }
    }
}
