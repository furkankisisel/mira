import AppIntents
import SwiftUI
import WidgetKit

/// Ticks a habit or records a mood. It runs without opening the app, which
/// takes the tick over when it is opened next.
struct TickIntent: AppIntent {
    static let title: LocalizedStringResource = "Tick in Mira"
    static let isDiscoverable = false

    @Parameter(title: "Key")
    var key: String

    @Parameter(title: "Value")
    var value: Int

    init() {}

    init(key: String, value: Int) {
        self.key = key
        self.value = value
    }

    /// Ticks or unticks `habit` for `day`, the day the widget was drawn for.
    init(habit: WidgetHabit, day: Day) {
        self.init(key: PendingTicks.habitKey(habit.id, day: day.key), value: habit.isDone ? 0 : 1)
    }

    /// Records `mood` (1 to 5) for `day`.
    init(mood: Int, day: Day) {
        self.init(key: PendingTicks.moodKey(day: day.key), value: mood)
    }

    func perform() async throws -> some IntentResult {
        PendingTicks.put(key, value)
        // The other widgets may show the same habit.
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// Shows another room in the friends race.
struct NextRoomIntent: AppIntent {
    static let title: LocalizedStringResource = "Next room in Mira"
    static let isDiscoverable = false

    @Parameter(title: "Room")
    var room: Int

    init() {}

    init(room: Int) {
        self.room = room
    }

    static var shown: Int { AppGroup.defaults?.integer(forKey: "race_room") ?? 0 }

    func perform() async throws -> some IntentResult {
        AppGroup.defaults?.set(room, forKey: "race_room")
        return .result()
    }
}
