import SwiftUI

/// Кнопка-капсула (§2.1). В теме «стекло» — нативные `.glass` / `.glassProminent`,
/// в теме «заливка» — bordered-стили с цветами темы.
struct GlassButton: View {
    enum Kind { case regular, prominent }

    let title: Text
    var systemImage: String?
    var kind: Kind = .regular
    let action: () -> Void

    init(_ title: Text, systemImage: String? = nil, kind: Kind = .regular, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.kind = kind
        self.action = action
    }

    /// Заголовок по ключу String Catalog.
    init(loc key: String, systemImage: String? = nil, kind: Kind = .regular, action: @escaping () -> Void) {
        self.init(Text(loc: key), systemImage: systemImage, kind: kind, action: action)
    }

    @Environment(\.theme) private var theme

    var body: some View {
        styled(Button(action: action) { label })
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(kind == .prominent ? theme.accent.color : nil)
    }

    @ViewBuilder
    private var label: some View {
        if let systemImage {
            Label { title } icon: { Image(systemName: systemImage) }
                .fontWeight(.semibold)
        } else {
            title.fontWeight(.semibold)
        }
    }

    @ViewBuilder
    private func styled<B: View>(_ button: B) -> some View {
        switch (theme.surfaceStyle, kind) {
        case (.glass, .regular):
            button.buttonStyle(.glass).foregroundStyle(theme.textPrimary.color)
        case (.glass, .prominent):
            button.buttonStyle(.glassProminent)
        case (.solid, .regular):
            button.buttonStyle(.bordered).foregroundStyle(theme.textPrimary.color)
        case (.solid, .prominent):
            button.buttonStyle(.borderedProminent)
        }
    }
}

/// Круглая иконка-кнопка (кнопка фокуса, «+» и т. п.).
struct GlassIconButton: View {
    let systemImage: String
    let accessibilityKey: String
    let action: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .frame(width: Sizes.iconButton - Spacing.l, height: Sizes.iconButton - Spacing.l)
        }
        .modifier(IconButtonStyleModifier(surface: theme.surfaceStyle))
        .buttonBorderShape(.circle)
        .controlSize(.large)
        .foregroundStyle(theme.textPrimary.color)
        .accessibilityLabel(Text(loc: accessibilityKey))
    }
}

private struct IconButtonStyleModifier: ViewModifier {
    let surface: SurfaceStyle
    func body(content: Content) -> some View {
        switch surface {
        case .glass: content.buttonStyle(.glass)
        case .solid: content.buttonStyle(.bordered)
        }
    }
}

#Preview("Кнопки") {
    ZStack {
        ThemedBackground()
        VStack(spacing: Spacing.blockGap) {
            GlassButton(Text(verbatim: "Glass"), systemImage: "sparkles") {}
            GlassButton(Text(verbatim: "Prominent"), kind: .prominent) {}
            GlassIconButton(systemImage: "scope", accessibilityKey: "focus.start") {}
        }
    }
    .environment(\.theme, BuiltInThemes.claudeLight)
}
