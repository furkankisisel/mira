import SwiftUI

/// A colour that can be mixed, written as 0xAARRGGBB like in the Dart code.
struct Tint {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(_ argb: UInt32) {
        red = Double((argb >> 16) & 255) / 255
        green = Double((argb >> 8) & 255) / 255
        blue = Double(argb & 255) / 255
        alpha = Double(argb >> 24) / 255
    }

    /// Reads "#rrggbb", as the app saves its theme.
    init?(hex: String) {
        let digits = hex.replacingOccurrences(of: "#", with: "")
        guard digits.count == 6, let rgb = UInt32(digits, radix: 16) else { return nil }
        self.init(0xFF00_0000 | rgb)
    }

    static let white = Tint(0xFFFF_FFFF)
    static let black = Tint(0xFF00_0000)

    var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    var luminance: Double {
        func linear(_ part: Double) -> Double {
            part <= 0.04045 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4)
        }
        let r: Double = 0.2126 * linear(red)
        let g: Double = 0.7152 * linear(green)
        let b: Double = 0.0722 * linear(blue)
        return r + g + b
    }

    func opacity(_ value: Double) -> Tint {
        Tint(red: red, green: green, blue: blue, alpha: value)
    }

    func mixed(with other: Tint, _ t: Double) -> Tint {
        func part(_ a: Double, _ b: Double) -> Double { a * (1 - t) + b * t }
        return Tint(
            red: part(red, other.red),
            green: part(green, other.green),
            blue: part(blue, other.blue),
            alpha: part(alpha, other.alpha)
        )
    }

    /// This colour lying on the opaque colour `ground`.
    func over(_ ground: Tint) -> Tint { ground.mixed(with: opacity(1), alpha) }
}

enum Plant { case pine, palm, cactus, snowPine, lavender }

/// The places of room_world.dart, in the same order and colours.
enum World: CaseIterable {
    case forest, coast, canyon, snow, heath

    struct Palette {
        let skyTop, skyBottom, ridge, mountain, mountainShade, ground, accent: Tint

        init(
            _ skyTop: UInt32, _ skyBottom: UInt32, _ ridge: UInt32, _ mountain: UInt32,
            _ mountainShade: UInt32, _ ground: UInt32, _ accent: UInt32
        ) {
            self.skyTop = Tint(skyTop)
            self.skyBottom = Tint(skyBottom)
            self.ridge = Tint(ridge)
            self.mountain = Tint(mountain)
            self.mountainShade = Tint(mountainShade)
            self.ground = Tint(ground)
            self.accent = Tint(accent)
        }
    }

    var palette: Palette {
        switch self {
        case .forest:
            return Palette(
                0xFFA9CFD4, 0xFFEAF1E4, 0xFFB5CDBE, 0xFF86A98E, 0xFF739880, 0xFF5F8569, 0xFFD9785F
            )
        case .coast:
            return Palette(
                0xFFA4CFE0, 0xFFF6EBD5, 0xFF8DBBC6, 0xFFDCC59C, 0xFFCBB184, 0xFFC2A873, 0xFFE0705C
            )
        case .canyon:
            return Palette(
                0xFFF0CDA6, 0xFFFAEBD3, 0xFFE5B58F, 0xFFCF8E6A, 0xFFBB7A58, 0xFFA7694B, 0xFF4E7F7C
            )
        case .snow:
            return Palette(
                0xFFB0C6DC, 0xFFEFF3F5, 0xFFC6D3DE, 0xFFA3B7CA, 0xFF8FA5BA, 0xFFDDE6EC, 0xFFD06A62
            )
        case .heath:
            return Palette(
                0xFFB9AFCF, 0xFFF6D9C8, 0xFFB5A3C2, 0xFF917FA6, 0xFF7E6C95, 0xFF6C6A82, 0xFFE3A24F
            )
        }
    }

    var plant: Plant {
        switch self {
        case .forest: return .pine
        case .coast: return .palm
        case .canyon: return .cactus
        case .snow: return .snowPine
        case .heath: return .lavender
        }
    }

    /// RoomWorld.forEmoji: every member sees the same place.
    static func ofRoom(_ emoji: String) -> World {
        switch emoji {
        case "🏠", "🏃": return .forest
        case "🎯", "📚": return .heath
        case "🧘", "🎨", "💡": return .coast
        case "🌟", "🏆", "🚀": return .snow
        case "🔥", "💪": return .canyon
        default:
            let sum = emoji.unicodeScalars.reduce(0) { $0 + Int($1.value) }
            return allCases[sum % allCases.count]
        }
    }

    /// A landscape that goes with each theme of theme_variations.dart.
    static func ofTheme(_ primary: String) -> World {
        switch primary.lowercased() {
        case "#c07355", "#c28135": return .canyon  // terracotta, amber
        case "#4a6e82", "#525252": return .snow  // fjord, basalt
        case "#9e846a": return .coast  // sandstone
        case "#7a688a": return .heath  // heather
        default: return .forest  // cotton, moss
        }
    }
}

/// SkyTone of sky_painter.dart: sky and land at a given hour.
struct SkyTone {
    let top, bottom, hillBack, hillFront: Tint

    var ink: Tint { top.luminance < 0.28 ? Tint(0xFFF6F3EC) : Tint(0xFF26302F) }

    private init(_ top: Tint, _ bottom: Tint, _ back: Tint, _ front: Tint) {
        self.top = top
        self.bottom = bottom
        hillBack = back
        hillFront = front
    }

    private init(_ top: UInt32, _ bottom: UInt32, _ back: UInt32, _ front: UInt32) {
        self.init(Tint(top), Tint(bottom), Tint(back), Tint(front))
    }

    private static let night = SkyTone(0xFF232C44, 0xFF3F4866, 0xFF2F3A50, 0xFF222C3D)
    private static let keys: [(hour: Double, tone: SkyTone)] = [
        (0, night),
        (5, night),
        (6.5, SkyTone(0xFF8E97B5, 0xFFF1C7AE, 0xFF8C93A0, 0xFF66766F)),
        (8.5, SkyTone(0xFFB5D2DB, 0xFFF5E6CC, 0xFFA9BFAE, 0xFF83A089)),
        (13, SkyTone(0xFFA9D0DC, 0xFFE3EFEA, 0xFFA6C3A4, 0xFF7FA282)),
        (17, SkyTone(0xFFB9CFD3, 0xFFF6DFB6, 0xFFB0B88F, 0xFF869A73)),
        (19.3, SkyTone(0xFF8F84A3, 0xFFEFB08E, 0xFF8D7F8E, 0xFF63666F)),
        (21, night),
        (24, night),
    ]

    static func at(_ hour: Double) -> SkyTone {
        let found = keys.firstIndex(where: { hour <= $0.hour }) ?? keys.count - 1
        let i = max(1, found)
        let a = keys[i - 1]
        let b = keys[i]
        let t = (hour - a.hour) / (b.hour - a.hour)
        return SkyTone(
            a.tone.top.mixed(with: b.tone.top, t),
            a.tone.bottom.mixed(with: b.tone.bottom, t),
            a.tone.hillBack.mixed(with: b.tone.hillBack, t),
            a.tone.hillFront.mixed(with: b.tone.hillFront, t)
        )
    }

    static func nightAmount(_ hour: Double) -> Double {
        if hour >= 21 || hour <= 5 { return 1 }
        if hour > 19.3 { return (hour - 19.3) / 1.7 }
        if hour < 6.5 { return (6.5 - hour) / 1.5 }
        return 0
    }
}

/// A line of many short pieces, to find places along it.
struct Track {
    private let points: [CGPoint]
    private let lengths: [CGFloat]  // up to each point

    var length: CGFloat { lengths[lengths.count - 1] }

    /// `points` must not be empty.
    init(_ points: [CGPoint]) {
        var lengths: [CGFloat] = [0]
        for i in points.indices.dropFirst() {
            let a = points[i - 1]
            let b = points[i]
            lengths.append(lengths[i - 1] + hypot(b.x - a.x, b.y - a.y))
        }
        self.points = points
        self.lengths = lengths
    }

    func point(at distance: CGFloat) -> CGPoint {
        guard let i = lengths.firstIndex(where: { $0 >= distance }) else {
            return points[points.count - 1]
        }
        guard i > 0 else { return points[0] }
        let piece = lengths[i] - lengths[i - 1]
        let t = piece > 0 ? (distance - lengths[i - 1]) / piece : 0
        let a = points[i - 1]
        let b = points[i]
        return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    func path(from start: CGFloat, to end: CGFloat) -> Path {
        var path = Path()
        path.move(to: point(at: start))
        for i in points.indices where lengths[i] > start && lengths[i] < end {
            path.addLine(to: points[i])
        }
        path.addLine(to: point(at: end))
        return path
    }
}

/// The app's landscapes: rooms (room_world.dart) and the sky (sky_painter.dart).
/// The Android twin is Scene in WidgetScenery.kt; all measures are the same.
final class Landscape {
    let canvas: GraphicsContext
    let w: CGFloat
    let h: CGFloat

    /// How far all colours sink into the night.
    var dusk: Double = 0

    init(_ canvas: GraphicsContext, _ size: CGSize) {
        self.canvas = canvas
        w = size.width
        h = size.height
    }

    /// A landscape of its own in the upper part of this one.
    func upper(_ height: CGFloat) -> Landscape {
        let size = CGSize(width: w, height: height)
        var part = canvas
        part.clip(to: Path(CGRect(origin: .zero, size: size)))
        return Landscape(part, size)
    }

    private func tone(_ color: Tint) -> Tint {
        dusk > 0 ? color.mixed(with: Tint(0xFF1A2230), dusk) : color
    }

    private func tone(argb: UInt32) -> Tint { tone(Tint(argb)) }

    func fill(_ path: Path, _ color: Tint) {
        canvas.fill(path, with: .color(color.color))
    }

    func disc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
    }

    func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Tint) {
        fill(disc(x, y, r), color)
    }

    private func stroke(_ path: Path, _ color: Tint, _ width: CGFloat) {
        let style = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        canvas.stroke(path, with: .color(color.color), style: style)
    }

    private func line(
        _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ color: Tint, _ width: CGFloat
    ) {
        var path = Path()
        path.move(to: CGPoint(x: x1, y: y1))
        path.addLine(to: CGPoint(x: x2, y: y2))
        stroke(path, color, width)
    }

    private func polygon(_ points: [(CGFloat, CGFloat)]) -> Path {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        path.closeSubpath()
        return path
    }

    private func gradient(_ top: Tint, _ bottom: Tint) {
        let colors = Gradient(colors: [tone(top).color, tone(bottom).color])
        canvas.fill(
            Path(CGRect(x: 0, y: 0, width: w, height: h)),
            with: .linearGradient(colors, startPoint: .zero, endPoint: CGPoint(x: 0, y: h))
        )
    }

    private func land(_ color: Tint, _ height: (CGFloat) -> CGFloat) {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: h))
        for x in stride(from: CGFloat(0), through: w + 4, by: 4) {
            path.addLine(to: CGPoint(x: x, y: height(x)))
        }
        path.addLine(to: CGPoint(x: w + 8, y: h))
        path.closeSubpath()
        fill(path, color)
    }

    // MARK: The sky of the day

    /// The sky at `hour` over hills that are `ground` points high.
    func sky(_ hour: Double, ground: CGFloat) {
        let sky = SkyTone.at(hour)
        let night = SkyTone.nightAmount(hour)
        gradient(sky.top, sky.bottom)
        if night > 0 { stars(night * 0.7) }
        let horizon = h - ground
        let isDay = hour >= 6 && hour <= 20
        let sinceDusk = (hour + 4).truncatingRemainder(dividingBy: 24)
        let p = CGFloat(isDay ? (hour - 6) / 14 : sinceDusk / 10)
        let x = w * (0.6 + 0.34 * p)  // the left side belongs to the text
        let y = horizon + 14 - sin(p * CGFloat.pi) * (horizon - 14)
        if isDay { sun(x, y, 14) } else { moon(x, y, 13) }
        if night < 1 {
            let white = Tint.white.opacity(0.55 * (1 - night))
            cloud(0.66 * w, 0.42 * h, 1, white)
            cloud(0.9 * w, 0.2 * h, 0.7, white)
        }
        land(sky.hillBack) { hill($0, top: horizon - 8, height: 14, phase: 0.9) }
        land(sky.hillFront) { frontHill($0, ground) }
        dusk = night * 0.5  // what stands on the hills
    }

    private func stars(_ strength: Double) {
        for (x, y, r) in Landscape.starPlaces {
            circle(x * w, y * h, r, Tint.white.opacity(strength))
        }
    }

    private func hill(_ x: CGFloat, top: CGFloat, height: CGFloat, phase: CGFloat) -> CGFloat {
        let f = x / w
        let large = sin(f * 4.2 + phase) * height * 0.6
        let small = sin(f * 9 + phase * 2) * height * 0.25
        return top + large + small
    }

    private func frontHill(_ x: CGFloat, _ ground: CGFloat) -> CGFloat {
        hill(x, top: h - ground + 8, height: 9, phase: 2.4)
    }

    private func sun(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        circle(x, y, r * 1.93, Tint(0x33FFF3CF))
        circle(x, y, r * 1.43, Tint(0x55FFEFC0))
        circle(x, y, r, tone(argb: 0xFFF7D486))
    }

    private func moon(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        let bite = disc(x + r * 0.46, y - r * 0.31, r * 0.85)
        fill(disc(x, y, r).subtracting(bite), Tint(0xFFF3ECD9))
    }

    func cloud(_ x: CGFloat, _ y: CGFloat, _ scale: CGFloat, _ color: Tint) {
        let base = Path(
            roundedRect: CGRect(x: -26, y: 0, width: 52, height: 13), cornerRadius: 6.5)
        let left = Path(ellipseIn: CGRect(x: -16, y: -9, width: 21, height: 20))
        let right = Path(ellipseIn: CGRect(x: -1, y: -5, width: 16, height: 16))
        var place = canvas
        place.translateBy(x: x, y: y)
        place.scaleBy(x: scale, y: scale)
        place.fill(base.union(left).union(right), with: .color(color.color))
    }

    /// The way over the front hill: walked up to `progress`, a flag at its end.
    func hillTrail(_ world: World, ground: CGFloat, progress: CGFloat) {
        let lift: CGFloat = 8
        let end = w - 26
        var points: [CGPoint] = []
        for x in stride(from: CGFloat(18), to: end, by: 4) {
            points.append(CGPoint(x: x, y: frontHill(x, ground) + lift))
        }
        points.append(CGPoint(x: end, y: frontHill(end, ground) + lift))
        let track = Track(points)
        dashes(track, 4, Tint.white.opacity(0.6), 2)
        let done = min(max(progress, 0), 1)
        let accent = world.palette.accent
        if done > 0 { stroke(track.path(from: 0, to: track.length * done), .white, 3) }
        flag(end, frontHill(end, ground) + lift, scale: 130, up: done, accent)
        let at = track.point(at: track.length * done)
        circle(at.x, at.y, 6.5, .white)
        circle(at.x, at.y, 4.2, accent)
    }

    /// A few plants of `world` on the front hill of `sky`.
    func hillPlants(_ world: World, ground: CGFloat) {
        let plants: [(CGFloat, CGFloat)] = [(0.46, 24), (0.51, 16), (0.74, 19)]
        for (x, size) in plants {
            plant(world.plant, x * w, frontHill(x * w, ground) + 2, size)
        }
    }

    /// One plant on the hill for every streak, the longest on the right.
    func garden(_ world: World, ground: CGFloat, streaks: [Int]) {
        let step = min(36, (w * 0.56) / CGFloat(max(1, streaks.count)))
        for (i, streak) in streaks.enumerated() {
            let x = w - 24 - step * CGFloat(i)
            grown(world, x, frontHill(x, ground) + 3, full: h * 0.6, streak: streak)
        }
    }

    // MARK: The landscape of the theme

    /// The sky behind a theme landscape. In the dark theme it is night there,
    /// so light text can stand on it.
    func themeSky(_ top: Tint, _ bottom: Tint, dark: Bool) {
        if dark { dusk = 0.7 }
        gradient(top, bottom)
        if dark {
            stars(0.45)
            dusk = 0.5
        }
    }

    /// The sun, or the moon in the dark theme.
    func light(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        if dusk > 0 { moon(x, y, r) } else { sun(x, y, r) }
    }

    /// Ridge and hills whose front one begins at `ground` (0...1 of the height).
    func ridges(_ world: World, _ ground: CGFloat) {
        let colors = world.palette
        land(tone(colors.ridge)) { x in
            let f = x / w
            let wave = sin(f * 7 + 1) * 0.05 + sin(f * 15) * 0.018
            return h * (ground - 0.14 + wave)
        }
        land(tone(colors.mountain)) { x in
            let wave = sin(x / w * 5 + 3.4) * 0.05
            return h * (ground - 0.03 + wave)
        }
        land(tone(colors.ground)) { groundAt($0, ground) }
    }

    func groundAt(_ x: CGFloat, _ ground: CGFloat) -> CGFloat {
        let wave = sin(x / w * 5 + 2.2) * 0.022
        return h * (ground + 0.025 + wave)
    }

    /// A seedling that becomes a full plant within a month.
    func grown(_ world: World, _ x: CGFloat, _ y: CGFloat, full: CGFloat, streak: Int) {
        if streak < 3 {
            sprout(x, y, full * (0.2 + 0.05 * CGFloat(streak)))
        } else {
            let age = CGFloat(min(streak, 30)) / 30
            plant(world.plant, x, y, full * (0.42 + 0.58 * age))
        }
    }

    private func sprout(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        line(x, y, x, y - s * 0.7, tone(argb: 0xFF4F7F55), max(1.6, s * 0.1))
        let sides: [CGFloat] = [-1, 1]
        for side in sides {
            var leaf = Path()
            leaf.move(to: CGPoint(x: x, y: y - s * 0.6))
            leaf.addQuadCurve(
                to: CGPoint(x: x + side * s * 0.55, y: y - s),
                control: CGPoint(x: x + side * s * 0.1, y: y - s * 1.1)
            )
            leaf.addQuadCurve(
                to: CGPoint(x: x, y: y - s * 0.6),
                control: CGPoint(x: x + side * s * 0.5, y: y - s * 0.6)
            )
            fill(leaf, tone(argb: 0xFF6FA36F))
        }
    }

    func rain(from top: CGFloat, to bottom: CGFloat) {
        let color = Tint.white.opacity(dusk > 0 ? 0.3 : 0.65)
        for i in 0..<26 {
            let across = (CGFloat(i) * 0.381).truncatingRemainder(dividingBy: 1)
            let down = (CGFloat(i) * 0.617).truncatingRemainder(dividingBy: 1)
            let x = w * across
            let y = top + (bottom - top) * down
            line(x, y, x - 3, y + 9, color, 1.6)
        }
    }

    func rainbow(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        let bands: [UInt32] = [0xFFE08A7D, 0xFFEBC07A, 0xFFA9C98F, 0xFF8DBBD0, 0xFFB3A0CC]
        for (i, band) in bands.enumerated() {
            stroke(disc(x, y, r - CGFloat(i) * 4.2), tone(argb: band).opacity(0.75), 4.4)
        }
    }

    // MARK: The room's mountain

    /// RoomWorldPainter: `up` is how far up its pole the team's flag is.
    func mountain(_ world: World, flag up: CGFloat) {
        let colors = world.palette
        gradient(colors.skyTop, colors.skyBottom)
        circle(w * 0.16, h * 0.24, h * 0.085, tone(argb: 0xFFFBEBC3))
        let white = Tint.white.opacity(dusk > 0 ? 0.13 : 0.6)
        cloud(w * 0.36, h * 0.17, h * 0.0046, white)
        cloud(w * 0.9, h * 0.3, h * 0.0035, white)
        land(tone(colors.ridge)) { x in
            let f = x / w
            let wave = sin(f * 7 + 1) * 0.05 + sin(f * 15) * 0.018
            return h * (0.62 + wave)
        }

        let px = w * 0.665
        let py = h * 0.22
        let left: [(CGFloat, CGFloat)] = [
            (w * 0.2, h), (w * 0.41, h * 0.66), (w * 0.49, h * 0.56),
            (w * 0.58, h * 0.33), (px - w * 0.022, py),
        ]
        let slope: [(CGFloat, CGFloat)] = [
            (px + w * 0.035, py), (w * 0.755, h * 0.42), (w * 0.82, h * 0.5),
            (w * 0.92, h * 0.74), (w * 1.02, h),
        ]
        let shade: [(CGFloat, CGFloat)] = [
            (w * 0.86, h), (w * 0.8, h * 0.7), (w * 0.74, h * 0.56), (w * 0.72, h * 0.4),
        ]
        fill(polygon(left + slope), tone(colors.mountain))
        fill(polygon(slope + shade), tone(colors.mountainShade))
        land(tone(colors.ground)) { x in
            let wave = sin(x / w * 5 + 2.2) * 0.022
            return h * (0.835 + wave)
        }
        let dots = Tint.white.opacity(dusk > 0 ? 0.42 : 0.85)
        dashes(trail(), h * 0.024, dots, max(1.8, h * 0.0125))
        flag(px - w * 0.012, py, scale: h, up: up, colors.accent)
        let plants: [(CGFloat, CGFloat, CGFloat)] = [
            (0.05, 0.83, 0.9), (0.125, 0.85, 0.65), (0.93, 0.87, 1),
            (0.985, 0.85, 0.75), (0.3, 0.815, 0.6),
        ]
        for (x, y, s) in plants {
            plant(world.plant, w * x, h * y, h * 0.2 * s)
        }
    }

    /// RoomTrail: from the camp at the bottom left to the flag on the summit.
    func trail() -> Track {
        let pts = Landscape.trailPlaces.map { CGPoint(x: $0.0 * w, y: $0.1 * h) }
        var points = [pts[0]]
        for i in 0..<(pts.count - 1) {
            let p0 = pts[max(0, i - 1)]
            let p1 = pts[i]
            let p2 = pts[i + 1]
            let p3 = pts[min(pts.count - 1, i + 2)]
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            for step in 1...12 {
                points.append(Landscape.cubic(p1, c1, c2, p2, CGFloat(step) / 12))
            }
        }
        return Track(points)
    }

    private static func cubic(
        _ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint, _ t: CGFloat
    ) -> CGPoint {
        let s = 1 - t
        let ka: CGFloat = s * s * s
        let kb: CGFloat = 3 * s * s * t
        let kc: CGFloat = 3 * s * t * t
        let kd: CGFloat = t * t * t
        let x: CGFloat = ka * a.x + kb * b.x + kc * c.x + kd * d.x
        let y: CGFloat = ka * a.y + kb * b.y + kc * c.y + kd * d.y
        return CGPoint(x: x, y: y)
    }

    private func dashes(_ track: Track, _ dash: CGFloat, _ color: Tint, _ width: CGFloat) {
        guard dash > 0 else { return }
        for d in stride(from: CGFloat(0), to: track.length, by: dash * 2.3) {
            stroke(track.path(from: d, to: d + dash), color, width)
        }
    }

    private func flag(
        _ x: CGFloat, _ y: CGFloat, scale: CGFloat, up: CGFloat, _ color: Tint
    ) {
        let pole = scale * 0.165
        line(x, y, x, y - pole, tone(argb: 0xFF5B4B3F), max(1.6, scale * 0.011))
        let fh = scale * 0.07
        let fw = -scale * 0.12  // flies to the left, off the trail
        let top = y - fh - (pole - fh) * min(max(up, 0), 1)
        var path = Path()
        path.move(to: CGPoint(x: x, y: top))
        path.addQuadCurve(
            to: CGPoint(x: x + fw, y: top + fh * 0.12),
            control: CGPoint(x: x + fw * 0.5, y: top - fh * 0.18)
        )
        path.addLine(to: CGPoint(x: x + fw * 0.8, y: top + fh * 0.55))
        path.addLine(to: CGPoint(x: x + fw, y: top + fh * 0.95))
        path.addQuadCurve(
            to: CGPoint(x: x, y: top + fh),
            control: CGPoint(x: x + fw * 0.5, y: top + fh * 0.8)
        )
        path.closeSubpath()
        fill(path, color)
    }

    // MARK: Plants

    /// (`x`, `y`) is where the plant touches the ground.
    func plant(_ plant: Plant, _ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        switch plant {
        case .pine: pine(x, y, s, snow: false)
        case .snowPine: pine(x, y, s, snow: true)
        case .palm: palm(x, y, s)
        case .cactus: cactus(x, y, s)
        case .lavender: lavender(x, y, s)
        }
    }

    private func pine(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat, snow: Bool) {
        func tier(_ top: CGFloat, _ bottom: CGFloat, _ half: CGFloat) -> Path {
            let base = y - s * bottom
            return polygon([(x, y - s * top), (x + s * half, base), (x - s * half, base)])
        }
        line(x, y, x, y - s * 0.25, tone(argb: 0xFF7A6250), s * 0.09)
        let green = tone(argb: snow ? 0xFF6F8C8E : 0xFF446B54)
        fill(tier(0.72, 0.18, 0.27), green)
        fill(tier(1, 0.48, 0.2), green)
        if snow { fill(tier(1, 0.78, 0.085), tone(Tint.white)) }
    }

    private func palm(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        let top = CGPoint(x: x + s * 0.12, y: y - s * 0.78)
        var stem = Path()
        stem.move(to: CGPoint(x: x, y: y))
        stem.addQuadCurve(to: top, control: CGPoint(x: x + s * 0.02, y: y - s * 0.45))
        stroke(stem, tone(argb: 0xFF7A6250), s * 0.09)
        var leaf = Path()
        leaf.move(to: .zero)
        leaf.addQuadCurve(
            to: CGPoint(x: s * 0.42, y: s * 0.05), control: CGPoint(x: s * 0.2, y: -s * 0.12))
        leaf.addQuadCurve(to: .zero, control: CGPoint(x: s * 0.2, y: s * 0.06))
        let green = tone(argb: 0xFF5E8E6C).color
        let angles: [Double] = [-2.9, -2.3, -1.4, -0.6, 0.05]
        for angle in angles {
            var place = canvas
            place.translateBy(x: top.x, y: top.y)
            place.rotate(by: .radians(angle))
            place.fill(leaf, with: .color(green))
        }
    }

    private func cactus(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        let green = tone(argb: 0xFF5F8468)
        line(x, y, x, y - s * 0.72, green, s * 0.17)
        var arms = Path()
        arms.move(to: CGPoint(x: x, y: y - s * 0.28))
        arms.addLine(to: CGPoint(x: x - s * 0.22, y: y - s * 0.28))
        arms.addLine(to: CGPoint(x: x - s * 0.22, y: y - s * 0.48))
        arms.move(to: CGPoint(x: x, y: y - s * 0.4))
        arms.addLine(to: CGPoint(x: x + s * 0.22, y: y - s * 0.4))
        arms.addLine(to: CGPoint(x: x + s * 0.22, y: y - s * 0.56))
        stroke(arms, green, s * 0.12)
    }

    private func lavender(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        let stems: [(CGFloat, CGFloat)] = [(-0.2, 0.55), (0, 0.75), (0.2, 0.6)]
        for (dx, length) in stems {
            let tx = x + s * dx * 1.3
            let ty = y - s * length
            line(x + s * dx * 0.5, y, tx, ty, tone(argb: 0xFF7C8A72), s * 0.05)
            for i in 0..<3 {
                let n = CGFloat(i)
                circle(tx, ty + s * 0.09 * n, s * (0.05 + 0.012 * n), tone(argb: 0xFFC39BD0))
            }
        }
    }

    private static let starPlaces: [(CGFloat, CGFloat, CGFloat)] = [
        (0.08, 0.16, 1.3), (0.24, 0.56, 0.9), (0.31, 0.12, 1.1), (0.42, 0.33, 0.8),
        (0.5, 0.1, 1.4), (0.58, 0.46, 0.9), (0.67, 0.2, 1.1), (0.74, 0.5, 0.8),
        (0.83, 0.13, 1.3), (0.9, 0.4, 1), (0.96, 0.22, 0.8), (0.14, 0.6, 0.8),
    ]
    private static let trailPlaces: [(CGFloat, CGFloat)] = [
        (0.06, 0.9), (0.24, 0.88), (0.42, 0.885), (0.6, 0.82), (0.78, 0.74), (0.7, 0.64),
        (0.56, 0.56), (0.6, 0.46), (0.7, 0.39), (0.715, 0.3), (0.695, 0.235),
    ]
}
