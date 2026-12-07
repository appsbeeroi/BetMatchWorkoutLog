import Foundation
import Combine

final class LaunchViewModel: ObservableObject {
    enum Phase {
        case loading
        case intro
        case journal
    }

    @Published private(set) var phase: Phase = .loading
    @Published private(set) var progress: Double = 0
    @Published private(set) var statusLine = "Dusting the plates"

    let title = "Workout Log"
    let tagline = "New year, new numbers"
    let subtitleParts = ["Sets", "Reps", "Weight"]
    let yearTitle: String
    let flakes = Snowflake.field(count: 48, seed: 2027)

    private let store = JournalStore.shared
    private let steps = [
        "Dusting the plates",
        "Chalking the bar",
        "Finding last week's numbers",
        "Opening today's sheet"
    ]
    private var hasStarted = false

    init() {
        yearTitle = String(JournalCalendar.nextYear(from: .now))
    }

    var progressCaption: String {
        "\(Int((progress * 100).rounded()))%"
    }

    func start() {
        guard !hasStarted else { return }
        hasStarted = true
        SoundService.shared.play(.bell)
        Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(for: .milliseconds(350))
            for (index, step) in steps.enumerated() {
                statusLine = step
                progress = Double(index + 1) / Double(steps.count)
                try? await Task.sleep(for: .milliseconds(640))
            }
            try? await Task.sleep(for: .milliseconds(260))
            phase = store.settings.hasFinishedIntro ? .journal : .intro
        }
    }

    func finishIntro() {
        phase = .journal
    }
}
