import Foundation

/// All texts of the widgets, in Turkish for a Turkish app and in English for
/// every other language. They follow the language chosen in the app, which can
/// differ from the phone's, so they cannot come from a strings file.
struct WidgetTexts {
    let isTurkish: Bool

    /// The app saves its language; before its first start the phone's counts.
    static var current: WidgetTexts {
        let code = AppGroup.defaults?.string(forKey: "widget_language")
            ?? Locale.preferredLanguages.first ?? "en"
        return WidgetTexts(isTurkish: code == "tr" || code.hasPrefix("tr-"))
    }

    private func pick(_ turkish: String, _ english: String) -> String {
        isTurkish ? turkish : english
    }

    var locale: Locale { Locale(identifier: pick("tr_TR", "en_US")) }

    // MARK: Names and descriptions in the widget gallery

    var todayHabitsName: String { pick("Bugünün Alışkanlıkları", "Today's Habits") }
    var rhythmName: String { pick("Canlı Ritim", "Live Rhythm") }
    var financeName: String { pick("Bugünün Finansı", "Today's Finances") }
    var moodName: String { pick("Duygu Durumu", "Mood") }
    var singleStreakName: String { pick("Alışkanlık Streak", "Habit Streak") }
    var allStreaksName: String { pick("Tüm Streak'ler", "All Streaks") }
    var raceName: String { pick("Arkadaş Yarışı", "Friends Race") }
    var dreamsName: String { pick("Gök & Bahçe", "Sky & Garden") }
    var dreamsDescription: String {
        pick("Mira'da seçtiğin pano ya da albüm resmi", "The board or album picture you pick in Mira")
    }
    var dreamsEmpty: String { pick("Henüz pano yok", "No boards yet") }
    var dreamsEmptyHint: String { pick("Pano seçmek için dokun", "Tap to pick a board") }

    var todayHabitsDescription: String {
        pick(
            "Bugünkü alışkanlıklarınızı gösterir; uygulamayı açmadan işaretleyin",
            "Shows today's habits; tick them without opening the app"
        )
    }
    var rhythmDescription: String {
        pick(
            "Canlı ritminizi ve odak alışkanlığınızı gösterir",
            "Shows your live rhythm and focus habit"
        )
    }
    var financeDescription: String {
        pick("Bugünkü gelir ve giderlerinizi gösterir", "Shows today's income and expenses")
    }
    var moodDescription: String {
        pick(
            "Bugünkü duygu durumunuzu tek dokunuşla kaydedin",
            "Record today's mood with one tap"
        )
    }
    var singleStreakDescription: String {
        pick(
            "Odak alışkanlığınızın streak'ini gösterir; dokunup işaretleyin",
            "Shows the streak of your focus habit; tap to tick it"
        )
    }
    var allStreaksDescription: String {
        pick(
            "Tüm alışkanlıkların streak'lerini gösterir",
            "Shows the streaks of all your habits"
        )
    }
    var raceDescription: String {
        pick("Arkadaşlarınla zirveye tırman", "Climb the mountain with your friends")
    }

    // MARK: Habits

    var today: String { pick("Bugün", "Today") }
    var allDone: String { pick("Hepsi tamam 🎉", "All done 🎉") }
    var noHabits: String { pick("Henüz alışkanlık yok", "No habits yet") }
    var noHabitsToday: String { pick("Bugün için alışkanlık yok", "No habits for today") }
    var tapToAdd: String { pick("Eklemek için dokun", "Tap to add") }
    var minutes: String { pick("dk", "min") }

    func tick(_ title: String) -> String { pick("Tamamla: \(title)", "Complete: \(title)") }
    func untick(_ title: String) -> String { pick("Geri al: \(title)", "Undo: \(title)") }
    func done(_ title: String) -> String { pick("Tamamlandı: \(title)", "Completed: \(title)") }
    func open(_ title: String) -> String {
        pick("Uygulamada aç: \(title)", "Open in the app: \(title)")
    }
    func subtasks(_ done: Int, _ all: Int) -> String {
        pick("\(done) / \(all) alt görev", "\(done) / \(all) subtasks")
    }

    // MARK: Streaks

    func days(_ count: Int) -> String { pick("gün", count == 1 ? "day" : "days") }
    var streaksTitle: String { pick("Streak'lerim", "My Streaks") }
    var streaksEmpty: String { pick("Henüz streak yok", "No streaks yet") }
    var streaksEmptyHint: String {
        pick("Alışkanlıklarınızı tamamlayın!", "Complete your habits!")
    }

    // MARK: Live rhythm

    var noFocus: String { pick("Odak alışkanlığı yok", "No focus habit") }
    var noFocusHint: String {
        pick("Bir alışkanlığı odak olarak ayarlayın", "Set a habit as your focus")
    }
    func rhythmNext(_ time: String, _ window: String) -> String {
        pick("Sırada: \(time) · \(window)", "Next: \(time) · \(window)")
    }
    func rhythmWindow(_ window: String) -> String {
        switch window {
        case "focus": return pick("Odak Zamanı", "Focus Time")
        case "energy": return pick("Enerji Zamanı", "Energy Time")
        case "light": return pick("Hafif Zaman", "Light Time")
        default: return pick("Yansıma Zamanı", "Reflection Time")
        }
    }

    // MARK: Mood and finance

    var moodQuestion: String { pick("Bugün nasılsın?", "How are you today?") }
    func mood(_ score: Int) -> String {
        switch score {
        case 1: return pick("Berbat", "Terrible")
        case 2: return pick("Kötü", "Bad")
        case 3: return pick("Normal", "Neutral")
        case 4: return pick("İyi", "Good")
        default: return pick("Mükemmel", "Excellent")
        }
    }
    var income: String { pick("Gelir", "Income") }
    var expense: String { pick("Gider", "Expense") }

    // MARK: Friends race

    func raceLeft(_ count: Int) -> String {
        pick(
            "Zirveye \(count) görevin kaldı",
            "\(count) \(count == 1 ? "task" : "tasks") to your summit"
        )
    }
    var raceEmpty: String { pick("Henüz odan yok", "No room yet") }
    var raceEmptyHint: String {
        pick("Arkadaşlarını davet et, birlikte tırmanın", "Invite friends and climb together")
    }
    var raceNoTasks: String {
        pick("İlk görev eklenince yol açılır", "Add a task to open the trail")
    }
    var raceRestDay: String { pick("Bugün dinlenme günü", "Rest day today") }
    var raceFinished: String {
        pick("Ekip zirvede, bayrak dikildi", "The team made the summit")
    }
    var raceLeading: String { pick("Bugün zirvede sen varsın", "You lead today") }
    var raceLevel: String {
        pick("Bir üst sırayla berabersin", "You are level with the next place")
    }
    func raceBehind(_ points: Int, place: Int) -> String {
        pick("\(place). sıraya \(points) XP kaldı", "\(points) XP to reach place \(place)")
    }
    var raceDone: String {
        pick("Sen bitirdin, ekip yolda", "You are done, the team is on its way")
    }
    var raceYou: String { pick("sen", "you") }
    var raceNextRoom: String { pick("Sonraki oda", "Next room") }
}
