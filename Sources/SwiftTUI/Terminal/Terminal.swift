#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

/// Manages raw terminal mode, alternate screen buffer, and signal handling.
public final class Terminal: @unchecked Sendable {
    private var originalTermios: termios?
    private var isRawMode = false
    private var isAlternateScreen = false

    /// Shared instance for signal handler access.
    nonisolated(unsafe) static var shared: Terminal?

    /// Flag set by SIGWINCH handler — checked by the main loop.
    nonisolated(unsafe) public static var resizeFlag: Bool = false

    public init() {}

    // MARK: - Raw Mode

    /// Enable raw terminal mode (no echo, no line buffering, no signal processing).
    public func enableRawMode() {
        guard !isRawMode else { return }
        var raw = termios()
        tcgetattr(STDIN_FILENO, &raw)
        originalTermios = raw

        raw.c_lflag &= ~UInt(ECHO | ICANON | ISIG | IEXTEN)
        raw.c_iflag &= ~UInt(IXON | ICRNL | BRKINT | INPCK | ISTRIP)
        raw.c_oflag &= ~UInt(OPOST)
        raw.c_cflag |= UInt(CS8)

        // Read returns after 1 byte, with 100ms timeout
        raw.c_cc.16 = 1   // VMIN
        raw.c_cc.17 = 1   // VTIME (tenths of a second)

        tcsetattr(STDIN_FILENO, TCSAFLUSH, &raw)
        isRawMode = true
    }

    /// Restore original terminal mode.
    public func disableRawMode() {
        guard isRawMode, var original = originalTermios else { return }
        tcsetattr(STDIN_FILENO, TCSAFLUSH, &original)
        isRawMode = false
    }

    // MARK: - Alternate Screen

    /// Enter the alternate screen buffer.
    public func enterAlternateScreen() {
        guard !isAlternateScreen else { return }
        write("\u{1B}[?1049h")
        isAlternateScreen = true
    }

    /// Leave the alternate screen buffer (restores previous content).
    public func leaveAlternateScreen() {
        guard isAlternateScreen else { return }
        write("\u{1B}[?1049l")
        isAlternateScreen = false
    }

    // MARK: - Cursor

    public func hideCursor() {
        write("\u{1B}[?25l")
    }

    public func showCursor() {
        write("\u{1B}[?25h")
    }

    public func moveCursor(row: Int, col: Int) {
        write("\u{1B}[\(row + 1);\(col + 1)H")
    }

    // MARK: - Size

    /// Get the current terminal size in columns and rows.
    public func getSize() -> (width: Int, height: Int) {
        var ws = winsize()
        if ioctl(STDOUT_FILENO, UInt(TIOCGWINSZ), &ws) == 0 {
            return (width: Int(ws.ws_col), height: Int(ws.ws_row))
        }
        return (width: 80, height: 24)  // fallback
    }

    // MARK: - Signal Handling

    /// Install signal handlers for clean shutdown and resize.
    public func installSignalHandlers() {
        Terminal.shared = self

        // SIGINT — Ctrl+C
        signal(SIGINT) { _ in
            Terminal.shared?.restore()
            exit(0)
        }

        // SIGTERM
        signal(SIGTERM) { _ in
            Terminal.shared?.restore()
            exit(0)
        }

        // SIGWINCH — use sigaction WITHOUT SA_RESTART so read() returns EINTR
        var winchAction = sigaction()
        winchAction.__sigaction_u.__sa_handler = { _ in
            Terminal.resizeFlag = true
        }
        winchAction.sa_flags = 0  // no SA_RESTART — read() will be interrupted
        sigaction(SIGWINCH, &winchAction, nil)
    }

    // MARK: - Setup / Teardown

    /// Full terminal setup: raw mode + alternate screen + hidden cursor + signal handlers.
    public func setup() {
        enableRawMode()
        enterAlternateScreen()
        hideCursor()
        installSignalHandlers()
    }

    /// Full terminal restore: show cursor + leave alternate screen + restore mode.
    public func restore() {
        showCursor()
        leaveAlternateScreen()
        disableRawMode()
    }

    // MARK: - Output

    /// Write a string directly to stdout.
    public func write(_ string: String) {
        var str = string
        str.withUTF8 { buffer in
            _ = Darwin.write(STDOUT_FILENO, buffer.baseAddress, buffer.count)
        }
    }

    /// Flush stdout.
    public func flush() {
        fflush(stdout)
    }
}
