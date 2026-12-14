import SwiftUI
import WidgetKit

// MARK: - Days

/// A calendar day, named as habitWidgetDayKey() in the app does: "2026-12-14".
struct Day: Comparable {
    let key: String
    private let start: Date

    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    init(_ date: Date) {
        let calendar = Day.calendar
        start = calendar.startOfDay(for: date)
        let parts = calendar.dateComponents([.year, .month, .day], from: start)
        key = String(
            format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    init?(key: String) {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        let components = DateComponents(year: parts[0], month: parts[1], day: parts[2])
        guard let date = Day.calendar.date(from: components) else { return nil }
        self.init(date)
    }

    func adding(_ days: Int) -> Day {
        Day(Day.calendar.date(byAdding: .day, value: days, to: start) ?? start)
    }

    func days(until other: Day) -> Int {
        Day.calendar.dateComponents([.day], from: start, to: other.start).day ?? 0
    }

    static func == (a: Day, b: Day) -> Bool { a.key == b.key }
    static func < (a: Day, b: Day) -> Bool { a.key < b.key }
}

// MARK: - Habits

/// The list written by HomeWidgetService._habitList().
private struct HabitList: Decodable {
    let date: String
    let habits: [WidgetHabit.Record]
}

/// A habit as written by habitWidgetItem() in lib/services/habit_widget_data.dart.
struct WidgetHabit: Identifiable {
    struct Record: Decodable {
        let id: String
        let title: String
        let emoji: String
        let color: Int
        let type: String
        let unit: String
        let room: String?
        let focus: Bool
        let target: Int
        let progress: Int
        let done: Bool
        let streakBefore: Int
        let due: String
        let history: String
    }

    private let record: Record
    private let written: Day
    private let today: Day
    private let pending: [String: Int]

    init(_ record: Record, written: Day, today: Day, pending: [String: Int]) {
        self.record = record
        self.written = written
        self.today = today
        self.pending = pending
    }

    var id: String { record.id }
    var title: String { record.title }
    var emoji: String { record.emoji.isEmpty ? "📌" : record.emoji }
    var color: Tint { Tint(UInt32(truncatingIfNeeded: record.color)) }
    var type: String { record.type }
    var unit: String { record.unit }
    var room: String? { record.room }
    var isFocus: Bool { record.focus }
    var target: Int { record.target }

    /// Amounts, timers and subtasks need the app, and so do room habits.
    var canTick: Bool { room == nil && (type == "simple" || type == "checkbox") }

    var progress: Int { written == today ? record.progress : 0 }
    var isDue: Bool { isDue(on: today) }
    var isDone: Bool { isDone(on: today) }

    /// A day that is still open does not end the streak.
    var streak: Int {
        var count = record.streakBefore
        var day = written
        while day < today {
            if isDue(on: day) { count = isDone(on: day) ? count + 1 : 0 }
            day = day.adding(1)
        }
        return isDone ? count + 1 : count
    }

    /// The last seven days, today last: done, missed, or nil when not due.
    var week: [Bool?] {
        (0..<7).map { index -> Bool? in
            let day = today.adding(index - 6)
            return isDue(on: day) ? isDone(on: day) : nil
        }
    }

    /// History covers the days before the list was written: "1", "0" or "-".
    private func history(on day: Day) -> Character? {
        let history = Array(record.history)
        let back = day.days(until: written)
        return back >= 1 && back <= history.count ? history[history.count - back] : nil
    }

    private func isDue(on day: Day) -> Bool {
        if day < written {
            guard let mark = history(on: day) else { return false }
            return mark != "-"
        }
        let due = Array(record.due)
        let ahead = written.days(until: day)
        return ahead < due.count && due[ahead] == "1"
    }

    private func isDone(on day: Day) -> Bool {
        if let tick = pending[PendingTicks.habitKey(id, day: day.key)] { return tick == 1 }
        if day < written { return history(on: day) == "1" }
        return day == written && record.done
    }
}

// MARK: - Everything a widget needs to draw itself

/// The app's data as it is now, seen at the moment a widget is drawn for.
struct WidgetScope {
    let date: Date
    let size: CGSize
    let texts: WidgetTexts
    let colors: WidgetColors
    let world: World
    let today: Day
    /// The time of day, 0 to 24.
    let hour: Double

    /// `isFlat`: see WidgetFrame.
    init(date: Date, size: CGSize, isFlat: Bool) {
        self.date = date
        self.size = size
        let defaults = AppGroup.defaults
        let primary = defaults?.string(forKey: "theme_primary_color") ?? ""
        let isDark = defaults?.bool(forKey: "theme_is_dark") ?? false
        texts = WidgetTexts.current
        colors = WidgetColors(isDark: isDark, primary: primary, isFlat: isFlat)
        world = World.ofTheme(primary)
        today = Day(date)
        let time = Calendar.current.dateComponents([.hour, .minute], from: date)
        hour = Double(time.hour ?? 0) + Double(time.minute ?? 0) / 60
    }

    var isLarge: Bool { size.height >= 240 }
    var isWide: Bool { size.width >= 250 }

    /// The colour of text on the sky of the day.
    var ink: Tint { colors.isFlat ? .white : SkyTone.at(hour).ink }

    func string(_ key: String) -> String { AppGroup.defaults?.string(forKey: key) ?? "" }
    func number(_ key: String) -> Double { AppGroup.defaults?.double(forKey: key) ?? 0 }
    func flag(_ key: String) -> Bool { AppGroup.defaults?.bool(forKey: key) ?? false }

    func decode<T: Decodable>(_ type: T.Type, _ key: String) -> T? {
        try? JSONDecoder().decode(type, from: Data(string(key).utf8))
    }

    var ownHabits: [WidgetHabit] { habits("widget_habits") }
    var dueToday: [WidgetHabit] {
        (ownHabits + habits("widget_room_habits")).filter { $0.isDue }
    }

    private func habits(_ key: String) -> [WidgetHabit] {
        guard let list = decode(HabitList.self, key), let written = Day(key: list.date) else {
            return []
        }
        let pending = PendingTicks.all()
        return list.habits.map {
            WidgetHabit($0, written: written, today: today, pending: pending)
        }
    }
}

/// One window of the live rhythm, in minutes of the day.
struct RhythmRange: Decodable {
    let window: String
    let start: Int
    let end: Int

    func contains(_ minute: Int) -> Bool {
        start > end ? minute >= start || minute < end : minute >= start && minute < end
    }

    static func all() -> [RhythmRange] {
        let json = AppGroup.defaults?.string(forKey: "widget_rhythm_schedule") ?? ""
        return (try? JSONDecoder().decode([RhythmRange].self, from: Data(json.utf8))) ?? []
    }
}

// MARK: - Timeline

struct MiraEntry: TimelineEntry {
    let date: Date
}

/// One picture for every hour: the sky moves on, and at midnight a new day
/// begins, also when the app stays closed. The app asks for a new timeline
/// whenever its data changes.
struct MiraProvider: TimelineProvider {
    /// Adds the moments at which a rhythm window begins or ends.
    var followsRhythm = false

    func placeholder(in context: Context) -> MiraEntry { MiraEntry(date: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (MiraEntry) -> Void) {
        completion(MiraEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MiraEntry>) -> Void) {
        let now = Date()
        let end = now.addingTimeInterval(12 * 3600)
        var times = [DateComponents(minute: 0)]
        if followsRhythm {
            for range in RhythmRange.all() {
                for minute in [range.start, range.end] {
                    times.append(DateComponents(hour: minute / 60 % 24, minute: minute % 60))
                }
            }
        }
        var dates: Set<Date> = [now]
        for time in times {
            var last = now
            while let next = Calendar.current.nextDate(
                after: last, matching: time, matchingPolicy: .nextTime), next <= end
            {
                dates.insert(next)
                last = next
            }
        }
        let entries = dates.sorted().map { MiraEntry(date: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}
