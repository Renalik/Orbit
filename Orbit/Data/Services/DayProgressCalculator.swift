import Foundation

/// Минимум, который нужен для расчёта процента дня.
struct TaskScoreInput: Hashable, Sendable {
    var status: TaskStatus
    var partialPercent: Int?

    init(status: TaskStatus, partialPercent: Int? = nil) {
        self.status = status
        self.partialPercent = partialPercent
    }
}

/// Итог дня: либо «нет данных» (нет задач), либо процент 0…100.
enum DayOutcome: Hashable, Sendable {
    case noTasks
    case percent(Double)

    var percentValue: Double? {
        if case .percent(let value) = self { return value }
        return nil
    }
}

/// Процент дня (§3 «Правила расчёта»).
/// Среднее по задачам дня, кроме `cancelled`: done = 100, partial = partialPercent, pending/missed = 0.
/// День без задач (или только отменённые) — «нет данных».
enum DayProgressCalculator {

    static func score(of task: TaskScoreInput) -> Double? {
        switch task.status {
        case .cancelled: return nil
        case .done: return 100
        case .partial: return Double(PartialPercent.clamp(task.partialPercent ?? PartialPercent.range.lowerBound))
        case .pending, .missed: return 0
        }
    }

    static func outcome(for tasks: [TaskScoreInput]) -> DayOutcome {
        let scores = tasks.compactMap(score(of:))
        guard !scores.isEmpty else { return .noTasks }
        return .percent(scores.reduce(0, +) / Double(scores.count))
    }

    /// Процент дня или `nil`, если задач нет.
    static func percent(for tasks: [TaskScoreInput]) -> Double? {
        outcome(for: tasks).percentValue
    }

    /// Целый процент для показа (округление к ближайшему).
    static func displayPercent(for tasks: [TaskScoreInput]) -> Int? {
        percent(for: tasks).map { Int($0.rounded()) }
    }

    /// Счётчики «выполнено N из M» (отменённые не считаются; частичные — не выполнены).
    static func counts(for tasks: [TaskScoreInput]) -> (done: Int, total: Int) {
        let active = tasks.filter { $0.status != .cancelled }
        return (active.filter { $0.status == .done }.count, active.count)
    }

    /// Уровень тепловой карты: 0 — нет данных, 1…5 — 0 %, 1–25, 26–50, 51–75, 76–100 (§2.3).
    static func heatmapLevel(for outcome: DayOutcome) -> Int {
        guard case .percent(let raw) = outcome else { return 0 }
        let p = Int(raw.rounded())
        switch p {
        case ..<1: return 1
        case 1...25: return 2
        case 26...50: return 3
        case 51...75: return 4
        default: return 5
        }
    }
}
