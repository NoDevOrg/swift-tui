#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

/// Application that renders views to the terminal with reactive state, focus, and input handling.
@MainActor
public final class Application {
    private let terminal = Terminal()
    private var screen: Screen
    private let renderFunc: (inout Buffer, RenderContext) -> Void
    private let keyHandlerStore = KeyHandlerStore()
    private let focusStore = FocusStore()

    /// Create an application with a render closure that draws into the buffer.
    public init(render: @escaping (inout Buffer) -> Void) {
        let size = Terminal().getSize()
        self.screen = Screen(width: size.width, height: size.height)
        self.renderFunc = { buffer, _ in render(&buffer) }
    }

    /// Create an application from a root View.
    public convenience init<V: View>(rootView: V) {
        self.init(viewRender: { buffer, context in
            let region = Region(row: 0, col: 0, width: buffer.width, height: buffer.height)
            rootView.render(into: &buffer, region: region, context: context)
        })
    }

    /// Internal init that takes a context-aware render function.
    private init(viewRender: @escaping (inout Buffer, RenderContext) -> Void) {
        let size = Terminal().getSize()
        self.screen = Screen(width: size.width, height: size.height)
        self.renderFunc = viewRender
    }

    /// Run the application: setup terminal, render, handle input, clean up.
    public func run() {
        terminal.setup()
        drawAndFlush()

        while true {
            let key = KeyReader.read()

            // Check for resize
            if Terminal.resizeFlag {
                Terminal.resizeFlag = false
                let size = terminal.getSize()
                screen.resize(width: size.width, height: size.height)
                terminal.write("\u{1B}[2J")
                drawAndFlush()
            }

            guard let key else { continue }

            // Ctrl+C always quits
            if key == .ctrl("c") {
                break
            }

            // Tab/Shift-Tab handled by focus store (consumed, not dispatched)
            if key == .tab, focusStore.hasFocusableViews {
                focusStore.focusNext()
            } else if key == .shiftTab, focusStore.hasFocusableViews {
                focusStore.focusPrevious()
            } else if keyHandlerStore.hasHandlers {
                keyHandlerStore.dispatch(key)
            } else {
                // No handlers — 'q' quits (backward compat for static examples)
                if key == .character("q") {
                    break
                }
            }

            // Re-render if state or focus changed
            if RenderFlag.needsRender {
                RenderFlag.needsRender = false
                drawAndFlush()
            }
        }

        terminal.restore()
    }

    private func drawAndFlush() {
        keyHandlerStore.clear()
        focusStore.beginFrame()
        screen.back.clear()
        let env = EnvironmentValues()
        let context = RenderContext(
            keyHandlerStore: keyHandlerStore,
            focusStore: focusStore,
            environmentValues: env
        )
        RenderEnvironment.current = env
        renderFunc(&screen.back, context)
        let output = screen.flush()
        terminal.write(output)
        terminal.flush()
    }
}
