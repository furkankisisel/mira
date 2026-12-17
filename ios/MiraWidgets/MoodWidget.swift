import AppIntents
import SwiftUI
import WidgetKit

extension WidgetScope {
    /// 1 to 5, or nil while today has no entry.
    fileprivate var todaysMood: Int? {
        if let tick = PendingTicks.all()[PendingTicks.moodKey(day: today.key)] { return tick }
        guard string("mood_date") == today.key, flag("mood_has_entry") else { return nil }
        let mood = Int(number("mood_value"))
        return (1...5).contains(mood) ? mood : nil
    }

    /// The colour today's mood was picked in on the app's strip. Nil for a
    /// mood ticked on the widget the app has not taken in yet.
    fileprivate var todaysColor: UInt32? {
        guard PendingTicks.all()[PendingTicks.moodKey(day: today.key)] == nil,
              todaysMood != nil else { return nil }
        let hex = string("mood_color").replacingOccurrences(of: "#", with: "")
        guard hex.count == 6, let rgb = UInt32(hex, radix: 16) else { return nil }
        return 0xFF00_0000 | rgb
    }
}

/// Today's mood; one tap on a face records it.
struct MoodWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "mood") { scope in
            MoodContent(scope: scope, mood: scope.todaysMood, color: scope.todaysColor)
        } picture: { scope, landscape in
            landscape.weather(scope.todaysMood, scope.world, dark: scope.colors.isDark)
        }
    }
}

private struct MoodContent: View {
    let scope: WidgetScope
    let mood: Int?
    let color: UInt32?

    var body: some View {
        let texts = scope.texts
        let colors = scope.colors
        VStack(spacing: 8) {
            if let mood, !scope.isWide {
                MoodFace(score: mood, size: 64, isFlat: colors.isFlat, color: color)
                VStack(spacing: 0) {
                    Text(texts.mood(mood)).look(17, colors.text, .bold)
                    Text(texts.today).look(12, colors.text)
                }
            } else {
                Text(mood.map { "\(texts.today): \(texts.mood($0))" } ?? texts.moodQuestion)
                    .look(scope.isWide ? 17 : 15, colors.text, .bold, lines: 2)
                    .multilineTextAlignment(.center)
                if scope.isWide {
                    faces(1...5, size: 42)
                } else {
                    VStack(spacing: 0) {
                        faces(1...3, size: 34)
                        faces(4...5, size: 34)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func faces(_ scores: ClosedRange<Int>, size: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(scores), id: \.self) { score in
                Button(intent: TickIntent(mood: score, day: scope.today)) {
                    MoodFace(
                        score: score,
                        size: mood == nil || mood == score ? size : size * 0.7,
                        isFlat: scope.colors.isFlat,
                        // Today's own colour, not the nearest of the five.
                        color: mood == score ? color : nil
                    )
                    .frame(width: size + 10, height: size + 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(scope.texts.mood(score))
            }
        }
    }
}

extension Landscape {
    /// The mood as weather over the hills: rain, clouds, sun, and a rainbow on top.
    fileprivate func weather(_ mood: Int?, _ world: World, dark: Bool) {
        let white = Tint.white.opacity(dark ? 0.15 : 0.7)
        switch mood {
        case 1: themeSky(Tint(0xFF9AA8B4), Tint(0xFFCFD7DA), dark: dark)
        case 2: themeSky(Tint(0xFFB0BEC7), Tint(0xFFDDE2E1), dark: dark)
        default: themeSky(world.palette.skyTop, world.palette.skyBottom, dark: dark)
        }
        if mood == 5 { rainbow(w * 0.5, h * 0.95, min(w * 0.46, h * 0.85)) }
        if (mood ?? 3) >= 3 { light(w * 0.87, h * 0.12, mood == 3 ? 9 : 11) }
        switch mood {
        case 1, 2:
            cloud(w * 0.16, h * 0.14, 1.3, white)
            cloud(w * 0.84, h * 0.12, 1.5, white)
            cloud(w * 0.52, h * 0.07, 1, white)
        case 3:
            cloud(w * 0.8, h * 0.13, 0.9, white)
            cloud(w * 0.16, h * 0.08, 0.8, white)
        default:
            cloud(w * 0.18, h * 0.09, 0.8, white)
        }
        if mood == 1 { rain(from: h * 0.2, to: h * 0.8) }
        ridges(world, 0.82)
        let plants: [(CGFloat, CGFloat)] = [(0.07, 0.2), (0.14, 0.14), (0.93, 0.22)]
        for (x, size) in plants {
            plant(world.plant, w * x, groundAt(w * x, 0.82) + 3, h * size)
        }
    }
}

struct MoodWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "MoodWidget", provider: MiraProvider()) { entry in
            MoodWidgetView(entry: entry)
        }
        .mira(texts.moodName, texts.moodDescription, [.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    MoodWidget()
} timeline: {
    MiraEntry(date: Date())
}
