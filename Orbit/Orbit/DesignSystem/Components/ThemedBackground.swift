import SwiftUI

/// Фон экрана по теме: сплошной, градиент или mesh (§2.3). Занимает всю область под safe area.
struct ThemedBackground: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Group {
            switch theme.background {
            case .solid(let color):
                color.color
            case .gradient(let stops, let angle):
                let (start, end) = Self.points(angle: angle)
                LinearGradient(colors: stops.map(\.color), startPoint: start, endPoint: end)
            case .mesh(let colors):
                MeshGradient(width: 3, height: 3, points: Self.meshPoints, colors: colors.map(\.color))
            }
        }
        .ignoresSafeArea()
    }

    /// Угол в градусах: 0 — слева направо, 90 — сверху вниз.
    static func points(angle: Double) -> (UnitPoint, UnitPoint) {
        let r = angle * .pi / 180
        let dx = cos(r) / 2, dy = sin(r) / 2
        return (UnitPoint(x: 0.5 - dx, y: 0.5 - dy), UnitPoint(x: 0.5 + dx, y: 0.5 + dy))
    }

    static let meshPoints: [SIMD2<Float>] = [
        [0, 0], [0.5, 0], [1, 0],
        [0, 0.5], [0.5, 0.5], [1, 0.5],
        [0, 1], [0.5, 1], [1, 1],
    ]
}

extension View {
    /// Фон темы позади контента экрана.
    func orbitScreenBackground() -> some View {
        background { ThemedBackground() }
    }
}
