import SwiftUI
import WidgetKit

/// Circular lock screen widget
struct CircularLockScreenWidget: View {
    var entry: QuoteEntry
    
    var body: some View {
        VStack(spacing: 0) {
            Text(entry.emotionEmoji)
                .font(.system(size: 36))
        }
        .containerBackground(for: .widget) {
            AccessoryWidgetBackground()
        }
    }
}

/// Rectangular lock screen widget
struct RectangularLockScreenWidget: View {
    var entry: QuoteEntry
    
    var body: some View {
        HStack(spacing: 8) {
            Text(entry.emotionEmoji)
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.quote)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(2)
            }
            
            Spacer(minLength: 0)
        }
        .containerBackground(for: .widget) {
            Color.clear
        }
    }
}

/// Inline lock screen widget
struct InlineLockScreenWidget: View {
    var entry: QuoteEntry
    
    var body: some View {
        HStack(spacing: 4) {
            Text(entry.emotionEmoji)
                .font(.system(size: 14))
            
            Text(getShortQuote())
                .font(.system(size: 14))
                .lineLimit(1)
        }
    }
    
    private func getShortQuote() -> String {
        let maxLength = 30
        if entry.quote.count > maxLength {
            return String(entry.quote.prefix(maxLength)) + "..."
        }
        return entry.quote
    }
}
