import Foundation
import Combine

final class QuickLineViewModel: ObservableObject {
    @Published var text = ""
    @Published var slip: Slip?
    @Published var slipText = ""
    @Published private(set) var shouldClose = false
    @Published private(set) var addedCount = 0

    let examples = ["Bench Press 60x8", "Pull-Up x10", "Deadlift 140×3", "Lateral Raise 10 x 15"]

    private let store = JournalStore.shared

    private var parsed: SetLine? {
        QuickLineParser.parse(text)
    }

    var isReadable: Bool { parsed != nil }

    var canSubmit: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var previewTitle: String {
        parsed?.exercise ?? (canSubmit ? "Reading the line" : "Name, weight × reps")
    }

    var previewCaption: String {
        if let parsed {
            return JournalFormat.figures(parsed, unit: store.settings.unit)
        }
        return canSubmit ? "No weight × reps found yet" : "One line, the way you would scribble it"
    }

    var addedCaption: String {
        addedCount == 0 ? "" : "\(JournalFormat.count(addedCount, "line")) added to the sheet"
    }

    func useExample(_ example: String) {
        SoundService.shared.play(.tap)
        text = example
    }

    func submit(andClose: Bool) {
        guard canSubmit else {
            HapticService.warning()
            return
        }
        guard let line = parsed else {
            SoundService.shared.play(.slip)
            let raw = text.trimmingCharacters(in: .whitespacesAndNewlines)
            slip = Slip(
                title: "The numbers did not read",
                message: "\"\(raw)\" has no weight × reps we can pick up. Keep it as an exercise name or fix the line.",
                actions: [
                    Slip.Action("Keep as a name") { [weak self] _ in
                        self?.commit(SetLine(exercise: raw), close: andClose)
                    },
                    Slip.Action("Fix the line", role: .quiet)
                ]
            )
            return
        }
        commit(line, close: andClose)
    }

    func close() {
        shouldClose = true
    }

    private func commit(_ line: SetLine, close: Bool) {
        store.addDraftLine(line)
        SoundService.shared.play(.nib)
        HapticService.tick()
        addedCount += 1
        text = ""
        if close {
            shouldClose = true
        }
    }
}
