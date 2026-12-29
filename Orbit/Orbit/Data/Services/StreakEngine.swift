import Foundation

/// Событие в истории стрика.
struct StreakEvent: Codable, Hashable, Sendable {
    enum Kind: String, Codable, Sendable {
        case counted         // день засчитан
        case broken          // день ниже порога — стрик сломан, можно восстановить
        case restored        // применён восстановитель
        case burned          // окно восстановления прошло — стрик сгорел
        case restorerEarned  // +1 восстановитель
    }

    var kind: Kind
    var date: Date
    /// Значение стрика после события (для `restorerEarned` — число восстановителей).
    var value: Int
}

/// Состояние стрика (§3 `StreakState`, §9). Чистое значение — хранится в SwiftData как `StreakStateRecord`.
struct StreakSnapshot: Codable, Hashable, Sendable {
    /// Текущая длина стрика. Пока стрик сломан и ждёт восстановления, хранит значение до поломки.
    var current: Int = 0
    var best: Int = 0
    /// Последний обработанный день (засчитанный, сломанный или пропущенный без задач).
    var lastCountedDate: Date?
    /// Восстановители в запасе, 0…3.
    var restorers: Int = 0
    /// Засчитанных дней подряд с последнего полученного восстановителя (0…14).
    var daysSinceLastRestorer: Int = 0
    /// День, в который стрик сломался. `nil` — стрик цел.
    var brokenOn: Date?
    /// Засчитанные дни после поломки (пока ждём восстановления).
    /// При восстановлении прибавляются к стрику, при сгорании становятся новым стриком.
    var countedSinceBreak: Int = 0
    var history: [StreakEvent] = []

    var isBroken: Bool { brokenOn != nil }
}

/// Правила стрика (§9).
struct StreakRules: Hashable, Sendable {
    /// Порог засчитывания дня, 50…100 %, по умолчанию 70.
    var threshold: Int = 70
    /// +1 восстановитель за каждые N засчитанных дней подряд.
    var restorerEvery: Int = 15
    /// Максимум восстановителей в запасе.
    var maxRestorers: Int = 3
    /// Сколько дней после сломанного дня можно применить восстановитель (до 23:59 второго дня).
    var restoreWindowDays: Int = 2

    static let thresholdRange: ClosedRange<Int> = 50...100

    init(threshold: Int = 70) {
        self.threshold = min(max(threshold, Self.thresholdRange.lowerBound), Self.thresholdRange.upperBound)
    }
}

enum StreakError: Error, Equatable {
    case notBroken
    case noRestorers
    case windowExpired
}

/// Логика стрика и восстановителей (§9). Без побочных эффектов: на вход состояние, на выход новое.
struct StreakEngine: Sendable {

    var rules: StreakRules
    var calendar: OrbitCalendar

    init(rules: StreakRules = StreakRules(), calendar: OrbitCalendar = .current) {
        self.rules = rules
        self.calendar = calendar
    }

    /// Засчитывается ли день. `nil` — день без задач (не влияет на стрик).
    func isCounted(_ outcome: DayOutcome) -> Bool? {
        switch outcome {
        case .noTasks: return nil
        case .percent(let p): return Int(p.rounded()) >= rules.threshold
        }
    }

    // MARK: Обработка дней

    /// Обработать завершившийся день. Повторный вызов для уже обработанного дня ничего не меняет.
    func evaluate(_ state: StreakSnapshot, day: Date, outcome: DayOutcome) -> StreakSnapshot {
        let day = calendar.startOfDay(day)
        if let last = state.lastCountedDate, calendar.startOfDay(last) >= day {
            return state
        }

        // Если окно восстановления к этому дню уже прошло — стрик сгорает.
        var s = refresh(state, now: day)

        switch isCounted(outcome) {
        case .none:
            break // день без задач — пропускаем

        case .some(true):
            if s.isBroken {
                s.countedSinceBreak += 1
            } else {
                s.current += 1
                s.best = max(s.best, s.current)
                s.history.append(StreakEvent(kind: .counted, date: day, value: s.current))
                s = advanceRestorerProgress(s, by: 1, on: day)
            }

        case .some(false):
            if s.isBroken {
                // Вторая поломка, пока первая не восстановлена: старая сгорает сразу.
                s = burn(s, on: day)
            }
            if s.current > 0 {
                s.brokenOn = day
                s.countedSinceBreak = 0
                s.history.append(StreakEvent(kind: .broken, date: day, value: s.current))
            } else {
                s.daysSinceLastRestorer = 0
            }
        }

        s.lastCountedDate = day
        return s
    }

    /// Обработать несколько дней по порядку.
    func evaluate(_ state: StreakSnapshot, days: [(day: Date, outcome: DayOutcome)]) -> StreakSnapshot {
        days.sorted { $0.day < $1.day }.reduce(state) { evaluate($0, day: $1.day, outcome: $1.outcome) }
    }

    // MARK: Окно восстановления

    /// Сжигает стрик, если окно восстановления прошло (начиная с 3-го дня после поломки).
    func refresh(_ state: StreakSnapshot, now: Date) -> StreakSnapshot {
        guard let broken = state.brokenOn else { return state }
        if calendar.daysBetween(broken, now) > rules.restoreWindowDays {
            return burn(state, on: now)
        }
        return state
    }

    /// Сколько дней ещё можно восстановить (2 — на следующий день после поломки, 1 — на второй).
    /// `nil`, если стрик не сломан или окно прошло.
    func restoreDaysLeft(_ state: StreakSnapshot, now: Date) -> Int? {
        guard let broken = state.brokenOn else { return nil }
        let passed = calendar.daysBetween(broken, now)
        guard passed <= rules.restoreWindowDays else { return nil }
        return rules.restoreWindowDays - max(passed, 1) + 1
    }

    func canRestore(_ state: StreakSnapshot, now: Date) -> Bool {
        (try? checkRestore(state, now: now)) != nil
    }

    /// Применить восстановитель: сломанный день «склеивается», дни после него прибавляются.
    func applyRestorer(_ state: StreakSnapshot, now: Date) throws -> StreakSnapshot {
        try checkRestore(state, now: now)
        var s = state
        s.restorers -= 1
        s.brokenOn = nil
        let bridged = s.countedSinceBreak
        s.countedSinceBreak = 0
        s.current += bridged
        s.best = max(s.best, s.current)
        s.history.append(StreakEvent(kind: .restored, date: calendar.startOfDay(now), value: s.current))
        s = advanceRestorerProgress(s, by: bridged, on: now)
        return s
    }

    // MARK: Вспомогательное

    private func checkRestore(_ state: StreakSnapshot, now: Date) throws {
        guard let broken = state.brokenOn else { throw StreakError.notBroken }
        guard calendar.daysBetween(broken, now) <= rules.restoreWindowDays else { throw StreakError.windowExpired }
        guard state.restorers > 0 else { throw StreakError.noRestorers }
    }

    private func burn(_ state: StreakSnapshot, on date: Date) -> StreakSnapshot {
        var s = state
        s.history.append(StreakEvent(kind: .burned, date: calendar.startOfDay(date), value: 0))
        s.brokenOn = nil
        s.current = s.countedSinceBreak
        s.daysSinceLastRestorer = 0
        let carried = s.countedSinceBreak
        s.countedSinceBreak = 0
        s.best = max(s.best, s.current)
        return advanceRestorerProgress(s, by: carried, on: date)
    }

    private func advanceRestorerProgress(_ state: StreakSnapshot, by days: Int, on date: Date) -> StreakSnapshot {
        guard days > 0 else { return state }
        var s = state
        for _ in 0..<days {
            s.daysSinceLastRestorer += 1
            if s.daysSinceLastRestorer >= rules.restorerEvery {
                s.daysSinceLastRestorer = 0
                if s.restorers < rules.maxRestorers {
                    s.restorers += 1
                    s.history.append(StreakEvent(kind: .restorerEarned, date: calendar.startOfDay(date), value: s.restorers))
                }
            }
        }
        return s
    }
}
