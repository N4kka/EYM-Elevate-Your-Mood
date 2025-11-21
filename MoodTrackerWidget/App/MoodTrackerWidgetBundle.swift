import WidgetKit
import SwiftUI

/// Main widget entry view that routes to appropriate size
struct QuoteEntryView: View {
    var entry: QuoteEntry
    @Environment(\.widgetFamily) var widgetFamily
    
    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        case .accessoryCircular:
            CircularLockScreenWidget(entry: entry)
        case .accessoryRectangular:
            RectangularLockScreenWidget(entry: entry)
        case .accessoryInline:
            InlineLockScreenWidget(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}

/// Widget configuration
struct MoodTrackerWidget: Widget {
    let kind: String = "MoodTrackerWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteEntryView(entry: entry)
        }
        .configurationDisplayName(getDisplayName())
        .description(getDescription())
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
    
    private func getDisplayName() -> String {
        let lang = Locale.current.language.languageCode?.identifier ?? "en"
        switch lang {
        case "it": return "Motivazione"
        case "es": return "Motivación"
        case "fr": return "Motivation"
        case "de": return "Motivation"
        case "pt": return "Motivação"
        default: return "Motivation"
        }
    }
    
    private func getDescription() -> String {
        let lang = Locale.current.language.languageCode?.identifier ?? "en"
        switch lang {
        case "it": return "Mostra il tuo umore e la citazione del giorno."
        case "es": return "Muestra tu estado de ánimo y la cita del día."
        case "fr": return "Affiche votre humeur et la citation du jour."
        case "de": return "Zeigt deine Stimmung und das Zitat des Tages."
        case "pt": return "Mostra seu humor e a citação do dia."
        default: return "Shows your mood and daily quote."
        }
    }
}

/// Widget bundle entry point
@main
struct MoodTrackerWidgetBundle: WidgetBundle {
    var body: some Widget {
        MoodTrackerWidget()
    }
}
