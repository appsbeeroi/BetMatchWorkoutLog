import SwiftUI
import WebKit

struct JournalWebView: UIViewRepresentable {
    @ObservedObject var viewModel: PrivacyViewModel

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = UIColor(Color(.navy))
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.allowsBackForwardNavigationGestures = true
        context.coordinator.observe(webView)
        webView.load(URLRequest(url: viewModel.url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        let coordinator = context.coordinator
        if coordinator.reloadToken != viewModel.reloadToken {
            coordinator.reloadToken = viewModel.reloadToken
            if webView.url == nil {
                webView.load(URLRequest(url: viewModel.url))
            } else {
                webView.reload()
            }
        }
        if coordinator.backToken != viewModel.backToken {
            coordinator.backToken = viewModel.backToken
            if webView.canGoBack {
                webView.goBack()
            }
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let viewModel: PrivacyViewModel
        private var observations: [NSKeyValueObservation] = []
        var reloadToken = 0
        var backToken = 0

        init(viewModel: PrivacyViewModel) {
            self.viewModel = viewModel
        }

        func observe(_ webView: WKWebView) {
            observations = [
                webView.observe(\.estimatedProgress, options: [.new]) { [viewModel] view, _ in
                    let value = view.estimatedProgress
                    Task { @MainActor in viewModel.progress = value }
                },
                webView.observe(\.canGoBack, options: [.new]) { [viewModel] view, _ in
                    let value = view.canGoBack
                    Task { @MainActor in viewModel.canGoBack = value }
                }
            ]
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            viewModel.didStart()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            viewModel.didFinish(title: webView.title)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            handle(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            handle(error)
        }

        private func handle(_ error: Error) {
            guard (error as NSError).code != NSURLErrorCancelled else { return }
            viewModel.didFail()
        }
    }
}
