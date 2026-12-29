import SwiftUI
import Observation

/// Активные темы и режим оформления (§2.3, §2.4).
/// Источник правды для UI; значения зеркалируются в App Group UserDefaults (их читают виджеты)
/// и в синглтон `AppSettings` (через `RootView`).
@MainActor
@Observable
final class ThemeManager {

    var mode: AppearanceMode {
        didSet { defaults.set(mode.rawValue, forKey: SharedDefaultsKey.appearanceMode) }
    }

    var activeLightID: String {
        didSet { defaults.set(activeLightID, forKey: SharedDefaultsKey.activeLightThemeID) }
    }

    var activeDarkID: String {
        didSet { defaults.set(activeDarkID, forKey: SharedDefaultsKey.activeDarkThemeID) }
    }

    /// Свои темы (до 10). Загружаются из SwiftData в `RootView`.
    private(set) var customThemes: [Theme] = []

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
        self.mode = AppearanceMode(rawValue: defaults.string(forKey: SharedDefaultsKey.appearanceMode) ?? "") ?? .system
        self.activeLightID = defaults.string(forKey: SharedDefaultsKey.activeLightThemeID) ?? BuiltInThemes.defaultLightID
        self.activeDarkID = defaults.string(forKey: SharedDefaultsKey.activeDarkThemeID) ?? BuiltInThemes.defaultDarkID
        if let data = defaults.data(forKey: SharedDefaultsKey.customThemesJSON),
           let themes = try? JSONDecoder().decode([Theme].self, from: data) {
            self.customThemes = themes
        }
    }

    // MARK: Списки

    var lightThemes: [Theme] { BuiltInThemes.light + customThemes.filter { !$0.isDark } }
    var darkThemes: [Theme] { BuiltInThemes.dark + customThemes.filter { $0.isDark } }

    func theme(id: String) -> Theme? {
        BuiltInThemes.theme(id: id) ?? customThemes.first { $0.id == id }
    }

    var activeLight: Theme { theme(id: activeLightID).flatMap { $0.isDark ? nil : $0 } ?? BuiltInThemes.claudeLight }
    var activeDark: Theme { theme(id: activeDarkID).flatMap { $0.isDark ? $0 : nil } ?? BuiltInThemes.claudeDark }

    // MARK: Разрешение

    /// Схема, которую навязываем окну: `nil` — системная.
    var preferredColorScheme: ColorScheme? {
        switch mode {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    /// Тема для текущей схемы окна.
    func theme(for scheme: ColorScheme) -> Theme {
        switch mode {
        case .light: activeLight
        case .dark: activeDark
        case .system: scheme == .dark ? activeDark : activeLight
        }
    }

    // MARK: Изменения

    /// Сделать тему активной (светлую или тёмную — по её типу).
    func activate(_ theme: Theme) {
        if theme.isDark { activeDarkID = theme.id } else { activeLightID = theme.id }
    }

    func isActive(_ theme: Theme) -> Bool {
        theme.isDark ? theme.id == activeDark.id : theme.id == activeLight.id
    }

    func setCustomThemes(_ themes: [Theme]) {
        customThemes = Array(themes.prefix(CustomThemeRecord.limit))
        if let data = try? JSONEncoder().encode(customThemes) {
            defaults.set(data, forKey: SharedDefaultsKey.customThemesJSON)
        }
    }
}
