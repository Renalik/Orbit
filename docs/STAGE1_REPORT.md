# Этап 1 — отчёт

## Что сделано

1. **project.yml (XcodeGen).** Таргеты `Orbit`, `OrbitWidgets`, `OrbitScreenTimeReport` (ExtensionKit), `OrbitScreenTimeMonitor`, `OrbitTests`.
   iOS 26.0, Swift 6, строгая конкурентность, только iPhone, портрет. App Group, Keychain sharing, Family Controls,
   Push (`aps-environment`), Background Modes (fetch, processing, remote-notification), идентификаторы BGTask для бэкапа.
   Bundle-префикс — одна переменная `ORBIT_BUNDLE_PREFIX`; App Group и Keychain group выводятся из неё и попадают
   в Info.plist (`OrbitAppGroup`, `OrbitKeychainGroup`), откуда их читает код (`AppGroup`).
2. **Структура папок** по §14.
3. **Данные.**
   - Все модели §3 в SwiftData: `TaskCategory`, `TaskTemplate`, `TemplateOverride`, `TaskItem`, `FocusSession`,
     `ScreenTimeDay`, `StreakStateRecord`, `CustomThemeRecord`, `ChatThread`, `ChatMessage`, `AIProviderConfig`,
     `AISuggestion`, `AppSettings`.
   - Контейнер в App Group (`OrbitModelContainer`); без App Group — локально, при ошибке базы — в памяти, без падения.
   - `DataBootstrap`: синглтоны настроек и стрика, 5 стартовых категорий.
   - `DayMaintenance`: пометка `missed` и генерация из шаблона на 14 дней; запускается при старте, при возврате
     в приложение и по `significantTimeChange` (полночь).
4. **Чистые сервисы** (без SwiftData, полностью покрыты тестами):
   `OrbitCalendar` (неделя с Пн), `DayProgressCalculator`, `TemplateTaskGenerator`, `MissedTaskMarker`, `StreakEngine`.
5. **Дизайн-система.** `HexColor`, `Theme` (все поля §2.3 + `BlockID`-переопределения, мягкое декодирование для тем
   от ИИ), 20 встроенных тем §2.4, `ThemeManager` (Системная / Светлая / Тёмная, активная светлая + тёмная),
   токены (`Spacing`, `Sizes`, `Motion`, `Opacity`), компоненты `GlassCard`, `GlassButton`, `GlassIconButton`,
   `GlassSegmentedControl`, `ThemedBackground` (solid / gradient / mesh), `ThemePreviewCard`.
6. **Локализация.** `Localizable.xcstrings` (ru + en, семантические ключи), `LanguageManager`
   (Системный / Русский / English), смена языка на лету.
7. **Таббар.** Нативный `TabView` iOS 26 с `Tab(value:)`, 5 вкладок, `TabIcon` с парами «контур / заливка».
   Главная — витрина дизайн-системы, Настройки — язык, режим и выбор тем (чтобы проверить всё на телефоне),
   остальные — заглушки с фоном темы.

## Тесты

41 тест Swift Testing в `OrbitTests/`:
- процент дня (пустой день, только отменённые, смешанные статусы, частичное 5–95, уровни тепловой карты);
- генерация из шаблона (дни недели, skip/modify, неактивные, дни до создания, весь день, 24:00, 14 дней без дублей,
  изменение только будущих);
- missed в полночь;
- **стрик**: день без задач, сломанный день, восстановитель в течение 2 дней (включая 23:59 второго дня),
  сгорание на 3-й, +1 восстановитель за 15 дней, максимум 3, вторая поломка, сброс прогресса;
- темы (20 штук, JSON туда-обратно, мягкое декодирование, переопределения блоков);
- слой данных на SwiftData в памяти (bootstrap, обслуживание дня, снимок стрика, своя тема).

37 тестов логики и тем прогнаны и зелёные (компилятор Swift 6.1). 4 теста слоя данных требуют SwiftData — их нужно
запустить в Xcode (`⌘U`).

## ⚠️ Что проверить на Mac

Сборка под iOS **не запускалась**: нужен Xcode на macOS. Первым делом:
1. `xcodegen generate` → `⌘B` → `⌘U`.
2. Если Xcode покажет ошибки или предупреждения — отправьте их Claude Code целиком с фразой «почини, не отключая функциональность».

Места, где риск выше всего (новые API iOS 26 и расширения):
- `Glass` / `.glassEffect(_:in:)` / `.buttonStyle(.glass)` в `ThemedSurface`, `GlassButton`;
- `TabView` + `Tab(value:)` и `symbolVariants` в `TabIcon`;
- расширение `OrbitScreenTimeReport` (шаблонный код Apple под Swift 6);
- `#Predicate` в `DayMaintenance`.

## Решения, принятые самостоятельно

- `Category` → **`TaskCategory`**, `Settings` → **`AppSettings`**, `StreakState` → **`StreakStateRecord`** (+ чистый
  `StreakSnapshot`): чтобы не конфликтовать с `Category` из рантайма Objective-C и разделить хранение и логику.
- Добавлено поле **`isAllDay`** в `TaskItem` (а у шаблона `startMinute/endMinute` опциональны) — для задач без времени из §5.4.
- Стрик, пока он сломан: засчитанные после поломки дни копятся в `countedSinceBreak`. При восстановлении они прибавляются
  к стрику, при сгорании становятся новым стриком. Вторая поломка до восстановления сразу сжигает первую.
- Восстановитель можно применить, пока прошло ≤ 2 календарных дня с поломки; при максимуме 3 счётчик 15 дней
  обнуляется без начисления.
- Перечисления в SwiftData хранятся строками (`statusRaw` и т. п.) — надёжнее для миграций.
- `HexColor` квантуется до 8 бит, чтобы тема совпадала сама с собой после JSON.
- Язык меняется на лету: тексты берутся из `<lang>.lproj` через `Text(loc:)`, корень пересобирается по `.id(language)`.
  Системные диалоги iOS переключатся после перезапуска.
- У `calendar` нет `.fill`-символа — заливку даёт `symbolVariant(.fill)`; финальные иконки меняются в `TabIcon`.
- Чекбоксы во встроенных темах: done = акцент, partial = янтарный, missed = красный.
- Временно: Главная — витрина дизайн-системы, Настройки — язык, режим и темы.

## Что дальше

Этап 2: онбординг и настоящая главная (gauge 270° в 5 стилях, задачи дня, экранное время, тепловая карта).
