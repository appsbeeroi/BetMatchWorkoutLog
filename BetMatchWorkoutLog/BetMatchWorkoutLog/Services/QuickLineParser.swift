import Foundation

enum QuickLineParser {
    private static let full = try? NSRegularExpression(pattern: "^(.+?)\\s+(\\d+(?:[.,]\\d+)?)\\s*(?:kg|lb)?\\s*[x]\\s*(\\d+)$", options: [.caseInsensitive])
    private static let repsOnly = try? NSRegularExpression(pattern: "^(.+?)\\s*[x]\\s*(\\d+)$", options: [.caseInsensitive])
    private static let weightOnly = try? NSRegularExpression(pattern: "^(.+?)\\s+(\\d+(?:[.,]\\d+)?)\\s*(?:kg|lb)?$", options: [.caseInsensitive])

    static func parse(_ text: String) -> SetLine? {
        let clean = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "×", with: "x")
            .replacingOccurrences(of: "*", with: "x")
            .replacingOccurrences(of: "х", with: "x")
        guard !clean.isEmpty else { return nil }
        if let groups = match(full, in: clean), groups.count == 3,
           let weight = JournalFormat.parseWeight(groups[1]),
           let reps = JournalFormat.parseReps(groups[2]) {
            return SetLine(exercise: groups[0], weight: weight, reps: reps)
        }
        if let groups = match(repsOnly, in: clean), groups.count == 2,
           let reps = JournalFormat.parseReps(groups[1]) {
            return SetLine(exercise: groups[0], weight: nil, reps: reps)
        }
        if let groups = match(weightOnly, in: clean), groups.count == 2,
           let weight = JournalFormat.parseWeight(groups[1]) {
            return SetLine(exercise: groups[0], weight: weight, reps: nil)
        }
        return nil
    }

    private static func match(_ expression: NSRegularExpression?, in text: String) -> [String]? {
        guard let expression,
              let result = expression.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        return (1..<result.numberOfRanges).compactMap { index in
            Range(result.range(at: index), in: text).map { String(text[$0]).trimmingCharacters(in: .whitespaces) }
        }
    }
}
