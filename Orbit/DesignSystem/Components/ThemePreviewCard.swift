import SwiftUI

/// Мини-превью темы для галереи (настройки, онбординг).
struct ThemePreviewCard: View {
    let theme: Theme
    var isSelected: Bool
    let action: () -> Void

    @Environment(\.theme) private var currentTheme

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.s) {
                preview
                Text(verbatim: theme.name)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(currentTheme.textPrimary.color)
                    .lineLimit(1)
            }
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel(Text(verbatim: theme.name))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var preview: some View {
        let shape = RoundedRectangle(cornerRadius: Spacing.l, style: .continuous)
        return ZStack(alignment: .topLeading) {
            ThemedBackground()
                .environment(\.theme, theme)
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack(spacing: Spacing.xs) {
                    ForEach(Array([theme.ringTasks, theme.ringPhone, theme.ringFocus].enumerated()), id: \.offset) { _, ring in
                        Circle()
                            .strokeBorder(LinearGradient(gradient: theme.gradient(ring),
                                                         startPoint: .top, endPoint: .bottom),
                                          lineWidth: 3)
                            .frame(width: 18, height: 18)
                    }
                }
                RoundedRectangle(cornerRadius: Spacing.s, style: .continuous)
                    .fill(theme.solidSurface.color)
                    .frame(height: 28)
                    .overlay(alignment: .leading) {
                        Capsule().fill(theme.textPrimary.color.opacity(0.5))
                            .frame(width: 40, height: 4)
                            .padding(.leading, Spacing.s)
                    }
                Capsule()
                    .fill(theme.accent.color)
                    .frame(width: 44, height: 14)
            }
            .padding(Spacing.m)
        }
        .frame(width: Sizes.themePreview.width, height: Sizes.themePreview.height)
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(isSelected ? currentTheme.accent.color : currentTheme.textPrimary.color.opacity(Opacity.hairline),
                               lineWidth: isSelected ? 3 : 1)
        }
        .overlay(alignment: .topTrailing) {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(currentTheme.solidSurface.color, currentTheme.accent.color)
                    .font(.title3)
                    .padding(Spacing.s)
            }
        }
    }
}
