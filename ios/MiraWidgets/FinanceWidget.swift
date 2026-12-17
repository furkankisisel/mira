import SwiftUI
import WidgetKit

/// Today's balance with what came in and went out.
struct FinanceWidgetView: View {
    let entry: MiraEntry

    var body: some View {
        WidgetFrame(entry, opens: "finance") { scope in
            Finance(scope: scope)
        } picture: { scope, landscape in
            let world = scope.world
            let (w, h) = (landscape.w, landscape.h)
            landscape.themeSky(
                world.palette.skyTop, world.palette.skyBottom, dark: scope.colors.isDark)
            landscape.light(w * 0.84, h * 0.17, h * 0.07)
            landscape.ridges(world, 0.62)
            let plants: [(CGFloat, CGFloat)] = [(0.9, 0.24), (0.78, 0.16)]
            for (x, size) in plants {
                let y = landscape.groundAt(w * x, 0.62) + 3
                landscape.plant(world.plant, w * x, y, h * size)
            }
        }
    }
}

private struct Finance: View {
    let scope: WidgetScope

    var body: some View {
        let colors = scope.colors
        let balance = amount("finance_balance")
        let text = money(balance, balance < 0 ? "-" : "")
        VStack(alignment: .leading, spacing: 0) {
            Text(scope.texts.today).look(14, colors.text, .medium)
            Text(text).look(text.count > 8 ? 20 : 26, colors.text, .bold)
            Spacer(minLength: 4)
            flow("arrow.up", money(amount("finance_income"), "+"), colors.income)
                .accessibilityLabel(
                    "\(scope.texts.income): \(money(amount("finance_income"), ""))")
                .padding(.bottom, 5)
            flow("arrow.down", money(amount("finance_expense"), "-"), colors.expense)
                .accessibilityLabel(
                    "\(scope.texts.expense): \(money(amount("finance_expense"), ""))")
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Yesterday's numbers are not today's: a new day starts at zero.
    private func amount(_ key: String) -> Double {
        scope.string("finance_date") == scope.today.key ? scope.number(key) : 0
    }

    private func money(_ value: Double, _ sign: String) -> String {
        let format = NumberFormatter()
        format.numberStyle = .decimal
        format.locale = scope.texts.locale
        format.maximumFractionDigits = 2
        let number = format.string(from: NSNumber(value: abs(value))) ?? "0"
        return sign + scope.string("finance_currency") + number
    }

    private func flow(_ icon: String, _ amount: String, _ color: Tint) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(color.color)
            Text(amount).look(13, color, .medium)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .frame(height: 28)
        .background(
            scope.colors.surface.color, in: RoundedRectangle(cornerRadius: 11, style: .continuous)
        )
        .accessibilityElement(children: .ignore)
    }
}

struct FinanceWidget: Widget {
    var body: some WidgetConfiguration {
        let texts = WidgetTexts.current
        return StaticConfiguration(kind: "FinanceWidget", provider: MiraProvider()) { entry in
            FinanceWidgetView(entry: entry)
        }
        .mira(texts.financeName, texts.financeDescription, [.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    FinanceWidget()
} timeline: {
    MiraEntry(date: Date())
}
