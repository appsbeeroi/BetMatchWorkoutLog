import Foundation
import Combine

final class PlacePickerViewModel: ObservableObject {
    struct DayChip: Identifiable {
        let id: Date
        let weekday: String
        let number: String
        let month: String
        let isToday: Bool
    }

    @Published private(set) var date: Date
    @Published private(set) var place: TrainingPlace
    @Published var spot: String
    @Published private(set) var shouldClose = false

    let placeOptions = TrainingPlace.allCases.map { (value: $0, title: $0.title) }
    let days: [DayChip]

    private let store = JournalStore.shared
    private let onApply: (Date, TrainingPlace, String) -> Void

    init(date: Date, place: TrainingPlace, spot: String, onApply: @escaping (Date, TrainingPlace, String) -> Void) {
        let day = Calendar.current.startOfDay(for: date)
        self.date = day
        self.place = place
        self.spot = spot
        self.onApply = onApply
        var range = JournalCalendar.recentDays(count: 28, ending: .now)
        if !range.contains(day) {
            range.insert(day, at: 0)
        }
        days = range.map {
            DayChip(
                id: $0,
                weekday: JournalFormat.weekdayShort($0),
                number: JournalFormat.dayNumber($0),
                month: JournalFormat.monthShort($0),
                isToday: Calendar.current.isDateInToday($0)
            )
        }
    }

    var dateCaption: String {
        JournalFormat.longDay(date)
    }

    var spotSuggestions: [String] {
        var seen = Set<String>()
        return store.sortedSessions
            .filter { $0.place == place }
            .map(\.spot)
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
            .prefix(4)
            .map { $0 }
    }

    func isSelected(_ chip: DayChip) -> Bool {
        chip.id == date
    }

    func selectDay(_ chip: DayChip) {
        guard chip.id != date else { return }
        SoundService.shared.play(.tap)
        date = chip.id
    }

    func selectPlace(_ value: TrainingPlace) {
        guard value != place else { return }
        SoundService.shared.play(.toggle)
        place = value
    }

    func pickSpot(_ value: String) {
        SoundService.shared.play(.tap)
        spot = value
    }

    func apply() {
        onApply(date, place, spot)
        SoundService.shared.play(.nib)
        shouldClose = true
    }

    func close() {
        shouldClose = true
    }
}
