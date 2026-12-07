import Foundation

enum JournalCalendar {
    static func calendar(mondayFirst: Bool) -> Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = mondayFirst ? 2 : 1
        return calendar
    }

    static func startOfWeek(for date: Date, offset: Int, mondayFirst: Bool) -> Date {
        let calendar = calendar(mondayFirst: mondayFirst)
        let start = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
        return calendar.date(byAdding: .weekOfYear, value: offset, to: start) ?? start
    }

    static func days(from start: Date) -> [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }
    }

    static func recentDays(count: Int, ending day: Date) -> [Date] {
        let end = Calendar.current.startOfDay(for: day)
        return (0..<count).reversed().compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: end) }
    }

    static func nextYear(from date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.year, .month], from: date)
        let year = parts.year ?? 2027
        return (parts.month ?? 1) >= 11 ? year + 1 : year
    }
}
