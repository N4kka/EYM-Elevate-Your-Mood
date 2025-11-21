import SwiftUI

struct MainTabView: View {
    @StateObject private var localizationManager = LocalizationManager.shared
    
    var body: some View {
        TabView {
            NavigationStack {
                EmotionListView()
            }
                .tabItem {
                    Label {
                        Text("tab.myMoods".localized)
                    } icon: {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 24))
                    }
                }
            
            CalendarView() // Already has NavigationStack inside
                .tabItem {
                    Label {
                        Text("tab.calendar".localized)
                    } icon: {
                        Image(systemName: "calendar")
                            .font(.system(size: 24))
                    }
                }
            
            SettingsView()
                .tabItem {
                    Label {
                        Text("tab.other".localized)
                    } icon: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 24))
                    }
                }
        }
        .tint(Color(red: 0.0, green: 0.9, blue: 0.8))
        .id(localizationManager.localeDidChange) // Force refresh when language changes
    }
}

#Preview {
    MainTabView()
}
