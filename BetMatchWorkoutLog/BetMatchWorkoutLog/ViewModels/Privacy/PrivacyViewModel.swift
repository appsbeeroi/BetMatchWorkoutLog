import Foundation
import Combine

final class PrivacyViewModel: ObservableObject {
    @Published var progress: Double = 0
    @Published var isLoading = true
    @Published var pageTitle = ""
    @Published var canGoBack = false
    @Published var hasFailed = false
    @Published private(set) var reloadToken = 0
    @Published private(set) var backToken = 0
    @Published private(set) var shouldClose = false

    let url = URL(string: "https://ikakiertn.com/privacy/policy")!

    var title: String {
        pageTitle.isEmpty ? "Privacy Policy" : pageTitle
    }

    var hostCaption: String {
        url.host() ?? ""
    }

    var showsProgress: Bool {
        isLoading && !hasFailed
    }

    func didStart() {
        hasFailed = false
        isLoading = true
    }

    func didFinish(title: String?) {
        isLoading = false
        pageTitle = title ?? ""
    }

    func didFail() {
        isLoading = false
        hasFailed = true
    }

    func reload() {
        SoundService.shared.play(.page)
        hasFailed = false
        reloadToken += 1
    }

    func goBack() {
        guard canGoBack else { return }
        SoundService.shared.play(.tap)
        backToken += 1
    }

    func close() {
        SoundService.shared.play(.tap)
        shouldClose = true
    }
}
