import Foundation
import Combine

final class DayViewModel: ObservableObject {
    struct Card: Identifiable {
        let id: UUID
        let place: String
        let spot: String
        let lines: [String]
        let isPattern: Bool
    }

    @Published var slip: Slip?
    @Published var slipText = ""
    @Published var openedSession: IdentifiedID?
    @Published private(set) var shouldClose = false

    private let date: Date
    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()

    init(date: Date) {
        self.date = Calendar.current.startOfDay(for: date)
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    var eyebrow: String {
        Calendar.current.isDateInToday(date) ? "Today" : JournalFormat.weekdayShort(date)
    }

    var title: String {
        JournalFormat.longDay(date)
    }

    var cards: [Card] {
        store.sessions(on: date).map { session in
            Card(
                id: session.id,
                place: session.place.title,
                spot: session.spot,
                lines: session.lines.map { JournalFormat.compact($0) },
                isPattern: session.isPattern
            )
        }
    }

    var isEmpty: Bool { cards.isEmpty }

    var isFuture: Bool {
        date > Calendar.current.startOfDay(for: .now)
    }

    var startTitle: String {
        isEmpty ? "Start a sheet on this day" : "Write another sheet on this day"
    }

    var emptyMessage: String {
        isFuture ? "This day is still ahead. Plan it by opening a sheet for it." : "No sheet was written on this day."
    }

    func open(_ id: UUID) {
        SoundService.shared.play(.tap)
        openedSession = IdentifiedID(id: id)
    }

    func startSheet() {
        let draftDay = Calendar.current.startOfDay(for: store.draft.date)
        guard store.draft.lines.isEmpty || draftDay == date else {
            SoundService.shared.play(.slip)
            slip = Slip(
                title: "The open sheet has lines",
                message: "Move the open sheet with its lines to \(JournalFormat.shortDay(date))?",
                actions: [
                    Slip.Action("Move it") { [weak self] _ in self?.moveAndGo() },
                    Slip.Action("Stay here", role: .quiet)
                ]
            )
            return
        }
        moveAndGo()
    }

    func close() {
        shouldClose = true
    }

    private func moveAndGo() {
        store.moveDraft(to: date)
        SoundService.shared.play(.page)
        shouldClose = true
        TabRouter.shared.selected = .sheet
    }
}
