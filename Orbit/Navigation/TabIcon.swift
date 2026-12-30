import SwiftUI

/// Иконки таббара (§2.2). Пары «контур / заливка» в одном месте:
/// когда отдельный агент нарисует свои иконки, меняется только этот enum (`.asset`).
enum TabIcon: Sendable {
    case home
    case schedule
    case stats
    case ai
    case settings

    enum Source: Sendable {
        case symbol(String)
        case asset(String)
    }

    /// Невыбранная вкладка — контур.
    var outline: Source {
        switch self {
        case .home: .symbol("house")
        case .schedule: .symbol("calendar")
        case .stats: .symbol("chart.bar")
        case .ai: .symbol("bubble.left")
        case .settings: .symbol("gearshape")
        }
    }

    /// Выбранная вкладка — заливка.
    /// У `calendar` нет отдельного `.fill`-символа: заливку даёт `symbolVariant(.fill)` в `image(selected:)`.
    var filled: Source {
        switch self {
        case .home: .symbol("house.fill")
        case .schedule: .symbol("calendar")
        case .stats: .symbol("chart.bar.fill")
        case .ai: .symbol("bubble.left.fill")
        case .settings: .symbol("gearshape.fill")
        }
    }

    /// Готовая картинка для состояния вкладки.
    func image(selected: Bool) -> some View {
        let source = selected ? filled : outline
        return Self.image(for: source)
            .environment(\.symbolVariants, selected ? .fill : .none)
    }

    private static func image(for source: Source) -> Image {
        switch source {
        case .symbol(let name): Image(systemName: name)
        case .asset(let name): Image(name)
        }
    }
}
