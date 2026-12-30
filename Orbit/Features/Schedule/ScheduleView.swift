import SwiftUI

/// Вкладка «Расписание». Наполнение — этап 3 (§5).
struct ScheduleView: View {
    var body: some View {
        PlaceholderScreen(titleKey: "tab.schedule", systemImage: "calendar", stageKey: "placeholder.stage3")
    }
}

#Preview("Светлая") { ScheduleView().environment(\.theme, BuiltInThemes.claudeLight) }
#Preview("Тёмная") { ScheduleView().environment(\.theme, BuiltInThemes.claudeDark).preferredColorScheme(.dark) }
