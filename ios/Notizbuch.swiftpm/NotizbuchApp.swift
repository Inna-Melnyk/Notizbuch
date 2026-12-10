import SwiftUI
import UIKit
import WebKit

/// The notebook itself is the web app; this shell only adds what a page in Safari cannot do:
/// switching system handwriting (Scribble) off for text, so the Pencil never takes the keyboard away.
let appURL = URL(string: "https://inna-melnyk.github.io/Notizbuch/")!

@main
struct NotizbuchApp: App {
    var body: some Scene {
        WindowGroup {
            WebScreen()
                .ignoresSafeArea(.keyboard)
                .ignoresSafeArea(.container, edges: [.bottom, .horizontal])
                .background(Color(red: 0.54, green: 0.14, blue: 0.31).ignoresSafeArea())
        }
    }
}

struct WebScreen: UIViewRepresentable {
    func makeCoordinator() -> WebController { WebController() }
    func makeUIView(context: Context) -> WKWebView { context.coordinator.makeWebView() }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

final class WebController: NSObject, WKScriptMessageHandler, WKNavigationDelegate, UIScribbleInteractionDelegate {
    private var webView: WKWebView?
    /// What the pencil button on the text panel says. Off by default, like in the page.
    private var allowScribble = false
    private var guarded = NSHashTable<UIView>.weakObjects()
    private var parked: [(view: UIView, interaction: UIInteraction)] = []

    func makeWebView() -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.userContentController.add(self, name: "nb")

        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = self
        view.allowsLinkPreview = false
        view.scrollView.bounces = false
        view.isOpaque = false
        view.backgroundColor = .clear
        if #available(iOS 16.4, *) { view.isInspectable = true }
        webView = view

        NotificationCenter.default.addObserver(self, selector: #selector(refreshScribble),
                                               name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(refreshScribble),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        view.load(URLRequest(url: appURL))
        applyScribble()
        return view
    }

    // MARK: Handwriting switch

    /// The page sends {scribble: true/false} whenever the pencil button changes.
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let on = body["scribble"] as? Bool else { return }
        allowScribble = on
        applyScribble()
    }

    func scribbleInteraction(_ interaction: UIScribbleInteraction, shouldBeginAt location: CGPoint) -> Bool {
        allowScribble
    }

    @objc private func refreshScribble() { applyScribble() }

    /// The web view and the view inside it that receives text input.
    private func inputViews() -> [UIView] {
        guard let webView else { return [] }
        var found: [UIView] = [webView]
        func walk(_ view: UIView) {
            for child in view.subviews {
                if String(describing: type(of: child)).hasPrefix("WKContent") { found.append(child) }
                walk(child)
            }
        }
        walk(webView)
        return found
    }

    private func applyScribble() {
        for view in inputViews() {
            if !guarded.contains(view) {
                view.addInteraction(UIScribbleInteraction(delegate: self))
                guarded.add(view)
            }
            if !allowScribble {
                // The web view also offers "write anywhere to start typing"; park it while handwriting is off.
                for interaction in view.interactions
                where String(describing: type(of: interaction)).contains("IndirectScribble") {
                    view.removeInteraction(interaction)
                    parked.append((view, interaction))
                }
            }
        }
        if allowScribble {
            for item in parked { item.view.addInteraction(item.interaction) }
            parked.removeAll()
        }
    }

    // MARK: Navigation

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        applyScribble()
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url,
           url.host != appURL.host, url.scheme == "https" || url.scheme == "http" {
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let page = """
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <body style="font:18px -apple-system;padding:15vh 8vw;color:#3a2a30;background:#fbf3f6">
        <h2>Немає з'єднання</h2><p>Записник не вдалося завантажити. Перевірте інтернет.</p>
        <p><a href="\(appURL.absoluteString)" style="color:#8a2350;font-weight:700">Спробувати ще раз</a></p>
        """
        webView.loadHTMLString(page, baseURL: nil)
    }
}
