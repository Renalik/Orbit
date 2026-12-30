import Foundation

/// 10 светлых + 10 тёмных встроенных тем (§2.4).
/// Кольца — градиент от указанного цвета к варианту на ~15 % светлее.
/// Тепловая карта — акцент 0.2…1.0, день без задач — textPrimary 0.06.
enum BuiltInThemes {

    // MARK: Светлые

    static let claudeLight = make("claude-light", "Claude Light", dark: false,
                                  bg: "#F5F4EE", surface: "#FFFFFF", text: "#1F1E1D", accent: "#D97757",
                                  rings: ("#D97757", "#6A9BCC", "#8DB580"))
    static let paper = make("paper", "Paper", dark: false,
                            bg: "#FFFFFF", surface: "#F2F2F7", text: "#000000", accent: "#007AFF",
                            rings: ("#FF2D55", "#34C759", "#007AFF"))
    static let mint = make("mint", "Mint", dark: false,
                           bg: "#EEF8F3", surface: "#FFFFFF", text: "#10302A", accent: "#1FB58F",
                           rings: ("#1FB58F", "#F2A541", "#4C8DF6"))
    static let sakura = make("sakura", "Sakura", dark: false,
                             bg: "#FFF1F4", surface: "#FFFFFF", text: "#3A1E27", accent: "#F06292",
                             rings: ("#F06292", "#9575CD", "#4DB6AC"))
    static let sky = make("sky", "Sky", dark: false,
                          bg: "#EEF5FF", surface: "#FFFFFF", text: "#0F2540", accent: "#3D8BFD",
                          rings: ("#3D8BFD", "#FF8A65", "#26C6DA"))
    static let lavender = make("lavender", "Lavender", dark: false,
                               bg: "#F4F0FF", surface: "#FFFFFF", text: "#2A2140", accent: "#8C6CF0",
                               rings: ("#8C6CF0", "#F0629B", "#3FC1C9"))
    static let sand = make("sand", "Sand", dark: false,
                           bg: "#F7F1E6", surface: "#FFFDF8", text: "#3B2F22", accent: "#C08A4B",
                           rings: ("#C08A4B", "#7A9E7E", "#5B7DB1"))
    static let lemon = make("lemon", "Lemon", dark: false,
                            bg: "#FFFBE8", surface: "#FFFFFF", text: "#2E2A12", accent: "#E6B800",
                            rings: ("#E6B800", "#FF7A59", "#4AA8FF"))
    static let arctic = make("arctic", "Arctic", dark: false,
                             bg: "#F2F6F8", surface: "#FFFFFF", text: "#1B2A33", accent: "#5AA9C8",
                             rings: ("#5AA9C8", "#E57C9A", "#7BC67E"))
    static let peach = make("peach", "Peach", dark: false,
                            bg: "#FFF3EC", surface: "#FFFFFF", text: "#3A2218", accent: "#FF8A5B",
                            rings: ("#FF8A5B", "#6C8CF5", "#3CC3A0"))

    // MARK: Тёмные

    static let claudeDark = make("claude-dark", "Claude Dark", dark: true,
                                 bg: "#262624", surface: "#30302E", text: "#F5F4EE", accent: "#D97757",
                                 rings: ("#D97757", "#6A9BCC", "#8DB580"))
    /// OLED, как на скриншотах ChatGPT.
    static let midnight = make("midnight", "Midnight", dark: true,
                               bg: "#000000", surface: "#1C1C1E", text: "#FFFFFF", accent: "#0A84FF",
                               rings: ("#FA114F", "#92E82A", "#1EEAEF"))
    static let graphite = make("graphite", "Graphite", dark: true,
                               bg: "#1A1B1E", surface: "#26282C", text: "#E8E8EA", accent: "#A0A4AB",
                               rings: ("#F2F2F2", "#8E9196", "#5E6166"))
    static let ocean = make("ocean", "Ocean", dark: true,
                            bg: "#0B1724", surface: "#13253A", text: "#E3F1FF", accent: "#3FA9F5",
                            rings: ("#3FA9F5", "#FFB347", "#4DE0C2"))
    static let forest = make("forest", "Forest", dark: true,
                             bg: "#0F1A14", surface: "#182A20", text: "#E6F2EA", accent: "#4CC38A",
                             rings: ("#4CC38A", "#E3B04B", "#6FA8DC"))
    static let neon = make("neon", "Neon", dark: true,
                           bg: "#0A0A12", surface: "#151526", text: "#F0F0FF", accent: "#00F0FF",
                           rings: ("#FF2BD6", "#00F0FF", "#B6FF00"))
    static let aurora = make("aurora", "Aurora", dark: true,
                             bg: "#0C1020", surface: "#161C33", text: "#EAF0FF", accent: "#7CF5C8",
                             rings: ("#7CF5C8", "#8F7CFF", "#FF7CC8"))
    static let ember = make("ember", "Ember", dark: true,
                            bg: "#170D0A", surface: "#261612", text: "#FFEDE6", accent: "#FF6A3D",
                            rings: ("#FF6A3D", "#FFC34D", "#FF3D6E"))
    static let royal = make("royal", "Royal", dark: true,
                            bg: "#120E1F", surface: "#1E1833", text: "#F3EEFF", accent: "#B38CFF",
                            rings: ("#B38CFF", "#F5C451", "#5CE1E6"))
    static let mocha = make("mocha", "Mocha", dark: true,
                            bg: "#1C1613", surface: "#2A211C", text: "#F2E8E1", accent: "#C89F7C",
                            rings: ("#C89F7C", "#8FB996", "#D98E73"))

    // MARK: Списки

    static let light: [Theme] = [claudeLight, paper, mint, sakura, sky, lavender, sand, lemon, arctic, peach]
    static let dark: [Theme] = [claudeDark, midnight, graphite, ocean, forest, neon, aurora, ember, royal, mocha]
    static let all: [Theme] = light + dark

    static let defaultLightID = claudeLight.id
    static let defaultDarkID = claudeDark.id

    static func theme(id: String) -> Theme? { all.first { $0.id == id } }

    // MARK: Фабрика

    private static func make(_ id: String, _ name: String, dark: Bool,
                             bg: HexColor, surface: HexColor, text: HexColor, accent: HexColor,
                             rings: (HexColor, HexColor, HexColor)) -> Theme {
        let partial: HexColor = dark ? "#FFB347" : "#F2A541"
        let missed: HexColor = dark ? "#FF6B6B" : "#E5484D"
        return Theme(
            id: id,
            name: name,
            isDark: dark,
            isBuiltIn: true,
            background: .solid(color: bg),
            surfaceStyle: .glass,
            glassTint: nil,
            glassTintOpacity: 0,
            solidSurface: surface,
            cornerRadius: 26,
            textPrimary: text,
            textSecondary: text.withAlpha(0.6),
            accent: accent,
            ringTasks: [rings.0, rings.0.lightened(0.15)],
            ringPhone: [rings.1, rings.1.lightened(0.15)],
            ringFocus: [rings.2, rings.2.lightened(0.15)],
            chartColors: [rings.0, rings.1, rings.2, accent],
            heatmap: Theme.defaultHeatmap(accent: accent),
            heatmapEmpty: text.withAlpha(0.06),
            checkbox: CheckboxColors(done: accent, partial: partial, missed: missed),
            tabBarTint: nil,
            font: .sfPro,
            blockOverrides: [:]
        )
    }
}
