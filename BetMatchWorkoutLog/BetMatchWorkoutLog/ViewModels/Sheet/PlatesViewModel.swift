import Foundation
import Combine

final class PlatesViewModel: ObservableObject {
    enum Tone {
        case emerald
        case gold
        case frost
    }

    struct Plate: Identifiable {
        let id: Int
        let label: String
        let height: Double
        let tone: Tone
    }

    @Published var targetInput: String

    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        let store = JournalStore.shared
        let recent = store.draft.lines.last(where: { $0.weight != nil })?.weight
            ?? store.sortedSessions.first?.lines.last(where: { $0.weight != nil })?.weight
        let fallback: Double = store.settings.unit == .kg ? 60 : 135
        targetInput = JournalFormat.number(recent ?? fallback)
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    private var unit: WeightUnit { store.settings.unit }

    private var target: Double? {
        JournalFormat.parseWeight(targetInput)
    }

    private var load: PlateLoad? {
        target.map { PlateCalculator.load(target: $0, bar: store.settings.barWeight, plates: unit.plates) }
    }

    var unitTitle: String { unit.title }

    var barOptions: [(value: Double, title: String)] {
        unit.barOptions.map { (value: $0, title: JournalFormat.weight($0, unit: unit)) }
    }

    var barWeight: Double { store.settings.barWeight }

    var plates: [Plate] {
        guard let load else { return [] }
        let largest = unit.plates.max() ?? 1
        return load.perSide.enumerated().map { index, weight in
            let ratio = weight / largest
            let tone: Tone = ratio >= 0.7 ? .emerald : (ratio >= 0.3 ? .gold : .frost)
            return Plate(id: index, label: JournalFormat.number(weight), height: 0.42 + ratio * 0.58, tone: tone)
        }
    }

    var headline: String {
        guard let target else { return "Enter the total weight" }
        guard target > barWeight else { return "That is the bar or lighter" }
        let count = load?.perSide.count ?? 0
        return count == 0 ? "Plates are too heavy for this jump" : "\(JournalFormat.count(count, "plate")) on each side"
    }

    var loadedCaption: String {
        guard let load else { return "Bar \(JournalFormat.weight(barWeight, unit: unit))" }
        return "Loaded \(JournalFormat.weight(load.loaded, unit: unit)) with a \(JournalFormat.weight(barWeight, unit: unit)) bar"
    }

    var remainderCaption: String {
        guard let load, let target, target > barWeight else { return "" }
        return load.remainder > 0.001
            ? "\(JournalFormat.weight(load.remainder, unit: unit)) short with standard plates"
            : "Exact match"
    }

    var sideList: String {
        guard let load, !load.perSide.isEmpty else { return "" }
        return load.perSide.map { JournalFormat.number($0) }.joined(separator: " + ")
    }

    func selectBar(_ value: Double) {
        guard value != store.settings.barWeight else { return }
        SoundService.shared.play(.toggle)
        store.settings.barWeight = value
    }

    func nudge(_ direction: Double) {
        let step: Double = unit == .kg ? 2.5 : 5
        let next = max(0, (target ?? 0) + step * direction)
        SoundService.shared.play(.tap)
        targetInput = JournalFormat.number(next)
    }
}
