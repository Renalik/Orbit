import SwiftUI

/// Отступы и размеры (§2.1). Во вью — только эти токены, без «магических чисел».
enum Spacing {
    /// Отступ от краёв экрана.
    static let screenEdge: CGFloat = 16
    /// Между блоками.
    static let blockGap: CGFloat = 12
    /// Внутренний отступ карточки.
    static let cardPadding: CGFloat = 16
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum Sizes {
    /// Высота парных блоков на главной (§4.3).
    static let pairedBlockHeight: CGFloat = 96
    static let iconButton: CGFloat = 44
    static let segmentHeight: CGFloat = 40
    /// Превью темы в галерее.
    static let themePreview = CGSize(width: 104, height: 140)
}

/// Анимации (§2.1).
enum Motion {
    /// `spring(response: 0.4, dampingFraction: 0.8)` — по умолчанию везде.
    static let spring = Animation.spring(response: 0.4, dampingFraction: 0.8)
    /// Для переключателей метрик (§6.3).
    static let metricSpring = Animation.spring(response: 0.45, dampingFraction: 0.8)

    /// С учётом «Уменьшения движения»: вместо пружины — короткий fade.
    static func standard(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.15) : spring
    }
}

/// Непрозрачности, которые используются поверх цветов темы.
enum Opacity {
    static let selectionFill: Double = 0.12
    static let hairline: Double = 0.08
    static let pressedScale: CGFloat = 0.97
    static let blockOverrideTint: Double = 0.35
}
