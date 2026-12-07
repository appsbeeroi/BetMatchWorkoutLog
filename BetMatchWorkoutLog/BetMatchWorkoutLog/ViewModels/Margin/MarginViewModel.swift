import Foundation
import Combine

final class MarginViewModel: ObservableObject {
    struct SoundPreview: Identifiable {
        let id: String
        let sound: JournalSound
    }

    @Published var spotInput: String
    @Published var slip: Slip?
    @Published var slipText = ""
    @Published var isPrivacyOpen = false
    @Published private(set) var toast: String?

    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()
    private var toastTask: Task<Void, Never>?

    init() {
        spotInput = JournalStore.shared.settings.usualSpot
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    let units: [(value: WeightUnit, title: String)] = WeightUnit.allCases.map { ($0, $0.title) }

    let places: [(value: TrainingPlace, title: String)] = TrainingPlace.allCases.map { ($0, $0.title) }

    let weekStarts: [(value: Bool, title: String)] = [(true, "Monday"), (false, "Sunday")]

    let soundPreviews = [
        SoundPreview(id: "Bell", sound: .bell),
        SoundPreview(id: "Nib", sound: .nib),
        SoundPreview(id: "Stamp", sound: .stamp),
        SoundPreview(id: "Page", sound: .page)
    ]

    var unit: WeightUnit { store.settings.unit }

    var place: TrainingPlace { store.settings.usualPlace }

    var weekStartsMonday: Bool { store.settings.weekStartsMonday }

    var soundsOn: Bool { store.settings.soundsOn }

    var aimValue: String { "\(store.settings.weeklyAim)" }

    var barOptions: [Double] { unit.barOptions }

    var unitCaption: String {
        "New lines are written in \(unit.title). Lines already written keep their numbers."
    }

    func barTitle(_ value: Double) -> String {
        JournalFormat.weight(value, unit: unit)
    }

    func isBar(_ value: Double) -> Bool {
        store.settings.barWeight == value
    }

    var journalCaption: String {
        let sheets = store.sessions.count
        let lines = store.sessions.reduce(0) { $0 + $1.lines.count }
        return "\(JournalFormat.count(sheets, "sheet")) and \(JournalFormat.count(lines, "line")) kept on this iPhone only."
    }

    var versionCaption: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "Workout Log \(version) (\(build))"
    }

    func selectUnit(_ value: WeightUnit) {
        guard value != unit else { return }
        SoundService.shared.play(.toggle)
        store.changeUnit(value)
    }

    func selectBar(_ value: Double) {
        SoundService.shared.play(.tap)
        store.settings.barWeight = value
    }

    func selectPlace(_ value: TrainingPlace) {
        guard value != place else { return }
        SoundService.shared.play(.toggle)
        store.settings.usualPlace = value
    }

    func commitSpot() {
        let clean = spotInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean != store.settings.usualSpot else { return }
        store.settings.usualSpot = clean
    }

    func selectWeekStart(_ monday: Bool) {
        guard monday != weekStartsMonday else { return }
        SoundService.shared.play(.toggle)
        store.settings.weekStartsMonday = monday
    }

    func changeAim(by delta: Int) {
        let next = min(7, max(1, store.settings.weeklyAim + delta))
        guard next != store.settings.weeklyAim else {
            HapticService.warning()
            return
        }
        SoundService.shared.play(.tap)
        store.settings.weeklyAim = next
    }

    func toggleSounds() {
        store.settings.soundsOn.toggle()
        HapticService.press()
        SoundService.shared.play(.toggle)
    }

    func preview(_ preview: SoundPreview) {
        HapticService.tick()
        SoundService.shared.play(preview.sound, force: true)
    }

    func requestErase() {
        SoundService.shared.play(.slip)
        slip = Slip(
            title: "Erase the whole journal?",
            message: "Every sheet, your own names and week notes will be gone. Type DELETE to confirm.",
            fieldPlaceholder: "DELETE",
            requiredText: "DELETE",
            actions: [
                Slip.Action("Erase everything", role: .destructive) { [weak self] _ in
                    self?.store.eraseJournal()
                    SoundService.shared.play(.remove)
                    HapticService.success()
                    self?.show("A clean journal")
                },
                Slip.Action("Keep my journal", role: .quiet)
            ]
        )
    }

    func openPrivacy() {
        SoundService.shared.play(.page)
        isPrivacyOpen = true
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
