import Foundation

struct Language: Identifiable, Codable, Hashable {
    let id: String // ISO language code (e.g., "en", "it")
    let name: String // Name in English
    let nativeName: String // Name in native language
    let flag: String // Flag emoji
    
    static let all: [Language] = [
        Language(id: "en", name: "English", nativeName: "English", flag: "🇬🇧"),
        Language(id: "it", name: "Italian", nativeName: "Italiano", flag: "🇮🇹"),
        Language(id: "es", name: "Spanish", nativeName: "Español", flag: "🇪🇸"),
        Language(id: "fr", name: "French", nativeName: "Français", flag: "🇫🇷"),
        Language(id: "de", name: "German", nativeName: "Deutsch", flag: "🇩🇪"),
        Language(id: "pt", name: "Portuguese", nativeName: "Português", flag: "🇵🇹"),
    ]
    
    static func findByCode(_ code: String) -> Language? {
        return all.first { $0.id == code }
    }
}
