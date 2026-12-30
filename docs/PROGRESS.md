# Orbit — прогресс по подэтапам

> Связь между сессиями. Читать в начале каждого подэтапа, обновлять в конце (см. CLAUDE.md §15).
> Пути — от корня репозитория. Подробный отчёт этапа 1: `docs/STAGE1_REPORT.md`.

---

## Готово

- **1** — каркас: project.yml (XcodeGen, 4 таргета + тесты), модели SwiftData §3, контейнер в App Group, чистые сервисы
  (процент дня, шаблон → задачи, missed, стрик), дизайн-система (Theme, 20 тем, ThemeManager, токены, компоненты),
  локализация ru + en, нативный TabView с 5 вкладками. 41 тест Swift Testing.
- **1.5** — git, `docs/PROGRESS.md`, CLAUDE.md §15 «Порядок работы по подэтапам». Код этапа 1 не менялся.

---

## Карта кода

### Проект и приложение
- `project.yml` — XcodeGen: таргеты Orbit / OrbitWidgets / OrbitScreenTimeReport / OrbitScreenTimeMonitor / OrbitTests; префикс `ORBIT_BUNDLE_PREFIX`, App Group и Keychain group выводятся из него.
- `Orbit/App/OrbitApp.swift` — `@main OrbitApp`: создаёт контейнер, запускает `DataBootstrap` и `DayMaintenance`, кладёт `ThemeManager` и `LanguageManager` в окружение.
- `Orbit/App/RootView.swift` — `RootView`: тема под схему окна, язык (`.id(language)`), подгрузка своих тем, `DayMaintenance` при возврате и в полночь, зеркалирование в `AppSettings`.

### Навигация
- `Orbit/Navigation/MainTabView.swift` — `MainTabView`: нативный `TabView` iOS 26, `Tab(value:)`, хаптика выбора.
- `Orbit/Navigation/AppTab.swift` — `AppTab`: 5 вкладок по порядку, `icon`, `titleKey`.
- `Orbit/Navigation/TabIcon.swift` — `TabIcon`: пары «контур / заливка» (`.symbol` / `.asset`), единственное место замены иконок таббара.

### Данные: модели (`Orbit/Data/Models/`)
- `Models.swift` — все `@Model` §3: `TaskCategory`, `TaskTemplate`, `TemplateOverride`, `TaskItem`, `FocusSession`, `ScreenTimeDay`, `StreakStateRecord`, `CustomThemeRecord` (лимит 10), `ChatThread`, `ChatMessage`, `AIProviderConfig`, `AISuggestion`, `AppSettings` (все настройки §11).
- `DomainEnums.swift` — `TaskStatus`, `TaskSourceKind`, `TemplateOverrideAction`, `ScreenTimeSource`, `ChatRole`, `AISuggestionStatus`, `PausedInterval`, `PartialPercent`.
- `SettingsEnums.swift` — `AppearanceMode`, `AppLanguage`, `GaugeStyleKind`, `ChartStyleKind`, `HeatmapCellShape`, `SeasonalEffectKind`.

### Данные: хранение (`Orbit/Data/Persistence/`)
- `OrbitModelContainer.swift` — `OrbitModelContainer.make()` / `.memory()`: схема, база в App Group, фолбэк локально / в память.
- `DataBootstrap.swift` — `DataBootstrap`: синглтоны `settings(in:)`, `streak(in:)`, 5 стартовых категорий (один раз).
- `DayMaintenance.swift` — `DayMaintenance.run(in:)`: пометка `missed` + генерация экземпляров шаблона на 14 дней.

### Данные: чистые сервисы (`Orbit/Data/Services/`, без SwiftData, с тестами)
- `OrbitCalendar.swift` — `OrbitCalendar`: неделя с Пн, начало дня, минуты дня, `make(y,m,d,h,min)`.
- `DayProgressCalculator.swift` — `DayProgressCalculator` + `TaskScoreInput`, `DayOutcome`: процент дня, счётчики, уровень тепловой карты.
- `TemplateTaskGenerator.swift` — `TemplateTaskGenerator` + `TemplateSpec`, `OverrideSpec`, `GeneratedTask`, `TemplateDayKey`: экземпляры шаблона с overrides, без дублей.
- `MissedTaskMarker.swift` — `MissedTaskMarker` + `MissedCheckInput`: какие задачи пометить `missed`, следующий запуск.
- `StreakEngine.swift` — `StreakEngine` + `StreakSnapshot`, `StreakRules` (порог 50–100), `StreakEvent`, `StreakError`: подсчёт дня, поломка, восстановители.

### Дизайн-система (`Orbit/DesignSystem/`)
- `Theme/Theme.swift` — `Theme` (все поля §2.3, мягкое декодирование), `ThemeBackground`, `SurfaceStyle`, `ThemeFont`, `CheckboxColors`, `BlockID`.
- `Theme/BuiltInThemes.swift` — `BuiltInThemes`: 10 светлых + 10 тёмных, `defaultLightID` / `defaultDarkID`.
- `Theme/HexColor.swift` — `HexColor`: hex ↔ цвет, квантование до 8 бит, смешивание.
- `Theme/Theme+SwiftUI.swift` — `HexColor.color`, `Theme.fontDesign`, `EnvironmentValues.theme` (`@Environment(\.theme)`).
- `Tokens/Tokens.swift` — `Spacing`, `Sizes`, `Motion` (spring, reduce motion), `Opacity`.
- `ThemeManager.swift` — `ThemeManager` (`@Observable`): режим, активные светлая/тёмная, свои темы, `theme(for:)`, зеркало в App Group.
- `Components/ThemedSurface.swift` — модификаторы `.themedSurface(_:block:interactive:)` и `.themedCardSurface(block:)`: стекло или заливка + `BlockID`-переопределения.
- `Components/GlassCard.swift` — `GlassCard`: карточка-блок; `CardPressStyle` для заливки.
- `Components/GlassButton.swift` — `GlassButton` (regular / prominent, `loc:`), `GlassIconButton` (круглая).
- `Components/GlassSegmentedControl.swift` — `GlassSegmentedControl`: сегмент на всю ширину со скользящей пилюлей.
- `Components/ThemedBackground.swift` — `ThemedBackground` + `.orbitScreenBackground()`: solid / gradient / mesh.
- `Components/ThemePreviewCard.swift` — `ThemePreviewCard`: карточка-превью темы для галереи.
- `Components/PlaceholderScreen.swift` — `PlaceholderScreen`: временный экран вкладки (удалить, когда вкладки наполнятся).

### Экраны (`Orbit/Features/`)
- `Home/HomePlaceholderView.swift` — временная витрина дизайн-системы вместо главной.
- `Schedule/ScheduleView.swift`, `Stats/StatsView.swift`, `Chat/ChatView.swift` — заглушки на `PlaceholderScreen`.
- `Settings/SettingsView.swift` — временные настройки: язык, режим, галереи светлых/тёмных тем.
- `Onboarding/`, `Focus/`, `Orbit/AI/` — пустые папки (`.gitkeep`).

### Система (`Orbit/System/`)
- `AppGroup.swift` — `AppGroup` (identifier, keychainGroup, containerURL, defaults) и `SharedDefaultsKey` (ключи зеркала для расширений).
- `Localization/L10n.swift` — `L10n.string/format/locale/bundle` и `Text(loc:)`: строки на выбранном языке.
- `Localization/LanguageManager.swift` — `LanguageManager` (`@Observable`): Системный / Русский / English, `locale`.
- `Orbit/Resources/Localizable.xcstrings` — String Catalog ru + en, семантические ключи (61 ключ).

### Расширения
- `OrbitWidgets/OrbitWidgetsBundle.swift` — `OrbitWidgetsBundle` с одним виджетом-заглушкой; общий код подключён через `project.yml`.
- `OrbitScreenTimeReport/OrbitScreenTimeReport.swift` — минимальный `DeviceActivityReportExtension` («всего за период»).
- `OrbitScreenTimeMonitor/OrbitDeviceActivityMonitor.swift` — пустой `DeviceActivityMonitor`.

### Тесты (`OrbitTests/`)
- `TestSupport.swift` — `testCalendar` (Europe/Moscow) и `day(y,m,d,h,min)`.
- `DayProgressCalculatorTests`, `TemplateTaskGeneratorTests`, `MissedTaskMarkerTests`, `StreakEngineTests`, `ThemeTests`, `DataLayerTests` (SwiftData в памяти).

---

## Принятые решения

- **Переименования моделей:** `Category` → `TaskCategory`, `Settings` → `AppSettings`, `StreakState` → `StreakStateRecord` (+ чистый `StreakSnapshot`): нет конфликта с `Category` из рантайма Objective-C, хранение отделено от логики.
- **Задачи без времени:** поле `TaskItem.isAllDay`; у `TaskTemplate` `startMinute/endMinute` опциональны (§5.4).
- **Перечисления в SwiftData хранятся строками** (`statusRaw`, `sourceRaw` и т. п.), наружу — типизированные свойства. Надёжнее для миграций.
- **Стрик, пока сломан:** засчитанные после поломки дни копятся в `countedSinceBreak`; при восстановлении прибавляются к стрику, при сгорании становятся новым стриком. Вторая поломка до восстановления сразу сжигает первую.
- **Восстановитель:** можно применить, пока прошло ≤ 2 календарных дня с поломки; на максимуме (3) счётчик 15 дней обнуляется без начисления.
- **`HexColor` квантуется до 8 бит**, чтобы тема совпадала сама с собой после JSON.
- **Язык на лету:** тексты через `Text(loc:)` / `L10n` из `<lang>.lproj`, корень пересобирается по `.id(language)`. Системные диалоги iOS меняют язык после перезапуска (`AppleLanguages`).
- **Источник правды для темы и языка** — `ThemeManager` / `LanguageManager` (App Group UserDefaults); `RootView` зеркалирует их в синглтон `AppSettings` (для бэкапа).
- **App Group / Keychain group** приходят в код из Info.plist (`OrbitAppGroup`, `OrbitKeychainGroup`), туда — из `ORBIT_BUNDLE_PREFIX`.
- **Фолбэки без падений:** нет App Group (бесплатный аккаунт) — база и UserDefaults локально; база не открылась — контейнер в памяти с логом.
- **Стартовые категории** создаются один раз (флаг `orbit.categoriesSeeded`); удалённые пользователем не возвращаются.
- **Генерация из шаблона** — лениво на 14 дней вперёд (`DayMaintenance.lookaheadDays`) при старте, возврате в приложение и `significantTimeChange`.
- **Иконка «Расписание»:** у `calendar` нет `.fill`-символа, заливку даёт `symbolVariant(.fill)`.
- **Чекбоксы во встроенных темах:** done = акцент, partial = янтарный, missed = красный.
- **OrbitScreenTimeReport** — таргет ExtensionKit (`extensionkit-extension`), как требует `DeviceActivityReport`.
- **(1.5) Info.plist и entitlements не коммитятся:** их генерирует XcodeGen из `project.yml`. Любые изменения plist/entitlements — только через `project.yml`.
- **(1.5) Ветка `main`**, коммиты с номером подэтапа: «Этап 1», «Подэтап 2.1: …».

---

## Заглушки и долги

| Что | Где сейчас | Заменить в |
|---|---|---|
| **Сборка под iOS ни разу не запускалась** (этап 1 делался без Xcode). 4 теста `DataLayerTests` не прогонялись | весь проект | **перед 2.1**: `xcodegen generate` → `⌘B` → `⌘U`, починить ошибки |
| Рискованные места новых API: `Glass` / `.glassEffect`, `.buttonStyle(.glass)`, `Tab(value:)`, `symbolVariants`, шаблон ScreenTimeReport под Swift 6, `#Predicate` в `DayMaintenance` | `ThemedSurface`, `GlassButton`, `TabIcon`, `OrbitScreenTimeReport`, `DayMaintenance` | при первой сборке (перед 2.1), позже 8.4 |
| Онбординга нет, `AppSettings.onboardingCompleted` не проверяется в `RootView` | `RootView`, `Features/Onboarding/` | 2.1 |
| Главная — витрина дизайн-системы | `HomePlaceholderView` | 2.2–2.7 |
| `StreakEngine` не подключён к жизни приложения: никто не вызывает `evaluate`/`refresh` и не пишет в `StreakStateRecord` | `DayMaintenance`, `StreakStateRecord` | 2.6 (пересчёт при отметке задач), полночь — в `DayMaintenance`; UI восстановителя — 4.7 |
| Вкладка «Расписание» — заглушка | `ScheduleView` | 3.1–3.5 |
| Вкладка «Статистика» — заглушка | `StatsView` | 4.2–4.7 |
| Вкладка «ИИ» — заглушка; папка `AI/` пустая; хранилища ключей в Keychain нет (есть только `AppGroup.keychainGroup`) | `ChatView`, `Orbit/AI/` | 5.1 (Keychain, провайдеры), 5.4 (интерфейс) |
| Формат `attachmentsJSON` / `toolCallsJSON` / `actionCardsJSON` в `ChatMessage` не определён | `Models.swift` | 5.4–5.8 |
| Настройки — только язык, режим и темы | `SettingsView` | 6.1 (структура), 6.2 (темы и редактор) |
| `AppSettings` зеркалируется в App Group только частично (режим, темы, язык) | `RootView.syncSettings`, `SharedDefaultsKey` | 6.1 |
| `GaugeStyleKind` / `ChartStyleKind` / `SeasonalEffectKind` — только перечисления | `SettingsEnums.swift` | 2.3–2.5 / 4.3 / 6.4–6.5 |
| Звуков нет, папка `Resources/Sounds/` пустая | — | заглушка менеджера в 2.3, настоящий в 6.6 |
| Режим фокуса не сделан | `Features/Focus/` | заглушка сервиса в 2.2, настоящий в 7.1 |
| Виджет-заглушка | `OrbitWidgetsBundle.swift` | 7.3–7.5 |
| ScreenTimeReport — только сумма, без темы | `OrbitScreenTimeReport.swift` | 7.6 |
| ScreenTimeMonitor пустой | `OrbitDeviceActivityMonitor.swift` | 7.7 |
| `PlaceholderScreen` и ключи `placeholder.*` в каталоге | `Components/PlaceholderScreen.swift` | удалить, когда последняя вкладка наполнится (не позже 6.1) |
| Иконки таббара — SF Symbols | `TabIcon` | по готовности своих иконок (меняется только `TabIcon`), не позже 8.1 |
| Иконка приложения пустая (AppIcon без картинок) | `Assets.xcassets/AppIcon.appiconset` | владелец положит файлы; проверить в 8.4 |
| `Config.xcconfig` (Google Client ID) не существует, в `.gitignore` уже есть | — | 6.8 |

---

## Текущий подэтап

_(пусто)_
