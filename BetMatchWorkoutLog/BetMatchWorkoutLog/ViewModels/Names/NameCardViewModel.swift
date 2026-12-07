import Foundation
import Combine

final class NameCardViewModel: ObservableObject {
    struct HistoryRow: Identifiable {
        let id: UUID
        let day: String
        let figures: String
        let isUp: Bool
    }

    struct Target: Identifiable {
        let id: UUID
        let title: String
    }

    @Published var slip: Slip?
    @Published var slipText = ""
    @Published var isMergeOpen = false
    @Published private(set) var shouldClose = false
    @Published private(set) var toast: String?

    private let nameID: UUID
    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()
    private var toastTask: Task<Void, Never>?

    init(nameID: UUID) {
        self.nameID = nameID
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    private var name: ExerciseName? { store.name(id: nameID) }

    private var unit: WeightUnit { store.settings.unit }

    private var entries: [LineEntry] {
        name.map { store.history(for: $0.title) } ?? []
    }

    var exists: Bool { name != nil }

    var title: String { name?.title ?? "" }

    var eyebrow: String {
        guard let name else { return "Name" }
        if name.isHidden { return "Hidden name" }
        return name.isBuiltIn ? "Suggested name" : "Your name"
    }

    var lastFigures: String {
        guard let last = entries.first else { return "Not written yet" }
        return last.line.hasNumbers ? JournalFormat.figures(last.line, unit: unit) : "Written without numbers"
    }

    var lastCaption: String {
        guard let last = entries.first else { return "The first line you write becomes last time." }
        return "Last time · \(JournalFormat.longDay(last.session.date))"
    }

    var bestCaption: String? {
        let weighted = entries.filter { $0.line.weight != nil }
        guard let best = weighted.max(by: { ($0.line.weight ?? 0, $0.line.reps ?? 0) < ($1.line.weight ?? 0, $1.line.reps ?? 0) }) else { return nil }
        return "Heaviest · \(JournalFormat.figures(best.line, unit: unit))"
    }

    var countCaption: String {
        let days = Set(entries.map(\.session.id)).count
        return "\(JournalFormat.count(entries.count, "line")) on \(JournalFormat.count(days, "date"))"
    }

    var history: [HistoryRow] {
        entries.prefix(30).map { entry in
            let previous = store.previousEntry(for: entry.line.exercise, before: entry.session)
            return HistoryRow(
                id: entry.line.id,
                day: JournalFormat.shortDay(entry.session.date),
                figures: entry.line.hasNumbers ? JournalFormat.figures(entry.line, unit: unit) : "No numbers",
                isUp: previous.map { store.isProgress(entry.line, over: $0.line) } ?? false
            )
        }
    }

    var hasHistory: Bool { !entries.isEmpty }

    var hideTitle: String {
        (name?.isHidden ?? false) ? "Return to the list" : "Hide from suggestions"
    }

    var canDelete: Bool { !(name?.isBuiltIn ?? true) }

    var mergeTargets: [Target] {
        store.visibleNames
            .filter { $0.id != nameID }
            .map { Target(id: $0.id, title: $0.title) }
    }

    func writeToday() {
        guard let name else { return }
        if name.isHidden {
            store.setHidden(id: name.id, hidden: false)
        }
        SoundService.shared.play(.page)
        store.pendingExercise = name.title
        shouldClose = true
        TabRouter.shared.selected = .sheet
    }

    func requestRename() {
        SoundService.shared.play(.slip)
        slipText = title
        slip = Slip(
            title: "Rename \(title)",
            message: "Every line already written with this name will follow the new one.",
            fieldPlaceholder: "New name",
            actions: [
                Slip.Action("Rename") { [weak self] text in self?.rename(text) },
                Slip.Action("Keep it", role: .quiet)
            ]
        )
    }

    func openMerge() {
        SoundService.shared.play(.tap)
        isMergeOpen = true
    }

    func requestMerge(into target: Target) {
        isMergeOpen = false
        SoundService.shared.play(.slip)
        slip = Slip(
            title: "Merge into \(target.title)?",
            message: "Lines written as \(title) will be written as \(target.title). This card goes away.",
            actions: [
                Slip.Action("Merge") { [weak self] _ in self?.merge(into: target.id) },
                Slip.Action("Cancel", role: .quiet)
            ]
        )
    }

    func toggleHidden() {
        guard let name else { return }
        SoundService.shared.play(.toggle)
        store.setHidden(id: name.id, hidden: !name.isHidden)
        show(name.isHidden ? "Back on the list" : "Hidden from suggestions")
    }

    func requestDelete() {
        SoundService.shared.play(.slip)
        slip = Slip(
            title: "Delete \(title)?",
            message: "The name leaves the list. Lines already written keep it.",
            actions: [
                Slip.Action("Delete name", role: .destructive) { [weak self] _ in self?.delete() },
                Slip.Action("Keep it", role: .quiet)
            ]
        )
    }

    func close() {
        shouldClose = true
    }

    private func rename(_ text: String) {
        if store.renameName(id: nameID, to: text) {
            SoundService.shared.play(.nib)
            HapticService.success()
            show("Renamed")
        } else {
            HapticService.warning()
            show("That name is already on the list")
        }
    }

    private func merge(into targetID: UUID) {
        store.mergeName(sourceID: nameID, into: targetID)
        SoundService.shared.play(.stamp)
        HapticService.success()
        shouldClose = true
    }

    private func delete() {
        store.deleteName(id: nameID)
        SoundService.shared.play(.remove)
        shouldClose = true
    }

    private func show(_ text: String) {
        toastTask?.cancel()
        toast = text
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            self?.toast = nil
        }
    }
}
