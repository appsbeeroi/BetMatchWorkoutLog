import Foundation

struct WorkoutSession: Identifiable, Codable, Hashable {
    var id = UUID()
    var date: Date
    var place: TrainingPlace
    var spot: String
    var note: String
    var lines: [SetLine]
    var isPattern: Bool
    var savedAt: Date

    static func blank(on date: Date, place: TrainingPlace, spot: String) -> WorkoutSession {
        WorkoutSession(
            date: date,
            place: place,
            spot: spot,
            note: "",
            lines: [],
            isPattern: false,
            savedAt: .distantFuture
        )
    }
}
