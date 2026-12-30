import Foundation
import SwiftData
import OSLog

/// Схема и контейнер SwiftData. База лежит в App Group, чтобы её видели виджеты и расширения.
enum OrbitModelContainer {

    static let schema = Schema([
        TaskCategory.self,
        TaskTemplate.self,
        TemplateOverride.self,
        TaskItem.self,
        FocusSession.self,
        ScreenTimeDay.self,
        StreakStateRecord.self,
        CustomThemeRecord.self,
        ChatThread.self,
        ChatMessage.self,
        AIProviderConfig.self,
        AISuggestion.self,
        AppSettings.self,
    ])

    private static let log = Logger(subsystem: "orbit", category: "data")

    /// Основной контейнер приложения и расширений.
    /// Если App Group не подписан (бесплатный аккаунт) — база в песочнице приложения.
    /// Если база не открывается — контейнер в памяти, чтобы приложение не падало (ошибка пишется в лог).
    static func make(inMemory: Bool = false) -> ModelContainer {
        if inMemory { return memory() }

        let configuration: ModelConfiguration
        if AppGroup.containerURL != nil {
            configuration = ModelConfiguration("Orbit", schema: schema,
                                               groupContainer: .identifier(AppGroup.identifier),
                                               cloudKitDatabase: .none)
        } else {
            log.warning("App Group недоступен — база хранится локально в приложении")
            configuration = ModelConfiguration("Orbit", schema: schema,
                                               groupContainer: .none,
                                               cloudKitDatabase: .none)
        }

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            log.error("Не удалось открыть базу: \(error.localizedDescription, privacy: .public)")
            return memory()
        }
    }

    /// Контейнер в памяти — для превью и тестов.
    static func memory() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("In-memory SwiftData container failed: \(error)")
        }
    }
}
