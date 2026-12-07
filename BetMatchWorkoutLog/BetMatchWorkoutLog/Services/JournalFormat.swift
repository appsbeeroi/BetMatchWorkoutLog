import Foundation

enum JournalFormat {
    private static let locale = Locale(identifier: "en_US_POSIX")

    private static let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static var formatters: [String: DateFormatter] = [:]

    private static func formatter(_ pattern: String) -> DateFormatter {
        if let cached = formatters[pattern] { return cached }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = pattern
        formatters[pattern] = formatter
        return formatter
    }

    static func number(_ value: Double) -> String {
        numberFormatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    static func figures(_ line: SetLine, unit: WeightUnit) -> String {
        switch (line.weight, line.reps) {
        case let (weight?, reps?): "\(number(weight)) \(unit.title) × \(reps)"
        case let (weight?, nil): "\(number(weight)) \(unit.title)"
        case let (nil, reps?): "\(reps) reps"
        default: "No numbers yet"
        }
    }

    static func compact(_ line: SetLine) -> String {
        switch (line.weight, line.reps) {
        case let (weight?, reps?): "\(line.exercise) \(number(weight))×\(reps)"
        case let (weight?, nil): "\(line.exercise) \(number(weight))"
        case let (nil, reps?): "\(line.exercise) ×\(reps)"
        default: line.exercise
        }
    }

    static func weight(_ value: Double, unit: WeightUnit) -> String {
        "\(number(value)) \(unit.title)"
    }

    static func shortDay(_ date: Date) -> String {
        formatter("MMM d").string(from: date)
    }

    static func longDay(_ date: Date) -> String {
        formatter("EEEE, MMMM d").string(from: date)
    }

    static func weekdayShort(_ date: Date) -> String {
        formatter("EEE").string(from: date)
    }

    static func weekdayLetter(_ date: Date) -> String {
        String(formatter("EEEEE").string(from: date))
    }

    static func dayNumber(_ date: Date) -> String {
        formatter("dd").string(from: date)
    }

    static func monthShort(_ date: Date) -> String {
        formatter("MMM").string(from: date).uppercased()
    }

    static func year(_ date: Date) -> String {
        formatter("yyyy").string(from: date)
    }

    static func range(_ start: Date, _ end: Date) -> String {
        "\(shortDay(start)) – \(shortDay(end))"
    }

    static func count(_ value: Int, _ singular: String, _ plural: String? = nil) -> String {
        "\(value) \(value == 1 ? singular : (plural ?? singular + "s"))"
    }

    static func parseWeight(_ text: String) -> Double? {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
        guard let value = Double(clean), value >= 0 else { return nil }
        return value
    }

    static func parseReps(_ text: String) -> Int? {
        guard let value = Int(text.trimmingCharacters(in: .whitespacesAndNewlines)), value > 0 else { return nil }
        return value
    }

    static func input(_ value: Double?) -> String {
        value.map { number($0) } ?? ""
    }
}
