import SwiftUI

struct QuoteView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    let emotion: Emotion
    let subEmotions: [String]
    let onSave: (Emotion, [String], String) -> Void
    
    @State private var currentQuote: String = ""
    @State private var isLoadingQuote: Bool = true
    @State private var navigateToList = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        ZStack {
            Color(red: 207/255, green: 243/255, blue: 243/255)
                .ignoresSafeArea()
            
            // Language Selector Button
            VStack {
                HStack {
                    Spacer()
                    LanguageSelectorButton()
                        .padding(.top, 50)
                        .padding(.trailing, 20)
                }
                Spacer()
            }
            .zIndex(1)
            
            ScrollView {
                VStack(spacing: isIPad ? 50 : 40) {
                    Spacer()
                        .frame(height: isIPad ? 60 : 40)
                    
                    VStack(spacing: isIPad ? 25 : 20) {
                        Text(emotion.emoji)
                            .font(.system(size: isIPad ? 90 : 70))
                        
                        Text(emotion.localizedName)
                            .font(.system(size: isIPad ? 36 : 28, weight: .semibold))
                            .foregroundColor(.black)
                        
                        if !subEmotions.isEmpty {
                            Text(subEmotions.map { subKey in
                                "emotionSub.\(emotion.rawValue).\(subKey)".localized.capitalized
                            }.joined(separator: " • "))
                                .font(.system(size: isIPad ? 20 : 16))
                                .foregroundColor(.black.opacity(0.7))
                        }
                    }
                    
                    ZStack {
                        if isLoadingQuote {
                            VStack(spacing: 15) {
                                ProgressView()
                                    .scaleEffect(1.5)
                                    .tint(Color(red: 0.0, green: 0.9, blue: 0.8))
                                
                                Text("Loading quote...")
                                    .font(.system(size: isIPad ? 16 : 14))
                                    .foregroundColor(.black.opacity(0.6))
                            }
                            .padding(isIPad ? 40 : 30)
                            .frame(maxWidth: isIPad ? 700 : .infinity, minHeight: isIPad ? 150 : 120)
                            .background(Color.white)
                            .cornerRadius(isIPad ? 30 : 20)
                        } else {
                            Text(currentQuote)
                                .font(.system(size: isIPad ? 22 : 18, weight: .medium))
                                .foregroundColor(.black)
                                .multilineTextAlignment(.center)
                                .padding(isIPad ? 40 : 30)
                                .frame(maxWidth: isIPad ? 700 : .infinity)
                                .background(Color.white)
                                .cornerRadius(isIPad ? 30 : 20)
                        }
                    }
                    .padding(.horizontal, isIPad ? 80 : 40)
                    
                    Button(action: {
                        hasCompletedOnboarding = true
                        onSave(emotion, subEmotions, currentQuote)
                    }) {
                        Text("quote.saveMood".localized)
                            .font(.system(size: isIPad ? 22 : 18, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: isIPad ? 300 : 200, height: isIPad ? 64 : 56)
                            .background(Color(red: 0.0, green: 0.9, blue: 0.8))
                            .cornerRadius(isIPad ? 32 : 28)
                    }
                    
                    Spacer()
                        .frame(height: isIPad ? 60 : 40)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .id(localizationManager.localeDidChange)
        .task {
            await fetchQuote()
        }
    }
    
    private func fetchQuote() async {
        isLoadingQuote = true
        currentQuote = await MoodService.shared.fetchQuoteWithRetry(for: emotion, subEmotions: subEmotions)
        isLoadingQuote = false
    }
}

#Preview {
    NavigationStack {
        QuoteView(emotion: .joy, subEmotions: ["serenity", "contentment"], onSave: { _, _, _ in })
    }
}
