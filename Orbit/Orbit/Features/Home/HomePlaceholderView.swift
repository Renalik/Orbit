import SwiftUI

/// Вкладка «Главная» на этапе 1: витрина дизайн-системы, чтобы проверить темы,
/// стекло и компоненты на телефоне. На этапе 2 заменяется настоящей главной (§4).
struct HomePlaceholderView: View {
    @Environment(\.theme) private var theme
    @Environment(\.locale) private var locale
    @State private var segment = 0
    @State private var tapCount = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.blockGap) {
                    header

                    HStack(spacing: Spacing.blockGap) {
                        pairedCard(block: .homeStats, icon: "chart.bar.fill", titleKey: "home.stats.title",
                                   subtitleKey: "home.preview.statsSubtitle")
                        pairedCard(block: .homeNewTask, icon: "plus", titleKey: "home.newTask.title",
                                   subtitleKey: "home.newTask.subtitle")
                    }

                    GlassSegmentedControl(selection: $segment, options: [0, 1, 2]) { index in
                        Text(loc: ["stats.period.day", "stats.period.week", "stats.period.month"][index])
                    }

                    GlassCard(block: .homeGauge) {
                        VStack(alignment: .leading, spacing: Spacing.m) {
                            Text(loc: "home.preview.ringsTitle").font(.headline)
                            HStack(spacing: Spacing.l) {
                                ring(theme.ringTasks, value: 0.72)
                                ring(theme.ringPhone, value: 0.48)
                                ring(theme.ringFocus, value: 0.9)
                            }
                            heatmapStrip
                        }
                    }

                    HStack(spacing: Spacing.blockGap) {
                        GlassButton(loc: "home.preview.glassButton", systemImage: "sparkles") { tapCount += 1 }
                        GlassButton(loc: "home.preview.prominentButton", kind: .prominent) { tapCount += 1 }
                    }
                    .frame(maxWidth: .infinity)

                    Text(loc: "home.preview.note")
                        .font(.footnote)
                        .foregroundStyle(theme.textSecondary.color)
                        .padding(.horizontal, Spacing.xs)
                }
                .padding(.horizontal, Spacing.screenEdge)
                .padding(.bottom, Spacing.xxl)
            }
            .background { ThemedBackground() }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: tapCount)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(Date.now, format: .dateTime.weekday(.abbreviated).day().month(.wide).locale(locale))
                    .font(.title3.weight(.medium))
                    .foregroundStyle(theme.textSecondary.color)
                Text(loc: "home.preview.greeting")
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(theme.textPrimary.color)
            }
            Spacer()
            GlassIconButton(systemImage: "scope", accessibilityKey: "focus.start") { tapCount += 1 }
        }
        .padding(.top, Spacing.l)
    }

    private func pairedCard(block: BlockID, icon: String, titleKey: String, subtitleKey: String) -> some View {
        Button { tapCount += 1 } label: {
            GlassCard(block: block) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Image(systemName: icon)
                        .font(.headline)
                        .foregroundStyle(theme.accent.color)
                    Spacer(minLength: 0)
                    Text(loc: titleKey).font(.headline)
                    Text(loc: subtitleKey)
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary.color)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, minHeight: Sizes.pairedBlockHeight - 2 * Spacing.cardPadding,
                       alignment: .leading)
            }
        }
        .buttonStyle(CardPressStyle())
    }

    private func ring(_ colors: [HexColor], value: Double) -> some View {
        let width: CGFloat = 10
        return ZStack {
            Circle().stroke(colors[0].color.opacity(0.2), lineWidth: width)
            Circle()
                .trim(from: 0, to: value)
                .stroke(AngularGradient(gradient: theme.gradient(colors), center: .center,
                                        startAngle: .degrees(0), endAngle: .degrees(360 * value)),
                        style: StrokeStyle(lineWidth: width, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 64, height: 64)
        .accessibilityHidden(true)
    }

    private var heatmapStrip: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<14, id: \.self) { index in
                RoundedRectangle(cornerRadius: Spacing.xs, style: .continuous)
                    .fill(theme.heatmapColor(level: index % 6).color)
                    .aspectRatio(1, contentMode: .fit)
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview("Светлая") {
    HomePlaceholderView()
        .environment(\.theme, BuiltInThemes.claudeLight)
}

#Preview("Тёмная") {
    HomePlaceholderView()
        .environment(\.theme, BuiltInThemes.midnight)
        .preferredColorScheme(.dark)
}
