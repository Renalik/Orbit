import Foundation
import SwiftData

/// Обслуживание дней: пометка `missed` после полуночи и ленивая генерация задач
/// из шаблона на 14 дней вперёд (§3). Логика — в чистых сервисах, здесь только чтение/запись.
@MainActor
enum DayMaintenance {

    static let lookaheadDays = 14

    static func run(in context: ModelContext, now: Date = .now, calendar: OrbitCalendar = .current) {
        markMissed(in: context, now: now, calendar: calendar)
        generateTemplateInstances(in: context, from: now, days: lookaheadDays, calendar: calendar)
        try? context.save()
    }

    static func markMissed(in context: ModelContext, now: Date, calendar: OrbitCalendar) {
        let today = calendar.startOfDay(now)
        let pending = TaskStatus.pending.rawValue
        let descriptor = FetchDescriptor<TaskItem>(predicate: #Predicate { $0.statusRaw == pending && $0.date < today })
        guard let tasks = try? context.fetch(descriptor), !tasks.isEmpty else { return }

        let ids = Set(MissedTaskMarker(calendar: calendar).idsToMarkMissed(tasks.map(\.missedInput), now: now))
        for task in tasks where ids.contains(task.id) {
            task.status = .missed
        }
    }

    /// Создать недостающие экземпляры шаблонов для дней [from, from + days).
    static func generateTemplateInstances(in context: ModelContext, from: Date, days: Int, calendar: OrbitCalendar) {
        let first = calendar.startOfDay(from)
        let last = calendar.addingDays(days, to: first)

        guard let templates = try? context.fetch(FetchDescriptor<TaskTemplate>(predicate: #Predicate { $0.isActive == true })),
              !templates.isEmpty else { return }

        let overrides = (try? context.fetch(FetchDescriptor<TemplateOverride>(
            predicate: #Predicate { $0.date >= first && $0.date < last }))) ?? []

        let templateSource = TaskSourceKind.template.rawValue
        let existingItems = (try? context.fetch(FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.sourceRaw == templateSource && $0.date >= first && $0.date < last }))) ?? []
        let existing = Set(existingItems.compactMap { item in
            item.templateID.map { TemplateDayKey(templateID: $0, day: item.date, calendar: calendar) }
        })

        let generated = TemplateTaskGenerator(calendar: calendar).instances(
            from: first, days: days,
            templates: templates.map(\.spec),
            overrides: overrides.map(\.spec),
            existing: existing)

        for task in generated {
            context.insert(TaskItem(generated: task))
        }
    }
}
