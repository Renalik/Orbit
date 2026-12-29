import Foundation
import Testing
@testable import Orbit

@Suite("Пометка missed в полночь")
struct MissedTaskMarkerTests {

    let marker = MissedTaskMarker(calendar: testCalendar)

    @Test("Pending прошлых дней → missed, сегодняшние и завершённые не трогаются")
    func marking() {
        let yesterdayPending = MissedCheckInput(id: UUID(), day: day(2026, 12, 28), status: .pending)
        let oldPending = MissedCheckInput(id: UUID(), day: day(2026, 12, 1), status: .pending)
        let yesterdayDone = MissedCheckInput(id: UUID(), day: day(2026, 12, 28), status: .done)
        let yesterdayPartial = MissedCheckInput(id: UUID(), day: day(2026, 12, 28), status: .partial)
        let todayPending = MissedCheckInput(id: UUID(), day: day(2026, 12, 29), status: .pending)
        let tomorrowPending = MissedCheckInput(id: UUID(), day: day(2026, 12, 30), status: .pending)

        let ids = marker.idsToMarkMissed(
            [yesterdayPending, oldPending, yesterdayDone, yesterdayPartial, todayPending, tomorrowPending],
            now: day(2026, 12, 29, 0, 0)
        )
        #expect(Set(ids) == [yesterdayPending.id, oldPending.id])
    }

    @Test("За минуту до полуночи сегодняшние ещё pending")
    func beforeMidnight() {
        let t = MissedCheckInput(id: UUID(), day: day(2026, 12, 29), status: .pending)
        #expect(marker.idsToMarkMissed([t], now: day(2026, 12, 29, 23, 59)).isEmpty)
        #expect(marker.idsToMarkMissed([t], now: day(2026, 12, 30, 0, 0)) == [t.id])
    }

    @Test("Следующий запуск — ближайшая полночь")
    func nextRun() {
        #expect(marker.nextRun(after: day(2026, 12, 29, 21, 36)) == day(2026, 12, 30))
    }
}
