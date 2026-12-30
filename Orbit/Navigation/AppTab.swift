import SwiftUI

/// Вкладки по порядку (§2.2).
enum AppTab: String, CaseIterable, Hashable, Identifiable, Sendable {
    case home
    case schedule
    case stats
    case ai
    case settings

    var id: String { rawValue }

    var icon: TabIcon {
        switch self {
        case .home: .home
        case .schedule: .schedule
        case .stats: .stats
        case .ai: .ai
        case .settings: .settings
        }
    }

    var titleKey: String { "tab.\(rawValue)" }
}
