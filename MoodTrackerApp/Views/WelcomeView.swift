import SwiftUI

struct WelcomeView: View {
    @StateObject private var localizationManager = LocalizationManager.shared
    @State private var navigateToHome = false
    
    var body: some View {
        NavigationStack {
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
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Text("welcome.title".localized)
                            .font(.system(size: 28, weight: .semibold))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.black)
                            .padding(.horizontal, 40)
                        
                        Image(systemName: "face.smiling.inverse")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .foregroundColor(Color(red: 0.0, green: 0.9, blue: 0.8))
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 30) {
                        Text("welcome.subtitle".localized)
                            .font(.system(size: 18, weight: .regular))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.black.opacity(0.7))
                            .padding(.horizontal, 40)
                        
                        Button(action: {
                            navigateToHome = true
                        }) {
                            Text("welcome.getStarted".localized)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color(red: 0.0, green: 0.9, blue: 0.8))
                                .cornerRadius(28)
                        }
                        .padding(.horizontal, 40)
                        .padding(.bottom, 50)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToHome) {
                HomeView()
            }
            .id(localizationManager.localeDidChange)
        }
    }
}

#Preview {
    WelcomeView()
}
