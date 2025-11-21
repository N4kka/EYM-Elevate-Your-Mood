import Foundation
import SwiftUI

// --- Supporting Models ---

struct MoodEntry: Identifiable, Codable {
    let id: UUID
    // NOTE: Requires the Emotion enum to be defined and accessible
    let emotion: Emotion
    let subEmotions: [String] // These are the raw string keys
    let quote: String
    let date: Date
    
    init(id: UUID = UUID(), emotion: Emotion, subEmotions: [String], quote: String, date: Date = Date()) {
        self.id = id
        self.emotion = emotion
        self.subEmotions = subEmotions
        self.quote = quote
        self.date = date
    }
}

// Quotable API Response Models
struct QuotableResponse: Decodable {
    let results: [Quote]
}

struct Quote: Decodable {
    let content: String
    let author: String
}
