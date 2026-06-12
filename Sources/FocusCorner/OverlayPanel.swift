import AppKit
import Combine
import SwiftUI

final class OverlayPanel: NSPanel {
    private let positionXKey = "focuscorner.overlay.origin.x"
    private let positionYKey = "focuscorner.overlay.origin.y"
    private var dragStartMouseLocation: NSPoint?
    private var dragStartOrigin: NSPoint?
    private var cancellables = Set<AnyCancellable>()

    init(engine: TimerEngine) {
        let frame = NSRect(x: 0, y: 0, width: 250, height: 104)

        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]

        contentView = ClearHostingView(
            rootView: OverlayView(engine: engine)
        )
        orderFrontRegardless()
        restoreSavedPositionOrUseDefault()
        updateMouseEventHandling(isRunning: engine.isRunning)
        observeTimerState(engine)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    @objc private func screenParametersChanged() {
        keepVisibleOnCurrentScreen()
    }

    private func observeTimerState(_ engine: TimerEngine) {
        engine.$isRunning
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] isRunning in
                self?.updateMouseEventHandling(isRunning: isRunning)
            }
            .store(in: &cancellables)
    }

    private func updateMouseEventHandling(isRunning: Bool) {
        ignoresMouseEvents = isRunning == false
    }

    private func restoreSavedPositionOrUseDefault() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: positionXKey) != nil,
           defaults.object(forKey: positionYKey) != nil {
            setFrameOrigin(
                NSPoint(
                    x: defaults.double(forKey: positionXKey),
                    y: defaults.double(forKey: positionYKey)
                )
            )
            keepVisibleOnCurrentScreen()
        } else {
            positionTopRight()
            saveCurrentPosition()
        }
    }

    private func positionTopRight() {
        guard let screen = NSScreen.main else { return }
        let visibleFrame = screen.visibleFrame
        let margin: CGFloat = 28
        let origin = NSPoint(
            x: visibleFrame.maxX - frame.width - margin,
            y: visibleFrame.maxY - frame.height - margin
        )
        setFrameOrigin(origin)
    }

    private func saveCurrentPosition() {
        dragStartMouseLocation = nil
        dragStartOrigin = nil
        UserDefaults.standard.set(frame.origin.x, forKey: positionXKey)
        UserDefaults.standard.set(frame.origin.y, forKey: positionYKey)
    }

    private func keepVisibleOnCurrentScreen() {
        guard let screen = NSScreen.main else { return }
        let visibleFrame = screen.visibleFrame
        let margin: CGFloat = 12

        let x = min(
            max(frame.origin.x, visibleFrame.minX + margin),
            visibleFrame.maxX - frame.width - margin
        )
        let y = min(
            max(frame.origin.y, visibleFrame.minY + margin),
            visibleFrame.maxY - frame.height - margin
        )

        setFrameOrigin(NSPoint(x: x, y: y))
        saveCurrentPosition()
    }

    override func mouseDown(with event: NSEvent) {
        dragStartMouseLocation = NSEvent.mouseLocation
        dragStartOrigin = frame.origin
    }

    override func mouseDragged(with event: NSEvent) {
        guard let startMouseLocation = dragStartMouseLocation,
              let startOrigin = dragStartOrigin else {
            return
        }

        let currentMouseLocation = NSEvent.mouseLocation
        let deltaX = currentMouseLocation.x - startMouseLocation.x
        let deltaY = currentMouseLocation.y - startMouseLocation.y

        setFrameOrigin(
            NSPoint(
                x: startOrigin.x + deltaX,
                y: startOrigin.y + deltaY
            )
        )
    }

    override func mouseUp(with event: NSEvent) {
        saveCurrentPosition()
    }
}

final class ClearHostingView<Content: View>: NSHostingView<Content> {
    required init(rootView: Content) {
        super.init(rootView: rootView)
        configureTransparentBackground()
    }

    @MainActor @preconcurrency required dynamic init?(coder: NSCoder) {
        super.init(coder: coder)
        configureTransparentBackground()
    }

    override var isOpaque: Bool {
        false
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        configureTransparentBackground()
        window?.isOpaque = false
        window?.backgroundColor = .clear
    }

    private func configureTransparentBackground() {
        wantsLayer = true
        layer?.isOpaque = false
        layer?.backgroundColor = NSColor.clear.cgColor
        enclosingScrollView?.drawsBackground = false
    }
}
