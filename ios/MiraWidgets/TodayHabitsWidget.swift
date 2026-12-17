import SwiftUI
import WidgetKit

/// Today's habits; they can be ticked right on the home screen.
struct TodayHabitsWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "habits") { scope in
            TodayHabits(scope: scope, due: scope.dueToday)
        } picture: { scope, landscape in
            let due = scope.dueToday
            let sky = landscape.upper(TodayHabits.banner(scope))
            let ground: CGFloat = scope.isLarge ? 34 : 22
            sky.sky(scope.hour, ground: ground)
            sky.hillPlants(scope.world, ground: ground)
            if !due.isEmpty {
                let done = due.filter { $0.isDone }.count
                let progress = CGFloat(done) / CGFloat(due.count)
                sky.hillTrail(scope.world, ground: ground, progress: progress)
            }
        }
    }
}

private struct TodayHabits: View {
    let scope: WidgetScope
    let due: [WidgetHabit]

    static func banner(_ scope: WidgetScope) -> CGFloat { scope.isLarge ? 96 : 50 }

    var body: some View {
        VStack(spacing: 0) {
            header
                .frame(height: TodayHabits.banner(scope), alignment: .top)
            if due.isEmpty {
                EmptyHint(
                    scope: scope, title: scope.texts.noHabitsToday, hint: scope.texts.tapToAdd)
            } else {
                list
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(scope.texts.today).look(scope.isLarge ? 20 : 17, scope.ink, .bold)
            if !due.isEmpty {
                Text(summary).look(14, scope.ink, .medium)
            }
            Spacer(minLength: 0)
        }
        .padding(.leading, 16)
        .padding(.top, scope.isLarge ? 14 : 9)
    }

    private var summary: String {
        let done = due.filter { $0.isDone }.count
        if done == due.count { return scope.texts.allDone }
        let hidden = due.count - shown.count
        return "\(done) / \(due.count)" + (hidden > 0 ? "  (+\(hidden))" : "")
    }

    // A widget cannot be scrolled: as many rows as fit, in two columns when one
    // is not enough.

    private let gap: CGFloat = 5

    private var space: CGFloat { scope.size.height - TodayHabits.banner(scope) - 14 }

    private var rows: Int {
        max(1, Int((space + gap) / (scope.isLarge ? 50 : 40)))
    }

    private var rowHeight: CGFloat {
        min(46, (space - gap * CGFloat(rows - 1)) / CGFloat(rows))
    }

    private var columns: Int { due.count > rows ? 2 : 1 }

    /// What is still open comes first when not everything fits.
    private var shown: [WidgetHabit] {
        let places = rows * columns
        if due.count <= places { return due }
        let sorted = due.filter { !$0.isDone } + due.filter { $0.isDone }
        return Array(sorted.prefix(places))
    }

    private var list: some View {
        let habits = shown
        let columns = self.columns
        let lines = (habits.count + columns - 1) / columns
        return VStack(spacing: gap) {
            ForEach(0..<lines, id: \.self) { line in
                HStack(spacing: gap) {
                    ForEach(0..<columns, id: \.self) { column in
                        let index = line * columns + column
                        if index < habits.count {
                            HabitPill(scope: scope, habit: habits[index], height: rowHeight)
                                .frame(maxWidth: .infinity)
                        } else {
                            Color.clear.frame(maxWidth: .infinity, maxHeight: rowHeight)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 6)
        .padding(.horizontal, 8)
    }
}

struct TodayHabitsWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "TodayHabitsWidget", provider: MiraProvider()) { entry in
            TodayHabitsWidgetView(entry: entry)
        }
        .mira(
            texts.todayHabitsName, texts.todayHabitsDescription, [.systemMedium, .systemLarge])
    }
}

#Preview(as: .systemLarge) {
    TodayHabitsWidget()
} timeline: {
    MiraEntry(date: Date())
}
