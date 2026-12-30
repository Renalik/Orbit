import Foundation

/// Идентификаторы, общие для приложения и всех расширений.
/// Значения приходят из Info.plist (ключи `OrbitAppGroup`, `OrbitKeychainGroup`),
/// а туда — из одной переменной `ORBIT_BUNDLE_PREFIX` в project.yml.
enum AppGroup {

    /// `group.<prefix>.orbit`
    static var identifier: String {
        if let value = Bundle.main.object(forInfoDictionaryKey: "OrbitAppGroup") as? String,
           !value.isEmpty, !value.contains("$(") {
            return value
        }
        return "group.com.owner.orbit"
    }

    /// `<TeamID>.<prefix>.orbit.shared` — общий доступ к Keychain (ключи ИИ).
    static var keychainGroup: String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "OrbitKeychainGroup") as? String,
              !value.isEmpty, !value.contains("$(") else { return nil }
        return value
    }

    /// Папка контейнера App Group или `nil`, если группа не подписана
    /// (например, бесплатный аккаунт разработчика). Тогда приложение работает локально.
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    /// UserDefaults App Group (зеркало настроек для виджетов и расширений).
    /// Если группа недоступна — обычные `standard`, чтобы ничего не падало.
    static var defaults: UserDefaults {
        if containerURL != nil, let shared = UserDefaults(suiteName: identifier) {
            return shared
        }
        return .standard
    }
}

/// Ключи зеркала настроек в App Group UserDefaults.
enum SharedDefaultsKey {
    static let appearanceMode = "orbit.appearanceMode"
    static let activeLightThemeID = "orbit.activeLightThemeID"
    static let activeDarkThemeID = "orbit.activeDarkThemeID"
    static let customThemesJSON = "orbit.customThemesJSON"
    static let language = "orbit.language"
    static let userName = "orbit.userName"
    static let streakThreshold = "orbit.streakThreshold"
}
