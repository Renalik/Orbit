import SwiftUI

/// Вкладка «Настройки» на этапе 1: язык, режим оформления, активные светлая и тёмная темы.
/// Полные 17 групп настроек (§11) — этап 6.
struct SettingsView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(LanguageManager.self) private var languageManager
    @Environment(\.theme) private var theme

    var body: some View {
        @Bindable var themeManager = themeManager
        @Bindable var languageManager = languageManager

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.blockGap) {
                    section("settings.language") {
                        GlassSegmentedControl(selection: $languageManager.language,
                                              options: AppLanguage.allCases,
                                              block: .settingsSection) { Text(loc: "language.\($0.rawValue)") }
                    }

                    section("settings.appearance") {
                        GlassSegmentedControl(selection: $themeManager.mode,
                                              options: AppearanceMode.allCases,
                                              block: .settingsSection) { Text(loc: "appearance.\($0.rawValue)") }
                    }

                    section("settings.lightTheme") {
                        gallery(themeManager.lightThemes)
                    }

                    section("settings.darkTheme") {
                        gallery(themeManager.darkThemes)
                    }

                    Text(loc: "settings.moreLater")
                        .font(.footnote)
                        .foregroundStyle(theme.textSecondary.color)
                        .padding(.horizontal, Spacing.xs)
                }
                .padding(.horizontal, Spacing.screenEdge)
                .padding(.bottom, Spacing.xxl)
            }
            .background { ThemedBackground() }
            .navigationTitle(Text(loc: "tab.settings"))
        }
    }

    private func section<Content: View>(_ titleKey: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text(loc: titleKey)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.textSecondary.color)
                .padding(.horizontal, Spacing.xs)
            content()
        }
    }

    private func gallery(_ themes: [Theme]) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.m) {
                ForEach(themes) { item in
                    ThemePreviewCard(theme: item, isSelected: themeManager.isActive(item)) {
                        withAnimation(Motion.spring) { themeManager.activate(item) }
                    }
                }
            }
            .padding(.vertical, Spacing.xs)
            .padding(.horizontal, Spacing.xs)
        }
        .scrollIndicators(.hidden)
        .sensoryFeedback(.selection, trigger: themes.filter { themeManager.isActive($0) }.map(\.id))
    }
}

#Preview("Светлая") {
    SettingsView()
        .environment(ThemeManager())
        .environment(LanguageManager())
        .environment(\.theme, BuiltInThemes.claudeLight)
}

#Preview("Тёмная") {
    SettingsView()
        .environment(ThemeManager())
        .environment(LanguageManager())
        .environment(\.theme, BuiltInThemes.claudeDark)
        .preferredColorScheme(.dark)
}
