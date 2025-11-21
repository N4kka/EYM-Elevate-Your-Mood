import SwiftUI

struct EmotionDetailView: View {
    let entry: MoodEntry
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    @EnvironmentObject var moodService: MoodService
    @State private var showDeleteConfirmation = false
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    // Get localized emotion and sub-emotion names
    private var localizedDetails: (mainName: String, subNames: [String]) {
        moodService.getLocalizedMoodDetails(for: entry)
    }
    
    var body: some View {
        ZStack {
            Color(red: 207/255, green: 243/255, blue: 243/255)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: isIPad ? 40 : 30) {
                    Spacer()
                        .frame(height: isIPad ? 40 : 20)
                    
                    Text(entry.emotion.emoji)
                        .font(.system(size: isIPad ? 120 : 100))
                    
                    VStack(spacing: isIPad ? 15 : 10) {
                        Text(localizedDetails.mainName)
                            .font(.system(size: isIPad ? 40 : 32, weight: .bold))
                            .foregroundColor(.black)
                        
                        if !entry.subEmotions.isEmpty {
                            Text(localizedDetails.subNames.joined(separator: " • "))
                                .font(.system(size: isIPad ? 20 : 16))
                                .foregroundColor(.black.opacity(0.7))
                        }
                    }
                    
                    // Decode URL-encoded characters in quote
                    Text(entry.quote.removingPercentEncoding ?? entry.quote)
                        .font(.system(size: isIPad ? 24 : 20, weight: .medium))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(isIPad ? 40 : 30)
                        .frame(maxWidth: isIPad ? 700 : .infinity)
                        .background(Color.white)
                        .cornerRadius(isIPad ? 30 : 20)
                        .padding(.horizontal, isIPad ? 60 : 40)
                    
                    Spacer()
                        .frame(height: isIPad ? 40 : 20)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showDeleteConfirmation = true
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: isIPad ? 22 : 18))
                        .foregroundColor(.red)
                }
            }
        }
        .alert("emotionDetail.deleteMood".localized, isPresented: $showDeleteConfirmation) {
            Button("common.cancel".localized, role: .cancel) { }
            Button("emotionDetail.delete".localized, role: .destructive) {
                onDelete()
                dismiss()
            }
        } message: {
            Text("\("emotionList.deleteConfirm".localized) \(localizedDetails.mainName) \("emotionList.moodEntry".localized)")
        }
    }
}

#Preview {
    NavigationStack {
        EmotionDetailView(
            entry: MoodEntry(emotion: .joy, subEmotions: ["serenity", "contentment"], quote: "Keep spreading that positive energy!"),
            onDelete: {}
        )
    }
}
