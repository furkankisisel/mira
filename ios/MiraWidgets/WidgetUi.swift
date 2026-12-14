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

    @Environment(\.showsWidgetContainerBackground) private var showsBackground
    @Environment(\.widgetRenderingMode) private var renderingMode

    init(
        _ entry: MiraEntry,
        @ViewBuilder content: @escaping (WidgetScope) -> Content,
        picture: @escaping (WidgetScope, Landscape) -> Void
    ) {
        self.entry = entry
        self.content = content
        self.picture = picture
    }

    var body: some View {
        let isFlat = !showsBackground || renderingMode != .fullColor
        GeometryReader { geometry in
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

/// The faces of mood_face.dart, `score` 1 (worst) to 5.
struct MoodFace: View {
    let score: Int
    let size: CGFloat
    let isFlat: Bool

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 100, y: size.height / 100)
            context.drawLayer { draw(in: $0) }
        }
        .frame(width: size, height: size)
    }

    private func draw(in layer: GraphicsContext) {
        var layer = layer
        let skins: [UInt32] = [0xFFA79BBE, 0xFF9DB5C6, 0xFFDCCFB2, 0xFFEBCB7E, 0xFFA9C495]
        let skin = isFlat ? Tint.white : Tint(skins[score - 1])
        layer.fill(circle(50, 50, 50, 50), with: .color(skin.color))
        if score >= 4 && !isFlat {
            let blush = GraphicsContext.Shading.color(Tint(0x55D9785F).color)
            layer.fill(circle(22, 56, 6.5, 4), with: blush)
            layer.fill(circle(78, 56, 6.5, 4), with: blush)
        }
        // On a tinted home screen only the shape is left: cut the features out.
        if isFlat { layer.blendMode = .destinationOut }
        let ink = GraphicsContext.Shading.color(Tint(0xFF3B3A3F).color)
        let pen = StrokeStyle(lineWidth: 5.5, lineCap: .round)
        switch score {
        case 1:  // closed, sunken
            layer.stroke(eyelid(33.5, 42, down: 4.5), with: ink, style: pen)
            layer.stroke(eyelid(66.5, 42, down: 4.5), with: ink, style: pen)
        case 5:  // closed with joy
            layer.stroke(eyelid(33.5, 44, down: -6), with: ink, style: pen)
            layer.stroke(eyelid(66.5, 44, down: -6), with: ink, style: pen)
        default:
            layer.fill(circle(33.5, 42, 4.3, 4.3), with: ink)
            layer.fill(circle(66.5, 42, 4.3, 4.3), with: ink)
        }
        switch score {
        case 1: layer.stroke(mouth(35, 69, bend: 47), with: ink, style: pen)
        case 2: layer.stroke(mouth(36, 66.5, bend: 55.5), with: ink, style: pen)
        case 3: layer.stroke(mouth(37, 64, bend: 64), with: ink, style: pen)
        case 4: layer.stroke(mouth(36, 61.5, bend: 72.5), with: ink, style: pen)
        default: layer.fill(laugh, with: ink)
        }
    }

    private func circle(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: 2 * rx, height: 2 * ry))
    }

    /// Half an ellipse, hanging down or, with a negative `down`, arching up.
    private func eyelid(_ x: CGFloat, _ y: CGFloat, down: CGFloat) -> Path {
        let k: CGFloat = 0.5523  // a quarter circle as a curve
        var path = Path()
        path.move(to: CGPoint(x: x - 6.5, y: y))
        path.addCurve(
            to: CGPoint(x: x, y: y + down),
            control1: CGPoint(x: x - 6.5, y: y + down * k),
            control2: CGPoint(x: x - 6.5 * k, y: y + down)
        )
        path.addCurve(
            to: CGPoint(x: x + 6.5, y: y),
            control1: CGPoint(x: x + 6.5 * k, y: y + down),
            control2: CGPoint(x: x + 6.5, y: y + down * k)
        )
        return path
    }

    private func mouth(_ x: CGFloat, _ y: CGFloat, bend: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: x, y: y))
        path.addQuadCurve(to: CGPoint(x: 100 - x, y: y), control: CGPoint(x: 50, y: bend))
        return path
    }

    private var laugh: Path {
        var path = Path()
        path.move(to: CGPoint(x: 35, y: 58))
        path.addQuadCurve(to: CGPoint(x: 65, y: 58), control: CGPoint(x: 50, y: 60))
        path.addQuadCurve(to: CGPoint(x: 50, y: 77), control: CGPoint(x: 62, y: 77))
        path.addQuadCurve(to: CGPoint(x: 35, y: 58), control: CGPoint(x: 38, y: 77))
        path.closeSubpath()
        return path
    }
}
