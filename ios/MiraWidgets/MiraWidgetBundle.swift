import SwiftUI
import WidgetKit

@main
struct MiraWidgetBundle: WidgetBundle {
    var body: some Widget {
        TodayHabitsWidget()
        FriendsRaceWidget()
        LiveRhythmWidget()
        MoodWidget()
        SingleStreakWidget()
        AllStreaksWidget()
        FinanceWidget()
        DreamsWidget()
    }
}
