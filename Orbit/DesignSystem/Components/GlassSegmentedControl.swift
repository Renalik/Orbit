import SwiftUI

/// Стеклянный сегмент-переключатель на всю ширину (§5, §6.1, §6.3):
/// капсула-поверхность, внутри скользящая «пилюля» выбранного сегмента, лёгкая хаптика.
struct GlassSegmentedControl<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [Value]
    var block: BlockID? = nil
    let label: (Value) -> Text

    init(selection: Binding<Value>, options: [Value], block: BlockID? = nil, label: @escaping (Value) -> Text) {
        self._selection = selection
        self.options = options
        self.block = block
        self.label = label
    }

    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(Motion.standard(reduceMotion: reduceMotion)) { selection = option }
                } label: {
                    label(option)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(isSelected ? theme.textPrimary.color : theme.textSecondary.color)
                        .frame(maxWidth: .infinity, minHeight: Sizes.segmentHeight)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(theme.textPrimary.color.opacity(Opacity.selectionFill))
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Spacing.xs)
        .themedSurface(Capsule(), block: block, interactive: false)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

#Preview("Сегмент") {
    @Previewable @State var value = 0
    ZStack {
        ThemedBackground()
        GlassSegmentedControl(selection: $value, options: [0, 1, 2]) { Text(verbatim: ["День", "Неделя", "Месяц"][$0]) }
            .padding(Spacing.screenEdge)
    }
    .environment(\.theme, BuiltInThemes.claudeDark)
    .preferredColorScheme(.dark)
}
