import Foundation
import Combine

final class NamesViewModel: ObservableObject {
    struct Entry: Identifiable {
        let id: UUID
        let title: String
        let detail: String
        let isWritten: Bool
        let isBuiltIn: Bool
        let isHidden: Bool
    }

    struct Section: Identifiable {
        let id: String
        let entries: [Entry]
    }

    @Published var query = ""
    @Published var showsHidden = false
    @Published var slip: Slip?
    @Published var slipText = ""
    @Published var openedName: IdentifiedID?
    @Published var jumpTarget: String?
    @Published private(set) var toast: String?

    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()
    private var toastTask: Task<Void, Never>?

    init() {
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    static let hiddenSectionID = "Hidden"

    private var cleanQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func matches(_ name: ExerciseName) -> Bool {
        cleanQuery.isEmpty || name.title.localizedCaseInsensitiveContains(cleanQuery)
    }

    private func entry(_ name: ExerciseName) -> Entry {
        let last = store.history(for: name.title).first
        let detail: String
        if let last {
            let figures = last.line.hasNumbers ? JournalFormat.figures(last.line, unit: store.settings.unit) : "Written"
            detail = "\(figures) · \(JournalFormat.shortDay(last.session.date))"
        } else {
            detail = name.isBuiltIn ? "Suggested name" : "Your name, not written yet"
        }
        return Entry(id: name.id, title: name.title, detail: detail, isWritten: last != nil, isBuiltIn: name.isBuiltIn, isHidden: name.isHidden)
    }

    var sections: [Section] {
        let visible = store.visibleNames.filter { matches($0) }
        let grouped = Dictionary(grouping: visible) { name in
            name.title.first.map { String($0).uppercased() } ?? "#"
        }
        var result = grouped.keys.sorted().map { letter in
            Section(id: letter, entries: grouped[letter, default: []].map { entry($0) })
        }
        if showsHidden {
            let hidden = store.hiddenNames.filter { matches($0) }.map { entry($0) }
            if !hidden.isEmpty {
                result.append(Section(id: Self.hiddenSectionID, entries: hidden))
            }
        }
        return result
    }

    var letters: [String] {
        sections.map(\.id).filter { $0 != Self.hiddenSectionID }
    }

    var isEmpty: Bool { sections.isEmpty }

    var emptyTitle: String {
        cleanQuery.isEmpty ? "No names on the list" : "Nothing called \(cleanQuery)"
    }

    var emptyMessage: String {
        cleanQuery.isEmpty ? "Add the exercises you do. They will be offered while you write." : "Add it as a new name, it takes a second."
    }

    var countCaption: String {
        let total = store.visibleNames.count
        let written = store.visibleNames.filter { !store.history(for: $0.title).isEmpty }.count
        return "\(JournalFormat.count(total, "name")) · \(written) written"
    }

    var hiddenToggleTitle: String? {
        let count = store.hiddenNames.count
        guard count > 0 else { return nil }
        return showsHidden ? "Fold hidden names" : "Show \(JournalFormat.count(count, "hidden name"))"
    }

    func open(_ entry: Entry) {
        SoundService.shared.play(.tap)
        openedName = IdentifiedID(id: entry.id)
    }

    func clearQuery() {
        query = ""
    }

    func jump(to letter: String) {
        HapticService.tick()
        jumpTarget = letter
    }

    func toggleHidden() {
        SoundService.shared.play(.toggle)
        showsHidden.toggle()
    }

    func restore(_ entry: Entry) {
        SoundService.shared.play(.stamp)
        store.setHidden(id: entry.id, hidden: false)
        show("\(entry.title) is back on the list")
    }

    func requestAdd() {
        SoundService.shared.play(.slip)
        slipText = cleanQuery
        slip = Slip(
            title: "New exercise name",
            message: "It will be offered on the sheet while you write.",
            fieldPlaceholder: "For example Cable Fly",
            actions: [
                Slip.Action("Add to the list") { [weak self] text in self?.add(text) },
                Slip.Action("Not now", role: .quiet)
            ]
        )
    }

    private func add(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if store.addName(clean) {
            SoundService.shared.play(.save)
            HapticService.success()
            query = ""
            show("\(clean) added")
        } else {
            HapticService.warning()
            show("\(clean) is already on the list")
        }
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
