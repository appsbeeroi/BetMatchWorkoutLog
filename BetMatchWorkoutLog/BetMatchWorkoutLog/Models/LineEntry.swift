import Foundation

struct LineEntry: Identifiable, Hashable {
    let line: SetLine
    let session: WorkoutSession

    var id: UUID { line.id }
}
