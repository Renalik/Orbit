import Foundation
import Testing
@testable import Orbit

@Suite("Процент дня")
struct DayProgressCalculatorTests {

    @Test("Нет задач — нет данных")
    func emptyDay() {
        #expect(DayProgressCalculator.outcome(for: []) == .noTasks)
        #expect(DayProgressCalculator.percent(for: []) == nil)
    }

    @Test("Только отменённые — тоже нет данных")
    func onlyCancelled() {
        let tasks = [TaskScoreInput(status: .cancelled), TaskScoreInput(status: .cancelled)]
        #expect(DayProgressCalculator.outcome(for: tasks) == .noTasks)
    }

    @Test("done = 100, partial = процент, pending/missed = 0, cancelled не считается")
    func mixed() {
        let tasks = [
            TaskScoreInput(status: .done),
            TaskScoreInput(status: .partial, partialPercent: 50),
            TaskScoreInput(status: .pending),
            TaskScoreInput(status: .missed),
            TaskScoreInput(status: .cancelled),
        ]
        // (100 + 50 + 0 + 0) / 4 = 37.5
        #expect(DayProgressCalculator.percent(for: tasks) == 37.5)
        #expect(DayProgressCalculator.displayPercent(for: tasks) == 38)
        let counts = DayProgressCalculator.counts(for: tasks)
        #expect(counts.done == 1)
        #expect(counts.total == 4)
    }

    @Test("Все выполнены — 100 %")
    func allDone() {
        #expect(DayProgressCalculator.percent(for: Array(repeating: TaskScoreInput(status: .done), count: 3)) == 100)
    }

    @Test("Частичное выполнение приводится к 5…95 с шагом 5")
    func partialClamp() {
        #expect(PartialPercent.clamp(0) == 5)
        #expect(PartialPercent.clamp(100) == 95)
        #expect(PartialPercent.clamp(42) == 40)
        #expect(PartialPercent.clamp(43) == 45)
        #expect(DayProgressCalculator.percent(for: [TaskScoreInput(status: .partial, partialPercent: 120)]) == 95)
    }

    @Test("Уровни тепловой карты", arguments: [
        (DayOutcome.noTasks, 0),
        (.percent(0), 1),
        (.percent(1), 2), (.percent(25), 2),
        (.percent(26), 3), (.percent(50), 3),
        (.percent(51), 4), (.percent(75), 4),
        (.percent(76), 5), (.percent(100), 5),
    ])
    func heatmap(outcome: DayOutcome, level: Int) {
        #expect(DayProgressCalculator.heatmapLevel(for: outcome) == level)
    }
}
