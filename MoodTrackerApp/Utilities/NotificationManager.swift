import UserNotifications
import SwiftUI
import Combine

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Error requesting notification permission: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleDailyNotification(at time: Date = Date()) {
        cancelAllNotifications()
        
        let calendar = Calendar.current
        var dateComponents = DateComponents()
        dateComponents.hour = calendar.component(.hour, from: time)
        dateComponents.minute = calendar.component(.minute, from: time)
        
        let content = UNMutableNotificationContent()
        content.title = "Time to track your mood!"
        content.body = "How did you feel today? Add your daily mood entry."
        content.sound = .default
        content.categoryIdentifier = "MOOD_REMINDER"
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyMoodReminder", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                let timeFormatter = DateFormatter()
                timeFormatter.timeStyle = .short
                print("Daily notification scheduled for \(timeFormatter.string(from: time))")
            }
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyMoodReminder"])
        print("All notifications cancelled")
    }
    
    func hasMoodEntryForToday() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: "moodEntries"),
              let entries = try? JSONDecoder().decode([MoodEntry].self, from: data) else {
            return false
        }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return entries.contains { entry in
            calendar.isDate(entry.date, inSameDayAs: today)
        }
    }
}
