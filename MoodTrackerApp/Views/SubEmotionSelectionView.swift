import SwiftUI

struct SubEmotionSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    let emotion: Emotion
    let onSave: (Emotion, [String], String) -> Void
    
    @State private var selectedSubEmotions: Set<String> = []
    @State private var navigateToQuote = false
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    // Helper to get the localization key prefix for sub-emotions (e.g., "emotionSub.trust")
    private var subEmotionKeyPrefix: String {
        // Uses the rawValue of the main emotion (e.g., "emotionSub.trust")
        return "emotionSub.\(emotion.rawValue)"
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 207/255, green: 243/255, blue: 243/255)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: isIPad ? 40 : 30) {
                        
                        VStack(spacing: 15) {
                            HStack(spacing: 15) {
                                Text(emotion.emoji)
                                    .font(.system(size: isIPad ? 40 : 32))
                                
                                // ✅ Uses the new localizedName property from the Emotion model
                                Text(emotion.localizedName)
                                    .font(.system(size: isIPad ? 40 : 32, weight: .bold))
                                    .foregroundColor(.black)
                            }
                            
                            Text("subEmotion.instruction".localized)
                                .font(.system(size: isIPad ? 20 : 16))
                                .foregroundColor(.black)
                        }
                        
                        VStack(spacing: isIPad ? 20 : 15) {
                            ForEach(emotion.subEmotions, id: \.self) { subEmotionKey in
                                SubEmotionButton(
                                    // ✅ Uses the full localization key to fetch the translated sub-emotion name
                                    text: "\(subEmotionKeyPrefix).\(subEmotionKey)".localized.capitalized,
                                    isSelected: selectedSubEmotions.contains(subEmotionKey),
                                    isDisabled: !selectedSubEmotions.contains(subEmotionKey) && selectedSubEmotions.count >= 3,
                                    isIPad: isIPad
                                ) {
                                    toggleSubEmotion(subEmotionKey)
                                }
                            }
                        }
                        .padding(.horizontal, isIPad ? 120 : 40)
                        .frame(maxWidth: isIPad ? 600 : .infinity)
                        
                        Text("\(selectedSubEmotions.count)/3 \("subEmotion.selected".localized)")
                            .font(.system(size: isIPad ? 18 : 14))
                            .foregroundColor(.black)
                        
                        Button(action: {
                            navigateToQuote = true
                        }) {
                            Text("subEmotion.continue".localized)
                                .font(.system(size: isIPad ? 22 : 18, weight: .semibold))
                                .foregroundColor(selectedSubEmotions.count == 3 ? .black : .gray)
                                .frame(width: isIPad ? 300 : 200, height: isIPad ? 64 : 56)
                                .background(selectedSubEmotions.count == 3 ? Color(red: 0.0, green: 0.9, blue: 0.8) : Color.gray.opacity(0.3))
                                .cornerRadius(isIPad ? 32 : 28)
                        }
                        .disabled(selectedSubEmotions.count != 3)
                        
                        Spacer()
                            .frame(height: isIPad ? 40 : 0)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: geometry.size.height)
                }
            }
        }
        .navigationTitle("subEmotion.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color(red: 207/255, green: 243/255, blue: 243/255), for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationDestination(isPresented: $navigateToQuote) {
            QuoteView(
                emotion: emotion,
                // The subEmotions stored in the array/set are now the localization keys
                subEmotions: Array(selectedSubEmotions),
                onSave: onSave
            )
        }
    }
    
    // The internal logic now tracks the raw string keys, not display names
    private func toggleSubEmotion(_ subEmotionKey: String) {
        if selectedSubEmotions.contains(subEmotionKey) {
            selectedSubEmotions.remove(subEmotionKey)
        } else if selectedSubEmotions.count < 3 {
            selectedSubEmotions.insert(subEmotionKey)
        }
    }
}

// This definition should be placed in the same file or imported scope
struct SubEmotionButton: View {
    let text: String
    let isSelected: Bool
    let isDisabled: Bool
    let isIPad: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: isIPad ? 18 : 16, weight: .medium))
                .foregroundColor(isDisabled ? .gray : isSelected ? .black : .black.opacity(0.8))
                .padding(.vertical, isIPad ? 16 : 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: isIPad ? 32 : 28)
                        // Background color depends on selection/disable state
                        .fill(isDisabled ? Color.gray.opacity(0.1) : isSelected ? Color(red: 0.0, green: 0.9, blue: 0.8) : Color.white)
                        // Border visibility depends on selection
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(.clear, lineWidth: isIPad ? 2 : 1.5)
                        )
                )
        }
        // Disable the button entirely if three emotions are already selected and this one isn't one of them
        .disabled(isDisabled)
    }
}
