import Foundation
import SwiftUI
import WidgetKit
import Combine

struct TranslationResponse: Codable {
    let responseData: ResponseData
    
    struct ResponseData: Codable {
        let translatedText: String
    }
}

struct ZenQuoteResponse: Codable {
    let q: String  // quote text
    let a: String  // author
    let h: String  // HTML formatted (optional, not used)
}

class MoodService: ObservableObject {
    static let shared = MoodService()
    
    @Published var moods: [MoodEntry] = []
    
    // Track recently shown quotes to prevent repeats
    private var recentlyShownQuotes: [String] = []
    private let maxRecentQuotes = 20
    
    init() {
        loadMoods()
        loadRecentQuotes()
        generateDailyQuoteIfNeeded()
    }
    
    // Get current language code
    private var currentLanguageCode: String {
        return LocalizationManager.shared.currentLanguage.id
    }
    
    // MARK: - Mood Management
    
    func loadMoods() {
        guard let data = UserDefaults.standard.data(forKey: "moodEntries"),
              let loadedEntries = try? JSONDecoder().decode([MoodEntry].self, from: data) else {
            moods = []
            return
        }
        moods = loadedEntries
    }
    
    func saveMoods() {
        if let data = try? JSONEncoder().encode(moods) {
            UserDefaults.standard.set(data, forKey: "moodEntries")
        }
    }
    
    // MARK: - Recent Quotes Tracking
    
    func loadRecentQuotes() {
        if let savedQuotes = UserDefaults.standard.array(forKey: "recentQuotes") as? [String] {
            recentlyShownQuotes = savedQuotes
        }
    }
    
    func recordQuote(_ quote: String) {
        let quoteHash = String(quote.hashValue)
        recentlyShownQuotes.append(quoteHash)
        if recentlyShownQuotes.count > maxRecentQuotes {
            recentlyShownQuotes.removeFirst()
        }
        UserDefaults.standard.set(recentlyShownQuotes, forKey: "recentQuotes")
        print("📝 Recorded quote (total recent: \(recentlyShownQuotes.count))")
    }
    
    func wasRecentlyShown(_ quote: String) -> Bool {
        let quoteHash = String(quote.hashValue)
        return recentlyShownQuotes.contains(quoteHash)
    }
    
    func addMood(emotion: Emotion, subEmotionKeys: [String], quote: String) {
        let entry = MoodEntry(emotion: emotion, subEmotions: subEmotionKeys, quote: quote)
        moods.append(entry)
        saveMoods()
        
        print("📊 Adding mood to MoodService:")
        print("   Emotion: \(emotion.rawValue) \(emotion.emoji)")
        print("   Quote: \(quote)")
        
        // Update widget with the new mood
        let widgetData = WidgetData(quote: quote, emotionEmoji: emotion.emoji)
        widgetData.saveToSharedDefaults()
        
        // Force widget reload
        WidgetCenter.shared.reloadAllTimelines()
        print("🔄 Widget timeline reloaded")
    }
    
    func deleteMood(entry: MoodEntry) {
        moods.removeAll { $0.id == entry.id }
        saveMoods()
    }
    
    func hasMoodEntryForToday() -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return moods.contains { entry in
            let entryDay = calendar.startOfDay(for: entry.date)
            return entryDay == today
        }
    }
    
    func getLocalizedMoodDetails(for entry: MoodEntry) -> (mainName: String, subNames: [String]) {
        let mainName = entry.emotion.localizedName
        let subNames = entry.subEmotions.map { subKey in
            "emotionSub.\(entry.emotion.rawValue).\(subKey)".localized.capitalized
        }
        return (mainName, subNames)
    }
    
    // MARK: - Quote Fetching
    
    // Translate text using MyMemory Translation API
    private func translateText(_ text: String, to targetLang: String) async throws -> String {
        // If target language is English, no translation needed
        if targetLang == "en" {
            return text
        }
        
        let encodedText = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? text
        let urlString = "https://api.mymemory.translated.net/get?q=\(encodedText)&langpair=en|\(targetLang)"
        
        guard let url = URL(string: urlString) else {
            throw QuoteServiceError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw QuoteServiceError.serverError
        }
        
        let translationResponse = try JSONDecoder().decode(TranslationResponse.self, from: data)
        
        // Decode URL-encoded characters from translation response
        var decodedTranslation = translationResponse.responseData.translatedText
        
        // Apply decoding multiple times in case of double-encoding
        while let decoded = decodedTranslation.removingPercentEncoding, 
              decoded != decodedTranslation {
            decodedTranslation = decoded
        }
        
        print("🔤 Translation: '\(translationResponse.responseData.translatedText)' → '\(decodedTranslation)'")
        
        return decodedTranslation
    }
    
    // Fetch quote from ZenQuotes API with translation support
    func fetchZenQuote(for emotion: Emotion) async throws -> String {
        let url = URL(string: "https://zenquotes.io/api/random")!
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw QuoteServiceError.serverError
        }
        
        let quotes = try JSONDecoder().decode([ZenQuoteResponse].self, from: data)
        
        guard let quote = quotes.first else {
            throw QuoteServiceError.noQuoteFound
        }
        
        // Decode URL-encoded characters (%20, %22, etc.)
        var decodedQuoteText = quote.q
        var decodedAuthor = quote.a
        
        // Apply decoding multiple times in case of double-encoding
        while let decoded = decodedQuoteText.removingPercentEncoding, 
              decoded != decodedQuoteText {
            decodedQuoteText = decoded
        }
        
        while let decoded = decodedAuthor.removingPercentEncoding, 
              decoded != decodedAuthor {
            decodedAuthor = decoded
        }
        
        let targetLanguage = currentLanguageCode
        
        // If English, return as is
        if targetLanguage == "en" {
            var fullQuote = "\"\(decodedQuoteText)\" - \(decodedAuthor)"
            
            // Decode final quote one more time to be absolutely sure
            while let decoded = fullQuote.removingPercentEncoding, 
                  decoded != fullQuote {
                fullQuote = decoded
            }
            
            print("🧘 ZenQuote (EN): \(fullQuote.prefix(50))...")
            return fullQuote
        }
        
        // Translate to target language
        do {
            let translatedQuote = try await translateText(decodedQuoteText, to: targetLanguage)
            
            // Check if translation quality is poor (contains % symbols or looks encoded)
            if translatedQuote.contains("%") {
                print("⚠️ Translation contains encoding symbols, using local quote")
                throw QuoteServiceError.decodingError
            }
            
            // Check if translation is mixed language (contains common English words after translation)
            let englishWords = ["the", "and", "or", "but", "your", "you", "can", "will", "have", "has", "harder", "work"]
            let lowercaseTranslation = translatedQuote.lowercased()
            let containsEnglish = englishWords.contains { lowercaseTranslation.contains(" \($0) ") }
            
            if containsEnglish {
                print("⚠️ Translation is mixed/partial, using local quote instead")
                throw QuoteServiceError.decodingError
            }
            
            // Build the full quote
            var fullQuote = "\"\(translatedQuote)\" - \(decodedAuthor)"
            
            // CRITICAL: Decode the entire assembled quote one more time
            // This catches any encoding that happened during translation
            while let decoded = fullQuote.removingPercentEncoding, 
                  decoded != fullQuote {
                fullQuote = decoded
            }
            
            // Also decode HTML entities (e.g., &quot;, &amp;)
            fullQuote = fullQuote
                .replacingOccurrences(of: "&quot;", with: "\"")
                .replacingOccurrences(of: "&amp;", with: "&")
                .replacingOccurrences(of: "&lt;", with: "<")
                .replacingOccurrences(of: "&gt;", with: ">")
                .replacingOccurrences(of: "&#39;", with: "'")
            
            print("🧘 ZenQuote (\(targetLanguage.uppercased())): \(fullQuote.prefix(50))...")
            return fullQuote
        } catch {
            // If translation fails or is poor quality, use local quote
            print("⚠️ Translation failed or poor quality, using local quote for \(emotion.rawValue)")
            return getLocalQuote(for: emotion)
        }
    }
    
    // Fetch quote with retry logic to avoid repeats (using ZenQuotes API)
    func fetchQuoteWithRetry(for emotion: Emotion, subEmotions: [String]) async -> String {
        var attempts = 0
        let maxAttempts = 5
        
        // Try ZenQuotes API with retry
        while attempts < maxAttempts {
            do {
                let quote = try await fetchZenQuote(for: emotion)
                
                // Check if recently shown
                if !wasRecentlyShown(quote) {
                    recordQuote(quote)
                    print("✅ New unique quote found (attempt \(attempts + 1))")
                    return quote
                }
                
                print("⚠️ Quote was recently shown, retrying... (attempt \(attempts + 1))")
                attempts += 1
            } catch {
                print("❌ ZenQuotes API failed (attempt \(attempts + 1)): \(error.localizedDescription)")
                attempts += 1
                
                // Small delay before retry
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            }
        }
        
        // All attempts failed, use local fallback
        print("📚 Using local fallback quote after \(maxAttempts) attempts")
        let localQuote = getLocalQuote(for: emotion)
        recordQuote(localQuote)
        return localQuote
    }
    
    // MARK: - Widget Quote Management
    
    /// Generate and save a daily quote for the widget based on today's mood
    func generateDailyQuoteIfNeeded() {
        // Check if we have a mood entry for today
        if let todaysMood = getTodaysMoodEntry() {
            // Use today's mood for the widget
            let widgetData = WidgetData(
                quote: todaysMood.quote,
                emotionEmoji: todaysMood.emotion.emoji
            )
            widgetData.saveToSharedDefaults()
            WidgetCenter.shared.reloadAllTimelines()
        } else {
            // No mood today - don't show anything in widget
            // Widget will show a "Add your mood" message
        }
    }
    
    /// Get today's mood entry if it exists
    private func getTodaysMoodEntry() -> MoodEntry? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return moods.first { entry in
            let entryDay = calendar.startOfDay(for: entry.date)
            return entryDay == today
        }
    }
    

    
    // Local fallback quotes (localized)
    private func getLocalQuote(for emotion: Emotion) -> String {
        let lang = currentLanguageCode
        
        let localQuotes: [String: [Emotion: [String]]] = [
            "en": [
                .joy: [
                    "\"Happiness is not something ready made. It comes from your own actions.\" - Dalai Lama",
                    "\"The purpose of our lives is to be happy.\" - Dalai Lama",
                    "\"Joy is the simplest form of gratitude.\" - Karl Barth"
                ],
                .anger: [
                    "\"For every minute you are angry you lose sixty seconds of happiness.\" - Ralph Waldo Emerson",
                    "\"The best fighter is never angry.\" - Lao Tzu",
                    "\"Holding onto anger is like drinking poison and expecting the other person to die.\" - Buddha"
                ],
                .fear: [
                    "\"Fear is only as deep as the mind allows.\" - Japanese Proverb",
                    "\"Courage is not the absence of fear, but triumph over it.\" - Nelson Mandela",
                    "\"The only thing we have to fear is fear itself.\" - Franklin D. Roosevelt"
                ],
                .sadness: [
                    "\"Every man has his secret sorrows which the world knows not.\" - Henry Wadsworth Longfellow",
                    "\"Tears are words that need to be written.\" - Paulo Coelho",
                    "\"The way sadness works is one of the strange riddles of the world.\" - Lemony Snicket"
                ],
                .surprise: [
                    "\"Life is full of surprises and serendipity.\" - Janette Rallison",
                    "\"Expect the unexpected and believe it when it happens.\" - Terry Pratchett",
                    "\"The art of life is a constant readjustment to our surroundings.\" - Kakuzo Okakura"
                ],
                .disgust: [
                    "\"Trust your instincts. Intuition doesn't lie.\" - Oprah Winfrey",
                    "\"Listen to your gut. It knows what's right.\" - Unknown",
                    "\"Your values are your compass in life.\" - Unknown"
                ],
                .anticipation: [
                    "\"The future belongs to those who believe in the beauty of their dreams.\" - Eleanor Roosevelt",
                    "\"Hope is being able to see that there is light despite all of the darkness.\" - Desmond Tutu",
                    "\"The best way to predict the future is to create it.\" - Abraham Lincoln"
                ],
                .trust: [
                    "\"Love and compassion are necessities, not luxuries.\" - Dalai Lama",
                    "\"Trust is the glue of life.\" - Stephen Covey",
                    "\"Where there is love there is life.\" - Mahatma Gandhi"
                ]
            ],
            "it": [
                .joy: [
                    "\"La felicità non è qualcosa di già pronto. Viene dalle tue azioni.\" - Dalai Lama",
                    "\"Lo scopo della nostra vita è essere felici.\" - Dalai Lama",
                    "\"La gioia è la forma più semplice di gratitudine.\" - Karl Barth"
                ],
                .anger: [
                    "\"Per ogni minuto in cui sei arrabbiato perdi sessanta secondi di felicità.\" - Ralph Waldo Emerson",
                    "\"Il miglior combattente non è mai arrabbiato.\" - Lao Tzu",
                    "\"Trattenere la rabbia è come bere veleno aspettandosi che l'altro muoia.\" - Buddha"
                ],
                .fear: [
                    "\"La paura è profonda solo quanto la mente lo permette.\" - Proverbio Giapponese",
                    "\"Il coraggio non è l'assenza di paura, ma il trionfo su di essa.\" - Nelson Mandela",
                    "\"L'unica cosa di cui dobbiamo aver paura è la paura stessa.\" - Franklin D. Roosevelt"
                ],
                .sadness: [
                    "\"Ogni uomo ha le sue pene segrete che il mondo non conosce.\" - Henry Wadsworth Longfellow",
                    "\"Le lacrime sono parole che devono essere scritte.\" - Paulo Coelho",
                    "\"Il modo in cui funziona la tristezza è uno degli enigmi del mondo.\" - Lemony Snicket"
                ],
                .surprise: [
                    "\"La vita è piena di sorprese e serendipità.\" - Janette Rallison",
                    "\"Aspettati l'inaspettato e credici quando accade.\" - Terry Pratchett",
                    "\"L'arte della vita è un costante adattamento all'ambiente.\" - Kakuzo Okakura"
                ],
                .disgust: [
                    "\"Fidati del tuo istinto. L'intuizione non mente.\" - Oprah Winfrey",
                    "\"Ascolta il tuo istinto. Sa cosa è giusto.\" - Sconosciuto",
                    "\"I tuoi valori sono la tua bussola nella vita.\" - Sconosciuto"
                ],
                .anticipation: [
                    "\"Il futuro appartiene a coloro che credono nella bellezza dei loro sogni.\" - Eleanor Roosevelt",
                    "\"La speranza è essere in grado di vedere che c'è luce nonostante l'oscurità.\" - Desmond Tutu",
                    "\"Il modo migliore per prevedere il futuro è crearlo.\" - Abraham Lincoln"
                ],
                .trust: [
                    "\"Amore e compassione sono necessità, non lussi.\" - Dalai Lama",
                    "\"La fiducia è la colla della vita.\" - Stephen Covey",
                    "\"Dove c'è amore c'è vita.\" - Mahatma Gandhi"
                ]
            ],
            "es": [
                .joy: [
                    "\"La felicidad no es algo hecho. Viene de tus propias acciones.\" - Dalai Lama",
                    "\"El propósito de nuestras vidas es ser felices.\" - Dalai Lama",
                    "\"La alegría es la forma más simple de gratitud.\" - Karl Barth"
                ],
                .anger: [
                    "\"Por cada minuto que estás enojado pierdes sesenta segundos de felicidad.\" - Ralph Waldo Emerson",
                    "\"El mejor luchador nunca está enojado.\" - Lao Tzu",
                    "\"Aferrarse a la ira es como beber veneno esperando que el otro muera.\" - Buddha"
                ],
                .fear: [
                    "\"El miedo es tan profundo como la mente lo permite.\" - Proverbio Japonés",
                    "\"El coraje no es la ausencia de miedo, sino el triunfo sobre él.\" - Nelson Mandela",
                    "\"Lo único que debemos temer es al miedo mismo.\" - Franklin D. Roosevelt"
                ],
                .sadness: [
                    "\"Todo hombre tiene sus penas secretas que el mundo desconoce.\" - Henry Wadsworth Longfellow",
                    "\"Las lágrimas son palabras que necesitan ser escritas.\" - Paulo Coelho",
                    "\"La forma en que funciona la tristeza es uno de los extraños enigmas del mundo.\" - Lemony Snicket"
                ],
                .surprise: [
                    "\"La vida está llena de sorpresas y serendipias.\" - Janette Rallison",
                    "\"Espera lo inesperado y créelo cuando suceda.\" - Terry Pratchett",
                    "\"El arte de la vida es un constante reajuste a nuestro entorno.\" - Kakuzo Okakura"
                ],
                .disgust: [
                    "\"Confía en tus instintos. La intuición no miente.\" - Oprah Winfrey",
                    "\"Escucha tu instinto. Sabe lo que es correcto.\" - Desconocido",
                    "\"Tus valores son tu brújula en la vida.\" - Desconocido"
                ],
                .anticipation: [
                    "\"El futuro pertenece a quienes creen en la belleza de sus sueños.\" - Eleanor Roosevelt",
                    "\"La esperanza es poder ver que hay luz a pesar de toda la oscuridad.\" - Desmond Tutu",
                    "\"La mejor manera de predecir el futuro es crearlo.\" - Abraham Lincoln"
                ],
                .trust: [
                    "\"El amor y la compasión son necesidades, no lujos.\" - Dalai Lama",
                    "\"La confianza es el pegamento de la vida.\" - Stephen Covey",
                    "\"Donde hay amor hay vida.\" - Mahatma Gandhi"
                ]
            ],
            "fr": [
                .joy: [
                    "\"Le bonheur n'est pas quelque chose de tout fait. Il vient de vos propres actions.\" - Dalai Lama",
                    "\"Le but de notre vie est d'être heureux.\" - Dalai Lama",
                    "\"La joie est la forme la plus simple de gratitude.\" - Karl Barth"
                ],
                .anger: [
                    "\"Pour chaque minute où vous êtes en colère, vous perdez soixante secondes de bonheur.\" - Ralph Waldo Emerson",
                    "\"Le meilleur combattant n'est jamais en colère.\" - Lao Tzu",
                    "\"S'accrocher à la colère, c'est comme boire du poison en espérant que l'autre meure.\" - Buddha"
                ],
                .fear: [
                    "\"La peur n'est aussi profonde que l'esprit le permet.\" - Proverbe Japonais",
                    "\"Le courage n'est pas l'absence de peur, mais le triomphe sur elle.\" - Nelson Mandela",
                    "\"La seule chose que nous devons craindre est la peur elle-même.\" - Franklin D. Roosevelt"
                ],
                .sadness: [
                    "\"Chaque homme a ses chagrins secrets que le monde ne connaît pas.\" - Henry Wadsworth Longfellow",
                    "\"Les larmes sont des mots qui doivent être écrits.\" - Paulo Coelho",
                    "\"La façon dont la tristesse fonctionne est l'une des étranges énigmes du monde.\" - Lemony Snicket"
                ],
                .surprise: [
                    "\"La vie est pleine de surprises et de sérendipité.\" - Janette Rallison",
                    "\"Attendez-vous à l'inattendu et croyez-y quand cela se produit.\" - Terry Pratchett",
                    "\"L'art de la vie est un ajustement constant à notre environnement.\" - Kakuzo Okakura"
                ],
                .disgust: [
                    "\"Faites confiance à vos instincts. L'intuition ne ment pas.\" - Oprah Winfrey",
                    "\"Écoutez votre instinct. Il sait ce qui est juste.\" - Inconnu",
                    "\"Vos valeurs sont votre boussole dans la vie.\" - Inconnu"
                ],
                .anticipation: [
                    "\"L'avenir appartient à ceux qui croient en la beauté de leurs rêves.\" - Eleanor Roosevelt",
                    "\"L'espoir est de pouvoir voir qu'il y a de la lumière malgré toute l'obscurité.\" - Desmond Tutu",
                    "\"La meilleure façon de prédire l'avenir est de le créer.\" - Abraham Lincoln"
                ],
                .trust: [
                    "\"L'amour et la compassion sont des nécessités, pas des luxes.\" - Dalai Lama",
                    "\"La confiance est la colle de la vie.\" - Stephen Covey",
                    "\"Là où il y a de l'amour, il y a de la vie.\" - Mahatma Gandhi"
                ]
            ],
            "de": [
                .joy: [
                    "\"Glück ist nichts Fertiges. Es kommt von deinen eigenen Handlungen.\" - Dalai Lama",
                    "\"Der Zweck unseres Lebens ist es, glücklich zu sein.\" - Dalai Lama",
                    "\"Freude ist die einfachste Form der Dankbarkeit.\" - Karl Barth"
                ],
                .anger: [
                    "\"Für jede Minute, die du wütend bist, verlierst du sechzig Sekunden Glück.\" - Ralph Waldo Emerson",
                    "\"Der beste Kämpfer ist nie wütend.\" - Lao Tzu",
                    "\"An Wut festzuhalten ist wie Gift zu trinken und zu erwarten, dass der andere stirbt.\" - Buddha"
                ],
                .fear: [
                    "\"Angst ist nur so tief, wie der Verstand es zulässt.\" - Japanisches Sprichwort",
                    "\"Mut ist nicht die Abwesenheit von Angst, sondern der Triumph über sie.\" - Nelson Mandela",
                    "\"Das Einzige, was wir fürchten müssen, ist die Angst selbst.\" - Franklin D. Roosevelt"
                ],
                .sadness: [
                    "\"Jeder Mensch hat seine geheimen Sorgen, die die Welt nicht kennt.\" - Henry Wadsworth Longfellow",
                    "\"Tränen sind Worte, die geschrieben werden müssen.\" - Paulo Coelho",
                    "\"Die Art, wie Traurigkeit funktioniert, ist eines der seltsamen Rätsel der Welt.\" - Lemony Snicket"
                ],
                .surprise: [
                    "\"Das Leben ist voller Überraschungen und Serendipität.\" - Janette Rallison",
                    "\"Erwarte das Unerwartete und glaube daran, wenn es passiert.\" - Terry Pratchett",
                    "\"Die Kunst des Lebens ist eine ständige Anpassung an unsere Umgebung.\" - Kakuzo Okakura"
                ],
                .disgust: [
                    "\"Vertraue deinen Instinkten. Intuition lügt nicht.\" - Oprah Winfrey",
                    "\"Höre auf dein Bauchgefühl. Es weiß, was richtig ist.\" - Unbekannt",
                    "\"Deine Werte sind dein Kompass im Leben.\" - Unbekannt"
                ],
                .anticipation: [
                    "\"Die Zukunft gehört denen, die an die Schönheit ihrer Träume glauben.\" - Eleanor Roosevelt",
                    "\"Hoffnung bedeutet, sehen zu können, dass es Licht gibt trotz all der Dunkelheit.\" - Desmond Tutu",
                    "\"Der beste Weg, die Zukunft vorherzusagen, ist, sie zu erschaffen.\" - Abraham Lincoln"
                ],
                .trust: [
                    "\"Liebe und Mitgefühl sind Notwendigkeiten, keine Luxusgüter.\" - Dalai Lama",
                    "\"Vertrauen ist der Klebstoff des Lebens.\" - Stephen Covey",
                    "\"Wo Liebe ist, ist Leben.\" - Mahatma Gandhi"
                ]
            ],
            "pt": [
                .joy: [
                    "\"A felicidade não é algo pronto. Vem de suas próprias ações.\" - Dalai Lama",
                    "\"O propósito de nossas vidas é ser feliz.\" - Dalai Lama",
                    "\"A alegria é a forma mais simples de gratidão.\" - Karl Barth"
                ],
                .anger: [
                    "\"Para cada minuto que você está com raiva, perde sessenta segundos de felicidade.\" - Ralph Waldo Emerson",
                    "\"O melhor lutador nunca está com raiva.\" - Lao Tzu",
                    "\"Segurar a raiva é como beber veneno esperando que o outro morra.\" - Buddha"
                ],
                .fear: [
                    "\"O medo é tão profundo quanto a mente permite.\" - Provérbio Japonês",
                    "\"Coragem não é a ausência de medo, mas o triunfo sobre ele.\" - Nelson Mandela",
                    "\"A única coisa que devemos temer é o próprio medo.\" - Franklin D. Roosevelt"
                ],
                .sadness: [
                    "\"Todo homem tem suas tristezas secretas que o mundo não conhece.\" - Henry Wadsworth Longfellow",
                    "\"Lágrimas são palavras que precisam ser escritas.\" - Paulo Coelho",
                    "\"A forma como a tristeza funciona é um dos estranhos enigmas do mundo.\" - Lemony Snicket"
                ],
                .surprise: [
                    "\"A vida está cheia de surpresas e serendipidade.\" - Janette Rallison",
                    "\"Espere o inesperado e acredite quando acontecer.\" - Terry Pratchett",
                    "\"A arte da vida é um reajuste constante ao nosso ambiente.\" - Kakuzo Okakura"
                ],
                .disgust: [
                    "\"Confie em seus instintos. A intuição não mente.\" - Oprah Winfrey",
                    "\"Ouça seu instinto. Ele sabe o que é certo.\" - Desconhecido",
                    "\"Seus valores são sua bússola na vida.\" - Desconhecido"
                ],
                .anticipation: [
                    "\"O futuro pertence àqueles que acreditam na beleza de seus sonhos.\" - Eleanor Roosevelt",
                    "\"Esperança é ser capaz de ver que há luz apesar de toda a escuridão.\" - Desmond Tutu",
                    "\"A melhor maneira de prever o futuro é criá-lo.\" - Abraham Lincoln"
                ],
                .trust: [
                    "\"Amor e compaixão são necessidades, não luxos.\" - Dalai Lama",
                    "\"Confiança é a cola da vida.\" - Stephen Covey",
                    "\"Onde há amor há vida.\" - Mahatma Gandhi"
                ]
            ]
        ]
        
        // Get quotes for the current language, fallback to English if not available
        let quotes = localQuotes[lang] ?? localQuotes["en"]!
        return quotes[emotion]?.randomElement() ?? "\"Believe in yourself and all that you are.\" - Unknown"
    }
}

enum QuoteServiceError: Error {
    case invalidURL
    case serverError
    case decodingError
    case noQuoteFound
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .serverError:
            return "Server error"
        case .decodingError:
            return "Failed to decode response"
        case .noQuoteFound:
            return "No quote found"
        }
    }
}
