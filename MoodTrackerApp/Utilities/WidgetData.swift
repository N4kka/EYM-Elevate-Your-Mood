import Foundation

/// Shared data structure for widget communication
struct WidgetData: Codable {
    let quote: String
    let emotionEmoji: String
    let date: Date
    
    init(quote: String, emotionEmoji: String, date: Date = Date()) {
        self.quote = quote
        self.emotionEmoji = emotionEmoji
        self.date = date
    }
    
    /// Save to shared App Group UserDefaults
    func saveToSharedDefaults() {
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.moodtracker.app") else {
            print("❌ Main App: Failed to access App Group container")
            return
        }
        
        if let encoded = try? JSONEncoder().encode(self) {
            sharedDefaults.set(encoded, forKey: "dailyQuote")
            sharedDefaults.synchronize()
            print("✅ Main App: Widget data saved successfully")
            print("   📝 Emoji: \(self.emotionEmoji)")
            print("   📝 Quote: \(self.quote)")
            print("   📝 Date: \(self.date)")
        } else {
            print("❌ Main App: Failed to encode WidgetData")
        }
    }
    
    /// Load from shared App Group UserDefaults
    static func loadFromSharedDefaults() -> WidgetData? {
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.moodtracker.app"),
              let data = sharedDefaults.data(forKey: "dailyQuote"),
              let widgetData = try? JSONDecoder().decode(WidgetData.self, from: data) else {
            return nil
        }
        
        return widgetData
    }
    
    /// Check if today's quote already exists
    static func hasTodaysQuote() -> Bool {
        guard let savedData = loadFromSharedDefaults() else {
            return false
        }
        
        let calendar = Calendar.current
        return calendar.isDateInToday(savedData.date)
    }
}
