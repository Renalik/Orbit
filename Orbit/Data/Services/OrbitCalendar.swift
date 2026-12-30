import Foundation

/// Календарь приложения: неделя всегда с понедельника (§11, «Время и календарь»),
/// день недели 1 = Пн … 7 = Вс.
struct OrbitCalendar: Sendable {

    let calendar: Calendar

    init(timeZone: TimeZone = .current, locale: Locale = .current) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        cal.locale = locale
        cal.firstWeekday = 2          // понедельник
        cal.minimumDaysInFirstWeek = 4 // ISO-8601
        self.calendar = cal
    }

    static let current = OrbitCalendar()

    var timeZone: TimeZone { calendar.timeZone }

    func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    /// 1 = Пн … 7 = Вс.
    func weekday(_ date: Date) -> Int {
        let system = calendar.component(.weekday, from: date) // 1 = Вс … 7 = Сб
        return (system + 5) % 7 + 1
    }

    func addingDays(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date.addingTimeInterval(Double(days) * 86_400)
    }

    /// Число календарных дней между началами двух дней (b − a).
    func daysBetween(_ a: Date, _ b: Date) -> Int {
        calendar.dateComponents([.day], from: startOfDay(a), to: startOfDay(b)).day ?? 0
    }

    func isSameDay(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }

    /// Дата = день + минуты от полуночи. 1440 = полночь следующего дня.
    /// Считаем через компоненты, чтобы корректно пережить переход на летнее время.
    func date(on day: Date, minute: Int) -> Date {
        let start = startOfDay(day)
        let clamped = max(0, min(minute, 24 * 60))
        if clamped == 24 * 60 { return addingDays(1, to: start) }
        return calendar.date(bySettingHour: clamped / 60, minute: clamped % 60, second: 0, of: start)
            ?? start.addingTimeInterval(Double(clamped) * 60)
    }

    /// Минуты от полуночи для даты.
    func minuteOfDay(_ date: Date) -> Int {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    /// Понедельник недели, в которую входит дата.
    func startOfWeek(_ date: Date) -> Date {
        addingDays(-(weekday(date) - 1), to: startOfDay(date))
    }

    /// Создать дату из компонентов (удобно в тестах и отладке).
    func make(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }
}
