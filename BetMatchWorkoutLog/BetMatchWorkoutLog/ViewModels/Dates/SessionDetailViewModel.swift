import Foundation
import Combine

final class SessionDetailViewModel: ObservableObject {
    struct Row: Identifiable {
        let id: UUID
        let number: String
        let exercise: String
        let figures: String
        let feel: String?
        let lastTime: String
        let isUp: Bool
    }

    @Published var noteInput: String
    @Published var slip: Slip?
    @Published var slipText = ""
    @Published var editingLine: SetLine?
    @Published var newLine: SetLine?
    @Published var isPlaceOpen = false
    @Published private(set) var shouldClose = false
    @Published private(set) var toast: String?

    private let sessionID: UUID
    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()

    init(sessionID: UUID) {
        self.sessionID = sessionID
        noteInput = JournalStore.shared.session(id: sessionID)?.note ?? ""
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    var session: WorkoutSession? {
        store.session(id: sessionID)
    }

    private var unit: WeightUnit { store.settings.unit }

    var exists: Bool { session != nil }

    var eyebrow: String {
        guard let session else { return "" }
        return session.spot.isEmpty ? session.place.title : "\(session.place.title) · \(session.spot)"
    }

    var title: String {
        session.map { JournalFormat.longDay($0.date) } ?? "Sheet"
    }

    var isPattern: Bool { session?.isPattern ?? false }

    var patternTitle: String {
        isPattern ? "Unmark pattern" : "Mark as pattern"
    }

    var summary: String {
        guard let session else { return "" }
        let names = Set(session.lines.map { JournalStore.key($0.exercise) }).count
        return "\(JournalFormat.count(session.lines.count, "line")) · \(JournalFormat.count(names, "exercise"))"
    }

    var rows: [Row] {
        guard let session else { return [] }
        return session.lines.enumerated().map { index, line in
            let previous = store.previousEntry(for: line.exercise, before: session)
            return Row(
                id: line.id,
                number: String(format: "%02d", index + 1),
                exercise: line.exercise,
                figures: JournalFormat.figures(line, unit: unit),
                feel: line.feel?.title,
                lastTime: previous.map {
                    "Before that \(JournalFormat.figures($0.line, unit: unit)) · \(JournalFormat.shortDay($0.session.date))"
                } ?? "Earliest entry for this exercise",
                isUp: previous.map { store.isProgress(line, over: $0.line) } ?? false
            )
        }
    }

    func edit(_ id: UUID) {
        SoundService.shared.play(.tap)
        editingLine = session?.lines.first { $0.id == id }
    }

    func startNewLine() {
        SoundService.shared.play(.tap)
        newLine = SetLine(exercise: "")
    }

    func save(_ line: SetLine) {
        guard var session else { return }
        if let index = session.lines.firstIndex(where: { $0.id == line.id }) {
            session.lines[index] = line
        } else {
            session.lines.append(line)
        }
        store.updateSession(session)
    }

    func deleteLine(_ id: UUID) {
        guard var session else { return }
        session.lines.removeAll { $0.id == id }
        store.updateSession(session)
        SoundService.shared.play(.remove)
    }

    func commitNote() {
        guard var session, session.note != noteInput else { return }
        session.note = noteInput
        store.updateSession(session)
    }

    func togglePattern() {
        store.togglePattern(id: sessionID)
        SoundService.shared.play(.stamp)
        HapticService.press()
        showToast(isPattern ? "Marked as the pattern. Lay it down from Sheet." : "Pattern mark removed.")
    }

    func copyToToday() {
        store.copyLinesToDraft(from: sessionID)
        SoundService.shared.play(.nib)
        HapticService.success()
        showToast("Lines copied to the open sheet.")
    }

    func openPlace() {
        SoundService.shared.play(.tap)
        isPlaceOpen = true
    }

    func applyPlace(date: Date, place: TrainingPlace, spot: String) {
        guard var session else { return }
        session.date = date
        session.place = place
        session.spot = spot.trimmingCharacters(in: .whitespacesAndNewlines)
        store.updateSession(session)
    }

    func requestDelete() {
        SoundService.shared.play(.slip)
        HapticService.warning()
        slip = Slip(
            title: "Tear out this sheet?",
            message: "The date and every line on it leave the journal. Last time on other sheets updates on its own.",
            actions: [
                Slip.Action("Tear it out", role: .destructive) { [weak self] _ in
                    guard let self else { return }
                    self.shouldClose = true
                    self.store.deleteSession(id: self.sessionID)
                    SoundService.shared.play(.remove)
                },
                Slip.Action("Keep the sheet", role: .quiet)
            ]
        )
    }

    func close() {
        commitNote()
        shouldClose = true
    }

    private func showToast(_ text: String) {
        toast = text
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.4))
            guard let self, self.toast == text else { return }
            self.toast = nil
        }
    }
}
