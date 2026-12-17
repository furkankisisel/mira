import SwiftUI
import WidgetKit

/// The current rhythm window, what comes next, and the focus or next open habit.
struct LiveRhythmWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "rhythm") { scope in
            LiveRhythm(scope: scope)
        } picture: { scope, landscape in
            let ground = min(66, landscape.h * 0.45)
            landscape.sky(scope.hour, ground: ground)
            landscape.hillPlants(scope.world, ground: ground)
        }
    }
}

private struct LiveRhythm: View {
    let scope: WidgetScope

    var body: some View {
        // Without a focus for today, whatever is still open
        let due = scope.dueToday
        let habit = due.first { $0.isFocus } ?? due.first { !$0.isDone }
        VStack(alignment: .leading, spacing: 0) {
            windows
            Spacer(minLength: 4)
            if let habit {
                let message = scope.string("focus_habit_ai_message")
                if habit.isFocus && !message.isEmpty && scope.isWide {
                    card {
                        Text(message).look(12, scope.colors.text)
                    }
                    .padding(.bottom, 5)
                }
                HabitPill(scope: scope, habit: habit, height: 44)
            } else {
                card {
                    let isFree = due.isEmpty
                    Text(isFree ? scope.texts.noFocus : scope.texts.allDone)
                        .look(13, scope.colors.text, .medium)
                    if isFree {
                        Text(scope.texts.noFocusHint).look(11, scope.colors.subtext)
                    }
                }
            }
        }
        .padding(scope.isWide ? 12 : 10)
    }

    private var windows: some View {
        let ranges = RhythmRange.all()
        let now = Int(scope.hour * 60 + 0.5)
        // Same choice as RhythmProfile.getCurrentWindow() in the app
        let current = ranges.first { $0.contains(now) }?.window ?? "reflection"
        let next = ranges
            .filter { $0.window != current && $0.start != $0.end }
            .min { wait(from: now, to: $0.start) < wait(from: now, to: $1.start) }
        return VStack(alignment: .leading, spacing: 1) {
            Text("\(emoji(current)) \(scope.texts.rhythmWindow(current))")
                .look(scope.isWide ? 18 : 15, scope.ink, .bold)
            if let next {
                let time = String(format: "%02d:%02d", next.start / 60 % 24, next.start % 60)
                Text(scope.texts.rhythmNext(time, scope.texts.rhythmWindow(next.window)))
                    .look(scope.isWide ? 13 : 11, scope.ink, lines: scope.isWide ? 1 : 2)
            }
        }
        .padding(.leading, 4)
    }

    /// Minutes until the time `start` comes round.
    private func wait(from now: Int, to start: Int) -> Int {
        (start - now + 24 * 60) % (24 * 60)
    }

    private func emoji(_ window: String) -> String {
        switch window {
        case "focus": return "🧠"
        case "energy": return "⚡"
        case "light": return "🌤️"
        default: return "🌙"
        }
    }

    /// A surface that keeps text readable on the landscape.
    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                scope.colors.surface.color,
                in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct LiveRhythmWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(
            kind: "LiveRhythmWidget", provider: MiraProvider(followsRhythm: true)
        ) { entry in
            LiveRhythmWidgetView(entry: entry)
        }
        .mira(texts.rhythmName, texts.rhythmDescription, [.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemMedium) {
    LiveRhythmWidget()
} timeline: {
    MiraEntry(date: Date())
}
