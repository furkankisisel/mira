import SwiftUI
import UIKit
import WidgetKit

/// One picture of the sky, the garden or their album: the one picked in the
/// app, the newest board while none is. The app copies it into the App Group's
/// folder (HomeWidgetService._dreamFile), the only one a widget can read.
private struct DreamPicture {
    let image: UIImage
    let title: String
    let isGarden: Bool

    static func current() -> DreamPicture? {
        for key in ["dream_widget_pick", "dream_widget_newest"] {
            guard let text = AppGroup.defaults?.string(forKey: key),
                  let data = text.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let path = json["path"] as? String,
                  let image = UIImage(contentsOfFile: path)
            else { continue }
            return DreamPicture(
                image: image,
                title: json["title"] as? String ?? "",
                isGarden: json["space"] as? String == "garden"
            )
        }
        return nil
    }
}

struct DreamsWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        let picture = DreamPicture.current()
        let space = picture?.isGarden == true ? "garden" : "sky"
        // A tap opens the app to pick what the widget shows.
        let url = URL(string: "mira://dreams?pick=1&space=\(space)&homeWidget")
        Group {
            if let picture {
                Color.clear
                    .containerBackground(for: .widget) {
                        Image(uiImage: picture.image)
                            .resizable()
                            .scaledToFill()
                    }
                    .accessibilityLabel(picture.title)
            } else {
                WidgetFrame(entry) { scope in
                    VStack(spacing: 6) {
                        Text("🪁").font(.system(size: 30))
                        EmptyHint(
                            scope: scope,
                            title: scope.texts.dreamsEmpty,
                            hint: scope.texts.dreamsEmptyHint
                        )
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } picture: { scope, landscape in
                    landscape.fill(
                        Path(CGRect(x: 0, y: 0, width: landscape.w, height: landscape.h)),
                        scope.colors.surface
                    )
                }
            }
        }
        .widgetURL(url)
    }
}

struct DreamsWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "DreamsWidget", provider: MiraProvider()) { entry in
            DreamsWidgetView(entry: entry)
        }
        .mira(texts.dreamsName, texts.dreamsDescription, [.systemSmall, .systemLarge])
    }
}

#Preview(as: .systemSmall) {
    DreamsWidget()
} timeline: {
    MiraEntry(date: Date())
}
