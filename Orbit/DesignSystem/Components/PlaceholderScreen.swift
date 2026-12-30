import SwiftUI

/// Временный экран-заглушка вкладки с фоном темы. Заменяется на этапах 2–6.
struct PlaceholderScreen: View {
    let titleKey: String
    let systemImage: String
    let stageKey: String

    @Environment(\.theme) private var theme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.blockGap) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: Spacing.s) {
                            Image(systemName: systemImage)
                                .font(.title2)
                                .foregroundStyle(theme.accent.color)
                            Text(loc: "placeholder.comingSoon")
                                .font(.headline)
                            Text(loc: stageKey)
                                .font(.subheadline)
                                .foregroundStyle(theme.textSecondary.color)
                        }
                    }
                }
                .padding(.horizontal, Spacing.screenEdge)
                .padding(.top, Spacing.s)
            }
            .background { ThemedBackground() }
            .navigationTitle(Text(loc: titleKey))
        }
    }
}
