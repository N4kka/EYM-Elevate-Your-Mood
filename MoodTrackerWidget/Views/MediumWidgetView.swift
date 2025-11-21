import SwiftUI
import WidgetKit

/// Medium widget view (4x2)
struct MediumWidgetView: View {
    var entry: QuoteEntry
    
    private let backgroundColor = Color(red: 207/255, green: 243/255, blue: 243/255)
    
    var body: some View {
        HStack(spacing: 16) {
            // Emotion emoji on left
            Text(entry.emotionEmoji)
                .font(.system(size: 50))
                .frame(width: 70)
            
            // Quote text on right
            Text(entry.quote)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
                .lineLimit(4)
                .minimumScaleFactor(0.8)
            
            Spacer(minLength: 0)
        }
        .padding(20)
        .containerBackground(for: .widget) {
            backgroundColor
        }
    }
}
