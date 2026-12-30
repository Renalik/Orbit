import Foundation

/// Снимок задачи для пометки пропусков.
struct MissedCheckInput: Hashable, Sendable {
    var id: UUID
    var day: Date
    var status: TaskStatus
}

/// Пропуск (§3): в 00:00 все `pending` задачи прошедших дней → `missed`.
/// Задачи на завтра не переносятся.
struct MissedTaskMarker: Sendable {

    var calendar: OrbitCalendar = .current

    /// ID задач, которые нужно пометить `missed` на момент `now`.
    func idsToMarkMissed(_ tasks: [MissedCheckInput], now: Date) -> [UUID] {
        let today = calendar.startOfDay(now)
        return tasks
            .filter { $0.status == .pending && calendar.startOfDay($0.day) < today }
            .map(\.id)
    }

    /// Следующая полночь — когда снова запускать проверку.
    func nextRun(after now: Date) -> Date {
        calendar.addingDays(1, to: calendar.startOfDay(now))
    }
}
