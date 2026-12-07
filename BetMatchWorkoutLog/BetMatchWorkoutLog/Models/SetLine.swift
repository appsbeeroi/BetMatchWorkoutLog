import Foundation

struct SetLine: Identifiable, Codable, Hashable {
    var id = UUID()
    var exercise: String
    var weight: Double?
    var reps: Int?
    var feel: SetFeel?

    var hasNumbers: Bool {
        weight != nil || reps != nil
    }
}
