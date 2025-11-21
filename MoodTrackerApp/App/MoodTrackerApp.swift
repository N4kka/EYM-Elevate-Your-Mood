import SwiftUI

@main
struct MoodTrackerApp: App {
    @StateObject private var moodService = MoodService.shared
    @Environment(\.scenePhase) private var scenePhase
    
    init() {
        NotificationManager.shared.requestAuthorization()
    }
    
    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(moodService)
                .onChange(of: scenePhase) { oldPhase, newPhase in
                    if newPhase == .active {
                        // Generate daily quote when app becomes active
                        moodService.generateDailyQuoteIfNeeded()
                    }
                }
        }
    }
}
