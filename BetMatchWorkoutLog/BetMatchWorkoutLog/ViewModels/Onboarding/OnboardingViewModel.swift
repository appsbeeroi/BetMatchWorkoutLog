import Foundation
import Combine
import DeveloperToolsSupport

final class OnboardingViewModel: ObservableObject {
    struct Page: Identifiable {
        let id: Int
        let number: String
        let title: String
        let message: String
        let ornament: ImageResource
    }

    struct PreviewLine: Identifiable {
        let id: Int
        let exercise: String
        let figures: String
    }

    @Published private(set) var index = 0
    @Published var exerciseInput = ""
    @Published private(set) var place: TrainingPlace = .gym
    @Published private(set) var unit: WeightUnit = .kg

    let pages = [
        Page(
            id: 0,
            number: "01",
            title: "One date, one sheet",
            message: "Every visit to the gym or a quiet session at home gets its own page. The date comes first, the lines follow.",
            ornament: .ornamentEmerald
        ),
        Page(
            id: 1,
            number: "02",
            title: "A line is a set",
            message: "Write the exercise in your own words, then the weight and reps. Add as many lines as the session needs. Type the first one you plan to do.",
            ornament: .ornamentGold
        ),
        Page(
            id: 2,
            number: "03",
            title: "Last time stays on the page",
            message: "Save a sheet and the next time you write the same exercise, the last weight and reps sit right under it. Pick where you train and how you count.",
            ornament: .ornamentFrost
        )
    ]

    let placeOptions = TrainingPlace.allCases.map { (value: $0, title: $0.title) }
    let unitOptions = WeightUnit.allCases.map { (value: $0, title: $0.title) }

    private let store = JournalStore.shared
    private let onFinish: () -> Void

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var page: Page { pages[index] }

    var stepCaption: String {
        "Step \(index + 1) of \(pages.count)"
    }

    var isFirst: Bool { index == 0 }

    var isLast: Bool { index == pages.count - 1 }

    var canContinue: Bool {
        index != 1 || !cleanExercise.isEmpty
    }

    var primaryTitle: String {
        isLast ? "Open the journal" : "Next page"
    }

    var hint: String {
        canContinue ? "" : "Write one exercise to turn the page"
    }

    var sheetCaption: String {
        "\(JournalFormat.weekdayShort(.now)) · \(JournalFormat.shortDay(.now)) · \(place.title)"
    }

    var previewLines: [PreviewLine] {
        [
            PreviewLine(id: 0, exercise: "Bench Press", figures: "\(unit == .kg ? "60" : "135") \(unit.title) × 8"),
            PreviewLine(id: 1, exercise: "Back Squat", figures: "\(unit == .kg ? "80" : "175") \(unit.title) × 5"),
            PreviewLine(id: 2, exercise: "Pull-Up", figures: "8 reps")
        ]
    }

    var suggestions: [String] {
        let query = JournalStore.key(exerciseInput)
        let pool = ExerciseName.builtInTitles
        let filtered = query.isEmpty ? Array(pool.prefix(8)) : pool.filter { JournalStore.key($0).contains(query) && JournalStore.key($0) != query }
        return Array(filtered.prefix(8))
    }

    var lastTimeExercise: String {
        cleanExercise.isEmpty ? "Bench Press" : cleanExercise
    }

    var lastTimeCaption: String {
        "Last time · \(unit == .kg ? "60" : "135") \(unit.title) × 8"
    }

    var todayCaption: String {
        "Today · \(unit == .kg ? "62.5" : "140") \(unit.title) × 8"
    }

    private var cleanExercise: String {
        exerciseInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func next() {
        guard canContinue else {
            HapticService.warning()
            return
        }
        if isLast {
            store.completeIntro(firstExercise: cleanExercise, place: place, unit: unit)
            SoundService.shared.play(.save)
            HapticService.success()
            onFinish()
            return
        }
        SoundService.shared.play(.page)
        HapticService.tick()
        index += 1
    }

    func back() {
        guard !isFirst else { return }
        SoundService.shared.play(.page)
        index -= 1
    }

    func pick(_ suggestion: String) {
        SoundService.shared.play(.tap)
        exerciseInput = suggestion
    }

    func selectPlace(_ value: TrainingPlace) {
        guard value != place else { return }
        SoundService.shared.play(.toggle)
        place = value
    }

    func selectUnit(_ value: WeightUnit) {
        guard value != unit else { return }
        SoundService.shared.play(.toggle)
        unit = value
    }
}
