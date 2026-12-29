import SwiftUI
import Observation

/// Переключатель языка интерфейса: Системный / Русский / English.
/// Смена применяется сразу (корень пересобирается через `.id(language)`),
/// а системные диалоги iOS подхватят язык после перезапуска (через `AppleLanguages`).
@MainActor
@Observable
final class LanguageManager {

    var language: AppLanguage {
        didSet { apply() }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
        self.language = AppLanguage(rawValue: defaults.string(forKey: SharedDefaultsKey.language) ?? "") ?? .system
    }

    /// Локаль для `\.locale` (даты, числа, «Вт, 29 декабря»).
    var locale: Locale {
        switch language {
        case .system: .autoupdatingCurrent
        case .ru: Locale(identifier: "ru_RU")
        case .en: Locale(identifier: "en_US")
        }
    }

    private func apply() {
        defaults.set(language.rawValue, forKey: SharedDefaultsKey.language)
        switch language {
        case .system:
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        case .ru:
            UserDefaults.standard.set(["ru"], forKey: "AppleLanguages")
        case .en:
            UserDefaults.standard.set(["en"], forKey: "AppleLanguages")
        }
    }
}
