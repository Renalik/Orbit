import Foundation

/// Цвет темы в виде `#RRGGBB` / `#RRGGBBAA`. Codable как одна строка — так тему удобно
/// хранить, экспортировать и генерировать через ИИ (§2.3).
struct HexColor: Hashable, Sendable, Codable, CustomStringConvertible, ExpressibleByStringLiteral {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    /// Компоненты квантуются до 8 бит, чтобы цвет совпадал сам с собой после записи в hex.
    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = Self.quantize(red)
        self.green = Self.quantize(green)
        self.blue = Self.quantize(blue)
        self.alpha = Self.quantize(alpha)
    }

    /// `#RGB`, `#RRGGBB`, `#RRGGBBAA` (решётка необязательна). Некорректная строка → `nil`.
    init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        if s.count == 3 { s = s.map { "\($0)\($0)" }.joined() }
        guard s.count == 6 || s.count == 8, let value = UInt64(s, radix: 16) else { return nil }
        if s.count == 6 {
            self.init(red: Double((value >> 16) & 0xFF) / 255,
                      green: Double((value >> 8) & 0xFF) / 255,
                      blue: Double(value & 0xFF) / 255)
        } else {
            self.init(red: Double((value >> 24) & 0xFF) / 255,
                      green: Double((value >> 16) & 0xFF) / 255,
                      blue: Double((value >> 8) & 0xFF) / 255,
                      alpha: Double(value & 0xFF) / 255)
        }
    }

    /// Для литералов во встроенных темах. Некорректный литерал — ошибка программиста.
    init(stringLiteral value: String) {
        guard let parsed = HexColor(hex: value) else {
            preconditionFailure("Bad hex color literal: \(value)")
        }
        self = parsed
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)
        guard let parsed = HexColor(hex: string) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid hex color \(string)")
        }
        self = parsed
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(hexString)
    }

    var hexString: String {
        let r = Self.byte(red), g = Self.byte(green), b = Self.byte(blue), a = Self.byte(alpha)
        return a == 255
            ? String(format: "#%02X%02X%02X", r, g, b)
            : String(format: "#%02X%02X%02X%02X", r, g, b, a)
    }

    var description: String { hexString }

    /// Смешивание с белым: 0.15 = на ~15 % светлее (для градиентов колец, §2.4).
    func lightened(_ amount: Double) -> HexColor {
        mixed(with: HexColor(red: 1, green: 1, blue: 1, alpha: alpha), amount: amount)
    }

    /// Смешивание с чёрным.
    func darkened(_ amount: Double) -> HexColor {
        mixed(with: HexColor(red: 0, green: 0, blue: 0, alpha: alpha), amount: amount)
    }

    func mixed(with other: HexColor, amount: Double) -> HexColor {
        let t = Self.unit(amount)
        return HexColor(red: red + (other.red - red) * t,
                        green: green + (other.green - green) * t,
                        blue: blue + (other.blue - blue) * t,
                        alpha: alpha + (other.alpha - alpha) * t)
    }

    func withAlpha(_ value: Double) -> HexColor {
        HexColor(red: red, green: green, blue: blue, alpha: value)
    }

    /// Относительная яркость (WCAG) — для выбора контрастного текста поверх цвета.
    var luminance: Double {
        func channel(_ c: Double) -> Double { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
    }

    var isLight: Bool { luminance > 0.5 }

    static let white: HexColor = "#FFFFFF"
    static let black: HexColor = "#000000"

    private static func unit(_ v: Double) -> Double { min(max(v, 0), 1) }
    private static func quantize(_ v: Double) -> Double { Double(byte(v)) / 255 }
    private static func byte(_ v: Double) -> Int { Int((unit(v) * 255).rounded()) }
}
