import Foundation

/// Фон экрана темы.
enum ThemeBackground: Codable, Hashable, Sendable {
    case solid(color: HexColor)
    /// 2…4 цвета, угол в градусах (0 = слева направо, 90 = сверху вниз).
    case gradient(stops: [HexColor], angle: Double)
    /// 9 цветов сетки 3×3 (`MeshGradient`).
    case mesh(colors: [HexColor])

    /// Основной цвет фона (для превью, виджетов, статус-бара).
    var primaryColor: HexColor {
        switch self {
        case .solid(let c): return c
        case .gradient(let stops, _): return stops.first ?? .black
        case .mesh(let colors): return colors[safe: 4] ?? colors.first ?? .black
        }
    }

    /// Приведение к допустимой форме.
    func normalized() -> ThemeBackground {
        switch self {
        case .solid:
            return self
        case .gradient(let stops, let angle):
            var s = Array(stops.prefix(4))
            if s.isEmpty { return .solid(color: .black) }
            while s.count < 2 { s.append(s[0]) }
            return .gradient(stops: s, angle: angle.truncatingRemainder(dividingBy: 360))
        case .mesh(let colors):
            if colors.isEmpty { return .solid(color: .black) }
            var c = Array(colors.prefix(9))
            while c.count < 9 { c.append(c[c.count % max(colors.count, 1)]) }
            return .mesh(colors: c)
        }
    }
}

enum SurfaceStyle: String, Codable, CaseIterable, Sendable {
    case glass
    case solid
}

enum ThemeFont: String, Codable, CaseIterable, Sendable {
    case sfPro
    case sfRounded
    case newYork
    case sfMono
}

struct CheckboxColors: Codable, Hashable, Sendable {
    var done: HexColor
    var partial: HexColor
    var missed: HexColor
}

/// Крупные блоки интерфейса, которые можно перекрасить по отдельности (§2.3).
enum BlockID: String, Codable, CaseIterable, Identifiable, Sendable, CodingKeyRepresentable {
    // Главная
    case homeGauge, homeStats, homeNewTask, homeScreenTime, homeTasks, homeHeatmap, homeFocusButton
    // Статистика
    case statsRings, statsChart, statsCategories, statsStreak, statsHeatmap, statsScreenTimeReport, statsTips
    // Расписание
    case scheduleTimeline, scheduleWeekStrip, scheduleSegment
    // Чат
    case chatUserBubble, chatInput, chatHeader
    // Общее
    case tabBar, settingsSection, sheet

    var id: String { rawValue }

    /// Ключ локализованного названия блока (для редактора темы).
    var titleKey: String { "block.\(rawValue)" }
}

/// Тема оформления (§2.3). Встроенные — в коде (`BuiltInThemes`), свои — в SwiftData (до 10).
struct Theme: Codable, Hashable, Identifiable, Sendable {
    var id: String
    var name: String
    var isDark: Bool
    var isBuiltIn: Bool

    var background: ThemeBackground
    var surfaceStyle: SurfaceStyle
    var glassTint: HexColor?
    /// 0…0.6
    var glassTintOpacity: Double
    var solidSurface: HexColor
    /// 12…36
    var cornerRadius: Double

    var textPrimary: HexColor
    var textSecondary: HexColor
    /// Кнопки, пузырь пользователя в чате, выделения.
    var accent: HexColor

    /// Градиенты колец: [начало, конец].
    var ringTasks: [HexColor]
    var ringPhone: [HexColor]
    var ringFocus: [HexColor]

    var chartColors: [HexColor]
    /// 5 уровней: 0 %, 1–25, 26–50, 51–75, 76–100.
    var heatmap: [HexColor]
    /// День без задач.
    var heatmapEmpty: HexColor
    var checkbox: CheckboxColors
    var tabBarTint: HexColor?
    var font: ThemeFont
    var blockOverrides: [BlockID: HexColor]

    static let cornerRadiusRange: ClosedRange<Double> = 12...36
    static let glassTintOpacityRange: ClosedRange<Double> = 0...0.6

    // MARK: Доступ к цветам

    /// Свой цвет блока, если задан.
    func override(for block: BlockID) -> HexColor? { blockOverrides[block] }

    /// Цвет блока: переопределение или значение по умолчанию.
    func color(for block: BlockID, default fallback: HexColor) -> HexColor {
        blockOverrides[block] ?? fallback
    }

    /// Цвет уровня тепловой карты (0 — нет данных, 1…5 — уровни).
    func heatmapColor(level: Int) -> HexColor {
        guard level > 0 else { return heatmapEmpty }
        return heatmap[safe: level - 1] ?? accent
    }

    /// Цвет категории/столбца по индексу, если у категории нет своего цвета.
    func chartColor(at index: Int) -> HexColor {
        guard !chartColors.isEmpty else { return accent }
        return chartColors[((index % chartColors.count) + chartColors.count) % chartColors.count]
    }

    // MARK: Нормализация

    /// Приводит все значения к допустимым диапазонам (важно для тем от ИИ и импорта).
    func normalized() -> Theme {
        var t = self
        t.background = background.normalized()
        t.glassTintOpacity = min(max(glassTintOpacity, Self.glassTintOpacityRange.lowerBound), Self.glassTintOpacityRange.upperBound)
        t.cornerRadius = min(max(cornerRadius, Self.cornerRadiusRange.lowerBound), Self.cornerRadiusRange.upperBound)
        t.ringTasks = Self.pair(ringTasks, fallback: accent)
        t.ringPhone = Self.pair(ringPhone, fallback: accent)
        t.ringFocus = Self.pair(ringFocus, fallback: accent)
        if t.chartColors.isEmpty { t.chartColors = [t.ringTasks[0], t.ringPhone[0], t.ringFocus[0], accent] }
        if t.heatmap.count != 5 { t.heatmap = Self.defaultHeatmap(accent: accent) }
        return t
    }

    static func pair(_ colors: [HexColor], fallback: HexColor) -> [HexColor] {
        switch colors.count {
        case 0: return [fallback, fallback.lightened(0.15)]
        case 1: return [colors[0], colors[0].lightened(0.15)]
        default: return Array(colors.prefix(2))
        }
    }

    /// Уровни тепловой карты по умолчанию: акцент с прозрачностью 0.2 / 0.4 / 0.6 / 0.8 / 1.0 (§2.4).
    static func defaultHeatmap(accent: HexColor) -> [HexColor] {
        [0.2, 0.4, 0.6, 0.8, 1.0].map { accent.withAlpha($0) }
    }

    /// Копия встроенной темы для редактирования («Дублировать»).
    func duplicated(name: String) -> Theme {
        var t = self
        t.id = "custom-" + UUID().uuidString.lowercased()
        t.name = name
        t.isBuiltIn = false
        return t
    }
}

// MARK: - Мягкое декодирование (темы от ИИ и импорт)

extension Theme {
    private enum CodingKeys: String, CodingKey {
        case id, name, isDark, isBuiltIn, background, surfaceStyle, glassTint, glassTintOpacity
        case solidSurface, cornerRadius, textPrimary, textSecondary, accent
        case ringTasks, ringPhone, ringFocus, chartColors, heatmap, heatmapEmpty, checkbox
        case tabBarTint, font, blockOverrides
    }

    /// Отсутствующие поля берутся из базовой темы (Claude Light / Claude Dark),
    /// значения приводятся к диапазонам. Неизвестные ключи `blockOverrides` пропускаются.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let isDark = try c.decodeIfPresent(Bool.self, forKey: .isDark) ?? false
        let base = isDark ? BuiltInThemes.claudeDark : BuiltInThemes.claudeLight

        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "custom-" + UUID().uuidString.lowercased()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? base.name
        self.isDark = isDark
        isBuiltIn = try c.decodeIfPresent(Bool.self, forKey: .isBuiltIn) ?? false
        background = try c.decodeIfPresent(ThemeBackground.self, forKey: .background) ?? base.background
        surfaceStyle = try c.decodeIfPresent(SurfaceStyle.self, forKey: .surfaceStyle) ?? base.surfaceStyle
        glassTint = try c.decodeIfPresent(HexColor.self, forKey: .glassTint)
        glassTintOpacity = try c.decodeIfPresent(Double.self, forKey: .glassTintOpacity) ?? base.glassTintOpacity
        solidSurface = try c.decodeIfPresent(HexColor.self, forKey: .solidSurface) ?? base.solidSurface
        cornerRadius = try c.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? base.cornerRadius
        textPrimary = try c.decodeIfPresent(HexColor.self, forKey: .textPrimary) ?? base.textPrimary
        textSecondary = try c.decodeIfPresent(HexColor.self, forKey: .textSecondary) ?? textPrimary.withAlpha(0.6)
        accent = try c.decodeIfPresent(HexColor.self, forKey: .accent) ?? base.accent
        ringTasks = try c.decodeIfPresent([HexColor].self, forKey: .ringTasks) ?? base.ringTasks
        ringPhone = try c.decodeIfPresent([HexColor].self, forKey: .ringPhone) ?? base.ringPhone
        ringFocus = try c.decodeIfPresent([HexColor].self, forKey: .ringFocus) ?? base.ringFocus
        chartColors = try c.decodeIfPresent([HexColor].self, forKey: .chartColors) ?? []
        heatmap = try c.decodeIfPresent([HexColor].self, forKey: .heatmap) ?? []
        heatmapEmpty = try c.decodeIfPresent(HexColor.self, forKey: .heatmapEmpty) ?? textPrimary.withAlpha(0.06)
        checkbox = try c.decodeIfPresent(CheckboxColors.self, forKey: .checkbox) ?? base.checkbox
        tabBarTint = try c.decodeIfPresent(HexColor.self, forKey: .tabBarTint)
        font = try c.decodeIfPresent(ThemeFont.self, forKey: .font) ?? base.font

        let rawOverrides = try c.decodeIfPresent([String: HexColor].self, forKey: .blockOverrides) ?? [:]
        blockOverrides = Dictionary(uniqueKeysWithValues: rawOverrides.compactMap { key, value in
            BlockID(rawValue: key).map { ($0, value) }
        })

        self = normalized()
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(isDark, forKey: .isDark)
        try c.encode(isBuiltIn, forKey: .isBuiltIn)
        try c.encode(background, forKey: .background)
        try c.encode(surfaceStyle, forKey: .surfaceStyle)
        try c.encodeIfPresent(glassTint, forKey: .glassTint)
        try c.encode(glassTintOpacity, forKey: .glassTintOpacity)
        try c.encode(solidSurface, forKey: .solidSurface)
        try c.encode(cornerRadius, forKey: .cornerRadius)
        try c.encode(textPrimary, forKey: .textPrimary)
        try c.encode(textSecondary, forKey: .textSecondary)
        try c.encode(accent, forKey: .accent)
        try c.encode(ringTasks, forKey: .ringTasks)
        try c.encode(ringPhone, forKey: .ringPhone)
        try c.encode(ringFocus, forKey: .ringFocus)
        try c.encode(chartColors, forKey: .chartColors)
        try c.encode(heatmap, forKey: .heatmap)
        try c.encode(heatmapEmpty, forKey: .heatmapEmpty)
        try c.encode(checkbox, forKey: .checkbox)
        try c.encodeIfPresent(tabBarTint, forKey: .tabBarTint)
        try c.encode(font, forKey: .font)
        try c.encode(Dictionary(uniqueKeysWithValues: blockOverrides.map { ($0.key.rawValue, $0.value) }),
                     forKey: .blockOverrides)
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
