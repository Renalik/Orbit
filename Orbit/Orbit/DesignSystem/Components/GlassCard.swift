import SwiftUI

/// Карточка-блок (§2.1): стекло или заливка по теме, интерактивная —
/// при нажатии слегка увеличивается, блик «перетекает» под пальцем, при отпускании пружинит.
struct GlassCard<Content: View>: View {
    var block: BlockID?
    var interactive: Bool = true
    var padding: CGFloat = Spacing.cardPadding
    @ViewBuilder var content: Content

    init(block: BlockID? = nil, interactive: Bool = true, padding: CGFloat = Spacing.cardPadding,
         @ViewBuilder content: () -> Content) {
        self.block = block
        self.interactive = interactive
        self.padding = padding
        self.content = content()
    }

    @Environment(\.theme) private var theme

    var body: some View {
        content
            .foregroundStyle(theme.textPrimary.color)
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .themedCardSurface(block: block, interactive: interactive)
    }
}

/// Стиль нажатия для карточек-кнопок в теме «заливка» (у стекла свой интерактив).
struct CardPressStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(theme.surfaceStyle == .solid && configuration.isPressed && !reduceMotion ? Opacity.pressedScale : 1)
            .animation(Motion.standard(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

#Preview("GlassCard — светлая") {
    ZStack {
        ThemedBackground()
        VStack(spacing: Spacing.blockGap) {
            GlassCard { Text(verbatim: "Liquid Glass").font(.headline) }
            GlassCard(block: .homeStats) { Text(verbatim: "Override").font(.headline) }
        }
        .padding(Spacing.screenEdge)
    }
    .environment(\.theme, BuiltInThemes.claudeLight)
}

#Preview("GlassCard — тёмная") {
    ZStack {
        ThemedBackground()
        GlassCard { Text(verbatim: "Midnight").font(.headline) }
            .padding(Spacing.screenEdge)
    }
    .environment(\.theme, BuiltInThemes.midnight)
    .preferredColorScheme(.dark)
}
