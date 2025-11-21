import WidgetKit

/// Timeline entry for the widget
struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: String
    let emotionEmoji: String
    let hasData: Bool
    
    static var placeholder: QuoteEntry {
        QuoteEntry(
            date: Date(),
            quote: "Add your mood to see it here",
            emotionEmoji: "😊",
            hasData: false
        )
    }
}
