import SwiftUI

/// Вкладка «Статистика». Наполнение — этап 4 (§6).
struct StatsView: View {
    var body: some View {
        PlaceholderScreen(titleKey: "tab.stats", systemImage: "chart.bar.fill", stageKey: "placeholder.stage4")
    }
}

#Preview("Светлая") { StatsView().environment(\.theme, BuiltInThemes.claudeLight) }
#Preview("Тёмная") { StatsView().environment(\.theme, BuiltInThemes.claudeDark).preferredColorScheme(.dark) }
