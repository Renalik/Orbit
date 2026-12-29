import SwiftUI

/// Строки из String Catalog с учётом выбранного в приложении языка (§1, §11 «Профиль»).
///
/// Ключи семантические (`tab.home`), переводы ru + en лежат в `Resources/Localizable.xcstrings`.
/// Язык берётся из App Group UserDefaults, поэтому работает из любого потока и в расширениях.
enum L10n {

    /// Код языка (`ru`/`en`) или `nil` — системный.
    static var languageCode: String? {
        let raw = AppGroup.defaults.string(forKey: SharedDefaultsKey.language) ?? AppLanguage.system.rawValue
        switch AppLanguage(rawValue: raw) ?? .system {
        case .system: return nil
        case .ru: return "ru"
        case .en: return "en"
        }
    }

    /// Бандл с переводами выбранного языка (`<lang>.lproj`) или главный — для системного.
    static var bundle: Bundle {
        guard let code = languageCode,
              let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Переведённая строка по ключу.
    static func string(_ key: String) -> String {
        bundle.localizedString(forKey: key, value: nil, table: nil)
    }

    /// Переведённая строка с подстановкой (`%@`, `%lld`).
    static func format(_ key: String, _ args: CVarArg...) -> String {
        String(format: string(key), locale: locale, arguments: args)
    }

    /// Локаль для форматирования дат и чисел.
    static var locale: Locale {
        languageCode.map { Locale(identifier: $0 == "ru" ? "ru_RU" : "en_US") } ?? .autoupdatingCurrent
    }
}

extension Text {
    /// Текст по ключу String Catalog на выбранном в приложении языке.
    init(loc key: String) {
        self.init(LocalizedStringKey(key), bundle: L10n.bundle)
    }
}
