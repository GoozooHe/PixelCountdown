import AppKit
import Combine

// MARK: - Touch Bar 专用窗口（不可见但承担 Touch Bar 渲染）

class TouchBarWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

class TouchBarWindowController: NSWindowController, NSTouchBarDelegate {

    private var model: CountdownTaskModel
    private var customTouchBar: NSTouchBar?
    private var displayLink: CVDisplayLink?
    private var textRenderer: PixelTextRenderer!
    private var progressRenderer: PixelFireProgressRenderer!
    private var cancellables = Set<AnyCancellable>()

    private let touchBarHeight: CGFloat = 30
    private let pixelTextPixelSize: CGFloat = 3.0

    private static let touchBarIdentifier = NSTouchBar.CustomizationIdentifier("com.pixelcountdown.touchbar")
    private static let pixelTextIdentifier = NSTouchBarItem.Identifier("com.pixelcountdown.text")
    private static let pixelProgressIdentifier = NSTouchBarItem.Identifier("com.pixelcountdown.progress")

    init(model: CountdownTaskModel) {
        self.model = model

        // 创建一个隐藏的窗口，悬浮于所有空间之上
        let window = TouchBarWindow(
            contentRect: NSRect(x: -1000, y: 0, width: 100, height: touchBarHeight),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.level = .floating
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isMovableByWindowBackground = false

        super.init(window: window)

        textRenderer = PixelTextRenderer(pixelSize: pixelTextPixelSize, color: .white, shadowColor: .black)
        progressRenderer = PixelFireProgressRenderer(barWidth: 200, barHeight: 20, color: model.selectedColor.nsColor)

        setupTouchBar()
        setupSubscriptions()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Touch Bar 设置

    private func setupTouchBar() {
        let tb = NSTouchBar()
        tb.delegate = self
        tb.customizationIdentifier = TouchBarWindowController.touchBarIdentifier
        tb.defaultItemIdentifiers = [
            TouchBarWindowController.pixelTextIdentifier,
            TouchBarWindowController.pixelProgressIdentifier
        ]
        self.customTouchBar = tb
        window?.contentView?.subviews.forEach { $0.removeFromSuperview() }
    }

    func ensureTouchBarVisible() {
        guard let w = window else { return }

        // 短暂激活窗口使其成为 key window，触发 Touch Bar 渲染
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        // 等待 runloop tick，让 firstResponder 就位
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.window?.firstResponder?.perform(#selector(NSResponder.makeTouchBar), with: nil)
            self?.startDisplayLink()
        }
    }

    // MARK: - NSTouchBarDelegate

    @available(macOS 10.12.2, *)
    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {

        if identifier == TouchBarWindowController.pixelTextIdentifier {
            let item = NSCustomTouchBarItem(identifier: identifier)

            let textView = PixelTouchBarTextView(
                frame: NSRect(x: 0, y: 0, width: 160, height: touchBarHeight),
                model: model,
                renderer: textRenderer
            )
            textView.wantsLayer = true

            item.view = textView
            item.customizationLabel = "Pixel Text"
            return item
        }

        if identifier == TouchBarWindowController.pixelProgressIdentifier {
            let item = NSCustomTouchBarItem(identifier: identifier)

            let progressView = PixelTouchBarProgressView(
                frame: NSRect(x: 0, y: 0, width: 220, height: touchBarHeight),
                model: model,
                renderer: progressRenderer
            )
            progressView.wantsLayer = true

            item.view = progressView
            item.customizationLabel = "Pixel Progress"
            return item
        }

        return nil
    }

    // MARK: - DisplayLink 动画驱动

    private func startDisplayLink() {
        stopDisplayLink()

        var displayLinkRef: CVDisplayLink?
        CVDisplayLinkCreateWithActiveCGDisplays(&displayLinkRef)

        guard let link = displayLinkRef else { return }
        displayLink = link

        let callback: CVDisplayLinkOutputCallback = { _, _, _, _, _, userInfo -> CVReturn in
            let controller = Unmanaged<TouchBarWindowController>.fromOpaque(userInfo!).takeUnretainedValue()
            DispatchQueue.main.async {
                controller.updateTouchBarViews()
            }
            return kCVReturnSuccess
        }

        CVDisplayLinkSetOutputCallback(link, callback, Unmanaged.passUnretained(self).toOpaque())
        CVDisplayLinkStart(link)
    }

    private func stopDisplayLink() {
        if let link = displayLink {
            CVDisplayLinkStop(link)
            displayLink = nil
        }
    }

    private func updateTouchBarViews() {
        NotificationCenter.default.post(name: .touchBarNeedsUpdate, object: nil)
        progressRenderer.color = model.selectedColor.nsColor
    }

    private func setupSubscriptions() {
        model.$selectedColor
            .sink { [weak self] newColor in
                self?.progressRenderer.color = newColor.nsColor
            }
            .store(in: &cancellables)

        // 任务停止时停止动画
        model.$isRunning
            .sink { [weak self] isRunning in
                if !isRunning {
                    self?.stopDisplayLink()
                }
            }
            .store(in: &cancellables)
    }

    deinit {
        stopDisplayLink()
    }
}

// MARK: - Touch Bar 通知

extension Notification.Name {
    static let touchBarNeedsUpdate = Notification.Name("touchBarNeedsUpdate")
}

// MARK: - 像素文字 Touch Bar 视图

@available(macOS 10.12.2, *)
class PixelTouchBarTextView: NSView {

    private let model: CountdownTaskModel
    private let renderer: PixelTextRenderer
    private var displayLink: CVDisplayLink?
    private var flashFrame: Int = 0

    init(frame: NSRect, model: CountdownTaskModel, renderer: PixelTextRenderer) {
        self.model = model
        self.renderer = renderer
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.withAlphaComponent(0.0).cgColor

        setupNotification()
        startDisplayLink()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupNotification() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(forceRedraw),
            name: .touchBarNeedsUpdate,
            object: nil
        )
    }

    @objc private func forceRedraw() {
        needsDisplay = true
    }

    private func startDisplayLink() {
        var link: CVDisplayLink?
        CVDisplayLinkCreateWithActiveCGDisplays(&link)
        guard let l = link else { return }
        displayLink = l

        let callback: CVDisplayLinkOutputCallback = { _, _, _, _, _, userInfo -> CVReturn in
            let view = Unmanaged<PixelTouchBarTextView>.fromOpaque(userInfo!).takeUnretainedValue()
            DispatchQueue.main.async {
                view.flashFrame += 1
                view.needsDisplay = true
            }
            return kCVReturnSuccess
        }

        CVDisplayLinkSetOutputCallback(l, callback, Unmanaged.passUnretained(self).toOpaque())
        CVDisplayLinkStart(l)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        guard let context = NSGraphicsContext.current?.cgContext else { return }

        context.clear(bounds)

        let displayText: String
        if model.isExpired {
            if (flashFrame / 10) % 2 == 0 {
                displayText = "\(model.taskName)已截止!"
            } else {
                displayText = "            "
            }
            renderer.color = .red
        } else if model.isRunning {
            displayText = model.taskName
            renderer.color = model.selectedColor.nsColor
        } else {
            displayText = "PixelCountdown"
            renderer.color = .white
        }

        let textWidth = renderer.width(for: displayText)
        let originX = (bounds.width - textWidth) / 2
        let originY = (bounds.height - 5 * renderer.pixelSize) / 2

        renderer.render(text: displayText, in: context, at: CGPoint(x: originX, y: originY))
    }

    deinit {
        if let link = displayLink {
            CVDisplayLinkStop(link)
        }
    }
}

// MARK: - 像素进度条 Touch Bar 视图

@available(macOS 10.12.2, *)
class PixelTouchBarProgressView: NSView {

    private let model: CountdownTaskModel
    private let renderer: PixelFireProgressRenderer
    private var cancellables = Set<AnyCancellable>()

    init(frame: NSRect, model: CountdownTaskModel, renderer: PixelFireProgressRenderer) {
        self.model = model
        self.renderer = renderer
        super.init(frame: frame)
        wantsLayer = true

        setupNotification()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupNotification() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(forceRedraw),
            name: .touchBarNeedsUpdate,
            object: nil
        )

        model.$progress
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.needsDisplay = true
            }
            .store(in: &cancellables)
    }

    @objc private func forceRedraw() {
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        guard let context = NSGraphicsContext.current?.cgContext else { return }

        context.clear(bounds)

        renderer.updateSparks(progress: CGFloat(model.progress))
        renderer.render(in: context, progress: CGFloat(model.progress), isExpired: model.isExpired)
    }
}
