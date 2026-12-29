import Foundation

/// Снимок шаблона «Моей недели» для генерации (без SwiftData).
struct TemplateSpec: Hashable, Sendable {
    var id: UUID
    var title: String
    var categoryID: UUID?
    /// 1 = Пн … 7 = Вс.
    var weekdays: Set<Int>
    /// Минуты от полуночи; `nil` — задача без времени (весь день).
    var startMinute: Int?
    var endMinute: Int?
    var focusLinked: Bool
    var remindersOn: Bool
    var isActive: Bool
    var createdAt: Date

    var isAllDay: Bool { startMinute == nil || endMinute == nil }
}

/// Снимок переопределения шаблона на конкретный день.
struct OverrideSpec: Hashable, Sendable {
    var templateID: UUID
    var date: Date
    var action: TemplateOverrideAction
    var title: String?
    var startMinute: Int?
    var endMinute: Int?
}

/// Результат генерации — данные для нового `TaskItem`.
struct GeneratedTask: Hashable, Sendable {
    var templateID: UUID
    var title: String
    var categoryID: UUID?
    var day: Date
    var start: Date
    var end: Date
    var isAllDay: Bool
    var focusLinked: Bool
    var remindersOn: Bool
}

/// Ленивая генерация экземпляров шаблона (§3 «Генерация задач из шаблона»).
struct TemplateTaskGenerator: Sendable {

    var calendar: OrbitCalendar = .current

    /// Экземпляры на один день.
    /// - Parameters:
    ///   - existingTemplateIDs: шаблоны, для которых экземпляр на этот день уже есть — не дублируем.
    func instances(for day: Date,
                   templates: [TemplateSpec],
                   overrides: [OverrideSpec],
                   existingTemplateIDs: Set<UUID> = []) -> [GeneratedTask] {
        let dayStart = calendar.startOfDay(day)
        let weekday = calendar.weekday(dayStart)

        let dayOverrides = Dictionary(
            overrides.filter { calendar.isSameDay($0.date, dayStart) }.map { ($0.templateID, $0) },
            uniquingKeysWith: { _, latest in latest }
        )

        return templates
            .filter { $0.isActive && $0.weekdays.contains(weekday) }
            .filter { !existingTemplateIDs.contains($0.id) }
            // Шаблон не создаёт задачи в днях до своего появления — прошлое не трогаем.
            .filter { calendar.startOfDay($0.createdAt) <= dayStart }
            .compactMap { template -> GeneratedTask? in
                var title = template.title
                var startMinute = template.startMinute
                var endMinute = template.endMinute

                if let override = dayOverrides[template.id] {
                    switch override.action {
                    case .skip:
                        return nil
                    case .modify:
                        if let t = override.title, !t.trimmingCharacters(in: .whitespaces).isEmpty { title = t }
                        if let s = override.startMinute { startMinute = s }
                        if let e = override.endMinute { endMinute = e }
                    }
                }

                let isAllDay = startMinute == nil || endMinute == nil
                let start: Date
                let end: Date
                if isAllDay {
                    start = dayStart
                    end = calendar.addingDays(1, to: dayStart)
                } else {
                    let s = startMinute!, e = max(endMinute!, startMinute!)
                    start = calendar.date(on: dayStart, minute: s)
                    end = calendar.date(on: dayStart, minute: e)
                }

                return GeneratedTask(templateID: template.id,
                                     title: title,
                                     categoryID: template.categoryID,
                                     day: dayStart,
                                     start: start,
                                     end: end,
                                     isAllDay: isAllDay,
                                     focusLinked: template.focusLinked,
                                     remindersOn: template.remindersOn)
            }
            .sorted { ($0.isAllDay ? 0 : 1, $0.start, $0.title) < ($1.isAllDay ? 0 : 1, $1.start, $1.title) }
    }

    /// Экземпляры на диапазон дней (фоновая генерация на 14 дней вперёд).
    /// - Parameter existing: пары (templateID, начало дня), которые уже созданы.
    func instances(from startDay: Date,
                   days: Int,
                   templates: [TemplateSpec],
                   overrides: [OverrideSpec],
                   existing: Set<TemplateDayKey>) -> [GeneratedTask] {
        guard days > 0 else { return [] }
        let first = calendar.startOfDay(startDay)
        return (0..<days).flatMap { offset -> [GeneratedTask] in
            let day = calendar.addingDays(offset, to: first)
            let already = Set(existing.filter { calendar.isSameDay($0.day, day) }.map(\.templateID))
            return instances(for: day, templates: templates, overrides: overrides, existingTemplateIDs: already)
        }
    }

    /// Изменение шаблона касается только будущих незавершённых экземпляров (§3).
    static func isMutableOnTemplateChange(status: TaskStatus, start: Date, now: Date) -> Bool {
        status == .pending && start > now
    }
}

/// Ключ «шаблон + день» для поиска уже созданных экземпляров.
struct TemplateDayKey: Hashable, Sendable {
    var templateID: UUID
    var day: Date
}

extension TemplateDayKey {
    /// Нормализует день к началу суток.
    init(templateID: UUID, day: Date, calendar: OrbitCalendar) {
        self.templateID = templateID
        self.day = calendar.startOfDay(day)
    }
}
