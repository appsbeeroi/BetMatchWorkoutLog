import Foundation

struct IdentifiedID: Identifiable, Hashable {
    let id: UUID
}

struct IdentifiedDate: Identifiable, Hashable {
    let date: Date

    var id: TimeInterval { date.timeIntervalSince1970 }
}
