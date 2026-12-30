import Foundation
import SwiftData

// Модели SwiftData (§3). Перечисления хранятся строкой (`…Raw`) — так надёжнее для миграций,
// наружу отдаются типизированные вычисляемые свойства.

// MARK: - Category

/// Категория задач. Названа `TaskCategory`, чтобы не конфликтовать с `Category` из рантайма Objective-C.
@Model
final class TaskCategory {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = ""
    var iconName: String = "circle.fill"
    var colorHex: String = "#D97757"
    var order: Int = 0
    var createdAt: Date = Date()

    init(id: UUID = UUID(), name: String, iconName: String, colorHex: String, order: Int, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.order = order
        self.createdAt = createdAt
    }
}

// MARK: - Template («Моя неделя»)

@Model
final class TaskTemplate {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var categoryID: UUID?
    /// 1 = Пн … 7 = Вс.
    var weekdays: [Int] = []
    /// Минуты от полуночи. `nil` — задача без времени (весь день).
    var startMinute: Int?
    var endMinute: Int?
    var focusLinked: Bool = false
    var remindersOn: Bool = true
    var isActive: Bool = true
    var createdAt: Date = Date()

    init(id: UUID = UUID(), title: String, categoryID: UUID?, weekdays: Set<Int>,
         startMinute: Int?, endMinute: Int?, focusLinked: Bool = false, remindersOn: Bool = true,
         isActive: Bool = true, createdAt: Date = .now) {
        self.id = id
        self.title = title
        self.categoryID = categoryID
        self.weekdays = weekdays.sorted()
        self.startMinute = startMinute
        self.endMinute = endMinute
        self.focusLinked = focusLinked
        self.remindersOn = remindersOn
        self.isActive = isActive
        self.createdAt = createdAt
    }

    var spec: TemplateSpec {
        TemplateSpec(id: id, title: title, categoryID: categoryID, weekdays: Set(weekdays),
                     startMinute: startMinute, endMinute: endMinute, focusLinked: focusLinked,
                     remindersOn: remindersOn, isActive: isActive, createdAt: createdAt)
    }
}

@Model
final class TemplateOverride {
    @Attribute(.unique) var id: UUID = UUID()
    var templateID: UUID = UUID()
    /// Начало дня, к которому относится переопределение.
    var date: Date = Date()
    var actionRaw: String = TemplateOverrideAction.skip.rawValue
    var modifiedTitle: String?
    var modifiedStartMinute: Int?
    var modifiedEndMinute: Int?

    init(id: UUID = UUID(), templateID: UUID, date: Date, action: TemplateOverrideAction,
         title: String? = nil, startMinute: Int? = nil, endMinute: Int? = nil) {
        self.id = id
        self.templateID = templateID
        self.date = date
        self.actionRaw = action.rawValue
        self.modifiedTitle = title
        self.modifiedStartMinute = startMinute
        self.modifiedEndMinute = endMinute
    }

    var action: TemplateOverrideAction {
        get { TemplateOverrideAction(rawValue: actionRaw) ?? .skip }
        set { actionRaw = newValue.rawValue }
    }

    var spec: OverrideSpec {
        OverrideSpec(templateID: templateID, date: date, action: action, title: modifiedTitle,
                     startMinute: modifiedStartMinute, endMinute: modifiedEndMinute)
    }
}

// MARK: - Task

@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var categoryID: UUID?
    /// Начало дня задачи.
    var date: Date = Date()
    var start: Date = Date()
    var end: Date = Date()
    /// Задача без времени (весь день): список над шкалой, не участвует в прогресс-баре текущей задачи.
    var isAllDay: Bool = false
    var sourceRaw: String = TaskSourceKind.oneOff.rawValue
    var templateID: UUID?
    var statusRaw: String = TaskStatus.pending.rawValue
    /// 5…95, только для `partial`.
    var partialPercent: Int?
    var completedAt: Date?
    var focusLinked: Bool = false
    var remindersOn: Bool = true
    var createdAt: Date = Date()

    init(id: UUID = UUID(), title: String, categoryID: UUID?, date: Date, start: Date, end: Date,
         isAllDay: Bool = false, source: TaskSourceKind = .oneOff, templateID: UUID? = nil,
         status: TaskStatus = .pending, focusLinked: Bool = false, remindersOn: Bool = true) {
        self.id = id
        self.title = title
        self.categoryID = categoryID
        self.date = date
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
        self.sourceRaw = source.rawValue
        self.templateID = templateID
        self.statusRaw = status.rawValue
        self.focusLinked = focusLinked
        self.remindersOn = remindersOn
        self.createdAt = .now
    }

    convenience init(generated g: GeneratedTask) {
        self.init(title: g.title, categoryID: g.categoryID, date: g.day, start: g.start, end: g.end,
                  isAllDay: g.isAllDay, source: .template, templateID: g.templateID,
                  focusLinked: g.focusLinked, remindersOn: g.remindersOn)
    }

    var status: TaskStatus {
        get { TaskStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }

    var source: TaskSourceKind {
        get { TaskSourceKind(rawValue: sourceRaw) ?? .oneOff }
        set { sourceRaw = newValue.rawValue }
    }

    var scoreInput: TaskScoreInput { TaskScoreInput(status: status, partialPercent: partialPercent) }
    var missedInput: MissedCheckInput { MissedCheckInput(id: id, day: date, status: status) }
}

// MARK: - Focus

@Model
final class FocusSession {
    @Attribute(.unique) var id: UUID = UUID()
    var start: Date = Date()
    var end: Date?
    var taskID: UUID?
    var pausedIntervals: [PausedInterval] = []

    init(id: UUID = UUID(), start: Date = .now, end: Date? = nil, taskID: UUID? = nil) {
        self.id = id
        self.start = start
        self.end = end
        self.taskID = taskID
    }
}

// MARK: - Screen time

@Model
final class ScreenTimeDay {
    @Attribute(.unique) var date: Date = Date()
    var autoMinutes: Int?
    var manualMinutes: Int?
    /// 8 бакетов по 3 часа (00–03 … 21–24), минуты.
    var buckets: [Int] = Array(repeating: 0, count: 8)
    var sourceRaw: String = ScreenTimeSource.auto.rawValue

    init(date: Date) {
        self.date = date
    }

    var source: ScreenTimeSource {
        get { ScreenTimeSource(rawValue: sourceRaw) ?? .auto }
        set { sourceRaw = newValue.rawValue }
    }

    /// Ручное значение важнее автоматического (§4.4).
    var effectiveMinutes: Int? { manualMinutes ?? autoMinutes }
}

// MARK: - Streak

/// Синглтон состояния стрика. Логика — в `StreakEngine`, здесь только хранение.
@Model
final class StreakStateRecord {
    var current: Int = 0
    var best: Int = 0
    var lastCountedDate: Date?
    var restorers: Int = 0
    var daysSinceLastRestorer: Int = 0
    var brokenOn: Date?
    var countedSinceBreak: Int = 0
    var history: [StreakEvent] = []

    init() {}

    var snapshot: StreakSnapshot {
        get {
            StreakSnapshot(current: current, best: best, lastCountedDate: lastCountedDate,
                           restorers: restorers, daysSinceLastRestorer: daysSinceLastRestorer,
                           brokenOn: brokenOn, countedSinceBreak: countedSinceBreak, history: history)
        }
        set {
            current = newValue.current
            best = newValue.best
            lastCountedDate = newValue.lastCountedDate
            restorers = newValue.restorers
            daysSinceLastRestorer = newValue.daysSinceLastRestorer
            brokenOn = newValue.brokenOn
            countedSinceBreak = newValue.countedSinceBreak
            history = newValue.history
        }
    }
}

// MARK: - Custom themes

/// Своя тема пользователя (до 10). Сама тема хранится JSON-ом `Theme`.
@Model
final class CustomThemeRecord {
    @Attribute(.unique) var id: String = UUID().uuidString
    var themeJSON: Data = Data()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    static let limit = 10

    init(theme: Theme) {
        self.id = theme.id
        self.themeJSON = (try? JSONEncoder().encode(theme)) ?? Data()
    }

    var theme: Theme? {
        get { try? JSONDecoder().decode(Theme.self, from: themeJSON) }
        set {
            guard let newValue, let data = try? JSONEncoder().encode(newValue) else { return }
            themeJSON = data
            updatedAt = .now
        }
    }
}

// MARK: - AI

@Model
final class ChatThread {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var providerID: String?
    var model: String?

    init(id: UUID = UUID(), title: String, providerID: String? = nil, model: String? = nil) {
        self.id = id
        self.title = title
        self.providerID = providerID
        self.model = model
    }
}

@Model
final class ChatMessage {
    @Attribute(.unique) var id: UUID = UUID()
    var threadID: UUID = UUID()
    var roleRaw: String = ChatRole.user.rawValue
    /// Markdown.
    var content: String = ""
    var createdAt: Date = Date()
    /// JSON-полезные нагрузки — формат определяется на этапе 5.
    var attachmentsJSON: Data?
    var toolCallsJSON: Data?
    var actionCardsJSON: Data?
    /// +1 / −1 / nil.
    var rating: Int?

    init(id: UUID = UUID(), threadID: UUID, role: ChatRole, content: String) {
        self.id = id
        self.threadID = threadID
        self.roleRaw = role.rawValue
        self.content = content
    }

    var role: ChatRole {
        get { ChatRole(rawValue: roleRaw) ?? .user }
        set { roleRaw = newValue.rawValue }
    }
}

/// Настроенный провайдер ИИ. Ключ — только в Keychain по `id`.
@Model
final class AIProviderConfig {
    @Attribute(.unique) var id: String = ""
    var kind: String = ""
    var displayName: String = ""
    var baseURL: String = ""
    var defaultModel: String = ""
    var enabled: Bool = false

    init(id: String, kind: String, displayName: String, baseURL: String, defaultModel: String, enabled: Bool = false) {
        self.id = id
        self.kind = kind
        self.displayName = displayName
        self.baseURL = baseURL
        self.defaultModel = defaultModel
        self.enabled = enabled
    }
}

@Model
final class AISuggestion {
    @Attribute(.unique) var id: UUID = UUID()
    var createdAt: Date = Date()
    var text: String = ""
    var proposedActionsJSON: Data?
    var statusRaw: String = AISuggestionStatus.new.rawValue

    init(id: UUID = UUID(), text: String) {
        self.id = id
        self.text = text
    }

    var status: AISuggestionStatus {
        get { AISuggestionStatus(rawValue: statusRaw) ?? .new }
        set { statusRaw = newValue.rawValue }
    }
}

// MARK: - Settings

/// Синглтон настроек (§11). Важные для виджетов поля зеркалируются в App Group UserDefaults.
@Model
final class AppSettings {
    // Профиль
    var userName: String = ""
    var languageRaw: String = AppLanguage.system.rawValue
    // Оформление
    var appearanceModeRaw: String = AppearanceMode.system.rawValue
    var activeLightThemeID: String = "claude-light"
    var activeDarkThemeID: String = "claude-dark"
    var gaugeStyleRaw: String = GaugeStyleKind.halo.rawValue
    var chartStyleRaw: String = ChartStyleKind.rounded.rawValue
    var heatmapCellShapeRaw: String = HeatmapCellShape.roundedSquare.rawValue
    var seasonalEffectRaw: String = SeasonalEffectKind.auto.rawValue
    var seasonalIntensity: Double = 0.6
    // Цели
    var phoneLimitMinutes: Int = 240
    var focusGoalMinutes: Int = 120
    var streakThreshold: Int = 70
    // Время
    var use24HourTime: Bool = false
    // Звуки и хаптика
    var soundsOn: Bool = true
    var soundVolume: Double = 0.7
    var hapticsOn: Bool = true
    // Уведомления
    var reminderLeadMinutes: [Int] = [20, 5]
    var notifyTaskStart: Bool = true
    var notifyTaskCheck: Bool = true
    var notifyScreenTimeMinute: Int = 22 * 60
    var notifyStreakDanger: Bool = true
    var notifyDailySummary: Bool = false
    var notifyWeeklySummary: Bool = false
    // ИИ
    var aiTemperature: Double = 0.7
    var aiProactiveTips: Bool = true
    var defaultProviderID: String?
    // Фокус
    var launchSystemFocus: Bool = false
    var focusShortcutOnName: String = ""
    var focusShortcutOffName: String = ""
    // Экранное время
    var screenTimeAutoCount: Bool = true
    // Безопасность
    var faceIDEnabled: Bool = false
    // Бэкап
    var lastBackupAt: Date?
    // Онбординг
    var onboardingCompleted: Bool = false

    init() {}

    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .system }
        set { languageRaw = newValue.rawValue }
    }

    var appearanceMode: AppearanceMode {
        get { AppearanceMode(rawValue: appearanceModeRaw) ?? .system }
        set { appearanceModeRaw = newValue.rawValue }
    }

    var gaugeStyle: GaugeStyleKind {
        get { GaugeStyleKind(rawValue: gaugeStyleRaw) ?? .halo }
        set { gaugeStyleRaw = newValue.rawValue }
    }
}
