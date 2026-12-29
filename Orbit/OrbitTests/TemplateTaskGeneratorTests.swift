import Foundation
import Testing
@testable import Orbit

@Suite("Генерация задач из шаблона")
struct TemplateTaskGeneratorTests {

    let generator = TemplateTaskGenerator(calendar: testCalendar)
    let created = day(2026, 1, 1)

    func template(_ title: String, weekdays: Set<Int>, start: Int? = 9 * 60, end: Int? = 10 * 60,
                  active: Bool = true, createdAt: Date? = nil) -> TemplateSpec {
        TemplateSpec(id: UUID(), title: title, categoryID: nil, weekdays: weekdays,
                     startMinute: start, endMinute: end, focusLinked: false, remindersOn: true,
                     isActive: active, createdAt: createdAt ?? created)
    }

    @Test("Неделя с понедельника: 1 = Пн, 7 = Вс")
    func weekdayMapping() {
        #expect(testCalendar.weekday(day(2026, 12, 28)) == 1) // понедельник
        #expect(testCalendar.weekday(day(2026, 12, 29)) == 2) // вторник
        #expect(testCalendar.weekday(day(2027, 1, 3)) == 7)   // воскресенье
        #expect(testCalendar.startOfWeek(day(2027, 1, 3, 15)) == day(2026, 12, 28))
    }

    @Test("Задачи только в выбранные дни недели и с правильным временем")
    func weekdaysAndTime() {
        let gym = template("Зал", weekdays: [1, 3, 5], start: 18 * 60, end: 19 * 60 + 30)
        let tuesday = generator.instances(for: day(2026, 12, 29), templates: [gym], overrides: [])
        #expect(tuesday.isEmpty)

        let wednesday = generator.instances(for: day(2026, 12, 30, 13), templates: [gym], overrides: [])
        #expect(wednesday.count == 1)
        #expect(wednesday[0].start == day(2026, 12, 30, 18))
        #expect(wednesday[0].end == day(2026, 12, 30, 19, 30))
        #expect(wednesday[0].day == day(2026, 12, 30))
        #expect(wednesday[0].templateID == gym.id)
    }

    @Test("Override skip убирает экземпляр, modify меняет название и время")
    func overrides() {
        let a = template("Английский", weekdays: [2])
        let b = template("Чтение", weekdays: [2], start: 20 * 60, end: 21 * 60)
        let d = day(2026, 12, 29)
        let ov = [
            OverrideSpec(templateID: a.id, date: d, action: .skip),
            OverrideSpec(templateID: b.id, date: d.addingTimeInterval(3600), action: .modify,
                         title: "Чтение (коротко)", startMinute: 21 * 60, endMinute: 21 * 60 + 30),
        ]
        let result = generator.instances(for: d, templates: [a, b], overrides: ov)
        #expect(result.count == 1)
        #expect(result[0].title == "Чтение (коротко)")
        #expect(result[0].start == day(2026, 12, 29, 21))
        #expect(result[0].end == day(2026, 12, 29, 21, 30))

        // Override другого дня не влияет.
        let nextWeek = generator.instances(for: day(2027, 1, 5), templates: [a, b], overrides: ov)
        #expect(nextWeek.count == 2)
    }

    @Test("Неактивные шаблоны, уже созданные экземпляры и дни до создания шаблона пропускаются")
    func filters() {
        let inactive = template("Старое", weekdays: Set(1...7), active: false)
        let existing = template("Уже есть", weekdays: Set(1...7))
        let future = template("Новое", weekdays: Set(1...7), createdAt: day(2027, 1, 1, 12))
        let d = day(2026, 12, 29)
        let result = generator.instances(for: d, templates: [inactive, existing, future], overrides: [],
                                         existingTemplateIDs: [existing.id])
        #expect(result.isEmpty)
        // В день создания — уже создаётся.
        #expect(generator.instances(for: day(2027, 1, 1), templates: [future], overrides: []).count == 1)
    }

    @Test("Задача без времени — весь день, идёт первой")
    func allDay() {
        let allDay = template("Без времени", weekdays: [2], start: nil, end: nil)
        let timed = template("Утро", weekdays: [2], start: 7 * 60, end: 8 * 60)
        let result = generator.instances(for: day(2026, 12, 29), templates: [timed, allDay], overrides: [])
        #expect(result.map(\.title) == ["Без времени", "Утро"])
        #expect(result[0].isAllDay)
        #expect(result[0].start == day(2026, 12, 29))
        #expect(result[0].end == day(2026, 12, 30))
    }

    @Test("Конец в 24:00 — полночь следующего дня")
    func endsAtMidnight() {
        let late = template("Поздно", weekdays: [2], start: 23 * 60, end: 24 * 60)
        let result = generator.instances(for: day(2026, 12, 29), templates: [late], overrides: [])
        #expect(result[0].end == day(2026, 12, 30))
    }

    @Test("Диапазон на 14 дней без дублей")
    func range() {
        let daily = template("Каждый день", weekdays: Set(1...7))
        let weekdaysOnly = template("Будни", weekdays: [1, 2, 3, 4, 5])
        let start = day(2026, 12, 28) // Пн
        let existing: Set<TemplateDayKey> = [TemplateDayKey(templateID: daily.id, day: start, calendar: testCalendar)]
        let result = generator.instances(from: start, days: 14, templates: [daily, weekdaysOnly],
                                         overrides: [], existing: existing)
        #expect(result.filter { $0.templateID == daily.id }.count == 13)
        #expect(result.filter { $0.templateID == weekdaysOnly.id }.count == 10)
    }

    @Test("Изменение шаблона трогает только будущие незавершённые экземпляры")
    func mutability() {
        let now = day(2026, 12, 29, 12)
        #expect(TemplateTaskGenerator.isMutableOnTemplateChange(status: .pending, start: day(2026, 12, 29, 18), now: now))
        #expect(!TemplateTaskGenerator.isMutableOnTemplateChange(status: .pending, start: day(2026, 12, 29, 9), now: now))
        #expect(!TemplateTaskGenerator.isMutableOnTemplateChange(status: .done, start: day(2026, 12, 30, 9), now: now))
    }
}
