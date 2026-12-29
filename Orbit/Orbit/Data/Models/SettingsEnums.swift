import Foundation

/// Режим оформления (§2.3).
enum AppearanceMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case system, light, dark
    var id: String { rawValue }
}

/// Язык интерфейса (§1, §11).
enum AppLanguage: String, Codable, CaseIterable, Identifiable, Sendable {
    case system
    case ru
    case en
    var id: String { rawValue }
}

/// Стиль прогресс-бара 270° (§10.1). Реализация — этап 2.
enum GaugeStyleKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case halo       // «Ореол» — по умолчанию
    case glass      // «Стекло»
    case ticks      // «Деления»
    case neon       // «Неон»
    case segments   // «Сегменты»
    var id: String { rawValue }
}

/// Стиль диаграмм (§10.2). Реализация — этап 4.
enum ChartStyleKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case rounded, gradient, minimal
    var id: String { rawValue }
}

/// Форма клеток тепловой карты.
enum HeatmapCellShape: String, Codable, CaseIterable, Identifiable, Sendable {
    case roundedSquare, square, circle
    var id: String { rawValue }
}

/// Сезонные эффекты (§10.3). Реализация — этап 6.
enum SeasonalEffectKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case off, auto, snow, sakura, fireflies, leaves
    var id: String { rawValue }
}
