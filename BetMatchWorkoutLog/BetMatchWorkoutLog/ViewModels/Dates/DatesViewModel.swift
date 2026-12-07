import Foundation
import Combine

final class DatesViewModel: ObservableObject {
    enum Filter: String, CaseIterable, Identifiable {
        case all
        case gym
        case home

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: "All"
            case .gym: "Gym"
            case .home: "Home"
            }
        }
    }

    struct Ticket: Identifiable {
        let id: UUID
        let day: String
        let month: String
        let weekday: String
        let place: String
        let spot: String
        let preview: [String]
        let more: String?
        let isPattern: Bool
    }

    @Published private(set) var filter: Filter = .all
    @Published var query = ""
    @Published var openedSession: IdentifiedID?

    let filters = Filter.allCases

    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    private var matching: [WorkoutSession] {
        let key = JournalStore.key(query)
        return store.sortedSessions.filter { session in
            let placeMatch: Bool
            switch filter {
            case .all: placeMatch = true
            case .gym: placeMatch = session.place == .gym
            case .home: placeMatch = session.place == .home
            }
            guard placeMatch else { return false }
            guard !key.isEmpty else { return true }
            return session.lines.contains { JournalStore.key($0.exercise).contains(key) }
                || JournalStore.key(session.spot).contains(key)
        }
    }

    var eyebrow: String {
        JournalFormat.count(store.sessions.count, "sheet") + " on file"
    }

    var resultCaption: String {
        let count = matching.count
        if !JournalStore.key(query).isEmpty {
            return "\(JournalFormat.count(count, "sheet")) with \"\(query.trimmingCharacters(in: .whitespaces))\""
        }
        return filter == .all ? "Every date, newest first" : "\(filter.title) dates only"
    }

    var tickets: [Ticket] {
        matching.map { session in
            let preview = session.lines.prefix(3).map { JournalFormat.compact($0) }
            let extra = session.lines.count - preview.count
            return Ticket(
                id: session.id,
                day: JournalFormat.dayNumber(session.date),
                month: JournalFormat.monthShort(session.date),
                weekday: JournalFormat.weekdayShort(session.date),
                place: session.place.title,
                spot: session.spot,
                preview: preview,
                more: extra > 0 ? "+ \(JournalFormat.count(extra, "more line"))" : nil,
                isPattern: session.isPattern
            )
        }
    }

    var emptyTitle: String {
        store.sessions.isEmpty ? "No dates yet" : "Nothing matches"
    }

    var emptyMessage: String {
        store.sessions.isEmpty
            ? "Save your first sheet and it lands here with its date."
            : "Try another exercise name or switch the place filter."
    }

    func select(_ value: Filter) {
        guard value != filter else { return }
        SoundService.shared.play(.toggle)
        filter = value
    }

    func open(_ id: UUID) {
        SoundService.shared.play(.tap)
        openedSession = IdentifiedID(id: id)
    }

    func clearQuery() {
        query = ""
    }
}
