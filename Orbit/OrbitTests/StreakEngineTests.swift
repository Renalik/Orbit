import Foundation
import Testing
@testable import Orbit

@Suite("Стрик и восстановители")
struct StreakEngineTests {

    let engine = StreakEngine(rules: StreakRules(threshold: 70), calendar: testCalendar)
    let start = day(2026, 12, 1)

    func d(_ offset: Int) -> Date { testCalendar.addingDays(offset, to: start) }

    /// N засчитанных дней подряд, начиная с `from`.
    func counted(_ n: Int, from: Int = 0, state: StreakSnapshot = StreakSnapshot()) -> StreakSnapshot {
        (0..<n).reduce(state) { s, i in engine.evaluate(s, day: d(from + i), outcome: .percent(100)) }
    }

    @Test("Засчитанные дни увеличивают стрик и рекорд")
    func counting() {
        let s = counted(5)
        #expect(s.current == 5)
        #expect(s.best == 5)
        #expect(!s.isBroken)
        #expect(s.lastCountedDate == d(4))
    }

    @Test("Порог: 70 % засчитывается, 69 % — нет")
    func threshold() {
        #expect(engine.isCounted(.percent(70)) == true)
        #expect(engine.isCounted(.percent(69.4)) == false)
        #expect(engine.isCounted(.noTasks) == nil)
        #expect(StreakRules(threshold: 20).threshold == 50)
        #expect(StreakRules(threshold: 120).threshold == 100)
    }

    @Test("День без задач стрик не обнуляет и не увеличивает")
    func dayWithoutTasks() {
        var s = counted(3)
        s = engine.evaluate(s, day: d(3), outcome: .noTasks)
        #expect(s.current == 3)
        #expect(!s.isBroken)
        s = engine.evaluate(s, day: d(4), outcome: .percent(80))
        #expect(s.current == 4)
    }

    @Test("Повторная обработка того же дня ничего не меняет")
    func idempotent() {
        let s = counted(3)
        #expect(engine.evaluate(s, day: d(2), outcome: .percent(0)) == s)
    }

    @Test("Сломанный день: стрик ждёт восстановления, осталось 2 дня")
    func brokenDay() {
        var s = counted(4)
        s = engine.evaluate(s, day: d(4), outcome: .percent(30))
        #expect(s.isBroken)
        #expect(s.brokenOn == d(4))
        #expect(s.current == 4)       // значение до поломки сохраняется
        #expect(engine.restoreDaysLeft(s, now: testCalendar.addingDays(1, to: d(4))) == 2)
        #expect(engine.restoreDaysLeft(s, now: testCalendar.addingDays(2, to: d(4))) == 1)
        #expect(engine.restoreDaysLeft(s, now: testCalendar.addingDays(3, to: d(4))) == nil)
    }

    @Test("Поломка при нулевом стрике ничего не ломает")
    func failWithZero() {
        let s = engine.evaluate(StreakSnapshot(), day: d(0), outcome: .percent(10))
        #expect(!s.isBroken)
        #expect(s.current == 0)
    }

    @Test("Восстановитель в течение 2 дней склеивает стрик и добавляет дни после поломки")
    func restoreWithinWindow() throws {
        var s = counted(15)               // 15 дней → 1 восстановитель
        #expect(s.restorers == 1)
        s = engine.evaluate(s, day: d(15), outcome: .percent(0))  // поломка
        s = engine.evaluate(s, day: d(16), outcome: .percent(90)) // засчитан, пока сломан
        #expect(s.current == 15)
        #expect(s.countedSinceBreak == 1)

        // На второй день после поломки, в 23:59 — ещё можно.
        let lastMoment = testCalendar.date(on: d(17), minute: 23 * 60 + 59)
        #expect(engine.canRestore(s, now: lastMoment))
        s = try engine.applyRestorer(s, now: lastMoment)
        #expect(!s.isBroken)
        #expect(s.restorers == 0)
        #expect(s.current == 16)
        #expect(s.best == 16)
        #expect(s.history.last?.kind == .restored)
    }

    @Test("На 3-й день стрик сгорает окончательно")
    func burnsOnThirdDay() {
        var s = counted(16)
        s = engine.evaluate(s, day: d(16), outcome: .percent(10))
        #expect(s.restorers == 1)

        let thirdDay = testCalendar.addingDays(3, to: d(16))
        #expect(!engine.canRestore(s, now: thirdDay))
        #expect(throws: StreakError.windowExpired) { try engine.applyRestorer(s, now: thirdDay) }

        s = engine.refresh(s, now: thirdDay)
        #expect(!s.isBroken)
        #expect(s.current == 0)
        #expect(s.best == 16)
        #expect(s.restorers == 1)          // запас не тратится
        #expect(s.history.last?.kind == .burned)
    }

    @Test("Сгорание при обработке дня: дни после поломки становятся новым стриком")
    func burnDuringEvaluation() {
        var s = counted(5)
        s = engine.evaluate(s, day: d(5), outcome: .percent(0))   // поломка
        s = engine.evaluate(s, day: d(6), outcome: .percent(100))
        s = engine.evaluate(s, day: d(7), outcome: .percent(100))
        s = engine.evaluate(s, day: d(8), outcome: .percent(100)) // 3-й день — сгорело
        #expect(!s.isBroken)
        #expect(s.current == 3)
        #expect(s.best == 5)
    }

    @Test("Без восстановителей применить нельзя")
    func noRestorers() {
        var s = counted(3)
        s = engine.evaluate(s, day: d(3), outcome: .percent(0))
        #expect(throws: StreakError.noRestorers) { try engine.applyRestorer(s, now: d(4)) }
        #expect(throws: StreakError.notBroken) { try engine.applyRestorer(counted(3), now: d(4)) }
    }

    @Test("+1 восстановитель за каждые 15 засчитанных дней подряд")
    func earnEvery15() {
        #expect(counted(14).restorers == 0)
        #expect(counted(15).restorers == 1)
        #expect(counted(29).restorers == 1)
        #expect(counted(30).restorers == 2)
        // Пустые дни не прерывают «подряд».
        var s = counted(10)
        s = engine.evaluate(s, day: d(10), outcome: .noTasks)
        s = counted(5, from: 11, state: s)
        #expect(s.restorers == 1)
    }

    @Test("Максимум 3 восстановителя")
    func maxThree() {
        let s = counted(100)
        #expect(s.current == 100)
        #expect(s.restorers == 3)
        #expect(s.history.filter { $0.kind == .restorerEarned }.count == 3)
    }

    @Test("Сгоревший стрик сбрасывает прогресс к восстановителю")
    func burnResetsProgress() {
        var s = counted(10)
        s = engine.evaluate(s, day: d(10), outcome: .percent(0))
        s = engine.refresh(s, now: d(14))
        #expect(s.daysSinceLastRestorer == 0)
        s = counted(14, from: 14, state: s)
        #expect(s.restorers == 0)
        s = counted(1, from: 28, state: s)
        #expect(s.restorers == 1)
    }

    @Test("Вторая поломка до восстановления сжигает первую")
    func secondBreak() {
        var s = counted(5)
        s = engine.evaluate(s, day: d(5), outcome: .percent(0))
        s = engine.evaluate(s, day: d(6), outcome: .percent(100))
        s = engine.evaluate(s, day: d(7), outcome: .percent(0))
        #expect(s.isBroken)
        #expect(s.brokenOn == d(7))
        #expect(s.current == 1)
        #expect(s.best == 5)
    }
}
