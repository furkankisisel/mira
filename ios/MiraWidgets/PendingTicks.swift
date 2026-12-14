import Foundation

/// The storage that both the app and its widgets can reach. This file belongs
/// to both targets; the id also stands in their entitlements and in
/// lib/services/home_widget_service.dart.
enum AppGroup {
    static let id = "group.com.koralabs.mira.widgets"

    static var defaults: UserDefaults? { UserDefaults(suiteName: id) }

    static var folder: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id)
    }
}

/// What was ticked on the widgets and has not reached the app's own data yet.
///
/// The app collects these when it is opened (HomeWidgetService.applyPendingTicks).
/// Until then the widgets lay them over the list the app wrote, so a tick shows
/// at once and cannot be lost, whatever the app writes in between. Every tick
/// has its own entry: the app and the widget run side by side, and neither may
/// write over what the other has just changed.
enum PendingTicks {
    private static let prefix = "pending_tick|"

    static func habitKey(_ id: String, day: String) -> String { "habit|\(day)|\(id)" }
    static func moodKey(day: String) -> String { "mood|\(day)" }

    static func all() -> [String: Int] {
        var ticks: [String: Int] = [:]
        for (key, value) in AppGroup.defaults?.dictionaryRepresentation() ?? [:] {
            guard key.hasPrefix(prefix), let value = value as? Int else { continue }
            ticks[String(key.dropFirst(prefix.count))] = value
        }
        return ticks
    }

    static func put(_ key: String, _ value: Int) {
        AppGroup.defaults?.set(value, forKey: prefix + key)
    }

    /// Forgets `ticks`, except those that were changed again in the meantime.
    static func confirm(_ ticks: [String: Int]) {
        let current = all()
        for (key, value) in ticks where current[key] == value {
            AppGroup.defaults?.removeObject(forKey: prefix + key)
        }
    }
}
