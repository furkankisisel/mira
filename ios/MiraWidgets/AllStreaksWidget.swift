import SwiftUI
import WidgetKit

extension WidgetScope {
    /// Habits with a running streak, the longest first.
    fileprivate var runningStreaks: [WidgetHabit] {
        ownHabits.filter { $0.streak > 0 }.sorted { $0.streak > $1.streak }
    }
}

/// Running streaks, longest first, each with its last seven days.
struct AllStreaksWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "habits") { scope in
            AllStreaks(scope: scope, running: scope.runningStreaks)
        } picture: { scope, landscape in
            let sky = landscape.upper(AllStreaks.banner(scope))
            let streaks = scope.runningStreaks.prefix(7).map { $0.streak }
            sky.sky(scope.hour, ground: 24)
            sky.garden(scope.world, ground: 24, streaks: streaks)
        }
    }
}

private struct AllStreaks: View {
    let scope: WidgetScope
    let running: [WidgetHabit]

    static func banner(_ scope: WidgetScope) -> CGFloat { scope.isLarge ? 92 : 56 }

    var body: some View {
        let banner = AllStreaks.banner(scope)
        let rowHeight: CGFloat = scope.isLarge ? 38 : 30
        let rows = max(1, Int((scope.size.height - banner - 10) / rowHeight))
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text(scope.texts.streaksTitle).look(scope.isLarge ? 20 : 17, scope.ink, .bold)
                if running.count > rows {
                    Text("+\(running.count - rows)").look(14, scope.ink, .medium)
                }
                Spacer(minLength: 0)
            }
            .padding(.leading, 16)
            .padding(.top, scope.isLarge ? 14 : 9)
            .frame(height: banner, alignment: .top)
            if running.isEmpty {
                EmptyHint(
                    scope: scope, title: scope.texts.streaksEmpty,
                    hint: scope.texts.streaksEmptyHint)
            } else {
                ForEach(running.prefix(rows)) { habit in
                    row(habit).frame(height: rowHeight)
                }
                .padding(.horizontal, 14)
                Spacer(minLength: 0)
            }
        }
    }

    private func row(_ habit: WidgetHabit) -> some View {
        HStack(spacing: 10) {
            EmojiBadge(
                emoji: habit.emoji, color: scope.colors.tint(habit.color),
                size: scope.isLarge ? 30 : 24)
            Text(habit.title).look(14, scope.colors.text, .medium)
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                ForEach(Array(habit.week.enumerated()), id: \.offset) { _, done in
                    dot(done, habit)
                }
            }
            .accessibilityHidden(true)
            Text("\(habit.streak)")
                .look(16, scope.colors.text, .bold)
                .frame(width: 34, alignment: .trailing)
        }
    }

    /// One day: done, missed, or smaller when the habit was not due.
    private func dot(_ done: Bool?, _ habit: WidgetHabit) -> some View {
        let full = scope.colors.isFlat ? Tint.white : habit.color
        let size: CGFloat = done == nil ? 4 : 9
        return Circle()
            .fill((done == true ? full : scope.colors.faint).color)
            .frame(width: size, height: size)
            .frame(width: 13, height: 13)
    }
}

struct AllStreaksWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "AllStreaksWidget", provider: MiraProvider()) { entry in
            AllStreaksWidgetView(entry: entry)
        }
        .mira(texts.allStreaksName, texts.allStreaksDescription, [.systemMedium, .systemLarge])
    }
}

#Preview(as: .systemMedium) {
    AllStreaksWidget()
} timeline: {
    MiraEntry(date: Date())
}
