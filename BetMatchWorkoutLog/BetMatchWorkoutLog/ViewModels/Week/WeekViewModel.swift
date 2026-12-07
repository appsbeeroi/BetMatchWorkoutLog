import Foundation
import Combine

final class WeekViewModel: ObservableObject {
    struct Day: Identifiable {
        let id: Date
        let letter: String
        let number: String
        let count: Int
        let isToday: Bool
    }

    struct Stat: Identifiable {
        let id: Int
        let value: String
        let caption: String
    }

    struct WatchRow: Identifiable {
        let id: UUID
        let day: String
        let figures: String
        let isUp: Bool
    }

    @Published private(set) var offset = 0
    @Published var noteInput = ""
    @Published var openedDay: IdentifiedDate?
    @Published var isAimOpen = false

    private let store = JournalStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        store.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        noteInput = store.weekNote(for: weekStart)
    }

    private var unit: WeightUnit { store.settings.unit }

    private var weekStart: Date {
        JournalCalendar.startOfWeek(for: .now, offset: offset, mondayFirst: store.settings.weekStartsMonday)
    }

    private var weekDays: [Date] {
        JournalCalendar.days(from: weekStart)
    }

    private var weekSessions: [WorkoutSession] {
        guard let end = Calendar.current.date(byAdding: .day, value: 7, to: weekStart) else { return [] }
        return store.sortedSessions.filter { $0.date >= weekStart && $0.date < end }
    }

    var eyebrow: String {
        switch offset {
        case 0: "This week"
        case -1: "Last week"
        default: "\(abs(offset)) weeks back"
        }
    }

    var rangeCaption: String {
        JournalFormat.range(weekStart, weekDays.last ?? weekStart)
    }

    var canGoForward: Bool { offset < 0 }

    var isEmptyWeek: Bool { weekSessions.isEmpty }

    var days: [Day] {
        weekDays.map { day in
            Day(
                id: day,
                letter: JournalFormat.weekdayLetter(day),
                number: JournalFormat.dayNumber(day),
                count: store.sessions(on: day).count,
                isToday: Calendar.current.isDateInToday(day)
            )
        }
    }

    var stats: [Stat] {
        let lines = weekSessions.reduce(0) { $0 + $1.lines.count }
        let names = Set(weekSessions.flatMap { $0.lines.map { JournalStore.key($0.exercise) } }).count
        return [
            Stat(id: 0, value: "\(weekSessions.count)", caption: weekSessions.count == 1 ? "Workout" : "Workouts"),
            Stat(id: 1, value: "\(lines)", caption: lines == 1 ? "Line written" : "Lines written"),
            Stat(id: 2, value: "\(names)", caption: names == 1 ? "Exercise" : "Exercises")
        ]
    }

    var aim: Int { store.settings.weeklyAim }

    var aimSlots: [Bool] {
        (0..<aim).map { $0 < weekSessions.count }
    }

    var aimCaption: String {
        "\(min(weekSessions.count, aim)) of \(aim) workouts"
    }

    var aimMessage: String {
        let left = aim - weekSessions.count
        if left <= 0 {
            return weekSessions.count > aim ? "Aim reached with \(weekSessions.count - aim) extra. Nice week." : "Aim reached for this week."
        }
        return "\(JournalFormat.count(left, "more workout")) to reach the aim."
    }

    var watchedTitle: String? {
        let title = store.settings.watchedExercise.trimmingCharacters(in: .whitespacesAndNewlines)
        return title.isEmpty ? nil : title
    }

    var watchRows: [WatchRow] {
        guard let watchedTitle else { return [] }
        let ids = Set(weekSessions.map(\.id))
        return store.history(for: watchedTitle)
            .filter { ids.contains($0.session.id) }
            .reversed()
            .map { entry in
                let previous = store.previousEntry(for: watchedTitle, before: entry.session)
                return WatchRow(
                    id: entry.line.id,
                    day: "\(JournalFormat.weekdayShort(entry.session.date)), \(JournalFormat.shortDay(entry.session.date))",
                    figures: JournalFormat.figures(entry.line, unit: unit),
                    isUp: previous.map { store.isProgress(entry.line, over: $0.line) } ?? false
                )
            }
    }

    var watchEmptyCaption: String {
        "No \(watchedTitle ?? "") lines this week yet."
    }

    var aimValue: String { "\(aim)" }

    var watchCandidates: [String] {
        let used = store.usedExerciseTitles
        return Array((used.isEmpty ? store.visibleNames.map(\.title) : used).prefix(12))
    }

    func isWatched(_ title: String) -> Bool {
        JournalStore.key(title) == JournalStore.key(store.settings.watchedExercise)
    }

    func previousWeek() {
        commitNote()
        SoundService.shared.play(.page)
        offset -= 1
        noteInput = store.weekNote(for: weekStart)
    }

    func nextWeek() {
        guard canGoForward else { return }
        commitNote()
        SoundService.shared.play(.page)
        offset += 1
        noteInput = store.weekNote(for: weekStart)
    }

    func openDay(_ day: Day) {
        SoundService.shared.play(.tap)
        openedDay = IdentifiedDate(date: day.id)
    }

    func presentAim() {
        SoundService.shared.play(.tap)
        isAimOpen = true
    }

    func changeAim(by delta: Int) {
        let next = min(7, max(1, aim + delta))
        guard next != aim else {
            HapticService.warning()
            return
        }
        SoundService.shared.play(.tap)
        store.settings.weeklyAim = next
    }

    func watch(_ title: String) {
        SoundService.shared.play(.toggle)
        store.settings.watchedExercise = isWatched(title) ? "" : title
    }

    func commitNote() {
        guard noteInput != store.weekNote(for: weekStart) else { return }
        store.setWeekNote(noteInput, for: weekStart)
    }
}
