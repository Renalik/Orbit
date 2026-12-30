import Foundation
@testable import Orbit

/// Фиксированный календарь для тестов: не зависит от пояса машины.
let testCalendar = OrbitCalendar(timeZone: TimeZone(identifier: "Europe/Moscow")!,
                                 locale: Locale(identifier: "ru_RU"))

func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ min: Int = 0) -> Date {
    testCalendar.make(y, m, d, h, min)
}
