import DeviceActivity
import SwiftUI

/// Расширение DeviceActivityReport — точный отчёт экранного времени (§6.8, §12.4).
/// Сейчас — минимальный отчёт «всего за период»; стилизация под тему — этап 7.
@main
struct OrbitScreenTimeReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        TotalActivityReport { total in
            TotalActivityView(totalActivity: total)
        }
    }
}

extension DeviceActivityReport.Context {
    static let totalActivity = Self("Total Activity")
}

struct TotalActivityReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .totalActivity
    let content: (String) -> TotalActivityView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .abbreviated
        formatter.zeroFormattingBehavior = .dropAll

        let total = await data
            .flatMap { $0.activitySegments }
            .reduce(0) { $0 + $1.totalActivityDuration }
        return formatter.string(from: total) ?? "—"
    }
}

struct TotalActivityView: View {
    let totalActivity: String

    var body: some View {
        Text(verbatim: totalActivity)
            .font(.largeTitle.weight(.semibold))
            .monospacedDigit()
    }
}
