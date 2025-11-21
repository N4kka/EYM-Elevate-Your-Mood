import SwiftUI
import WidgetKit

/// Large widget view (4x4)
struct LargeWidgetView: View {
    var entry: QuoteEntry
    
    private let backgroundColor = Color(red: 207/255, green: 243/255, blue: 243/255)
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            // Emotion emoji at top
            Text(entry.emotionEmoji)
                .font(.system(size: 60))
            
            Spacer()
            
            // Quote text in center
            Text(entry.quote)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .lineLimit(8)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 24)
            
            Spacer()
        }
        .padding(24)
        .containerBackground(for: .widget) {
            backgroundColor
        }
    }
}
