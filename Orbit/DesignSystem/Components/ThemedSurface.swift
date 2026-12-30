import SwiftUI

/// Поверхность блока по теме: Liquid Glass или сплошная заливка (§2.1, §2.3).
/// Учитывает `glassTint` темы и `blockOverrides[block]`.
struct ThemedSurface<S: Shape>: ViewModifier {
    let shape: S
    var block: BlockID?
    var interactive: Bool

    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        switch theme.surfaceStyle {
        case .glass:
            content.glassEffect(glass, in: shape)
        case .solid:
            content.background(solidFill.color, in: shape)
        }
    }

    private var overrideColor: HexColor? { block.flatMap { theme.override(for: $0) } }

    private var glass: Glass {
        var g = Glass.regular
        if let overrideColor {
            g = g.tint(overrideColor.color.opacity(Opacity.blockOverrideTint))
        } else if let tint = theme.glassTint, theme.glassTintOpacity > 0 {
            g = g.tint(tint.color.opacity(theme.glassTintOpacity))
        }
        return g.interactive(interactive)
    }

    private var solidFill: HexColor { overrideColor ?? theme.solidSurface }
}

extension View {
    /// Поверхность по теме в заданной форме.
    func themedSurface<S: Shape>(_ shape: S, block: BlockID? = nil, interactive: Bool = false) -> some View {
        modifier(ThemedSurface(shape: shape, block: block, interactive: interactive))
    }

    /// Поверхность карточки: скругление из темы.
    func themedCardSurface(block: BlockID? = nil, interactive: Bool = true) -> some View {
        modifier(ThemedCardSurface(block: block, interactive: interactive))
    }
}

private struct ThemedCardSurface: ViewModifier {
    var block: BlockID?
    var interactive: Bool
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        content.themedSurface(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous),
                              block: block, interactive: interactive)
    }
}
