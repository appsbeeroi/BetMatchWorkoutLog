import Foundation
import Combine

final class SheetViewModel: ObservableObject {
    struct Row: Identifiable {
        let id: UUID
        let number: String
        let exercise: String
        let figures: String
        let feel: String?
        let lastTime: String
        let isUp: Bool
    }

    @Published var exerciseInput = ""
    @Published var weightInput = ""
    @Published var repsInput = ""
    @Published var slip: Slip?
    @Published var slipText = ""
    @Published var editingLine: SetLine?
    @Published var isQuickLineOpen = false
    @Published var isPlatesOpen = false
    @Published var isPlaceOpen = false
    @Published private(set) var toast: String?

    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        if !store.pendingExercise.isEmpty {
            exerciseInput = store.pendingExercise
            store.pendingExercise = ""
        }
    }

    private var draft: WorkoutSession { store.draft }

    private var unit: WeightUnit { store.settings.unit }

    private var cleanExercise: String {
        exerciseInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var draftContext: WorkoutSession { draft }

    var draftDate: Date { draft.date }

    var draftPlace: TrainingPlace { draft.place }

    var draftSpot: String { draft.spot }

    var eyebrow: String {
        JournalFormat.longDay(draft.date)
    }

    var title: String {
        Calendar.current.isDateInToday(draft.date) ? "Today's sheet" : "Sheet for \(JournalFormat.shortDay(draft.date))"
    }

    var placeTitle: String { draft.place.title }

    var spotTitle: String {
        draft.spot.isEmpty ? "Name the place" : draft.spot
    }

    var unitTitle: String { unit.title }

    var lineCountCaption: String {
        JournalFormat.count(draft.lines.count, "line")
    }

    var isEmpty: Bool { draft.lines.isEmpty }

    var canAddLine: Bool { !cleanExercise.isEmpty }

    var rows: [Row] {
        draft.lines.enumerated().map { index, line in
            let previous = store.previousEntry(for: line.exercise, before: draft)
            let lastTime = previous.map {
                "Last time \(JournalFormat.figures($0.line, unit: unit)) · \(JournalFormat.shortDay($0.session.date))"
            } ?? "First time on these pages"
            return Row(
                id: line.id,
                number: String(format: "%02d", index + 1),
                exercise: line.exercise,
                figures: JournalFormat.figures(line, unit: unit),
                feel: line.feel?.title,
                lastTime: lastTime,
                isUp: previous.map { store.isProgress(line, over: $0.line) } ?? false
            )
        }
    }

    var suggestions: [String] {
        let query = JournalStore.key(exerciseInput)
        if query.isEmpty {
            let recent = store.usedExerciseTitles
            let pool = recent.isEmpty ? store.visibleNames.map(\.title) : recent
            return Array(pool.prefix(5))
        }
        return Array(
            store.visibleNames
                .map(\.title)
                .filter { JournalStore.key($0).contains(query) && JournalStore.key($0) != query }
                .prefix(6)
        )
    }

    var inputHint: String? {
        guard !cleanExercise.isEmpty,
              let previous = store.previousEntry(for: cleanExercise, before: draft) else { return nil }
        return "Last time \(JournalFormat.figures(previous.line, unit: unit)) · \(JournalFormat.shortDay(previous.session.date))"
    }

    var patternTitle: String? {
        guard isEmpty, let pattern = store.patternSession else { return nil }
        return pattern.spot.isEmpty ? "\(pattern.place.title) pattern" : pattern.spot
    }

    var patternCaption: String {
        guard let pattern = store.patternSession else { return "" }
        return "\(JournalFormat.count(pattern.lines.count, "line")) from \(JournalFormat.shortDay(pattern.date))"
    }

    func addLine() {
        guard canAddLine else {
            HapticService.warning()
            return
        }
        let line = SetLine(
            exercise: cleanExercise,
            weight: JournalFormat.parseWeight(weightInput),
            reps: JournalFormat.parseReps(repsInput)
        )
        let previous = store.previousEntry(for: line.exercise, before: draft)
        store.addDraftLine(line)
        if let previous, store.isProgress(line, over: previous.line) {
            SoundService.shared.play(.stamp)
            HapticService.success()
        } else {
            SoundService.shared.play(.nib)
            HapticService.tick()
        }
        weightInput = ""
        repsInput = ""
    }

    func pick(_ title: String) {
        SoundService.shared.play(.tap)
        exerciseInput = title
        if weightInput.isEmpty, repsInput.isEmpty,
           let previous = store.previousEntry(for: title, before: draft) {
            weightInput = JournalFormat.input(previous.line.weight)
            repsInput = previous.line.reps.map(String.init) ?? ""
        }
    }

    func edit(_ id: UUID) {
        SoundService.shared.play(.tap)
        editingLine = draft.lines.first { $0.id == id }
    }

    func saveEdited(_ line: SetLine) {
        store.updateDraftLine(line)
    }

    func deleteLine(_ id: UUID) {
        store.removeDraftLine(id: id)
        SoundService.shared.play(.remove)
    }

    func requestSave() {
        guard !isEmpty else {
            present(Slip(
                title: "Nothing on the page yet",
                message: "Add at least one line before saving the sheet.",
                actions: [Slip.Action("Got it")]
            ))
            return
        }
        let missing = draft.lines.filter { !$0.hasNumbers }.count
        guard missing == 0 else {
            present(Slip(
                title: "Some lines have no numbers",
                message: "\(JournalFormat.count(missing, "line")) without weight or reps. Save the sheet as it is or keep writing.",
                actions: [
                    Slip.Action("Save anyway") { [weak self] _ in self?.commitSave() },
                    Slip.Action("Keep writing", role: .quiet)
                ]
            ))
            return
        }
        commitSave()
    }

    func requestClear() {
        guard !isEmpty else { return }
        present(Slip(
            title: "Clear this sheet?",
            message: "Every line on the open sheet will be wiped. Saved dates stay exactly as they are.",
            actions: [
                Slip.Action("Clear the sheet", role: .destructive) { [weak self] _ in
                    self?.store.clearDraft()
                    SoundService.shared.play(.remove)
                },
                Slip.Action("Keep it", role: .quiet)
            ]
        ))
    }

    func layDownPattern() {
        store.layDownPattern()
        SoundService.shared.play(.nib)
        showToast("Pattern laid down. Adjust the numbers for today.")
    }

    func openQuickLine() {
        SoundService.shared.play(.tap)
        isQuickLineOpen = true
    }

    func openPlates() {
        SoundService.shared.play(.tap)
        isPlatesOpen = true
    }

    func openPlace() {
        SoundService.shared.play(.tap)
        isPlaceOpen = true
    }

    func applyPlace(date: Date, place: TrainingPlace, spot: String) {
        store.updateDraftPlace(date: date, place: place, spot: spot)
    }

    private func commitSave() {
        let ups = rows.filter(\.isUp).count
        guard let saved = store.saveDraft() else { return }
        SoundService.shared.play(ups > 0 ? .stamp : .save)
        HapticService.success()
        exerciseInput = ""
        weightInput = ""
        repsInput = ""
        if ups > 0 {
            showToast("Sheet saved. \(JournalFormat.count(ups, "line")) went up since last time.")
        } else {
            showToast("Sheet saved with \(JournalFormat.count(saved.lines.count, "line")).")
        }
    }

    private func present(_ value: Slip) {
        SoundService.shared.play(.slip)
        HapticService.warning()
        slip = value
    }

    private func showToast(_ text: String) {
        toast = text
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard let self, self.toast == text else { return }
            self.toast = nil
        }
    }
}
