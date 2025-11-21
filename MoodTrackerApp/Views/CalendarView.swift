import SwiftUI

enum CalendarViewType {
    case daily
    case weekly
    case monthly
}

struct CalendarView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    @EnvironmentObject var moodService: MoodService
    @State private var selectedViewType: CalendarViewType = .monthly
    @State private var currentDate = Date()
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 207/255, green: 243/255, blue: 243/255)
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: isIPad ? 30 : 20) {
                        // Title
                        Text("calendar.title".localized)
                            .font(.system(size: isIPad ? 42 : 34, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, isIPad ? 60 : 20)
                            .padding(.top, isIPad ? 40 : 20)
                        
                        Picker("View Type", selection: $selectedViewType) {
                            Text("calendar.daily".localized).tag(CalendarViewType.daily)
                            Text("calendar.weekly".localized).tag(CalendarViewType.weekly)
                            Text("calendar.monthly".localized).tag(CalendarViewType.monthly)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, isIPad ? 60 : 20)
                
                        switch selectedViewType {
                        case .daily:
                            DailyCalendarView(date: currentDate, entries: moodService.moods, isIPad: isIPad)
                        case .weekly:
                            WeeklyCalendarView(date: currentDate, entries: moodService.moods, isIPad: isIPad)
                        case .monthly:
                            MonthlyCalendarView(date: currentDate, entries: moodService.moods, isIPad: isIPad)
                        }
                    }
                    .padding(isIPad ? 40 : 20)
                    .frame(maxWidth: isIPad ? 900 : .infinity)
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationBarHidden(true)
    }
    .id(localizationManager.localeDidChange)
    }
}

struct MonthlyCalendarView: View {
    let date: Date
    let entries: [MoodEntry]
    let isIPad: Bool
    
    private let calendar = Calendar.current
    private var daysOfWeek: [String] {
        ["day.sun".localized, "day.mon".localized, "day.tue".localized, "day.wed".localized, "day.thu".localized, "day.fri".localized, "day.sat".localized]
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: date),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        
        var days: [Date?] = []
        var currentDate = monthFirstWeek.start
        
        while days.count < 42 {
            if calendar.isDate(currentDate, equalTo: date, toGranularity: .month) {
                days.append(currentDate)
            } else {
                days.append(nil)
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return days
    }
    
    var body: some View {
        VStack(spacing: isIPad ? 20 : 15) {
            Text(monthName)
                .font(.system(size: isIPad ? 32 : 24, weight: .bold))
                .foregroundColor(.black)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: isIPad ? 15 : 10) {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.system(size: isIPad ? 16 : 12, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                }
                
                ForEach(0..<daysInMonth.count, id: \.self) { index in
                    if let day = daysInMonth[index] {
                        CalendarDayCell(date: day, emotion: getEmotionForDate(day), isIPad: isIPad)
                    } else {
                        Color.clear
                            .frame(height: isIPad ? 70 : 50)
                    }
                }
            }
            .padding(isIPad ? 30 : 20)
            .background(Color.white.opacity(0.7))
            .cornerRadius(isIPad ? 30 : 20)
        }
    }
    
    private func getEmotionForDate(_ date: Date) -> Emotion? {
        let entriesForDate = entries.filter { entry in
            calendar.isDate(entry.date, inSameDayAs: date)
        }
        return entriesForDate.last?.emotion
    }
}

struct CalendarDayCell: View {
    let date: Date
    let emotion: Emotion?
    let isIPad: Bool
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: isIPad ? 6 : 4) {
            Text(dayNumber)
                .font(.system(size: isIPad ? 18 : 14, weight: isToday ? .bold : .regular))
                .foregroundColor(isToday ? .white : .black)
            
            if let emotion = emotion {
                Text(emotion.emoji)
                    .font(.system(size: isIPad ? 28 : 20))
            } else {
                Text("")
                    .font(.system(size: isIPad ? 28 : 20))
            }
        }
        .frame(height: isIPad ? 70 : 50)
        .frame(maxWidth: .infinity)
        .background(isToday ? Color.blue : Color.clear)
        .cornerRadius(isIPad ? 12 : 8)
    }
}

struct WeeklyCalendarView: View {
    let date: Date
    let entries: [MoodEntry]
    let isIPad: Bool
    
    private let calendar = Calendar.current
    
    private var weekDates: [Date] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) else {
            return []
        }
        
        var dates: [Date] = []
        var currentDate = weekInterval.start
        
        for _ in 0..<7 {
            dates.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return dates
    }
    
    private var weekRange: String {
        guard let firstDay = weekDates.first,
              let lastDay = weekDates.last else {
            return ""
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: firstDay)) - \(formatter.string(from: lastDay))"
    }
    
    var body: some View {
        VStack(spacing: isIPad ? 20 : 15) {
            Text(weekRange)
                .font(.system(size: isIPad ? 32 : 24, weight: .bold))
                .foregroundColor(.black)
            
            VStack(spacing: isIPad ? 15 : 10) {
                ForEach(weekDates, id: \.self) { date in
                    WeeklyDayRow(date: date, emotion: getEmotionForDate(date), isIPad: isIPad)
                }
            }
            .padding(isIPad ? 30 : 20)
            .background(Color.white.opacity(0.7))
            .cornerRadius(isIPad ? 30 : 20)
        }
    }
    
    private func getEmotionForDate(_ date: Date) -> Emotion? {
        let entriesForDate = entries.filter { entry in
            calendar.isDate(entry.date, inSameDayAs: date)
        }
        return entriesForDate.last?.emotion
    }
}

struct WeeklyDayRow: View {
    let date: Date
    let emotion: Emotion?
    let isIPad: Bool
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        HStack(spacing: isIPad ? 20 : 15) {
            VStack(alignment: .leading, spacing: isIPad ? 6 : 4) {
                Text(dayName)
                    .font(.system(size: isIPad ? 20 : 16, weight: .semibold))
                    .foregroundColor(isToday ? .blue : .black)
                
                Text(dayNumber)
                    .font(.system(size: isIPad ? 18 : 14))
                    .foregroundColor(.black.opacity(0.7))
            }
            
            Spacer()
            
            if let emotion = emotion {
                HStack(spacing: isIPad ? 12 : 8) {
                    Text(emotion.emoji)
                        .font(.system(size: isIPad ? 40 : 32))
                    
                    Text(emotion.rawValue)
                        .font(.system(size: isIPad ? 20 : 16, weight: .medium))
                        .foregroundColor(.black)
                }
            } else {
                Text("calendar.noMoodTracked".localized)
                    .font(.system(size: isIPad ? 18 : 14))
                    .foregroundColor(.black)
                    .italic()
            }
        }
        .padding(isIPad ? 20 : 15)
        .background(isToday ? Color.blue.opacity(0.1) : Color.white)
        .cornerRadius(isIPad ? 16 : 12)
    }
}

struct DailyCalendarView: View {
    let date: Date
    let entries: [MoodEntry]
    let isIPad: Bool
    
    private let calendar = Calendar.current
    
    private var todayFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private var todayEmotion: Emotion? {
        let entriesForDate = entries.filter { entry in
            calendar.isDate(entry.date, inSameDayAs: date)
        }
        return entriesForDate.last?.emotion
    }
    
    var body: some View {
        VStack(spacing: isIPad ? 30 : 20) {
            Text(todayFormatted)
                .font(.system(size: isIPad ? 32 : 24, weight: .bold))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
            
            VStack(spacing: isIPad ? 40 : 30) {
                if let emotion = todayEmotion {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: isIPad ? 200 : 150, height: isIPad ? 200 : 150)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        
                        Text(emotion.emoji)
                            .font(.system(size: isIPad ? 120 : 100))
                    }
                    
                    Text(emotion.rawValue)
                        .font(.system(size: isIPad ? 40 : 32, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("\("calendar.youFelt".localized) \(emotion.rawValue.lowercased()) \("calendar.today".localized)")
                        .font(.system(size: isIPad ? 22 : 18))
                        .foregroundColor(.black.opacity(0.7))
                } else {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: isIPad ? 200 : 150, height: isIPad ? 200 : 150)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: isIPad ? 90 : 70))
                            .foregroundColor(.black)
                    }
                    
                    Text("calendar.noMoodTracked".localized)
                        .font(.system(size: isIPad ? 32 : 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("calendar.trackEmotions".localized)
                        .font(.system(size: isIPad ? 20 : 16))
                        .foregroundColor(.black)
                }
            }
            .padding(isIPad ? 60 : 40)
            .background(Color.white.opacity(0.7))
            .cornerRadius(isIPad ? 30 : 20)
        }
    }
}

#Preview {
    CalendarView()
}
