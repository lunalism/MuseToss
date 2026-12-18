import AppKit
import WebKit

private enum PaneKind {
    case muse
    case toss

    var title: String {
        switch self {
        case .muse: return "Muse"
        case .toss: return "토스증권"
        }
    }

    var homeURL: URL {
        switch self {
        case .muse: return URL(string: "https://muse.ai")!
        case .toss: return URL(string: "https://www.tossinvest.com")!
        }
    }
}

private final class PaneView: NSView, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
    private let kind: PaneKind
    private let webView: WKWebView
    private let titleLabel = NSTextField(labelWithString: "")
    private let backButton = NSButton(title: "‹", target: nil, action: nil)
    private let forwardButton = NSButton(title: "›", target: nil, action: nil)
    private let reloadButton = NSButton(title: "↻", target: nil, action: nil)
    private let homeButton = NSButton(title: "⌂", target: nil, action: nil)
    private let externalButton = NSButton(title: "↗", target: nil, action: nil)
    private var observations: [NSKeyValueObservation] = []
    private var popupWindows: [NSWindow] = []

    init(kind: PaneKind) {
        self.kind = kind

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        self.webView = WKWebView(frame: .zero, configuration: configuration)
        super.init(frame: .zero)

        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.6 Safari/605.1.15"
        webView.allowsBackForwardNavigationGestures = true
        webView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.stringValue = kind.title
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        titleLabel.lineBreakMode = .byTruncatingTail

        configureButton(backButton, action: #selector(goBack), toolTip: "뒤로")
        configureButton(forwardButton, action: #selector(goForward), toolTip: "앞으로")
        configureButton(reloadButton, action: #selector(reloadPage), toolTip: "새로고침")
        configureButton(homeButton, action: #selector(goHome), toolTip: "처음 화면")
        configureButton(externalButton, action: #selector(openInBrowser), toolTip: "기본 브라우저로 열기")

        let header = NSStackView(views: [
            titleLabel,
            NSView(),
            backButton,
            forwardButton,
            reloadButton,
            homeButton,
            externalButton
        ])
        header.orientation = .horizontal
        header.alignment = .centerY
        header.spacing = 6
        header.edgeInsets = NSEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        header.translatesAutoresizingMaskIntoConstraints = false

        addSubview(header)
        addSubview(webView)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: topAnchor),
            header.leadingAnchor.constraint(equalTo: leadingAnchor),
            header.trailingAnchor.constraint(equalTo: trailingAnchor),
            header.heightAnchor.constraint(equalToConstant: 38),

            webView.topAnchor.constraint(equalTo: header.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        observations = [
            webView.observe(\.canGoBack, options: [.initial, .new]) { [weak self] webView, _ in
                self?.backButton.isEnabled = webView.canGoBack
            },
            webView.observe(\.canGoForward, options: [.initial, .new]) { [weak self] webView, _ in
                self?.forwardButton.isEnabled = webView.canGoForward
            },
            webView.observe(\.isLoading, options: [.initial, .new]) { [weak self] webView, _ in
                self?.reloadButton.title = webView.isLoading ? "×" : "↻"
                self?.reloadButton.toolTip = webView.isLoading ? "불러오기 중단" : "새로고침"
            }
        ]

        goHome()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureButton(_ button: NSButton, action: Selector, toolTip: String) {
        button.target = self
        button.action = action
        button.bezelStyle = .rounded
        button.controlSize = .small
        button.toolTip = toolTip
        button.widthAnchor.constraint(equalToConstant: 30).isActive = true
    }

    @objc private func goBack() {
        webView.goBack()
    }

    @objc private func goForward() {
        webView.goForward()
    }

    @objc private func reloadPage() {
        if webView.isLoading {
            webView.stopLoading()
        } else {
            webView.reload()
        }
    }

    @objc private func goHome() {
        webView.load(URLRequest(url: kind.homeURL))
    }

    @objc private func openInBrowser() {
        NSWorkspace.shared.open(webView.url ?? kind.homeURL)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }

        let allowedSchemes = ["http", "https", "about", "data", "blob"]
        if let scheme = url.scheme?.lowercased(), !allowedSchemes.contains(scheme) {
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
            return
        }

        if navigationAction.shouldPerformDownload {
            decisionHandler(.download)
        } else {
            decisionHandler(.allow)
        }
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationResponse: WKNavigationResponse,
        decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
    ) {
        if navigationResponse.canShowMIMEType {
            decisionHandler(.allow)
        } else {
            decisionHandler(.download)
        }
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        let popup = WKWebView(frame: NSRect(x: 0, y: 0, width: 900, height: 700), configuration: configuration)
        popup.navigationDelegate = self
        popup.uiDelegate = self
        popup.customUserAgent = webView.customUserAgent
        popup.allowsBackForwardNavigationGestures = true

        let popupWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 700),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        popupWindow.title = "\(kind.title) 인증"
        popupWindow.contentView = popup
        popupWindow.center()
        popupWindow.makeKeyAndOrderFront(nil)
        popupWindows.append(popupWindow)

        return popup
    }

    func webViewDidClose(_ webView: WKWebView) {
        guard let popupWindow = webView.window else { return }
        popupWindow.close()
        popupWindows.removeAll { $0 === popupWindow }
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = kind.title
        alert.informativeText = message
        alert.addButton(withTitle: "확인")
        alert.runModal()
        completionHandler()
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = kind.title
        alert.informativeText = message
        alert.addButton(withTitle: "확인")
        alert.addButton(withTitle: "취소")
        completionHandler(alert.runModal() == .alertFirstButtonReturn)
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptTextInputPanelWithPrompt prompt: String,
        defaultText: String?,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (String?) -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = kind.title
        alert.informativeText = prompt
        alert.addButton(withTitle: "확인")
        alert.addButton(withTitle: "취소")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 320, height: 24))
        input.stringValue = defaultText ?? ""
        alert.accessoryView = input

        if alert.runModal() == .alertFirstButtonReturn {
            completionHandler(input.stringValue)
        } else {
            completionHandler(nil)
        }
    }

    func webView(
        _ webView: WKWebView,
        runOpenPanelWith parameters: WKOpenPanelParameters,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping ([URL]?) -> Void
    ) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = parameters.allowsDirectories
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection

        panel.begin { response in
            completionHandler(response == .OK ? panel.urls : nil)
        }
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = self
    }

    func download(
        _ download: WKDownload,
        decideDestinationUsing response: URLResponse,
        suggestedFilename: String,
        completionHandler: @escaping (URL?) -> Void
    ) {
        let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser
        var destination = downloads.appendingPathComponent(suggestedFilename)

        if FileManager.default.fileExists(atPath: destination.path) {
            let base = destination.deletingPathExtension().lastPathComponent
            let ext = destination.pathExtension
            var index = 2
            repeat {
                let name = ext.isEmpty ? "\(base) \(index)" : "\(base) \(index).\(ext)"
                destination = downloads.appendingPathComponent(name)
                index += 1
            } while FileManager.default.fileExists(atPath: destination.path)
        }

        completionHandler(destination)
    }
}

private final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow!
    private var splitView: NSSplitView!
    private let musePane = PaneView(kind: .muse)
    private let tossPane = PaneView(kind: .toss)
    private var museIsOnLeft = true

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        buildWindow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    private func buildWindow() {
        splitView = NSSplitView()
        splitView.isVertical = true
        splitView.dividerStyle = .thin
        splitView.autosaveName = "MuseTossSplit"
        splitView.addArrangedSubview(musePane)
        splitView.addArrangedSubview(tossPane)
        splitView.translatesAutoresizingMaskIntoConstraints = false

        musePane.widthAnchor.constraint(greaterThanOrEqualToConstant: 360).isActive = true
        tossPane.widthAnchor.constraint(greaterThanOrEqualToConstant: 560).isActive = true

        let ratioControl = NSSegmentedControl(
            labels: ["30 : 70", "40 : 60", "50 : 50"],
            trackingMode: .selectOne,
            target: self,
            action: #selector(changeRatio(_:))
        )
        ratioControl.selectedSegment = 1
        ratioControl.controlSize = .small

        let swapButton = NSButton(title: "좌우 바꾸기", target: self, action: #selector(swapPanes))
        swapButton.bezelStyle = .rounded
        swapButton.controlSize = .small

        let toolbarTitle = NSTextField(labelWithString: "Muse&Toss")
        toolbarTitle.font = .systemFont(ofSize: 13, weight: .bold)

        let toolbar = NSStackView(views: [toolbarTitle, NSView(), ratioControl, swapButton])
        toolbar.orientation = .horizontal
        toolbar.alignment = .centerY
        toolbar.spacing = 10
        toolbar.edgeInsets = NSEdgeInsets(top: 7, left: 12, bottom: 7, right: 12)
        toolbar.translatesAutoresizingMaskIntoConstraints = false

        let root = NSView()
        root.addSubview(toolbar)
        root.addSubview(splitView)

        NSLayoutConstraint.activate([
            toolbar.topAnchor.constraint(equalTo: root.topAnchor),
            toolbar.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 42),

            splitView.topAnchor.constraint(equalTo: toolbar.bottomAnchor),
            splitView.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            splitView.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            splitView.bottomAnchor.constraint(equalTo: root.bottomAnchor)
        ])

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1600, height: 1000),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Muse&Toss"
        window.contentView = root
        window.minSize = NSSize(width: 1100, height: 700)
        window.setFrameAutosaveName("MuseTossWindow")
        window.center()
        window.makeKeyAndOrderFront(nil)

        DispatchQueue.main.async { [weak self] in
            self?.setLeftRatio(0.40)
        }
    }

    private func setLeftRatio(_ ratio: CGFloat) {
        let width = splitView.bounds.width
        guard width > 0 else { return }
        splitView.setPosition(width * ratio, ofDividerAt: 0)
    }

    @objc private func changeRatio(_ sender: NSSegmentedControl) {
        switch sender.selectedSegment {
        case 0: setLeftRatio(0.30)
        case 1: setLeftRatio(0.40)
        default: setLeftRatio(0.50)
        }
    }

    @objc private func swapPanes() {
        let leftRatio: CGFloat
        if splitView.bounds.width > 0 {
            leftRatio = musePane.frame.width / splitView.bounds.width
        } else {
            leftRatio = 0.40
        }

        splitView.removeArrangedSubview(musePane)
        splitView.removeArrangedSubview(tossPane)
        musePane.removeFromSuperview()
        tossPane.removeFromSuperview()

        if museIsOnLeft {
            splitView.addArrangedSubview(tossPane)
            splitView.addArrangedSubview(musePane)
        } else {
            splitView.addArrangedSubview(musePane)
            splitView.addArrangedSubview(tossPane)
        }

        museIsOnLeft.toggle()
        DispatchQueue.main.async { [weak self] in
            self?.setLeftRatio(1 - leftRatio)
        }
    }

    private func buildMenu() {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(
            withTitle: "Muse&Toss 종료",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "편집")
        editMenu.addItem(withTitle: "실행 취소", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "다시 실행", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "잘라내기", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "복사", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "붙여넣기", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "모두 선택", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)

        NSApp.mainMenu = mainMenu
    }
}

let app = NSApplication.shared
private let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.activate(ignoringOtherApps: true)
app.run()
