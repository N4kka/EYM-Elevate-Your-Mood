import SwiftUI
import WidgetKit

/// Small widget view (2x2)
struct SmallWidgetView: View {
    var entry: QuoteEntry
    
    private let backgroundColor = Color(red: 207/255, green: 243/255, blue: 243/255)
    
    var body: some View {
        VStack(spacing: 12) {
            // Emotion emoji at top
            Text(entry.emotionEmoji)
                .font(.system(size: 40))
            
            // Quote text
            Text(entry.quote)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .lineLimit(4)
                .minimumScaleFactor(0.7)
        }
        .padding(16)
        .containerBackground(for: .widget) {
            backgroundColor
        }
    }
}
