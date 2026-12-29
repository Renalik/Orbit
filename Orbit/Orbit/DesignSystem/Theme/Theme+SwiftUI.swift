import SwiftUI

extension HexColor {
    /// Цвет SwiftUI в sRGB.
    var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

extension Theme {
    var colorScheme: ColorScheme { isDark ? .dark : .light }

    var fontDesign: Font.Design {
        switch font {
        case .sfPro: .default
        case .sfRounded: .rounded
        case .newYork: .serif
        case .sfMono: .monospaced
        }
    }

    /// Градиент кольца/дуги «по ходу».
    func gradient(_ colors: [HexColor]) -> Gradient {
        Gradient(colors: colors.map(\.color))
    }
}

extension EnvironmentValues {
    /// Активная тема. Задаётся в корне (`RootView`), читается всеми вью: `@Environment(\.theme)`.
    @Entry var theme: Theme = BuiltInThemes.claudeLight
}
