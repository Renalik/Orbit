import WidgetKit
import SwiftUI

/// Виджеты, Live Activity и Control Center control. Наполнение — этап 7 (§12.1, §12.2).
/// Сейчас — один маленький виджет-заглушка, чтобы таргет собирался и был виден в галерее.
@main
struct OrbitWidgetsBundle: WidgetBundle {
    var body: some Widget {
        OrbitPlaceholderWidget()
    }
}

struct PlaceholderEntry: TimelineEntry {
    let date: Date
}

struct PlaceholderProvider: TimelineProvider {
    func placeholder(in context: Context) -> PlaceholderEntry { PlaceholderEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (PlaceholderEntry) -> Void) {
        completion(PlaceholderEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PlaceholderEntry>) -> Void) {
        completion(Timeline(entries: [PlaceholderEntry(date: .now)], policy: .never))
    }
}

struct OrbitPlaceholderWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "OrbitPlaceholder", provider: PlaceholderProvider()) { _ in
            PlaceholderWidgetView()
        }
        .configurationDisplayName("Orbit")
        .supportedFamilies([.systemSmall])
    }
}

/// Цвета берутся из активной темы через App Group.
struct PlaceholderWidgetView: View {
    @Environment(\.colorScheme) private var colorScheme

    private var theme: Theme {
        let defaults = AppGroup.defaults
        let id = colorScheme == .dark
            ? defaults.string(forKey: SharedDefaultsKey.activeDarkThemeID) ?? BuiltInThemes.defaultDarkID
            : defaults.string(forKey: SharedDefaultsKey.activeLightThemeID) ?? BuiltInThemes.defaultLightID
        return BuiltInThemes.theme(id: id) ?? (colorScheme == .dark ? BuiltInThemes.claudeDark : BuiltInThemes.claudeLight)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Image(systemName: "circle.circle")
                .font(.title2)
                .foregroundStyle(theme.accent.color)
            Spacer()
            Text(verbatim: "Orbit")
                .font(.headline)
                .foregroundStyle(theme.textPrimary.color)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(theme.background.primaryColor.color, for: .widget)
    }
}
