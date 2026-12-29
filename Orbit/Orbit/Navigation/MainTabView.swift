import SwiftUI

/// Нативный `TabView` iOS 26 (§2.2): плавающая стеклянная капсула,
/// выбранная вкладка — залитая иконка на стеклянной пилюле, остальные — серые контуры.
/// Каплю при перетаскивании пальцем рисует система — свою имитацию не делаем.
struct MainTabView: View {
    @Binding var selection: AppTab

    @Environment(\.theme) private var theme

    var body: some View {
        TabView(selection: $selection) {
            Tab(value: AppTab.home) {
                HomePlaceholderView()
            } label: {
                tabLabel(.home)
            }

            Tab(value: AppTab.schedule) {
                ScheduleView()
            } label: {
                tabLabel(.schedule)
            }

            Tab(value: AppTab.stats) {
                StatsView()
            } label: {
                tabLabel(.stats)
            }

            Tab(value: AppTab.ai) {
                ChatView()
            } label: {
                tabLabel(.ai)
            }

            Tab(value: AppTab.settings) {
                SettingsView()
            } label: {
                tabLabel(.settings)
            }
        }
        // Выбранная иконка: белая в тёмной теме, чёрная в светлой (или tabBarTint темы).
        .tint(theme.tabBarTint?.color ?? theme.textPrimary.color)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tabLabel(_ tab: AppTab) -> some View {
        Label {
            Text(loc: tab.titleKey)
        } icon: {
            tab.icon.image(selected: selection == tab)
        }
    }
}

#Preview("Таббар — светлая") {
    @Previewable @State var tab = AppTab.home
    MainTabView(selection: $tab)
        .environment(\.theme, BuiltInThemes.claudeLight)
        .environment(ThemeManager())
        .environment(LanguageManager())
        .preferredColorScheme(.light)
}

#Preview("Таббар — тёмная") {
    @Previewable @State var tab = AppTab.home
    MainTabView(selection: $tab)
        .environment(\.theme, BuiltInThemes.midnight)
        .environment(ThemeManager())
        .environment(LanguageManager())
        .preferredColorScheme(.dark)
}
