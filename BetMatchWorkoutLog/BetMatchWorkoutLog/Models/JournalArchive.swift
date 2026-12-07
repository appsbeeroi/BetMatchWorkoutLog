import Foundation

struct JournalArchive: Codable {
    var sessions: [WorkoutSession]
    var names: [ExerciseName]
    var settings: JournalSettings
    var draft: WorkoutSession
    var weekNotes: [String: String]
}
