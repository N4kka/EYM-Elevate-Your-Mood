import SwiftUI

struct LanguageSelectorButton: View {
    @StateObject private var localizationManager = LocalizationManager.shared
    @State private var showLanguageSelector = false
    
    var body: some View {
        Button(action: {
            showLanguageSelector = true
        }) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 50, height: 50)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                
                Text(localizationManager.currentLanguage.flag)
                    .font(.system(size: 28))
            }
        }
        .sheet(isPresented: $showLanguageSelector) {
            LanguageSelectorView()
        }
    }
}
