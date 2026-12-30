import DeviceActivity
import Foundation

/// DeviceActivityMonitor — приблизительный авто-подсчёт экранного времени (§12.4).
/// На этапе 7: события-пороги каждые 15 мин → запись минут и метки времени в App Group → 3-часовые бакеты.
final class OrbitDeviceActivityMonitor: DeviceActivityMonitor {

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        // Этап 7: записать порог в AppGroup.defaults.
    }
}
