# Orbit

Личный планировщик дня для iPhone в стиле iOS 26 Liquid Glass. Полное ТЗ в `CLAUDE.md`, промты по этапам в `docs/PROMPTS.md`.

**Текущий статус: этап 1 (каркас, дизайн-система, таббар).** Отчёт: `docs/STAGE1_REPORT.md`.

## Требования

- Mac с **Xcode 26** (или новее, включая беты), iOS 26 SDK.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`.
- iPhone на iOS 26 для проверки стекла и таббара.

## Первый запуск

1. Откройте `project.yml` и поменяйте две строки в `settings.base`:
   - `ORBIT_BUNDLE_PREFIX` — например, `com.ivanov` (из него получатся `com.ivanov.orbit`, `group.com.ivanov.orbit` и т. д.);
   - `DEVELOPMENT_TEAM` — ваш Team ID (Xcode → Settings → Accounts).
2. Сгенерируйте проект и откройте его:
   ```bash
   xcodegen generate
   open Orbit.xcodeproj
   ```
3. Выберите схему **Orbit**, ваш iPhone и нажмите Run.

### Сборка и тесты из терминала

```bash
xcodegen generate
xcodebuild -project Orbit.xcodeproj -scheme Orbit \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
xcodebuild -project Orbit.xcodeproj -scheme Orbit \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

(Имя симулятора замените на любой из `xcrun simctl list devices`.)

## Если подпись не проходит

- **Бесплатный аккаунт (Personal Team)** не даёт Push Notifications и Family Controls. Временно уберите из `project.yml`
  строки `aps-environment` и `com.apple.developer.family-controls` (во всех таргетах) и перегенерируйте проект.
  Приложение рассчитано на это: без App Group база хранится локально, без Family Controls блок экранного времени прячется.
- **Family Controls** на платном аккаунте для разработки работает сразу; для распространения нужен отдельный запрос в Apple
  (нам не нужно: приложение для одного человека).

## Структура

```
Orbit/
  App/              точка входа, RootView
  Navigation/       TabView, AppTab, TabIcon (замена иконок в одном месте)
  DesignSystem/     Theme (модель, 20 тем), ThemeManager, токены, компоненты
  Features/         Home, Schedule, Stats, Chat, Settings, Onboarding, Focus
  Data/             Models (SwiftData), Persistence (контейнер в App Group), Services (чистые расчёты)
  AI/               этап 5
  System/           App Group, локализация; позже уведомления, бэкап, экранное время
  Resources/        Assets, Localizable.xcstrings (ru + en), Sounds/
OrbitWidgets/            виджеты (этап 7)
OrbitScreenTimeReport/   DeviceActivityReport (этап 7)
OrbitScreenTimeMonitor/  DeviceActivityMonitor (этап 7)
OrbitTests/              Swift Testing
docs/reference/          скриншоты ChatGPT для таббара и чата
```
