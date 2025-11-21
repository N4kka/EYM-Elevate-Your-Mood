import SwiftUI

struct EmotionListView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var localizationManager = LocalizationManager.shared
    
    // Inject the MoodService as an EnvironmentObject
    @EnvironmentObject var moodService: MoodService
    @State private var showAddEmotion = false
    @State private var entryToDelete: MoodEntry?
    @State private var showDeleteConfirmation = false
    @State private var showNoMoodAlert = false
    @State private var hasCheckedForTodaysMood = false
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    private var columns: [GridItem] {
        if isIPad {
            return [GridItem(.flexible()), GridItem(.flexible())]
        } else {
            return [GridItem(.flexible())]
        }
    }
    
    var body: some View {
        ZStack {
            Color(red: 207/255, green: 243/255, blue: 243/255)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                    // Custom Title and Add Button
                    HStack {
                        Text("emotionList.title".localized)
                            .font(.system(size: isIPad ? 42 : 34, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {
                            showAddEmotion = true
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: isIPad ? 40 : 32))
                                .foregroundColor(Color(red: 0.0, green: 0.9, blue: 0.8))
                        }
                    }
                    .padding(.horizontal, isIPad ? 30 : 15)
                    .padding(.top, isIPad ? 40 : 20)
                    .padding(.bottom, isIPad ? 20 : 15)
                    
                    // Check moodService.moods instead of entries.isEmpty
                    if moodService.moods.isEmpty {
                        Spacer()
                        VStack(spacing: isIPad ? 30 : 20) {
                            Text("emotionList.noMoods".localized)
                                .font(.system(size: isIPad ? 26 : 20, weight: .medium))
                                .foregroundColor(.black)
                            
                            Text("emotionList.tapToAdd".localized)
                                .font(.system(size: isIPad ? 20 : 16))
                                .foregroundColor(.black)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            // Iterate over moodService.moods (sorted latest to oldest)
                            LazyVGrid(columns: columns, spacing: isIPad ? 20 : 15) {
                                ForEach(moodService.moods.sorted(by: { $0.date > $1.date })) { entry in
                                    NavigationLink(destination: EmotionDetailView(entry: entry, onDelete: {
                                        // Call moodService.deleteMood
                                        moodService.deleteMood(entry: entry)
                                    })) {
                                        EmotionRow(entry: entry, isIPad: isIPad)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            entryToDelete = entry
                                            showDeleteConfirmation = true
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(isIPad ? 30 : 15)
                        }
                }
            }
        }
        .navigationTitle("") // Empty title to avoid double navigation bars
        .id(localizationManager.localeDidChange)
        .onAppear {
            // Only check for mood if we haven't checked yet (avoid showing alert after just adding a mood)
            if !hasCheckedForTodaysMood {
                // Delay check to allow any pending mood saves to complete
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    checkMoodForToday()
                    hasCheckedForTodaysMood = true
                }
            }
        }
        .alert("emotionList.noMoodAlert".localized, isPresented: $showNoMoodAlert) {
            Button("emotionList.addMood".localized) {
                showAddEmotion = true
            }
            Button("common.cancel".localized, role: .cancel) { }
        } message: {
            Text("emotionList.noMoodMessage".localized)
        }
        .sheet(isPresented: $showAddEmotion) {
            AddEmotionView(onSave: { emotion, subEmotions, quote in
                showAddEmotion = false
                // Use moodService.addMood with the quote from QuoteView
                MoodService.shared.addMood(emotion: emotion, subEmotionKeys: subEmotions, quote: quote)
                NotificationManager.shared.scheduleDailyNotification()
            })
        }
        .alert("emotionList.deleteMood".localized, isPresented: $showDeleteConfirmation, presenting: entryToDelete) { entry in
            Button("common.cancel".localized, role: .cancel) { }
            Button("emotionList.delete".localized, role: .destructive) {
                // Call moodService.deleteMood
                moodService.deleteMood(entry: entry)
            }
        } message: { entry in
            Text("\("emotionList.deleteConfirm".localized) \(entry.emotion.rawValue) \("emotionList.moodEntry".localized)")
        }
    }
    
    // Use the MoodService's hasMoodEntryForToday function
    private func checkMoodForToday() {
        if !moodService.hasMoodEntryForToday() {
            showNoMoodAlert = true
        }
    }
}

struct EmotionRow: View {
    @EnvironmentObject var moodService: MoodService // Access to localization helpers
    let entry: MoodEntry
    let isIPad: Bool
    
    // Get localized names once
    private var localizedDetails: (mainName: String, subNames: [String]) {
        moodService.getLocalizedMoodDetails(for: entry)
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy - HH:mm"
        return formatter.string(from: entry.date)
    }
    
    var body: some View {
        HStack(spacing: isIPad ? 20 : 15) {
            Text(entry.emotion.emoji)
                .font(.system(size: isIPad ? 60 : 50))
            
            VStack(alignment: .center, spacing: isIPad ? 8 : 6) {
                // Use localized main emotion name
                Text(localizedDetails.mainName)
                    .font(.system(size: isIPad ? 22 : 18, weight: .semibold))
                    .foregroundColor(.black)
                
                if !entry.subEmotions.isEmpty {
                    // Use localized sub-emotion names
                    Text(localizedDetails.subNames.joined(separator: " • "))
                        .font(.system(size: isIPad ? 14 : 12))
                        .foregroundColor(.black.opacity(0.7))
                }
                
                Text(formattedDate)
                    .font(.system(size: isIPad ? 13 : 11, weight: .medium))
                    .foregroundColor(.black.opacity(0.6))
                
                // Decode URL-encoded characters in quote
                Text(entry.quote.removingPercentEncoding ?? entry.quote)
                    .font(.system(size: isIPad ? 16 : 14))
                    .foregroundColor(.black.opacity(0.7))
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.black)
                .font(.system(size: isIPad ? 18 : 14))
        }
        .padding(isIPad ? 20 : 15)
        .background(Color.white)
        .cornerRadius(isIPad ? 20 : 15)
    }
}

#Preview {
    EmotionListView()
}
