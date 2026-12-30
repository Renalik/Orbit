import Foundation

// Чистые доменные типы без SwiftData — их используют сервисы расчётов и тесты.

/// Статус задачи дня (§3).
enum TaskStatus: String, Codable, CaseIterable, Sendable {
    case pending
    case done
    case partial
    case missed
    case cancelled
}

/// Откуда задача: разовая или экземпляр шаблона «Моей недели».
enum TaskSourceKind: String, Codable, Sendable {
    case oneOff
    case template
}

/// Действие переопределения шаблона на конкретный день.
enum TemplateOverrideAction: String, Codable, Sendable {
    case skip
    case modify
}

/// Источник экранного времени за день.
enum ScreenTimeSource: String, Codable, Sendable {
    case auto
    case manual
    case mixed
}

/// Роль сообщения в чате.
enum ChatRole: String, Codable, Sendable {
    case user
    case assistant
    case system
    case tool
}

/// Статус проактивного совета ИИ.
enum AISuggestionStatus: String, Codable, Sendable {
    case new
    case accepted
    case dismissed
}

/// Пауза внутри фокус-сессии.
struct PausedInterval: Codable, Hashable, Sendable {
    var start: Date
    var end: Date?
}

/// Ограничения частичного выполнения (§4.5: 5–95 %, шаг 5).
enum PartialPercent {
    static let range: ClosedRange<Int> = 5...95
    static let step = 5

    /// Приводит значение к допустимому: в диапазон и к шагу 5.
    static func clamp(_ value: Int) -> Int {
        let bounded = min(max(value, range.lowerBound), range.upperBound)
        let snapped = Int((Double(bounded) / Double(step)).rounded()) * step
        return min(max(snapped, range.lowerBound), range.upperBound)
    }
}
