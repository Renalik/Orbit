import Foundation
import SwiftData
import Testing
@testable import Orbit

/// Интеграция чистых сервисов с SwiftData (контейнер в памяти).
@MainActor
@Suite("Слой данных")
struct DataLayerTests {

    @Test("Bootstrap создаёт синглтоны настроек и стрика")
    func bootstrap() throws {
        let container = OrbitModelContainer.memory()
        let context = container.mainContext
        DataBootstrap.run(in: context)
        DataBootstrap.run(in: context)
        #expect(try context.fetchCount(FetchDescriptor<AppSettings>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<StreakStateRecord>()) == 1)
    }

    @Test("Обслуживание дня: генерация из шаблона без дублей и пометка missed")
    func maintenance() throws {
        let container = OrbitModelContainer.memory()
        let context = container.mainContext
        let now = day(2026, 12, 29, 10)

        let template = TaskTemplate(title: "Зарядка", categoryID: nil, weekdays: Set(1...7),
                                    startMinute: 7 * 60, endMinute: 7 * 60 + 20, createdAt: day(2026, 12, 1))
        context.insert(template)
        let old = TaskItem(title: "Вчера", categoryID: nil, date: day(2026, 12, 28),
                           start: day(2026, 12, 28, 9), end: day(2026, 12, 28, 10))
        context.insert(old)

        DayMaintenance.run(in: context, now: now, calendar: testCalendar)
        DayMaintenance.run(in: context, now: now, calendar: testCalendar)

        let source = TaskSourceKind.template.rawValue
        let generated = try context.fetch(FetchDescriptor<TaskItem>(predicate: #Predicate { $0.sourceRaw == source }))
        #expect(generated.count == DayMaintenance.lookaheadDays)
        #expect(old.status == .missed)
    }

    @Test("Снимок стрика сохраняется и читается обратно")
    func streakRecord() {
        let record = StreakStateRecord()
        var snapshot = StreakSnapshot()
        snapshot.current = 12
        snapshot.restorers = 2
        snapshot.history = [StreakEvent(kind: .counted, date: day(2026, 12, 29), value: 12)]
        record.snapshot = snapshot
        #expect(record.snapshot == snapshot)
    }

    @Test("Своя тема хранится JSON-ом")
    func customTheme() {
        let theme = BuiltInThemes.aurora.duplicated(name: "Моя")
        let record = CustomThemeRecord(theme: theme)
        #expect(record.theme == theme)
        #expect(record.id == theme.id)
    }
}
