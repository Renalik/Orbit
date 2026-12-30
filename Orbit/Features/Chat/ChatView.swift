import SwiftUI

/// Вкладка «ИИ». Наполнение — этап 5 (§7).
struct ChatView: View {
    var body: some View {
        PlaceholderScreen(titleKey: "tab.ai", systemImage: "bubble.left.fill", stageKey: "placeholder.stage5")
    }
}

#Preview("Светлая") { ChatView().environment(\.theme, BuiltInThemes.claudeLight) }
#Preview("Тёмная") { ChatView().environment(\.theme, BuiltInThemes.midnight).preferredColorScheme(.dark) }
