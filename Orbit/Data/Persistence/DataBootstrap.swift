import Foundation
import SwiftData

/// Первичная подготовка базы: синглтоны и стартовые категории (§5.3).
@MainActor
enum DataBootstrap {

    /// Стартовые категории: Спорт, Учёба, Работа, Игры, Отдых.
    struct DefaultCategory {
        let key: String
        let icon: String
        let color: String
    }

    static let defaultCategories: [DefaultCategory] = [
        .init(key: "category.default.sport", icon: "figure.run", color: "#34C759"),
        .init(key: "category.default.study", icon: "book.fill", color: "#3D8BFD"),
        .init(key: "category.default.work", icon: "briefcase.fill", color: "#D97757"),
        .init(key: "category.default.games", icon: "gamecontroller.fill", color: "#8C6CF0"),
        .init(key: "category.default.rest", icon: "sofa.fill", color: "#1FB58F"),
    ]

    static func run(in context: ModelContext) {
        _ = settings(in: context)
        _ = streak(in: context)
        seedCategoriesIfNeeded(in: context)
        try? context.save()
    }

    /// Синглтон настроек.
    @discardableResult
    static func settings(in context: ModelContext) -> AppSettings {
        if let existing = try? context.fetch(FetchDescriptor<AppSettings>()).first {
            return existing
        }
        let created = AppSettings()
        context.insert(created)
        return created
    }

    /// Синглтон стрика.
    @discardableResult
    static func streak(in context: ModelContext) -> StreakStateRecord {
        if let existing = try? context.fetch(FetchDescriptor<StreakStateRecord>()).first {
            return existing
        }
        let created = StreakStateRecord()
        context.insert(created)
        return created
    }

    private static let seededKey = "orbit.categoriesSeeded"

    /// Категории создаются один раз; если пользователь их удалит — не возвращаем.
    static func seedCategoriesIfNeeded(in context: ModelContext) {
        let defaults = AppGroup.defaults
        guard !defaults.bool(forKey: seededKey) else { return }
        let count = (try? context.fetchCount(FetchDescriptor<TaskCategory>())) ?? 0
        if count == 0 {
            for (index, item) in defaultCategories.enumerated() {
                context.insert(TaskCategory(name: L10n.string(item.key), iconName: item.icon,
                                            colorHex: item.color, order: index))
            }
        }
        defaults.set(true, forKey: seededKey)
    }
}
