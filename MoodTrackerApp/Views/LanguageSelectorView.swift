import SwiftUI

struct LanguageSelectorView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var localizationManager = LocalizationManager.shared
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        ZStack {
            Color(red: 207/255, green: 243/255, blue: 243/255)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("settings.selectLanguage".localized)
                        .font(.system(size: isIPad ? 28 : 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: isIPad ? 32 : 28))
                            .foregroundColor(.black.opacity(0.3))
                    }
                }
                .padding(.horizontal, isIPad ? 40 : 20)
                .padding(.vertical, isIPad ? 30 : 20)
                
                // Languages List
                ScrollView {
                    VStack(spacing: isIPad ? 12 : 10) {
                        ForEach(Language.all) { language in
                            Button {
                                localizationManager.setLanguage(language)
                                // Don't dismiss - stay on settings
                            } label: {
                                HStack(spacing: isIPad ? 16 : 12) {
                                    Text(language.flag)
                                        .font(.system(size: isIPad ? 36 : 28))
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(language.nativeName)
                                            .font(.system(size: isIPad ? 20 : 17, weight: .semibold))
                                            .foregroundColor(.black)
                                        
                                        if language.id != "en" {
                                            Text(language.name)
                                                .font(.system(size: isIPad ? 16 : 14))
                                                .foregroundColor(.black.opacity(0.6))
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    if language.id == localizationManager.currentLanguage.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: isIPad ? 28 : 24))
                                            .foregroundColor(Color(red: 0.0, green: 0.9, blue: 0.8))
                                    }
                                }
                                .padding(isIPad ? 20 : 16)
                                .background(Color.white.opacity(0.7))
                                .cornerRadius(isIPad ? 20 : 16)
                            }
                        }
                    }
                    .padding(.horizontal, isIPad ? 40 : 20)
                    .padding(.bottom, isIPad ? 30 : 20)
                }
            }
        }
    }
}
