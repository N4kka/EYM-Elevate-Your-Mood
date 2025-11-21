import SwiftUI

struct AddEmotionView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    @State private var selectedEmotion: Emotion?
    @State private var navigateToSubEmotions = false
    let onSave: (Emotion, [String], String) -> Void
    
    private var adaptiveColumns: [GridItem] {
        let columnCount = 4 // Forced 4 columns for 3x4 grid (12 emotions total)
        return Array(repeating: GridItem(.flexible(), spacing: 20), count: columnCount)
    }
    
    private var titleSize: CGFloat {
        horizontalSizeClass == .regular ? 36 : 28
    }
    
    private var subtitleSize: CGFloat {
        horizontalSizeClass == .regular ? 20 : 16
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 207/255, green: 243/255, blue: 243/255)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 40) {
                        VStack(spacing: 20) {
                            Text("addEmotion.title".localized)
                                .font(.system(size: titleSize, weight: .semibold))
                                .foregroundColor(.black)
                            
                            Text("addEmotion.subtitle".localized)
                                .font(.system(size: subtitleSize))
                                .foregroundColor(.black)
                        }
                        .padding(.top, 40)
                        
                        LazyVGrid(columns: adaptiveColumns, spacing: 20) {
                            ForEach(Emotion.allCases, id: \.self) { emotion in
                                EmotionGridButton(
                                    emotion: emotion,
                                    isSelected: selectedEmotion == emotion,
                                    isIPad: horizontalSizeClass == .regular
                                ) {
                                    selectedEmotion = emotion
                                }
                            }
                        }
                        // Adjusted padding to allow space for the 4-column grid
                        .padding(.horizontal, horizontalSizeClass == .regular ? 40 : 20)
                        
                        Text("addEmotion.selectMood".localized)
                            .font(.system(size: horizontalSizeClass == .regular ? 18 : 14))
                            .foregroundColor(.black)
                            .italic()
                            .padding(.horizontal, 40)
                        
                        Button(action: {
                            navigateToSubEmotions = true
                        }) {
                            Text("addEmotion.continue".localized)
                                .font(.system(size: horizontalSizeClass == .regular ? 22 : 18, weight: .semibold))
                                .foregroundColor(selectedEmotion != nil ? .black : .gray)
                                .frame(width: horizontalSizeClass == .regular ? 300 : 200, height: horizontalSizeClass == .regular ? 64 : 56)
                                .background(selectedEmotion != nil ? Color(red: 0.0, green: 0.9, blue: 0.8) : Color.gray.opacity(0.3))
                                .cornerRadius(horizontalSizeClass == .regular ? 32 : 28)
                        }
                        .disabled(selectedEmotion == nil)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("addEmotion.newMood".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color(red: 207/255, green: 243/255, blue: 243/255), for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .navigationDestination(isPresented: $navigateToSubEmotions) {
                if let emotion = selectedEmotion {
                    // Note: SubEmotionSelectionView is not provided, assuming it will handle the 10 sub-emotions based on the Emotion enum change.
                    SubEmotionSelectionView(emotion: emotion, onSave: { emotion, subEmotions, quote in
                        onSave(emotion, subEmotions, quote)
                    })
                }
            }
        }
    }
}

// EmotionGridButton remains unchanged as the size adaptation is in the parent view.
struct EmotionGridButton: View {
    let emotion: Emotion
    let isSelected: Bool
    let isIPad: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: isIPad ? 12 : 8) {
                Text(emotion.emoji)
                    .font(.system(size: isIPad ? 50 : 40))
                
                Text(emotion.localizedName)
                    .font(.system(size: isIPad ? 14 : 12, weight: .semibold))
                    .foregroundColor(.black)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: isIPad ? 120 : 100)
            .background(emotion.color)
            .cornerRadius(isIPad ? 20 : 15)
            .overlay(
                RoundedRectangle(cornerRadius: isIPad ? 20 : 15)
                    .stroke(isSelected ? Color.black : Color.clear, lineWidth: isIPad ? 4 : 3)
            )
        }
    }
}

#Preview {
    AddEmotionView(onSave: { _, _, _ in })
}
