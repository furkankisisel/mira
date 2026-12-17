import AppIntents
import SwiftUI
import UIKit
import WidgetKit

/// The rooms as written by HomeWidgetService._updateRace().
private struct RaceList: Decodable {
    let date: String
    let rooms: [RaceRoom.Record]
}

private struct Racer: Identifiable {
    struct Record: Decodable {
        let uid: String
        let name: String
        let avatar: String
        let me: Bool
        let done: Int
        let points: Int
        let streak: Int
    }

    let uid: String
    let name: String
    let avatar: String
    let isMe: Bool
    let done: Int
    let points: Int
    let progress: CGFloat

    var id: String { uid }

    init(_ record: Record, isToday: Bool, habits: Int) {
        uid = record.uid
        name = record.name
        avatar = record.avatar
        isMe = record.me
        // A new day starts with the streak bonus only (room_score_model.dart)
        done = isToday ? record.done : 0
        points = isToday ? record.points : min(record.streak * 12, 120)
        progress = habits == 0 ? 0 : min(1, CGFloat(done) / CGFloat(habits))
    }
}

/// A room as written by roomRaceItem() in lib/services/room_race_data.dart.
private struct RaceRoom {
    struct Record: Decodable {
        let name: String
        let emoji: String
        let tasks: Int
        let due: [Int]
        let members: [Racer.Record]
    }

    let name: String
    let emoji: String
    let hasTasks: Bool
    /// How many tasks are due today.
    let habits: Int
    let racers: [Racer]
    let done: Int
    let goal: Int

    var progress: CGFloat { goal == 0 ? 0 : min(1, CGFloat(done) / CGFloat(goal)) }

    /// `age` is how many days ago the record was written; "due" begins there.
    init(_ record: Record, age: Int) {
        name = record.name
        emoji = record.emoji
        hasTasks = record.tasks > 0
        let last = record.due.count - 1
        let due = last < 0 ? 0 : record.due[min(max(age, 0), last)]
        let racers = record.members
            .map { Racer($0, isToday: age == 0, habits: due) }
            .sorted { $0.points > $1.points }
        habits = due
        self.racers = racers
        done = racers.reduce(0) { $0 + $1.done }
        goal = racers.count * due
    }
}

/// The room to show, and how the widget is divided between scene and text.
private struct Race {
    let room: RaceRoom?
    /// The room to show after this one, if there are several.
    let next: Int?
    let rows: Int
    let panel: CGFloat

    var world: World {
        let emoji = room?.emoji ?? ""
        return World.ofRoom(emoji.isEmpty ? "🏠" : emoji)
    }

    init(_ scope: WidgetScope) {
        var rooms: [RaceRoom] = []
        if let list = scope.decode(RaceList.self, "widget_race"), let day = Day(key: list.date) {
            let age = day.days(until: scope.today)
            rooms = list.rooms.map { RaceRoom($0, age: age) }
        }
        let index = rooms.isEmpty ? 0 : NextRoomIntent.shown % rooms.count
        let room = rooms.isEmpty ? nil : rooms[index]
        // Without its mountain the widget has space for more names.
        let space = scope.size.height - (scope.colors.isFlat ? 80 : 200)
        let most = min(room?.racers.count ?? 0, scope.colors.isFlat ? 6 : 3)
        rows = min(max(Int(space / 26), 0), most)
        panel = 70 + (rows > 0 ? CGFloat(rows) * 26 + 8 : 0)
        next = rooms.count > 1 ? (index + 1) % rooms.count : nil
        self.room = room
    }
}

/// Friends climbing the room's mountain: whoever gets more done stands higher.
struct FriendsRaceWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "rooms") { scope in
            RacePanel(scope: scope, race: Race(scope))
        } picture: { scope, landscape in
            let race = Race(scope)
            let scene = landscape.upper(max(scope.size.height - race.panel, 40))
            if scope.colors.isDark { scene.dusk = 0.5 }
            scene.mountain(race.world, flag: race.room?.progress ?? 0.5)
            if let room = race.room { scene.climbers(room.racers, race.world) }
        }
    }
}

private struct RacePanel: View {
    let scope: WidgetScope
    let race: Race

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 0) {
                if let room = race.room {
                    header(room)
                    status(room)
                    if race.rows > 0 { ranking(room).padding(.top, 8) }
                } else {
                    Text(scope.texts.raceEmpty).look(15, scope.colors.text, .bold)
                    Text(scope.texts.raceEmptyHint).look(12, scope.colors.accent)
                }
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: race.panel)
        }
    }

    private func header(_ room: RaceRoom) -> some View {
        HStack(spacing: 6) {
            Text("\(room.emoji) \(room.name)".trimmingCharacters(in: .whitespaces))
                .look(15, scope.colors.text, .bold)
            Spacer(minLength: 0)
            if room.goal > 0 {
                Text("\(room.done)/\(room.goal)").look(13, scope.colors.subtext, .bold)
            }
            if let next = race.next {
                Button(intent: NextRoomIntent(room: next)) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(scope.colors.subtext.color)
                        .frame(width: 34, height: 28, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(scope.texts.raceNextRoom)
            }
        }
        .frame(height: 28)
    }

    private func status(_ room: RaceRoom) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(sentence(room)).look(12, scope.colors.subtext, .medium)
            if room.goal > 0 {
                let accent = scope.colors.isFlat ? Tint.white : race.world.palette.accent
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule().fill(scope.colors.card.color)
                        Capsule().fill(accent.color)
                            .frame(width: geometry.size.width * room.progress)
                    }
                }
                .frame(height: 5)
            }
        }
    }

    /// The sentences of room_card.dart and room_arena.dart.
    private func sentence(_ room: RaceRoom) -> String {
        let texts = scope.texts
        if !room.hasTasks { return texts.raceNoTasks }
        if room.habits == 0 { return texts.raceRestDay }
        if room.done >= room.goal { return texts.raceFinished }
        let place = room.racers.firstIndex { $0.isMe }
        if room.done > 0, let place, room.racers.count > 1 {
            if place == 0 { return texts.raceLeading }
            let behind = room.racers[place - 1].points - room.racers[place].points
            return behind == 0 ? texts.raceLevel : texts.raceBehind(behind, place: place)
        }
        let mine = place.map { room.racers[$0].done } ?? 0
        let left = room.habits - mine
        return left <= 0 ? texts.raceDone : texts.raceLeft(left)
    }

    private func ranking(_ room: RaceRoom) -> some View {
        let racers = Array(room.racers.prefix(race.rows))
        return VStack(spacing: 0) {
            ForEach(Array(racers.enumerated()), id: \.element.id) { index, racer in
                HStack(spacing: 0) {
                    Text("\(index + 1)")
                        .look(13, scope.colors.subtext, .bold)
                        .frame(width: 20, alignment: .leading)
                    Text(racer.name + (racer.isMe ? " (\(scope.texts.raceYou))" : ""))
                        .look(13, scope.colors.text, racer.isMe ? .bold : .regular)
                    Spacer(minLength: 6)
                    Text("\(racer.points) XP").look(13, scope.colors.text, .bold)
                }
                .frame(height: 26)
            }
        }
    }
}

// MARK: - The climbers

extension Landscape {
    /// RoomScene: you are always shown, the others by how far they got.
    fileprivate func climbers(_ racers: [Racer], _ world: World) {
        let sorted = racers.sorted { $0.progress > $1.progress }
        var shown = Array(sorted.prefix(6))
        if let me = sorted.first(where: { $0.isMe }), !shown.contains(where: { $0.isMe }) {
            shown[shown.count - 1] = me
        }
        let size = min(max(h * 0.25, 22), 36)
        let trail = self.trail()
        var spots: [CGFloat] = []
        for racer in shown {
            let own = trail.length * (0.3 + 0.7 * racer.progress)
            if let last = spots.last {
                spots.append(min(own, last - size * 0.86))
            } else {
                spots.append(own)
            }
        }
        // Last in line first, so the leader stands in front.
        for (racer, spot) in zip(shown, spots).reversed() {
            let at = trail.point(at: min(max(spot, 0), trail.length))
            climber(racer, at.x, max(at.y - size * 0.52, size / 2 + 2), size, world)
        }
        if racers.count > shown.count {
            circle(w - 24, 24, 14, Tint(0xD9FFFFFF))
            letter("+\(racers.count - shown.count)", w - 24, 24, 13)
        }
    }

    private func letter(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat) {
        let label = Text(verbatim: text)
            .font(.system(size: size, weight: .bold))
            .foregroundColor(Tint(0xFF3A332C).color)
        canvas.draw(label, at: CGPoint(x: x, y: y))
    }

    private func climber(
        _ racer: Racer, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ world: World
    ) {
        let ring = max(2, size * 0.075)
        circle(x, y + 1.5, size / 2 + 0.8, Tint(0x33201C18))
        circle(x, y, size / 2, racer.isMe ? world.palette.accent : .white)
        let r = size / 2 - ring
        if let picture = self.picture(racer.avatar) {
            let shorter = min(picture.size.width, picture.size.height)
            let scale = shorter > 0 ? 2 * r / shorter : 0
            let width = picture.size.width * scale
            let height = picture.size.height * scale
            var round = canvas
            round.clip(to: disc(x, y, r))
            round.draw(
                Image(uiImage: picture),
                in: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)
            )
            return
        }
        let colors: [UInt32] = [
            0xFFE3A58D, 0xFFE5C57A, 0xFFA6C296, 0xFF95BCC6, 0xFFB7A6CB, 0xFFD79FAE,
        ]
        let sum = racer.uid.utf16.reduce(0) { $0 + Int($1) }
        circle(x, y, r, Tint(colors[sum % colors.count]))
        let initial = racer.name.isEmpty ? "?" : String(racer.name.prefix(1)).uppercased()
        letter(initial, x, y, r * 1.04)
    }

    /// A small profile picture that the app put into the shared folder. Only its
    /// name counts: iOS may move the folder when the app is updated.
    private func picture(_ path: String) -> UIImage? {
        guard !path.isEmpty, let folder = AppGroup.folder else { return nil }
        let name = (path as NSString).lastPathComponent
        let file = folder.appendingPathComponent("widget_avatars").appendingPathComponent(name)
        return UIImage(contentsOfFile: file.path)
    }
}

struct FriendsRaceWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "FriendsRaceWidget", provider: MiraProvider()) { entry in
            FriendsRaceWidgetView(entry: entry)
        }
        .mira(texts.raceName, texts.raceDescription, [.systemMedium, .systemLarge])
    }
}

#Preview(as: .systemLarge) {
    FriendsRaceWidget()
} timeline: {
    MiraEntry(date: Date())
}
