import Foundation
import Combine

final class LineEditorViewModel: ObservableObject {
    @Published var exercise: String
    @Published var weight: String
    @Published var reps: String
    @Published private(set) var feel: SetFeel?
    @Published var slip: Slip?
    @Published var slipText = ""
    @Published private(set) var shouldClose = false

    let feelOptions = SetFeel.allCases

    private let original: SetLine
    private let context: WorkoutSession
    private let isNew: Bool
    private let onSave: (SetLine) -> Void
    private let onDelete: () -> Void
    private let store = JournalStore.shared

    init(line: SetLine, context: WorkoutSession, isNew: Bool, onSave: @escaping (SetLine) -> Void, onDelete: @escaping () -> Void) {
        original = line
        self.context = context
        self.isNew = isNew
        self.onSave = onSave
        self.onDelete = onDelete
        exercise = line.exercise
        weight = JournalFormat.input(line.weight)
        reps = line.reps.map(String.init) ?? ""
        feel = line.feel
    }

    private var unit: WeightUnit { store.settings.unit }

    private var draftLine: SetLine {
        SetLine(
            id: original.id,
            exercise: exercise.trimmingCharacters(in: .whitespacesAndNewlines),
            weight: JournalFormat.parseWeight(weight),
            reps: JournalFormat.parseReps(reps),
            feel: feel
        )
    }

    var eyebrow: String {
        JournalFormat.longDay(context.date)
    }

    var title: String {
        isNew ? "New line" : "Edit line"
    }

    var unitTitle: String { unit.title }

    var canSave: Bool {
        !draftLine.exercise.isEmpty
    }

    var canDelete: Bool { !isNew }

    var lastTimeTitle: String {
        draftLine.exercise.isEmpty ? "Write an exercise" : draftLine.exercise
    }

    var lastTimeCaption: String {
        guard let previous = store.previousEntry(for: draftLine.exercise, before: context) else {
            return "Nothing earlier for this exercise yet"
        }
        return "Last time \(JournalFormat.figures(previous.line, unit: unit)) · \(JournalFormat.shortDay(previous.session.date))"
    }

    var todayCaption: String {
        "This line \(JournalFormat.figures(draftLine, unit: unit))"
    }

    var isUp: Bool {
        guard let previous = store.previousEntry(for: draftLine.exercise, before: context) else { return false }
        return store.isProgress(draftLine, over: previous.line)
    }

    var suggestions: [String] {
        let query = JournalStore.key(exercise)
        guard !query.isEmpty else { return Array(store.visibleNames.map(\.title).prefix(6)) }
        return Array(
            store.visibleNames
                .map(\.title)
                .filter { JournalStore.key($0).contains(query) && JournalStore.key($0) != query }
                .prefix(6)
        )
    }

    func pick(_ title: String) {
        SoundService.shared.play(.tap)
        exercise = title
    }

    func toggleFeel(_ value: SetFeel) {
        SoundService.shared.play(.toggle)
        feel = feel == value ? nil : value
    }

    func save() {
        guard canSave else {
            HapticService.warning()
            return
        }
        onSave(draftLine)
        SoundService.shared.play(isUp ? .stamp : .nib)
        HapticService.success()
        shouldClose = true
    }

    func requestDelete() {
        SoundService.shared.play(.slip)
        slip = Slip(
            title: "Remove this line?",
            message: "The line leaves this sheet. Other dates keep their own numbers.",
            actions: [
                Slip.Action("Remove line", role: .destructive) { [weak self] _ in
                    self?.onDelete()
                    self?.shouldClose = true
                },
                Slip.Action("Keep it", role: .quiet)
            ]
        )
    }

    func close() {
        shouldClose = true
    }
}
