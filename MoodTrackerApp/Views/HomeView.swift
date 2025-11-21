import SwiftUI

struct HomeView: View {
    @StateObject private var localizationManager = LocalizationManager.shared
    @State private var showAddEmotion = false
    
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
            
            VStack(spacing: 40) {
                Spacer()
                
                VStack(spacing: 20) {
                    Text("home.title".localized)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text("home.subtitle".localized)
                        .font(.system(size: 16))
                        .foregroundColor(.black.opacity(0.7))
                }
                
                Button(action: {
                    showAddEmotion = true
                }) {
                    Text("home.addMood".localized)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 200, height: 56)
                        .background(Color(red: 0.0, green: 0.9, blue: 0.8))
                        .cornerRadius(28)
                }
                
                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .id(localizationManager.localeDidChange)
        .sheet(isPresented: $showAddEmotion) {
            AddEmotionView(onSave: { emotion, subEmotions, quote in
                showAddEmotion = false
                MoodService.shared.addMood(emotion: emotion, subEmotionKeys: subEmotions, quote: quote)
                NotificationManager.shared.scheduleDailyNotification()
            })
        }
    }
    

}

#Preview {
    NavigationStack {
        HomeView()
    }
}
