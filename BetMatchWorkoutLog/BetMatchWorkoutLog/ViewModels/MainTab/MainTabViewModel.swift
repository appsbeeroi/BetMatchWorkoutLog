import UIKit
import Combine

final class MainTabViewModel: ObservableObject {
    @Published private(set) var selected: JournalTab
    @Published private(set) var isSlipActive = false
    @Published private(set) var isKeyboardUp = false

    let tabs = JournalTab.allCases

    private let router = TabRouter.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        selected = router.selected
        router.$selected
            .removeDuplicates()
            .sink { [weak self] tab in self?.selected = tab }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
            .sink { [weak self] _ in self?.isKeyboardUp = true }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
            .sink { [weak self] _ in self?.isKeyboardUp = false }
            .store(in: &cancellables)
    }

    var isBarHidden: Bool {
        isSlipActive || isKeyboardUp
    }

    func select(_ tab: JournalTab) {
        guard tab != selected else { return }
        SoundService.shared.play(.tab)
        HapticService.tick()
        router.selected = tab
    }

    func setSlipActive(_ active: Bool) {
        guard active != isSlipActive else { return }
        isSlipActive = active
    }
}
