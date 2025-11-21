import SwiftUI

struct SettingsView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @AppStorage("reminderHour") private var reminderHour: Int = 21
    @AppStorage("reminderMinute") private var reminderMinute: Int = 0
    @State private var showTimePicker = false
    @State private var reminderTime: Date = Date()
    @State private var showLanguageSelector = false
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        ZStack {
            Color(red: 207/255, green: 243/255, blue: 243/255)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: isIPad ? 30 : 20) {
                    Text("settings.title".localized)
                        .font(.system(size: isIPad ? 42 : 34, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, isIPad ? 0 : 20)
                        .padding(.top, isIPad ? 40 : 20)
                    
                    VStack(spacing: isIPad ? 16 : 12) {
                            SettingsRow(
                                icon: "globe",
                                title: "settings.language".localized,
                                isIPad: isIPad,
                                trailing: {
                                    Button(action: {
                                        showLanguageSelector = true
                                    }) {
                                        HStack(spacing: 8) {
                                            Text(localizationManager.currentLanguage.flag)
                                                .font(.system(size: isIPad ? 22 : 18))
                                            Text(localizationManager.currentLanguage.nativeName)
                                                .font(.system(size: isIPad ? 18 : 16, weight: .medium))
                                                .foregroundColor(.black)
                                        }
                                    }
                                }
                            )
                            
                            SettingsRow(
                                icon: "bell.fill",
                                title: "settings.notifications".localized,
                                isIPad: isIPad,
                                trailing: {
                                    Toggle("", isOn: $notificationsEnabled)
                                        .tint(Color(red: 0.0, green: 0.9, blue: 0.8))
                                        .onChange(of: notificationsEnabled) { oldValue, newValue in
                                            if newValue {
                                                requestNotificationPermission()
                                            } else {
                                                cancelNotifications()
                                            }
                                        }
                                }
                            )
                            
                            if notificationsEnabled {
                                SettingsRow(
                                    icon: "clock.fill",
                                    title: "settings.reminderTime".localized,
                                    isIPad: isIPad,
                                    trailing: {
                                        Button(action: {
                                            showTimePicker.toggle()
                                        }) {
                                            Text(timeString(from: reminderTime))
                                                .font(.system(size: isIPad ? 18 : 16, weight: .medium))
                                                .foregroundColor(Color(red: 0.0, green: 0.9, blue: 0.8))
                                        }
                                    }
                                )
                                
                                if showTimePicker {
                                    VStack(spacing: 12) {
                                        DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                                            .datePickerStyle(.wheel)
                                            .labelsHidden()
                                            .onChange(of: reminderTime) { oldValue, newValue in
                                                let calendar = Calendar.current
                                                reminderHour = calendar.component(.hour, from: newValue)
                                                reminderMinute = calendar.component(.minute, from: newValue)
                                                scheduleNotification()
                                            }
                                    }
                                    .padding()
                                    .background(Color.black.opacity(0.3))
                                    .cornerRadius(isIPad ? 20 : 16)
                                }
                            }
                            
                            Button {
                                if let url = URL(string: "https://boostyourmood.netlify.app/privacy") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                SettingsRow(
                                    icon: "lock.shield.fill",
                                    title: "settings.privacyPolicy".localized,
                                    isIPad: isIPad,
                                    trailing: {
                                        Image(systemName: "arrow.up.right")
                                            .foregroundColor(.black)
                                            .font(.system(size: isIPad ? 20 : 16, weight: .semibold))
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, isIPad ? 40 : 20)
                        .frame(maxWidth: isIPad ? 800 : .infinity)
                        .frame(maxWidth: .infinity)
                    
                    Spacer()
                }
            }
        }
        .onAppear {
            updateReminderTime()
        }
        .sheet(isPresented: $showLanguageSelector) {
            LanguageSelectorView()
        }
    }
    
    private func updateReminderTime() {
        var components = DateComponents()
        components.hour = reminderHour
        components.minute = reminderMinute
        reminderTime = Calendar.current.date(from: components) ?? Date()
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    self.scheduleNotification()
                }
            } else {
                DispatchQueue.main.async {
                    notificationsEnabled = false
                }
            }
        }
    }
    
    private func scheduleNotification() {
        var components = DateComponents()
        components.hour = reminderHour
        components.minute = reminderMinute
        let time = Calendar.current.date(from: components) ?? Date()
        NotificationManager.shared.scheduleDailyNotification(at: time)
    }
    
    private func cancelNotifications() {
        NotificationManager.shared.cancelAllNotifications()
    }
}

struct SettingsRow<Content: View>: View {
    let icon: String
    let title: String
    let isIPad: Bool
    let trailing: () -> Content
    
    var body: some View {
        HStack(spacing: isIPad ? 20 : 16) {
            Image(systemName: icon)
                .font(.system(size: isIPad ? 26 : 22))
                .foregroundColor(Color(red: 0.0, green: 0.9, blue: 0.8))
                .frame(width: isIPad ? 40 : 32)
            
            Text(title)
                .font(.system(size: isIPad ? 20 : 17, weight: .medium))
                .foregroundColor(.black)
            
            Spacer()
            
            trailing()
        }
        .padding(.vertical, isIPad ? 20 : 16)
        .padding(.horizontal, isIPad ? 24 : 20)
        .background(Color.white.opacity(0.7))
        .cornerRadius(isIPad ? 20 : 16)
    }
}

#Preview {
    SettingsView()
}
