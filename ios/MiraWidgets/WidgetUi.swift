import AppIntents
import SwiftUI
import WidgetKit

/// The app's neutral surfaces with the chosen theme as accent (theme_variations.dart).
struct WidgetColors {
    let isDark: Bool
    let isFlat: Bool
    let surface: Tint
    let card: Tint
    let text: Tint
    let subtext: Tint
    let outline: Tint
    /// For what is there but not filled.
    let faint: Tint
    let income: Tint
    let expense: Tint
    let accent: Tint

    init(isDark: Bool, primary: String, isFlat: Bool) {
        self.isDark = isDark
        self.isFlat = isFlat
        if isFlat {
            surface = Tint.white.opacity(0.14)
            card = Tint.white.opacity(0.14)
            text = .white
            subtext = Tint.white.opacity(0.7)
            outline = Tint.white.opacity(0.6)
            faint = Tint.white.opacity(0.25)
            income = .white
            expense = .white
            accent = .white
            return
        }
        surface = isDark ? Tint(0xFF181A19) : .white
        card = isDark ? Tint(0xFF242725) : Tint(0xFFF2F2EF)
        text = isDark ? Tint(0xFFE6E6E3) : Tint(0xFF1B1C1A)
        subtext = isDark ? Tint(0xFFA3A7A2) : Tint(0xFF6B6F69)
        outline = isDark ? Tint(0xFF64748B) : Tint(0xFF94A3B8)
        faint = isDark ? Tint(0xFF3B403D) : Tint(0xFFDADFE5)
        income = isDark ? Tint(0xFF7CC48A) : Tint(0xFF2E7D46)
        expense = isDark ? Tint(0xFFE8938A) : Tint(0xFFB94A3E)
        let seed = Tint(hex: primary) ?? Tint(0xFF5B6B4F)
        // The seed colours are too dark to read on the dark surface.
        accent = isDark ? Tint.white.opacity(0.4).over(seed) : seed
    }

    /// The soft tint of a habit's own colour behind its row, as on the today page.
    func tint(_ color: Tint) -> Tint {
        isFlat ? card : color.opacity(isDark ? 0.22 : 0.12).over(card)
    }

    /// What a habit's row is filled with once it is done.
    func filled(_ color: Tint) -> Tint { isFlat ? Tint.white.opacity(0.32) : color }

    /// Text that stands on `filled`.
    func onFilled(_ color: Tint) -> Tint {
        if isFlat { return .white }
        return color.luminance < 0.5 ? .white : .black
    }
}

extension Text {
    func look(
        _ size: CGFloat, _ color: Tint, _ weight: Font.Weight = .regular, lines: Int = 1
    ) -> some View {
        font(.system(size: size, weight: weight))
            .foregroundStyle(color.color)
            .lineLimit(lines)
            .minimumScaleFactor(0.8)
    }
}

/// The widget itself: a landscape up to the edges with the content on it.
///
/// Where the phone takes the background away (a tinted home screen, StandBy)
/// the widget is "flat": without its landscape, in white on dark.
struct WidgetFrame<Content: View>: View {
    private let entry: MiraEntry
    private let content: (WidgetScope) -> Content
    private let picture: (WidgetScope, Landscape) -> Void
    /// The page of Mira a tap opens, such as "mood".
    private let page: String?

    @Environment(\.showsWidgetContainerBackground) private var showsBackground
    @Environment(\.widgetRenderingMode) private var renderingMode

    init(
        _ entry: MiraEntry,
        opens page: String? = nil,
        @ViewBuilder content: @escaping (WidgetScope) -> Content,
        picture: @escaping (WidgetScope, Landscape) -> Void
    ) {
        self.entry = entry
        self.page = page
        self.content = content
        self.picture = picture
    }

    var body: some View {
        if let page, let url = URL(string: "mira://\(page)?homeWidget") {
            frame.widgetURL(url)
        } else {
            frame
        }
    }

    private var frame: some View {
        let isFlat = !showsBackground || renderingMode != .fullColor
        return GeometryReader { geometry in
            content(WidgetScope(date: entry.date, size: geometry.size, isFlat: isFlat))
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .containerBackground(for: .widget) {
            Canvas { context, size in
                guard !isFlat else { return }
                let scope = WidgetScope(date: entry.date, size: size, isFlat: false)
                let landscape = Landscape(context, size)
                landscape.fill(Path(CGRect(origin: .zero, size: size)), scope.colors.surface)
                picture(scope, landscape)
            }
        }
    }
}

extension WidgetConfiguration {
    /// What all widgets of the app have in common.
    func mira(
        _ name: String, _ description: String, _ families: [WidgetFamily]
    ) -> some WidgetConfiguration {
        configurationDisplayName(name)
            .description(description)
            .supportedFamilies(families)
            .contentMarginsDisabled()
    }
}

/// Text in the middle of a widget that has nothing to show yet.
struct EmptyHint: View {
    let scope: WidgetScope
    let title: String
    let hint: String

    var body: some View {
        VStack(spacing: 2) {
            Text(title).look(14, scope.colors.text, .medium)
            Text(hint).look(12, scope.colors.accent)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmojiBadge: View {
    let emoji: String
    let color: Tint
    let size: CGFloat

    var body: some View {
        Text(emoji)
            .font(.system(size: size * 0.48))
            .frame(width: size, height: size)
            .background(color.color, in: Circle())
            .accessibilityHidden(true)
    }
}

/// The round check mark of the today page. Habits that cannot simply be ticked
/// show what they need instead, and open the app.
struct CheckMark: View {
    let scope: WidgetScope
    let habit: WidgetHabit
    var size: CGFloat = 26

    var body: some View {
        if habit.canTick {
            Button(intent: TickIntent(habit: habit, day: scope.today)) { target }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    habit.isDone
                        ? scope.texts.untick(habit.title) : scope.texts.tick(habit.title))
        } else {
            target
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(
                    habit.isDone ? scope.texts.done(habit.title) : scope.texts.open(habit.title))
        }
    }

    /// Larger than what is seen, so that a finger hits it.
    private var target: some View {
        mark
            .frame(width: size + 14, height: size + 14)
            .contentShape(Rectangle())
    }

    @ViewBuilder
    private var mark: some View {
        if habit.isDone {
            if scope.colors.isFlat {
                symbol("checkmark.circle.fill", size, .white)
            } else {
                // A light habit colour would vanish on the white circle.
                let check = habit.color.luminance < 0.5 ? habit.color : Tint(0xFF3B3A3F)
                ZStack {
                    Circle().fill(.white).frame(width: size, height: size)
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.48, weight: .bold))
                        .foregroundStyle(check.color)
                }
            }
        } else if habit.canTick {
            Circle()
                .strokeBorder(scope.colors.outline.color, lineWidth: 2)
                .frame(width: size, height: size)
        } else {
            symbol(need, size * 0.7, scope.colors.subtext)
        }
    }

    private var need: String {
        switch habit.type {
        case "timer": return "timer"
        case "numerical": return "plus"
        case "subtasks": return "checklist"
        default: return "chevron.right"
        }
    }

    private func symbol(_ name: String, _ size: CGFloat, _ color: Tint) -> some View {
        Image(systemName: name)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundStyle(color.color)
    }
}

/// A habit as the soft coloured pill of the today page; filled once it is done.
struct HabitPill: View {
    let scope: WidgetScope
    let habit: WidgetHabit
    var height: CGFloat = 46

    var body: some View {
        let colors = scope.colors
        let isDone = habit.isDone
        let background = isDone ? colors.filled(habit.color) : colors.tint(habit.color)
        let badge = isDone ? Tint.white.opacity(0.28) : habit.color.opacity(0.16)
        let onFilled = colors.onFilled(habit.color)
        let detail = subtitle
        HStack(spacing: 8) {
            EmojiBadge(emoji: habit.emoji, color: badge, size: height >= 44 ? 32 : 26)
            VStack(alignment: .leading, spacing: 0) {
                Text(habit.title).look(13, isDone ? onFilled : colors.text, .medium)
                if !detail.isEmpty {
                    Text(detail).look(10, isDone ? onFilled.opacity(0.85) : colors.subtext)
                }
            }
            Spacer(minLength: 0)
            CheckMark(scope: scope, habit: habit, size: height >= 44 ? 26 : 23)
        }
        .padding(.leading, 8)
        .frame(height: height)
        .background(background.color, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    /// Second line of a habit: its room, how far it is, and its streak.
    private var subtitle: String {
        var parts: [String] = []
        if let room = habit.room, !room.isEmpty { parts.append(room) }
        switch habit.type {
        case "subtasks":
            parts.append(scope.texts.subtasks(habit.progress, habit.target))
        case "numerical", "timer":
            let standard = habit.type == "timer" ? scope.texts.minutes : ""
            let unit = habit.unit.isEmpty ? standard : habit.unit
            let amount = "\(habit.progress) / \(habit.target) \(unit)"
            parts.append(amount.trimmingCharacters(in: .whitespaces))
        default:
            break
        }
        let streak = habit.streak
        if streak > 0 { parts.append("🔥 \(streak)") }
        return parts.joined(separator: "  ·  ")
    }
}

/// The colours of the mood strip in mood_tone.dart, as balls of yarn:
/// `score` 1 (worst) to 5.
struct MoodFace: View {
    let score: Int
    let size: CGFloat
    let isFlat: Bool
    /// The colour the mood was picked in on the app's strip; without it the
    /// ball has the colour of its face.
    var color: UInt32? = nil

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 100, y: size.height / 100)
            context.drawLayer { draw(in: $0) }
        }
        .frame(width: size, height: size)
    }

    private static let stops: [UInt32] = [0xFF34304F, 0xFF4F6FA6, 0xFF79AE86, 0xFFF0B04A, 0xFFE0577E]
    private static let threads: [UInt32] = [0xFF6A6590, 0xFF3C547E, 0xFF5B8465, 0xFFB68538, 0xFFAA425F]

    /// A shade darker, for the threads: a quarter of the way to black.
    private static func darker(_ argb: UInt32) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            UInt32((Double((argb >> shift) & 0xFF) * 0.76).rounded()) << shift
        }
        return 0xFF00_0000 | channel(16) | channel(8) | channel(0)
    }

    private func draw(in layer: GraphicsContext) {
        var layer = layer
        let i = min(max(score, 1), 5) - 1
        let ball = Path(ellipseIn: CGRect(x: 0, y: 0, width: 100, height: 100))
        let wool = color ?? Self.stops[i]
        layer.fill(ball, with: .color(isFlat ? Tint.white.color : Tint(wool).color))
        layer.clip(to: ball)
        // On a tinted home screen only the shape is left: cut the threads out.
        if isFlat { layer.blendMode = .destinationOut }
        let thread = GraphicsContext.Shading.color(
            Tint(color.map(Self.darker) ?? Self.threads[i]).color)
        let pen = StrokeStyle(lineWidth: isFlat ? 5 : 6, lineCap: .round)
        for (turn, shift) in [(0.5, 0.0), (-0.8, 9.0), (1.7, 18.0)] {
            var wound = layer
            wound.translateBy(x: 50, y: 50)
            wound.rotate(by: .radians(turn))
            for k in -2...2 {
                let x = CGFloat(k) * 22 - 22
                wound.stroke(
                    Path(ellipseIn: CGRect(x: x, y: -115 + shift, width: 44, height: 230)),
                    with: thread, style: pen)
            }
        }
    }
}
