import SwiftUI
import SwiftData
import UIKit

/// Корень: выбирает тему под схему окна, навязывает схему/шрифт/язык и держит таббар.
struct RootView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(LanguageManager.self) private var languageManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @Query(sort: \CustomThemeRecord.createdAt) private var customThemeRecords: [CustomThemeRecord]

    @State private var selectedTab: AppTab = .home

    var body: some View {
        let theme = themeManager.theme(for: colorScheme)

        MainTabView(selection: $selectedTab)
            // При смене языка пересобираем дерево, чтобы все тексты перечитались из нужного .lproj.
            .id(languageManager.language)
            .environment(\.theme, theme)
            .environment(\.locale, languageManager.locale)
            .fontDesign(theme.fontDesign)
            .tint(theme.accent.color)
            .preferredColorScheme(themeManager.preferredColorScheme)
            .task(id: customThemeRecords.map(\.updatedAt)) {
                themeManager.setCustomThemes(customThemeRecords.compactMap(\.theme))
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { DayMaintenance.run(in: modelContext) }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                // Полночь / смена пояса: пометить пропуски и догенерировать дни.
                DayMaintenance.run(in: modelContext)
            }
            .onChange(of: themeManager.mode) { syncSettings() }
            .onChange(of: themeManager.activeLightID) { syncSettings() }
            .onChange(of: themeManager.activeDarkID) { syncSettings() }
            .onChange(of: languageManager.language) { syncSettings() }
    }

    /// Зеркалирование в синглтон `AppSettings` (источник для бэкапа, §12.5).
    private func syncSettings() {
        let settings = DataBootstrap.settings(in: modelContext)
        settings.appearanceMode = themeManager.mode
        settings.activeLightThemeID = themeManager.activeLightID
        settings.activeDarkThemeID = themeManager.activeDarkID
        settings.language = languageManager.language
        try? modelContext.save()
    }
}
