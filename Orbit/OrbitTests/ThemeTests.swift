import Foundation
import Testing
@testable import Orbit

@Suite("Темы")
struct ThemeTests {

    @Test("20 встроенных тем: 10 светлых и 10 тёмных, id уникальны")
    func builtIns() {
        #expect(BuiltInThemes.light.count == 10)
        #expect(BuiltInThemes.dark.count == 10)
        #expect(BuiltInThemes.light.allSatisfy { !$0.isDark && $0.isBuiltIn })
        #expect(BuiltInThemes.dark.allSatisfy { $0.isDark && $0.isBuiltIn })
        #expect(Set(BuiltInThemes.all.map(\.id)).count == 20)
        #expect(BuiltInThemes.theme(id: "claude-light") == BuiltInThemes.claudeLight)
        #expect(BuiltInThemes.theme(id: "midnight")?.background.primaryColor == HexColor.black)
    }

    @Test("Значения по умолчанию из §2.4")
    func defaults() {
        let t = BuiltInThemes.claudeLight
        #expect(t.accent.hexString == "#D97757")
        #expect(t.ringTasks.count == 2)
        #expect(t.ringTasks[0].hexString == "#D97757")
        #expect(t.ringTasks[1] == HexColor(hex: "#D97757")!.lightened(0.15))
        #expect(t.heatmap.map(\.alpha) == [0.2, 0.4, 0.6, 0.8, 1.0].map { (($0 * 255).rounded()) / 255 })
        #expect(t.heatmapEmpty == t.textPrimary.withAlpha(0.06))
        #expect(t.cornerRadius == 26)
    }

    @Test("Hex: разбор и вывод")
    func hex() {
        #expect(HexColor(hex: "#fff")?.hexString == "#FFFFFF")
        #expect(HexColor(hex: "0A84FF")?.hexString == "#0A84FF")
        #expect(HexColor(hex: "#11223380")?.hexString == "#11223380")
        #expect(HexColor(hex: "#xyz") == nil)
        #expect(HexColor(hex: "#12345") == nil)
        #expect(HexColor.black.lightened(1) == HexColor.white)
        #expect(HexColor.white.isLight)
        #expect(!HexColor.black.isLight)
    }

    @Test("JSON туда-обратно без потерь")
    func roundTrip() throws {
        var theme = BuiltInThemes.ocean.duplicated(name: "Мой океан")
        theme.blockOverrides = [.homeGauge: "#FF0000", .chatUserBubble: "#00FF00"]
        theme.background = .mesh(colors: Array(repeating: "#112233", count: 9))
        let data = try JSONEncoder().encode(theme)
        let decoded = try JSONDecoder().decode(Theme.self, from: data)
        #expect(decoded == theme)
        #expect(!decoded.isBuiltIn)
    }

    @Test("Мягкое декодирование: недостающее из базы, значения в диапазонах")
    func lenientDecoding() throws {
        let json = """
        {"name":"AI theme","isDark":true,"accent":"#FF00AA","cornerRadius":80,"glassTintOpacity":2,
         "ringTasks":["#123456"],"background":{"gradient":{"stops":["#000000"],"angle":450}},
         "blockOverrides":{"homeGauge":"#FFFFFF","unknownBlock":"#000000"}}
        """
        let t = try JSONDecoder().decode(Theme.self, from: Data(json.utf8))
        #expect(t.isDark)
        #expect(t.textPrimary == BuiltInThemes.claudeDark.textPrimary)
        #expect(t.cornerRadius == 36)
        #expect(t.glassTintOpacity == 0.6)
        #expect(t.ringTasks.count == 2)
        #expect(t.heatmap.count == 5)
        #expect(t.blockOverrides == [.homeGauge: HexColor.white])
        if case .gradient(let stops, let angle) = t.background {
            #expect(stops.count == 2)
            #expect(angle == 90)
        } else {
            Issue.record("Ожидался градиент")
        }
    }

    @Test("Цвет блока: переопределение или значение по умолчанию")
    func blockOverride() {
        var t = BuiltInThemes.paper
        #expect(t.color(for: .homeStats, default: t.accent) == t.accent)
        t.blockOverrides[.homeStats] = "#123456"
        #expect(t.color(for: .homeStats, default: t.accent).hexString == "#123456")
        #expect(t.heatmapColor(level: 0) == t.heatmapEmpty)
        #expect(t.heatmapColor(level: 5) == t.heatmap[4])
        #expect(t.chartColor(at: 5) == t.chartColors[1])
    }
}
