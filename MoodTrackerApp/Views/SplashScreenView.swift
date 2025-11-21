import SwiftUI

struct SplashScreenView: View {
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some View {
        if isActive {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                WelcomeView()
            }
        } else {
            ZStack {
                Color(red: 207/255, green: 243/255, blue: 243/255)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(systemName: "face.smiling.inverse")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .foregroundColor(Color(red: 0.0, green: 0.9, blue: 0.8))
                    
                    Text("MoodTracker")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.black)
                }
                .scaleEffect(size)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.easeIn(duration: 1.2)) {
                        self.size = 0.9
                        self.opacity = 1.0
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation {
                            self.isActive = true
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    SplashScreenView()
}
