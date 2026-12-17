import SwiftUI
import WidgetKit

extension WidgetScope {
    /// The habit chosen in the app, else the focus habit, else the longest streak.
    fileprivate var streakHabit: WidgetHabit? {
        let own = ownHabits
        let chosen = string("single_habit_id")
        return own.first { $0.id == chosen }
            ?? own.first { $0.isFocus }
            ?? own.max { $0.streak < $1.streak }
    }
}

/// The streak of one habit as a plant that grows with it.
struct SingleStreakWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "habits") { scope in
            SingleStreak(scope: scope, habit: scope.streakHabit)
        } picture: { scope, landscape in
            let habit = scope.streakHabit
            landscape.streakHill(
                scope.world,
                streak: habit?.streak ?? 0,
                isDone: habit.map { $0.isDue && $0.isDone } ?? false,
                dark: scope.colors.isDark
            )
        }
    }
}

private struct SingleStreak: View {
    let scope: WidgetScope
    let habit: WidgetHabit?

    var body: some View {
        let colors = scope.colors
        VStack(alignment: .leading, spacing: 0) {
            if let habit {
                HStack(spacing: 0) {
                    Text("\(habit.emoji) \(habit.title)").look(14, colors.text, .bold)
                    Spacer(minLength: 0)
                    if habit.isDue { CheckMark(scope: scope, habit: habit, size: 28) }
                }
                .frame(height: 42)
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text("\(habit.streak)").look(38, colors.text, .bold)
                    Text(scope.texts.days(habit.streak)).look(14, colors.text, .medium)
                }
            } else {
                Text(scope.texts.noHabits).look(15, colors.text, .bold, lines: 2)
                Text(scope.texts.tapToAdd).look(12, colors.text)
            }
            Spacer(minLength: 0)
        }
        .padding(.leading, 14)
        .padding(.top, habit == nil ? 14 : 6)
        .padding(.trailing, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

extension Landscape {
    fileprivate func streakHill(_ world: World, streak: Int, isDone: Bool, dark: Bool) {
        let ground: CGFloat = 0.78
        themeSky(world.palette.skyTop, world.palette.skyBottom, dark: dark)
        // The sun comes out once the habit is done.
        if isDone { light(w * 0.9, h * 0.47, h * 0.085) }
        cloud(w * 0.74, h * 0.4, 0.7, Tint.white.opacity(dark ? 0.1 : 0.55))
        ridges(world, ground)
        grown(world, w * 0.78, h * 0.88, full: h * 0.5, streak: streak)
        // Every full week adds a plant to the hill.
        let places: [CGFloat] = [0.58, 0.93, 0.44, 0.12]
        for (i, place) in places.prefix(streak / 7).enumerated() {
            let x = w * place
            grown(world, x, groundAt(x, ground) + 4, full: h * 0.24, streak: 12 + i * 4)
        }
    }
}

struct SingleStreakWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "SingleStreakWidget", provider: MiraProvider()) { entry in
            SingleStreakWidgetView(entry: entry)
        }
        .mira(texts.singleStreakName, texts.singleStreakDescription, [.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    SingleStreakWidget()
} timeline: {
    MiraEntry(date: Date())
}
