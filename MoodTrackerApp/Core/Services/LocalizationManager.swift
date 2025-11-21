import Foundation
import SwiftUI
import Combine

class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()
    
    @Published var currentLanguage: Language
    @Published var localeDidChange: Bool = false // Triggers refresh when locale changes
    
    private var localizations: [String: [String: String]] = [:]
    
    // Use UserDefaults directly to avoid @AppStorage initialization issues
    private var selectedLanguageCode: String {
        get { UserDefaults.standard.string(forKey: "selectedLanguageCode") ?? "en" }
        set { UserDefaults.standard.set(newValue, forKey: "selectedLanguageCode") }
    }
    
    private init() {
        // Initialize with saved values or device defaults
        let savedLanguageCode = UserDefaults.standard.string(forKey: "selectedLanguageCode")
        
        // If no saved preferences, detect from device locale
        let deviceLanguageCode: String
        
        if savedLanguageCode == nil {
            let locale = Locale.current
            deviceLanguageCode = locale.language.languageCode?.identifier ?? "en"
            
            // Save detected preference
            UserDefaults.standard.set(deviceLanguageCode, forKey: "selectedLanguageCode")
        } else {
            deviceLanguageCode = savedLanguageCode!
        }
        
        self.currentLanguage = Language.findByCode(deviceLanguageCode) ?? Language.all[0]
        
        loadLocalizations()
        
        print("🌍 Localization initialized: Language=\(currentLanguage.name)")
    }
    
    func setLanguage(_ language: Language) {
        currentLanguage = language
        selectedLanguageCode = language.id
        
        // Notify that locale changed to trigger content refresh
        localeDidChange.toggle()
        objectWillChange.send()
        
        print("🌍 Language changed to: \(language.name)")
    }
    
    func localized(_ key: String) -> String {
        return localizations[currentLanguage.id]?[key] ?? localizations["en"]?[key] ?? key
    }
    
    private func loadLocalizations() {
        // English
        localizations["en"] = [
            // Tab Bar
            "tab.myMoods": "My Moods",
            "tab.calendar": "Calendar",
            "tab.other": "Other",
            
            // Welcome
            "welcome.title": "Welcome to your mood tracker",
            "welcome.subtitle": "How do you feel today?\nTrack it easily",
            "welcome.getStarted": "Get Started",
            
            // Home
            "home.title": "How do you feel today?",
            "home.subtitle": "Track your emotions and get motivation",
            "home.addMood": "Add Mood",
            
            // Add Emotion
            "addEmotion.title": "How do you feel today?",
            "addEmotion.subtitle": "select your mood below",
            "addEmotion.selectMood": "Select a mood to continue",
            "addEmotion.continue": "Continue",
            "addEmotion.cancel": "Cancel",
            "addEmotion.newMood": "Add New Mood",
            
            // Sub Emotion Selection
            "subEmotion.title": "Refine Your Mood",
            "subEmotion.instruction": "Select up to 3 feelings",
            "subEmotion.selected": "selected",
            "subEmotion.continue": "Continue",
            
            // Quote
            "quote.saveMood": "Save Mood",
            
            // Emotion List
            "emotionList.title": "My Moods",
            "emotionList.noMoods": "No moods tracked yet",
            "emotionList.tapToAdd": "Tap + to add your first mood",
            "emotionList.delete": "Delete",
            "emotionList.deleteMood": "Delete Mood",
            "emotionList.deleteConfirm": "Are you sure you want to delete this",
            "emotionList.moodEntry": "mood entry?",
            "emotionList.noMoodAlert": "No mood added today",
            "emotionList.noMoodMessage": "No mood has been added for today. Would you like to add a new mood?",
            "emotionList.addMood": "Add Mood",
            
            // Emotion Detail
            "emotionDetail.delete": "Delete",
            "emotionDetail.deleteMood": "Delete Mood",
            
            // Calendar
            "calendar.title": "Your Emotions Calendar",
            "calendar.daily": "Daily",
            "calendar.weekly": "Weekly",
            "calendar.monthly": "Monthly",
            "calendar.noMoodTracked": "No mood tracked",
            "calendar.trackEmotions": "Track your emotions to see them here",
            "calendar.youFelt": "You felt",
            "calendar.today": "today",
            
            // Days of Week
            "day.sun": "Sun",
            "day.mon": "Mon",
            "day.tue": "Tue",
            "day.wed": "Wed",
            "day.thu": "Thu",
            "day.fri": "Fri",
            "day.sat": "Sat",
            "day.sunday": "Sunday",
            "day.monday": "Monday",
            "day.tuesday": "Tuesday",
            "day.wednesday": "Wednesday",
            "day.thursday": "Thursday",
            "day.friday": "Friday",
            "day.saturday": "Saturday",
            
            // Settings
            "settings.title": "Settings",
            "settings.notifications": "Notifications",
            "settings.reminderTime": "Reminder Time",
            "settings.privacyPolicy": "Privacy Policy",
            "settings.language": "Language",
            "settings.selectLanguage": "Select Language",
            
            // Emotions
            "emotion.joy": "Joyful",
            "emotion.sadness": "Sad",
            "emotion.anger": "Angry",
            "emotion.fear": "Afraid",
            "emotion.love": "Loving",
            "emotion.surprise": "Surprised",
            "emotion.disgust": "Disgusted",
            "emotion.anticipation": "Hopeful",
            "emotion.trust": "Trusting",

            // Sub Emotions
            "emotionSub.joy.serenity": "Serene",
            "emotionSub.joy.contentment": "Content",
            "emotionSub.joy.pleasure": "Pleased",
            "emotionSub.joy.cheerfulness": "Cheerful",
            "emotionSub.joy.pride": "Proud",
            "emotionSub.joy.ecstasy": "Ecstatic",
            "emotionSub.joy.gratification": "Gratified",
            "emotionSub.joy.optimism": "Optimistic",

            "emotionSub.anger.irritation": "Irritated",
            "emotionSub.anger.frustration": "Frustrated",
            "emotionSub.anger.annoyance": "Annoyed",
            "emotionSub.anger.rage": "Furious",
            "emotionSub.anger.resentment": "Resentful",
            "emotionSub.anger.exasperation": "Exasperated",
            "emotionSub.anger.bitterness": "Bitter",
            "emotionSub.anger.hostility": "Hostile",
            
            "emotionSub.fear.anxiety": "Anxious",
            "emotionSub.fear.apprehension": "Apprehensive",
            "emotionSub.fear.nervousness": "Nervous",
            "emotionSub.fear.terror": "Terrified",
            "emotionSub.fear.panic": "Panicked",
            "emotionSub.fear.worry": "Worried",
            "emotionSub.fear.dread": "Dreading",
            "emotionSub.fear.alarm": "Alarmed",

            "emotionSub.sadness.disappointment": "Disappointed",
            "emotionSub.sadness.sorrow": "Sorrowful",
            "emotionSub.sadness.gloom": "Gloomy",
            "emotionSub.sadness.grief": "Grieving",
            "emotionSub.sadness.hopelessness": "Hopeless",
            "emotionSub.sadness.loneliness": "Lonely",
            "emotionSub.sadness.regret": "Regretful",
            "emotionSub.sadness.emptiness": "Empty",

            "emotionSub.surprise.amazement": "Amazed",
            "emotionSub.surprise.astonishment": "Astonished",
            "emotionSub.surprise.shock": "Shocked",
            "emotionSub.surprise.bewilderment": "Bewildered",
            "emotionSub.surprise.confusion": "Confused",
            "emotionSub.surprise.wonder": "Wonderstruck",
            "emotionSub.surprise.startlement": "Startled",
            "emotionSub.surprise.incredulity": "Incredulous",


            "emotionSub.disgust.aversion": "Averse",
            "emotionSub.disgust.contempt": "Contemptuous",
            "emotionSub.disgust.revulsion": "Repulsed",
            "emotionSub.disgust.disdain": "Disdainful",
            "emotionSub.disgust.loathing": "Repulsed",
            "emotionSub.disgust.distaste": "Displeased",
            "emotionSub.disgust.abhorrence": "Abhorred",
            "emotionSub.disgust.sickness": "Sickened",

            "emotionSub.anticipation.interest": "Interested",
            "emotionSub.anticipation.vigilance": "Vigilant",
            "emotionSub.anticipation.curiosity": "Curious",
            "emotionSub.anticipation.expectancy": "Expectant",
            "emotionSub.anticipation.eagerness": "Eager",
            "emotionSub.anticipation.hope": "Hopeful",
            "emotionSub.anticipation.readiness": "Ready",
            "emotionSub.anticipation.optimism": "Optimistic",

            "emotionSub.trust.acceptance": "Accepting",
            "emotionSub.trust.affection": "Affectionate",
            "emotionSub.trust.admiration": "Admiring",
            "emotionSub.trust.kindness": "Kind",
            "emotionSub.trust.love": "Loving",
            "emotionSub.trust.appreciation": "Appreciative",
            "emotionSub.trust.reliance": "Reassured",
            "emotionSub.trust.security": "Secure",
            
            // Common
            "common.cancel": "Cancel",
            "common.done": "Done",
            "common.save": "Save",
            "common.delete": "Delete",
        ]
        
        // Italian
        localizations["it"] = [
            // Tab Bar
            "tab.myMoods": "I Miei Mood",
            "tab.calendar": "Calendario",
            "tab.other": "Altro",
            
            // Welcome
            "welcome.title": "Benvenuto nel tuo tracker dell'umore",
            "welcome.subtitle": "Come ti senti oggi?\nTraccia facilmente",
            "welcome.getStarted": "Inizia",
            
            // Home
            "home.title": "Come ti senti oggi?",
            "home.subtitle": "Traccia le tue emozioni e ricevi motivazione",
            "home.addMood": "Aggiungi Umore",
            
            // Add Emotion
            "addEmotion.title": "Come ti senti oggi?",
            "addEmotion.subtitle": "seleziona il tuo umore qui sotto",
            "addEmotion.selectMood": "Seleziona un umore per continuare",
            "addEmotion.continue": "Continua",
            "addEmotion.cancel": "Annulla",
            "addEmotion.newMood": "Aggiungi Nuovo Umore",
            
            // Sub Emotion Selection
            "subEmotion.title": "Raffina il Tuo Umore",
            "subEmotion.instruction": "Seleziona fino a 3 sentimenti",
            "subEmotion.selected": "selezionati",
            "subEmotion.continue": "Continua",
            
            // Quote
            "quote.saveMood": "Salva Umore",
            
            // Emotion List
            "emotionList.title": "I Miei Mood",
            "emotionList.noMoods": "Nessun umore tracciato",
            "emotionList.tapToAdd": "Tocca + per aggiungere il tuo primo umore",
            "emotionList.delete": "Elimina",
            "emotionList.deleteMood": "Elimina Umore",
            "emotionList.deleteConfirm": "Sei sicuro di voler eliminare questo",
            "emotionList.moodEntry": "elemento?",
            "emotionList.noMoodAlert": "Nessun umore aggiunto oggi",
            "emotionList.noMoodMessage": "Non è stato aggiunto nessun umore per oggi. Vuoi aggiungere un nuovo umore?",
            "emotionList.addMood": "Aggiungi Umore",
            
            // Emotion Detail
            "emotionDetail.delete": "Elimina",
            "emotionDetail.deleteMood": "Elimina Umore",
            
            // Calendar
            "calendar.title": "Calendario delle Emozioni",
            "calendar.daily": "Giornaliero",
            "calendar.weekly": "Settimanale",
            "calendar.monthly": "Mensile",
            "calendar.noMoodTracked": "Nessun umore tracciato",
            "calendar.trackEmotions": "Traccia le tue emozioni per vederle qui",
            "calendar.youFelt": "Ti sei sentito",
            "calendar.today": "oggi",
            
            // Days of Week
            "day.sun": "Dom",
            "day.mon": "Lun",
            "day.tue": "Mar",
            "day.wed": "Mer",
            "day.thu": "Gio",
            "day.fri": "Ven",
            "day.sat": "Sab",
            "day.sunday": "Domenica",
            "day.monday": "Lunedì",
            "day.tuesday": "Martedì",
            "day.wednesday": "Mercoledì",
            "day.thursday": "Giovedì",
            "day.friday": "Venerdì",
            "day.saturday": "Sabato",
            
            // Settings
            "settings.title": "Impostazioni",
            "settings.notifications": "Notifiche",
            "settings.reminderTime": "Orario Promemoria",
            "settings.privacyPolicy": "Privacy Policy",
            "settings.language": "Lingua",
            "settings.selectLanguage": "Seleziona Lingua",
            
            // Emotions
            "emotion.joy": "Gioioso",
            "emotion.sadness": "Triste",
            "emotion.anger": "Arrabbiato",
            "emotion.fear": "Impaurito",
            "emotion.love": "Amorevole",
            "emotion.surprise": "Sorpreso",
            "emotion.disgust": "Disgustato",
            "emotion.anticipation": "Speranzoso",
            "emotion.trust": "Fiducioso",
            
            // Sub Emotions
            "emotionSub.joy.serenity": "Sereno",
            "emotionSub.joy.contentment": "Contento",
            "emotionSub.joy.pleasure": "Piacere",
            "emotionSub.joy.cheerfulness": "Allegro",
            "emotionSub.joy.pride": "Orgoglioso",
            "emotionSub.joy.ecstasy": "Estasiato",
            "emotionSub.joy.gratification": "Soddisfatto",
            "emotionSub.joy.optimism": "Ottimista",
            
            "emotionSub.anger.irritation": "Irritato",
            "emotionSub.anger.frustration": "Frustrato",
            "emotionSub.anger.annoyance": "Infastidito",
            "emotionSub.anger.rage": "Furioso",
            "emotionSub.anger.resentment": "Risentito",
            "emotionSub.anger.exasperation": "Esasperato",
            "emotionSub.anger.bitterness": "Amareggiato",
            "emotionSub.anger.hostility": "Ostile",

            "emotionSub.fear.anxiety": "Ansioso",
            "emotionSub.fear.apprehension": "In apprensione",
            "emotionSub.fear.nervousness": "Nervoso",
            "emotionSub.fear.terror": "Terrorizzato",
            "emotionSub.fear.panic": "In preda al panico",
            "emotionSub.fear.worry": "Preoccupato",
            "emotionSub.fear.dread": "Pieno di timore",
            "emotionSub.fear.alarm": "Allarmato",
            
            "emotionSub.sadness.disappointment": "Deluso",
            "emotionSub.sadness.sorrow": "Addolorato",
            "emotionSub.sadness.gloom": "Cupamente triste",
            "emotionSub.sadness.grief": "Afflitto",
            "emotionSub.sadness.hopelessness": "Sconfortato",
            "emotionSub.sadness.loneliness": "Solo",
            "emotionSub.sadness.regret": "Pentito",
            "emotionSub.sadness.emptiness": "Vuoto",
            
            "emotionSub.surprise.amazement": "Stupito",
            "emotionSub.surprise.astonishment": "Sbalordito",
            "emotionSub.surprise.shock": "Scioccato",
            "emotionSub.surprise.bewilderment": "Confuso",
            "emotionSub.surprise.confusion": "Disorientato",
            "emotionSub.surprise.wonder": "Meravigliato",
            "emotionSub.surprise.startlement": "Sbalordito",
            "emotionSub.surprise.incredulity": "Incredulo",
            
            "emotionSub.disgust.aversion": "Averso",
            "emotionSub.disgust.contempt": "Sprezzante",
            "emotionSub.disgust.revulsion": "Rivoltato",
            "emotionSub.disgust.disdain": "Sdegnato",
            "emotionSub.disgust.loathing": "Nauseato",
            "emotionSub.disgust.distaste": "Infastidito",
            "emotionSub.disgust.abhorrence": "Inorridito",
            "emotionSub.disgust.sickness": "Nauseato",
            
            "emotionSub.anticipation.interest": "Interessato",
            "emotionSub.anticipation.vigilance": "Allerta",
            "emotionSub.anticipation.curiosity": "Curioso",
            "emotionSub.anticipation.expectancy": "In attesa",
            "emotionSub.anticipation.eagerness": "Impaziente",
            "emotionSub.anticipation.hope": "Speranzoso",
            "emotionSub.anticipation.readiness": "Preparato",
            "emotionSub.anticipation.optimism": "Ottimista",
            
            "emotionSub.trust.acceptance": "Accogliente",
            "emotionSub.trust.affection": "Affettuoso",
            "emotionSub.trust.admiration": "Ammirato",
            "emotionSub.trust.kindness": "Gentile",
            "emotionSub.trust.love": "Amoroso",
            "emotionSub.trust.appreciation": "Riconoscente",
            "emotionSub.trust.reliance": "Rassicurato",
            "emotionSub.trust.security": "Sicuro",
            
            // Common
            "common.cancel": "Annulla",
            "common.done": "Fatto",
            "common.save": "Salva",
            "common.delete": "Elimina",
        ]
        
        // Spanish
        localizations["es"] = [
            // Tab Bar
            "tab.myMoods": "Mis Estados",
            "tab.calendar": "Calendario",
            "tab.other": "Otro",
            
            // Welcome
            "welcome.title": "Bienvenido a tu rastreador de estado de ánimo",
            "welcome.subtitle": "¿Cómo te sientes hoy?\nRastréalo fácilmente",
            "welcome.getStarted": "Comenzar",
            
            // Home
            "home.title": "¿Cómo te sientes hoy?",
            "home.subtitle": "Rastrea tus emociones y obtén motivación",
            "home.addMood": "Añadir Estado",
            
            // Add Emotion
            "addEmotion.title": "¿Cómo te sientes hoy?",
            "addEmotion.subtitle": "selecciona tu estado de ánimo a continuación",
            "addEmotion.selectMood": "Selecciona un estado para continuar",
            "addEmotion.continue": "Continuar",
            "addEmotion.cancel": "Cancelar",
            "addEmotion.newMood": "Añadir Nuevo Estado",
            
            // Sub Emotion Selection
            "subEmotion.title": "Refina Tu Estado",
            "subEmotion.instruction": "Selecciona hasta 3 sentimientos",
            "subEmotion.selected": "seleccionados",
            "subEmotion.continue": "Continuar",
            
            // Quote
            "quote.saveMood": "Guardar Estado",
            
            // Emotion List
            "emotionList.title": "Mis Estados",
            "emotionList.noMoods": "No hay estados rastreados",
            "emotionList.tapToAdd": "Toca + para añadir tu primer estado",
            "emotionList.delete": "Eliminar",
            "emotionList.deleteMood": "Eliminar Estado",
            "emotionList.deleteConfirm": "¿Estás seguro de que quieres eliminar este",
            "emotionList.moodEntry": "elemento?",
            "emotionList.noMoodAlert": "No se añadió estado hoy",
            "emotionList.noMoodMessage": "No se ha añadido ningún estado para hoy. ¿Te gustaría añadir un nuevo estado?",
            "emotionList.addMood": "Añadir Estado",
            
            // Emotion Detail
            "emotionDetail.delete": "Eliminar",
            "emotionDetail.deleteMood": "Eliminar Estado",
            
            // Calendar
            "calendar.title": "Tu Calendario de Emociones",
            "calendar.daily": "Diario",
            "calendar.weekly": "Semanal",
            "calendar.monthly": "Mensual",
            "calendar.noMoodTracked": "No hay estado rastreado",
            "calendar.trackEmotions": "Rastrea tus emociones para verlas aquí",
            "calendar.youFelt": "Te sentiste",
            "calendar.today": "hoy",
            
            // Days of Week
            "day.sun": "Dom",
            "day.mon": "Lun",
            "day.tue": "Mar",
            "day.wed": "Mié",
            "day.thu": "Jue",
            "day.fri": "Vie",
            "day.sat": "Sáb",
            "day.sunday": "Domingo",
            "day.monday": "Lunes",
            "day.tuesday": "Martes",
            "day.wednesday": "Miércoles",
            "day.thursday": "Jueves",
            "day.friday": "Viernes",
            "day.saturday": "Sábado",
            
            // Settings
            "settings.title": "Configuración",
            "settings.notifications": "Notificaciones",
            "settings.reminderTime": "Hora de Recordatorio",
            "settings.privacyPolicy": "Política de Privacidad",
            "settings.language": "Idioma",
            "settings.selectLanguage": "Seleccionar Idioma",
            
            // Emotions
            "emotion.joy": "Alegre",
            "emotion.sadness": "Triste",
            "emotion.anger": "Enojado",
            "emotion.fear": "Asustado",
            "emotion.love": "Amoroso",
            "emotion.surprise": "Sorprendido",
            "emotion.disgust": "Asqueado",
            "emotion.anticipation": "Esperanzado",
            "emotion.trust": "Confiado",

            // Sub Emotions
            "emotionSub.joy.serenity": "Sereno",
            "emotionSub.joy.contentment": "Contento",
            "emotionSub.joy.pleasure": "Complacido",
            "emotionSub.joy.cheerfulness": "Alegre",
            "emotionSub.joy.pride": "Orgulloso",
            "emotionSub.joy.ecstasy": "Extasiado",
            "emotionSub.joy.gratification": "Satisfecho",
            "emotionSub.joy.optimism": "Optimista",

            "emotionSub.anger.irritation": "Irritado",
            "emotionSub.anger.frustration": "Frustrado",
            "emotionSub.anger.annoyance": "Molesto",
            "emotionSub.anger.rage": "Furioso",
            "emotionSub.anger.resentment": "Resentido",
            "emotionSub.anger.exasperation": "Exasperado",
            "emotionSub.anger.bitterness": "Amargado",
            "emotionSub.anger.hostility": "Hostil",

            "emotionSub.fear.anxiety": "Ansioso",
            "emotionSub.fear.apprehension": "Aprensivo",
            "emotionSub.fear.nervousness": "Nervioso",
            "emotionSub.fear.terror": "Aterrorizado",
            "emotionSub.fear.panic": "En pánico",
            "emotionSub.fear.worry": "Preocupado",
            "emotionSub.fear.dread": "Lleno de temor",
            "emotionSub.fear.alarm": "Alarmado",

            "emotionSub.sadness.disappointment": "Decepcionado",
            "emotionSub.sadness.sorrow": "Apenado",
            "emotionSub.sadness.gloom": "Melancólico",
            "emotionSub.sadness.grief": "En duelo",
            "emotionSub.sadness.hopelessness": "Desesperado",
            "emotionSub.sadness.loneliness": "Solo",
            "emotionSub.sadness.regret": "Arrepentido",
            "emotionSub.sadness.emptiness": "Vacío",

            "emotionSub.surprise.amazement": "Asombrado",
            "emotionSub.surprise.astonishment": "Atónito",
            "emotionSub.surprise.shock": "Impactado",
            "emotionSub.surprise.bewilderment": "Desconcertado",
            "emotionSub.surprise.confusion": "Confundido",
            "emotionSub.surprise.wonder": "Maravillado",
            "emotionSub.surprise.startlement": "Sobresaltado",
            "emotionSub.surprise.incredulity": "Incrédulo",

            "emotionSub.disgust.aversion": "Averso",
            "emotionSub.disgust.contempt": "Desdeñoso",
            "emotionSub.disgust.revulsion": "Repugnado",
            "emotionSub.disgust.disdain": "Desdeñoso",
            "emotionSub.disgust.loathing": "Repugnado",
            "emotionSub.disgust.distaste": "Disgustado",
            "emotionSub.disgust.abhorrence": "Horrorizado",
            "emotionSub.disgust.sickness": "Nauseado",

            "emotionSub.anticipation.interest": "Interesado",
            "emotionSub.anticipation.vigilance": "Atento",
            "emotionSub.anticipation.curiosity": "Curioso",
            "emotionSub.anticipation.expectancy": "Expectante",
            "emotionSub.anticipation.eagerness": "Impaciente",
            "emotionSub.anticipation.hope": "Esperanzado",
            "emotionSub.anticipation.readiness": "Preparado",
            "emotionSub.anticipation.optimism": "Optimista",

            "emotionSub.trust.acceptance": "Aceptante",
            "emotionSub.trust.affection": "Cariñoso",
            "emotionSub.trust.admiration": "Admirado",
            "emotionSub.trust.kindness": "Amable",
            "emotionSub.trust.love": "Amoroso",
            "emotionSub.trust.appreciation": "Agradecido",
            "emotionSub.trust.reliance": "Reasegurado",
            "emotionSub.trust.security": "Seguro",
            
            // Common
            "common.cancel": "Cancelar",
            "common.done": "Listo",
            "common.save": "Guardar",
            "common.delete": "Eliminar",
        ]
        
        // French
        localizations["fr"] = [
            // Tab Bar
            "tab.myMoods": "Mes Humeurs",
            "tab.calendar": "Calendrier",
            "tab.other": "Autre",
            
            // Welcome
            "welcome.title": "Bienvenue dans votre suivi d'humeur",
            "welcome.subtitle": "Comment vous sentez-vous aujourd'hui?\nSuivez facilement",
            "welcome.getStarted": "Commencer",
            
            // Home
            "home.title": "Comment vous sentez-vous aujourd'hui?",
            "home.subtitle": "Suivez vos émotions et obtenez de la motivation",
            "home.addMood": "Ajouter Humeur",
            
            // Add Emotion
            "addEmotion.title": "Comment vous sentez-vous aujourd'hui?",
            "addEmotion.subtitle": "sélectionnez votre humeur ci-dessous",
            "addEmotion.selectMood": "Sélectionnez une humeur pour continuer",
            "addEmotion.continue": "Continuer",
            "addEmotion.cancel": "Annuler",
            "addEmotion.newMood": "Ajouter Nouvelle Humeur",
            
            // Sub Emotion Selection
            "subEmotion.title": "Affinez Votre Humeur",
            "subEmotion.instruction": "Sélectionnez jusqu'à 3 sentiments",
            "subEmotion.selected": "sélectionnés",
            "subEmotion.continue": "Continuer",
            
            // Quote
            "quote.saveMood": "Enregistrer Humeur",
            
            // Emotion List
            "emotionList.title": "Mes Humeurs",
            "emotionList.noMoods": "Aucune humeur suivie",
            "emotionList.tapToAdd": "Appuyez sur + pour ajouter votre première humeur",
            "emotionList.delete": "Supprimer",
            "emotionList.deleteMood": "Supprimer Humeur",
            "emotionList.deleteConfirm": "Êtes-vous sûr de vouloir supprimer cet",
            "emotionList.moodEntry": "élément?",
            "emotionList.noMoodAlert": "Aucune humeur ajoutée aujourd'hui",
            "emotionList.noMoodMessage": "Aucune humeur n'a été ajoutée pour aujourd'hui. Voulez-vous ajouter une nouvelle humeur?",
            "emotionList.addMood": "Ajouter Humeur",
            
            // Emotion Detail
            "emotionDetail.delete": "Supprimer",
            "emotionDetail.deleteMood": "Supprimer Humeur",
            
            // Calendar
            "calendar.title": "Votre Calendrier des Émotions",
            "calendar.daily": "Quotidien",
            "calendar.weekly": "Hebdomadaire",
            "calendar.monthly": "Mensuel",
            "calendar.noMoodTracked": "Aucune humeur suivie",
            "calendar.trackEmotions": "Suivez vos émotions pour les voir ici",
            "calendar.youFelt": "Vous vous êtes senti",
            "calendar.today": "aujourd'hui",
            
            // Days of Week
            "day.sun": "Dim",
            "day.mon": "Lun",
            "day.tue": "Mar",
            "day.wed": "Mer",
            "day.thu": "Jeu",
            "day.fri": "Ven",
            "day.sat": "Sam",
            "day.sunday": "Dimanche",
            "day.monday": "Lundi",
            "day.tuesday": "Mardi",
            "day.wednesday": "Mercredi",
            "day.thursday": "Jeudi",
            "day.friday": "Vendredi",
            "day.saturday": "Samedi",
            
            // Settings
            "settings.title": "Paramètres",
            "settings.notifications": "Notifications",
            "settings.reminderTime": "Heure de Rappel",
            "settings.privacyPolicy": "Politique de Confidentialité",
            "settings.language": "Langue",
            "settings.selectLanguage": "Sélectionner la Langue",
            
            // Emotions
            "emotion.joy": "Joyeux",
            "emotion.sadness": "Triste",
            "emotion.anger": "En colère",
            "emotion.fear": "Effrayé",
            "emotion.love": "Amoureux",
            "emotion.surprise": "Surpris",
            "emotion.disgust": "Dégoûté",
            "emotion.anticipation": "Plein d'espoir",
            "emotion.trust": "Confiant",

            // Sub Emotions
            "emotionSub.joy.serenity": "Serein",
            "emotionSub.joy.contentment": "Satisfait",
            "emotionSub.joy.pleasure": "Ravi",
            "emotionSub.joy.cheerfulness": "Gai",
            "emotionSub.joy.pride": "Fier",
            "emotionSub.joy.ecstasy": "Extatique",
            "emotionSub.joy.gratification": "Satisfait",
            "emotionSub.joy.optimism": "Optimiste",

            "emotionSub.anger.irritation": "Irrité",
            "emotionSub.anger.frustration": "Frustré",
            "emotionSub.anger.annoyance": "Agacé",
            "emotionSub.anger.rage": "Furieux",
            "emotionSub.anger.resentment": "Rancunier",
            "emotionSub.anger.exasperation": "Exaspéré",
            "emotionSub.anger.bitterness": "Aigri",
            "emotionSub.anger.hostility": "Hostile",

            "emotionSub.fear.anxiety": "Anxieux",
            "emotionSub.fear.apprehension": "Inquiet",
            "emotionSub.fear.nervousness": "Nerveux",
            "emotionSub.fear.terror": "Terrifié",
            "emotionSub.fear.panic": "Paniqué",
            "emotionSub.fear.worry": "Préoccupé",
            "emotionSub.fear.dread": "Plein d'appréhension",
            "emotionSub.fear.alarm": "Alarmé",

            "emotionSub.sadness.disappointment": "Déçu",
            "emotionSub.sadness.sorrow": "Attristé",
            "emotionSub.sadness.gloom": "Morose",
            "emotionSub.sadness.grief": "En deuil",
            "emotionSub.sadness.hopelessness": "Sans espoir",
            "emotionSub.sadness.loneliness": "Seul",
            "emotionSub.sadness.regret": "Regrettant",
            "emotionSub.sadness.emptiness": "Vide",
            
            "emotionSub.surprise.amazement": "Étonné",
            "emotionSub.surprise.astonishment": "Stupéfait",
            "emotionSub.surprise.shock": "Choqué",
            "emotionSub.surprise.bewilderment": "Déconcerté",
            "emotionSub.surprise.confusion": "Confus",
            "emotionSub.surprise.wonder": "Émerveillé",
            "emotionSub.surprise.startlement": "Surpris (sursauté)",
            "emotionSub.surprise.incredulity": "Incrédule",

            "emotionSub.disgust.aversion": "Avec aversion",
            "emotionSub.disgust.contempt": "Méprisant",
            "emotionSub.disgust.revulsion": "Révolté",
            "emotionSub.disgust.disdain": "Méprisant",
            "emotionSub.disgust.loathing": "Révolté",
            "emotionSub.disgust.distaste": "Dégoûté",
            "emotionSub.disgust.abhorrence": "Horrifié",
            "emotionSub.disgust.sickness": "Écœuré",

            "emotionSub.anticipation.interest": "Intéressé",
            "emotionSub.anticipation.vigilance": "Vigilant",
            "emotionSub.anticipation.curiosity": "Curieux",
            "emotionSub.anticipation.expectancy": "Dans l'attente",
            "emotionSub.anticipation.eagerness": "Impatient",
            "emotionSub.anticipation.hope": "Plein d'espoir",
            "emotionSub.anticipation.readiness": "Prêt",
            "emotionSub.anticipation.optimism": "Optimiste",

            "emotionSub.trust.acceptance": "Acceptant",
            "emotionSub.trust.affection": "Affectueux",
            "emotionSub.trust.admiration": "Admiration (sentiment)",
            "emotionSub.trust.kindness": "Gentil",
            "emotionSub.trust.love": "Amoureux",
            "emotionSub.trust.appreciation": "Reconnaissant",
            "emotionSub.trust.reliance": "Rassuré",
            "emotionSub.trust.security": "Sûr",
            
            // Common
            "common.cancel": "Annuler",
            "common.done": "Terminé",
            "common.save": "Enregistrer",
            "common.delete": "Supprimer",
        ]
        
        // German
        localizations["de"] = [
            // Tab Bar
            "tab.myMoods": "Meine Stimmungen",
            "tab.calendar": "Kalender",
            "tab.other": "Andere",
            
            // Welcome
            "welcome.title": "Willkommen bei Ihrem Stimmungstracker",
            "welcome.subtitle": "Wie fühlst du dich heute?\nEinfach verfolgen",
            "welcome.getStarted": "Beginnen",
            
            // Home
            "home.title": "Wie fühlst du dich heute?",
            "home.subtitle": "Verfolgen Sie Ihre Emotionen und erhalten Sie Motivation",
            "home.addMood": "Stimmung Hinzufügen",
            
            // Add Emotion
            "addEmotion.title": "Wie fühlst du dich heute?",
            "addEmotion.subtitle": "wähle deine Stimmung unten aus",
            "addEmotion.selectMood": "Wähle eine Stimmung zum Fortfahren",
            "addEmotion.continue": "Weiter",
            "addEmotion.cancel": "Abbrechen",
            "addEmotion.newMood": "Neue Stimmung Hinzufügen",
            
            // Sub Emotion Selection
            "subEmotion.title": "Verfeinern Sie Ihre Stimmung",
            "subEmotion.instruction": "Wählen Sie bis zu 3 Gefühle",
            "subEmotion.selected": "ausgewählt",
            "subEmotion.continue": "Weiter",
            
            // Quote
            "quote.saveMood": "Stimmung Speichern",
            
            // Emotion List
            "emotionList.title": "Meine Stimmungen",
            "emotionList.noMoods": "Noch keine Stimmungen verfolgt",
            "emotionList.tapToAdd": "Tippe auf +, um deine erste Stimmung hinzuzufügen",
            "emotionList.delete": "Löschen",
            "emotionList.deleteMood": "Stimmung Löschen",
            "emotionList.deleteConfirm": "Möchtest du diesen",
            "emotionList.moodEntry": "Eintrag wirklich löschen?",
            "emotionList.noMoodAlert": "Heute keine Stimmung hinzugefügt",
            "emotionList.noMoodMessage": "Für heute wurde noch keine Stimmung hinzugefügt. Möchtest du eine neue Stimmung hinzufügen?",
            "emotionList.addMood": "Stimmung Hinzufügen",
            
            // Emotion Detail
            "emotionDetail.delete": "Löschen",
            "emotionDetail.deleteMood": "Stimmung Löschen",
            
            // Calendar
            "calendar.title": "Ihr Emotionskalender",
            "calendar.daily": "Täglich",
            "calendar.weekly": "Wöchentlich",
            "calendar.monthly": "Monatlich",
            "calendar.noMoodTracked": "Keine Stimmung verfolgt",
            "calendar.trackEmotions": "Verfolgen Sie Ihre Emotionen, um sie hier zu sehen",
            "calendar.youFelt": "Du hast dich gefühlt",
            "calendar.today": "heute",
            
            // Days of Week
            "day.sun": "So",
            "day.mon": "Mo",
            "day.tue": "Di",
            "day.wed": "Mi",
            "day.thu": "Do",
            "day.fri": "Fr",
            "day.sat": "Sa",
            "day.sunday": "Sonntag",
            "day.monday": "Montag",
            "day.tuesday": "Dienstag",
            "day.wednesday": "Mittwoch",
            "day.thursday": "Donnerstag",
            "day.friday": "Freitag",
            "day.saturday": "Samstag",
            
            // Settings
            "settings.title": "Einstellungen",
            "settings.notifications": "Benachrichtigungen",
            "settings.reminderTime": "Erinnerungszeit",
            "settings.privacyPolicy": "Datenschutzrichtlinie",
            "settings.language": "Sprache",
            "settings.selectLanguage": "Sprache Wählen",
            
            // Emotions
            "emotion.joy": "Freudig",
            "emotion.sadness": "Traurig",
            "emotion.anger": "Wütend",
            "emotion.fear": "Ängstlich",
            "emotion.love": "Liebevoll",
            "emotion.surprise": "Überrascht",
            "emotion.disgust": "Angewidert",
            "emotion.anticipation": "Hoffnungsvoll",
            "emotion.trust": "Vertrauensvoll",

            // Sub Emotions
            "emotionSub.joy.serenity": "Gelassen",
            "emotionSub.joy.contentment": "Zufrieden",
            "emotionSub.joy.pleasure": "Erfreut",
            "emotionSub.joy.cheerfulness": "Fröhlich",
            "emotionSub.joy.pride": "Stolz",
            "emotionSub.joy.ecstasy": "Ekstatisch",
            "emotionSub.joy.gratification": "Zufrieden",
            "emotionSub.joy.optimism": "Optimistisch",

            "emotionSub.anger.irritation": "Irritiert",
            "emotionSub.anger.frustration": "Frustriert",
            "emotionSub.anger.annoyance": "Genervt",
            "emotionSub.anger.rage": "Wütend",
            "emotionSub.anger.resentment": "Nachtragend",
            "emotionSub.anger.exasperation": "Exasperiert",
            "emotionSub.anger.bitterness": "Verbittert",
            "emotionSub.anger.hostility": "Feindselig",

            "emotionSub.fear.anxiety": "Ängstlich",
            "emotionSub.fear.apprehension": "Besorgt",
            "emotionSub.fear.nervousness": "Nervös",
            "emotionSub.fear.terror": "Entsetzt",
            "emotionSub.fear.panic": "Panisch",
            "emotionSub.fear.worry": "Besorgt",
            "emotionSub.fear.dread": "Von Furcht erfüllt",
            "emotionSub.fear.alarm": "Alarmiert",

            "emotionSub.sadness.disappointment": "Enttäuscht",
            "emotionSub.sadness.sorrow": "Betrübt",
            "emotionSub.sadness.gloom": "Trübsinnig",
            "emotionSub.sadness.grief": "Trauernd",
            "emotionSub.sadness.hopelessness": "Hoffnungslos",
            "emotionSub.sadness.loneliness": "Einsam",
            "emotionSub.sadness.regret": "Reumütig",
            "emotionSub.sadness.emptiness": "Leer",

            "emotionSub.surprise.amazement": "Erstaunt",
            "emotionSub.surprise.astonishment": "Verblüfft",
            "emotionSub.surprise.shock": "Geschockt",
            "emotionSub.surprise.bewilderment": "Verwirrt",
            "emotionSub.surprise.confusion": "Verwirrt",
            "emotionSub.surprise.wonder": "Verwundert",
            "emotionSub.surprise.startlement": "Erschrocken",
            "emotionSub.surprise.incredulity": "Ungläubig",

            "emotionSub.disgust.aversion": "Abgeneigt",
            "emotionSub.disgust.contempt": "Verächtlich",
            "emotionSub.disgust.revulsion": "Angewidert",
            "emotionSub.disgust.disdain": "Verächtlich",
            "emotionSub.disgust.loathing": "Angewidert",
            "emotionSub.disgust.distaste": "Widerwillig",
            "emotionSub.disgust.abhorrence": "Entsetzt",
            "emotionSub.disgust.sickness": "Angewidert",

            "emotionSub.anticipation.interest": "Interessiert",
            "emotionSub.anticipation.vigilance": "Wachsam",
            "emotionSub.anticipation.curiosity": "Neugierig",
            "emotionSub.anticipation.expectancy": "Erwartungsvoll",
            "emotionSub.anticipation.eagerness": "Ungeduldig",
            "emotionSub.anticipation.hope": "Hoffnungsvoll",
            "emotionSub.anticipation.readiness": "Bereit",
            "emotionSub.anticipation.optimism": "Optimistisch",

            "emotionSub.trust.acceptance": "Akzeptierend",
            "emotionSub.trust.affection": "Zärtlich",
            "emotionSub.trust.admiration": "Bewundernd",
            "emotionSub.trust.kindness": "Freundlich",
            "emotionSub.trust.love": "Liebevoll",
            "emotionSub.trust.appreciation": "Dankbar",
            "emotionSub.trust.reliance": "Beruhigt",
            "emotionSub.trust.security": "Sicher",
            
            // Common
            "common.cancel": "Abbrechen",
            "common.done": "Fertig",
            "common.save": "Speichern",
            "common.delete": "Löschen",
        ]
        
        // Portuguese
        localizations["pt"] = [
            // Tab Bar
            "tab.myMoods": "Meus Humores",
            "tab.calendar": "Calendário",
            "tab.other": "Outro",
            
            // Welcome
            "welcome.title": "Bem-vindo ao seu rastreador de humor",
            "welcome.subtitle": "Como você se sente hoje?\nRastreie facilmente",
            "welcome.getStarted": "Começar",
            
            // Home
            "home.title": "Como você se sente hoje?",
            "home.subtitle": "Rastreie suas emoções e obtenha motivação",
            "home.addMood": "Adicionar Humor",
            
            // Add Emotion
            "addEmotion.title": "Como você se sente hoje?",
            "addEmotion.subtitle": "selecione seu humor abaixo",
            "addEmotion.selectMood": "Selecione um humor para continuar",
            "addEmotion.continue": "Continuar",
            "addEmotion.cancel": "Cancelar",
            "addEmotion.newMood": "Adicionar Novo Humor",
            
            // Sub Emotion Selection
            "subEmotion.title": "Refine Seu Humor",
            "subEmotion.instruction": "Selecione até 3 sentimentos",
            "subEmotion.selected": "selecionados",
            "subEmotion.continue": "Continuar",
            
            // Quote
            "quote.saveMood": "Salvar Humor",
            
            // Emotion List
            "emotionList.title": "Meus Humores",
            "emotionList.noMoods": "Nenhum humor rastreado",
            "emotionList.tapToAdd": "Toque em + para adicionar seu primeiro humor",
            "emotionList.delete": "Excluir",
            "emotionList.deleteMood": "Excluir Humor",
            "emotionList.deleteConfirm": "Tem certeza de que deseja excluir este",
            "emotionList.moodEntry": "item?",
            "emotionList.noMoodAlert": "Nenhum humor adicionado hoje",
            "emotionList.noMoodMessage": "Nenhum humor foi adicionado para hoje. Gostaria de adicionar um novo humor?",
            "emotionList.addMood": "Adicionar Humor",
            
            // Emotion Detail
            "emotionDetail.delete": "Excluir",
            "emotionDetail.deleteMood": "Excluir Humor",
            
            // Calendar
            "calendar.title": "Seu Calendário de Emoções",
            "calendar.daily": "Diário",
            "calendar.weekly": "Semanal",
            "calendar.monthly": "Mensal",
            "calendar.noMoodTracked": "Nenhum humor rastreado",
            "calendar.trackEmotions": "Rastreie suas emoções para vê-las aqui",
            "calendar.youFelt": "Você se sentiu",
            "calendar.today": "hoje",
            
            // Days of Week
            "day.sun": "Dom",
            "day.mon": "Seg",
            "day.tue": "Ter",
            "day.wed": "Qua",
            "day.thu": "Qui",
            "day.fri": "Sex",
            "day.sat": "Sáb",
            "day.sunday": "Domingo",
            "day.monday": "Segunda",
            "day.tuesday": "Terça",
            "day.wednesday": "Quarta",
            "day.thursday": "Quinta",
            "day.friday": "Sexta",
            "day.saturday": "Sábado",
            
            // Settings
            "settings.title": "Configurações",
            "settings.notifications": "Notificações",
            "settings.reminderTime": "Hora do Lembrete",
            "settings.privacyPolicy": "Política de Privacidade",
            "settings.language": "Idioma",
            "settings.selectLanguage": "Selecionar Idioma",
            
            // Emotions
            "emotion.joy": "Alegre",
            "emotion.sadness": "Triste",
            "emotion.anger": "Irritado",
            "emotion.fear": "Com medo",
            "emotion.love": "Amoroso",
            "emotion.surprise": "Surpreso",
            "emotion.disgust": "Nojado",
            "emotion.anticipation": "Esperançoso",
            "emotion.trust": "Confiante",

            // Sub Emotions
            "emotionSub.joy.serenity": "Sereno",
            "emotionSub.joy.contentment": "Satisfeito",
            "emotionSub.joy.pleasure": "Prazeroso",
            "emotionSub.joy.cheerfulness": "Alegre",
            "emotionSub.joy.pride": "Orgulhoso",
            "emotionSub.joy.ecstasy": "Extasiado",
            "emotionSub.joy.gratification": "Satisfeito",
            "emotionSub.joy.optimism": "Otimista",

            "emotionSub.anger.irritation": "Irritado",
            "emotionSub.anger.frustration": "Frustrado",
            "emotionSub.anger.annoyance": "Irritado",
            "emotionSub.anger.rage": "Furioso",
            "emotionSub.anger.resentment": "Ressentido",
            "emotionSub.anger.exasperation": "Exasperado",
            "emotionSub.anger.bitterness": "Amargurado",
            "emotionSub.anger.hostility": "Hostil",

            "emotionSub.fear.anxiety": "Ansioso",
            "emotionSub.fear.apprehension": "Apreensivo",
            "emotionSub.fear.nervousness": "Nervoso",
            "emotionSub.fear.terror": "Aterrorizado",
            "emotionSub.fear.panic": "Em pânico",
            "emotionSub.fear.worry": "Preocupado",
            "emotionSub.fear.dread": "Cheio de temor",
            "emotionSub.fear.alarm": "Alarmado",

            "emotionSub.sadness.disappointment": "Decepcionado",
            "emotionSub.sadness.sorrow": "Triste",
            "emotionSub.sadness.gloom": "Melancólico",
            "emotionSub.sadness.grief": "Enlutado",
            "emotionSub.sadness.hopelessness": "Desesperado",
            "emotionSub.sadness.loneliness": "Sozinho",
            "emotionSub.sadness.regret": "Arrependido",
            "emotionSub.sadness.emptiness": "Vazio",

            "emotionSub.surprise.amazement": "Surpreso",
            "emotionSub.surprise.astonishment": "Estupefato",
            "emotionSub.surprise.shock": "Chocado",
            "emotionSub.surprise.bewilderment": "Desconcertado",
            "emotionSub.surprise.confusion": "Confuso",
            "emotionSub.surprise.wonder": "Maravilhado",
            "emotionSub.surprise.startlement": "Assustado",
            "emotionSub.surprise.incredulity": "Incrédulo",

            "emotionSub.disgust.aversion": "Averso",
            "emotionSub.disgust.contempt": "Desdenhoso",
            "emotionSub.disgust.revulsion": "Revoltado",
            "emotionSub.disgust.disdain": "Desdenhoso",
            "emotionSub.disgust.loathing": "Enojado",
            "emotionSub.disgust.distaste": "Desgostado",
            "emotionSub.disgust.abhorrence": "Horrorizado",
            "emotionSub.disgust.sickness": "Enojado (nauseado)",
            
            "emotionSub.anticipation.interest": "Interessado",
            "emotionSub.anticipation.vigilance": "Vigilante",
            "emotionSub.anticipation.curiosity": "Curioso",
            "emotionSub.anticipation.expectancy": "Expectante",
            "emotionSub.anticipation.eagerness": "Impaciente",
            "emotionSub.anticipation.hope": "Esperançoso",
            "emotionSub.anticipation.readiness": "Preparado",
            "emotionSub.anticipation.optimism": "Otimista",

            "emotionSub.trust.acceptance": "Aceitante",
            "emotionSub.trust.affection": "Afetuoso",
            "emotionSub.trust.admiration": "Admirado",
            "emotionSub.trust.kindness": "Gentil",
            "emotionSub.trust.love": "Amoroso",
            "emotionSub.trust.appreciation": "Agradecido",
            "emotionSub.trust.reliance": "Reassegurado",
            "emotionSub.trust.security": "Seguro",
            
            // Common
            "common.cancel": "Cancelar",
            "common.done": "Concluído",
            "common.save": "Salvar",
            "common.delete": "Excluir",
        ]
    }
}

// Helper extension for easy access to localized strings
extension String {
    var localized: String {
        LocalizationManager.shared.localized(self)
    }
}
