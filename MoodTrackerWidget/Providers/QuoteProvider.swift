import WidgetKit
import SwiftUI

/// Timeline provider for the widget
struct QuoteProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry.placeholder
    }
    
    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        let entry = loadQuoteEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        let currentDate = Date()
        let entry = loadQuoteEntry()
        
        // Update timeline at midnight
        let midnight = Calendar.current.startOfDay(for: currentDate.addingTimeInterval(86400))
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        
        completion(timeline)
    }
    
    private func loadQuoteEntry() -> QuoteEntry {
        // Debug: Check if App Group is accessible
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.moodtracker.app") else {
            print("❌ Widget: Failed to access App Group 'group.com.moodtracker.app'")
            return QuoteEntry.placeholder
        }
        
        // Debug: Check if data exists
        guard let quoteData = sharedDefaults.data(forKey: "dailyQuote") else {
            print("⚠️ Widget: No data found in shared UserDefaults for key 'dailyQuote'")
            return QuoteEntry.placeholder
        }
        
        // Debug: Try to decode
        guard let widgetData = try? JSONDecoder().decode(WidgetData.self, from: quoteData) else {
            print("❌ Widget: Failed to decode WidgetData")
            return QuoteEntry.placeholder
        }
        
        // Decode any URL-encoded characters in the quote (for backwards compatibility)
        let decodedQuote = widgetData.quote.removingPercentEncoding ?? widgetData.quote
        
        print("✅ Widget: Successfully loaded data - Emoji: \(widgetData.emotionEmoji), Quote: \(decodedQuote.prefix(50))...")
        
        return QuoteEntry(
            date: widgetData.date,
            quote: decodedQuote,
            emotionEmoji: widgetData.emotionEmoji,
            hasData: true
        )
    }
}
