#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

/// Synchronous keyboard input reader that parses ANSI escape sequences.
public enum KeyReader {

    /// Read a single key event from stdin. Returns nil on timeout/EINTR.
    public static func read() -> KeyEvent? {
        guard let byte = readByte() else { return nil }

        switch byte {
        case 0x1B:
            return readEscapeSequence()
        case 0x0D, 0x0A:
            return .enter
        case 0x09:
            return .tab
        case 0x7F, 0x08:
            return .backspace
        case 1...26:
            // Ctrl+A through Ctrl+Z
            let char = Character(UnicodeScalar(byte + 96))
            return .ctrl(char)
        case 32...126:
            return .character(Character(UnicodeScalar(byte)))
        default:
            return .unknown([byte])
        }
    }

    /// Parse bytes into a KeyEvent for testing purposes.
    public static func parse(_ bytes: [UInt8]) -> KeyEvent? {
        guard !bytes.isEmpty else { return nil }
        var iterator = bytes.makeIterator()
        return parseFromIterator(&iterator)
    }

    // MARK: - Internal

    private static func readEscapeSequence() -> KeyEvent {
        // Try to read the next byte quickly
        guard let byte2 = readByte() else {
            return .escape  // Standalone ESC
        }

        if byte2 == 0x5B {  // [ — CSI sequence
            return readCSISequence()
        }

        if byte2 == 0x4F {  // O — SS3 sequence
            guard let byte3 = readByte() else { return .escape }
            switch byte3 {
            case 0x41: return .up
            case 0x42: return .down
            case 0x43: return .right
            case 0x44: return .left
            case 0x48: return .home
            case 0x46: return .end
            default: return .unknown([0x1B, 0x4F, byte3])
            }
        }

        return .unknown([0x1B, byte2])
    }

    private static func readCSISequence() -> KeyEvent {
        guard let byte3 = readByte() else {
            return .unknown([0x1B, 0x5B])
        }

        // Simple sequences: ESC [ X
        switch byte3 {
        case 0x41: return .up
        case 0x42: return .down
        case 0x43: return .right
        case 0x44: return .left
        case 0x48: return .home
        case 0x46: return .end
        case 0x5A: return .shiftTab  // ESC [ Z
        default: break
        }

        // Extended sequences: ESC [ <number> ~
        if byte3 >= 0x30 && byte3 <= 0x39 {  // digit
            guard let byte4 = readByte() else {
                return .unknown([0x1B, 0x5B, byte3])
            }
            if byte4 == 0x7E {  // ~
                switch byte3 {
                case 0x31: return .home     // ESC [ 1 ~
                case 0x33: return .delete    // ESC [ 3 ~
                case 0x34: return .end       // ESC [ 4 ~
                case 0x35: return .pageUp    // ESC [ 5 ~
                case 0x36: return .pageDown  // ESC [ 6 ~
                default: return .unknown([0x1B, 0x5B, byte3, byte4])
                }
            }
            return .unknown([0x1B, 0x5B, byte3, byte4])
        }

        return .unknown([0x1B, 0x5B, byte3])
    }

    private static func readByte() -> UInt8? {
        var buf: UInt8 = 0
        let n = Darwin.read(STDIN_FILENO, &buf, 1)
        guard n > 0 else { return nil }
        return buf
    }

    // Iterator-based parsing for testing
    private static func parseFromIterator(_ iter: inout Array<UInt8>.Iterator) -> KeyEvent? {
        guard let byte = iter.next() else { return nil }

        switch byte {
        case 0x1B:
            guard let byte2 = iter.next() else { return .escape }
            if byte2 == 0x5B {
                guard let byte3 = iter.next() else { return .unknown([0x1B, 0x5B]) }
                switch byte3 {
                case 0x41: return .up
                case 0x42: return .down
                case 0x5A: return .shiftTab
                case 0x43: return .right
                case 0x44: return .left
                case 0x48: return .home
                case 0x46: return .end
                default:
                    if byte3 >= 0x30 && byte3 <= 0x39 {
                        guard let byte4 = iter.next() else { return .unknown([0x1B, 0x5B, byte3]) }
                        if byte4 == 0x7E {
                            switch byte3 {
                            case 0x31: return .home
                            case 0x33: return .delete
                            case 0x34: return .end
                            case 0x35: return .pageUp
                            case 0x36: return .pageDown
                            default: return .unknown([0x1B, 0x5B, byte3, byte4])
                            }
                        }
                        return .unknown([0x1B, 0x5B, byte3, byte4])
                    }
                    return .unknown([0x1B, 0x5B, byte3])
                }
            }
            if byte2 == 0x4F {
                guard let byte3 = iter.next() else { return .escape }
                switch byte3 {
                case 0x41: return .up
                case 0x42: return .down
                case 0x43: return .right
                case 0x44: return .left
                default: return .unknown([0x1B, 0x4F, byte3])
                }
            }
            return .unknown([0x1B, byte2])
        case 0x0D, 0x0A:
            return .enter
        case 0x09:
            return .tab
        case 0x7F, 0x08:
            return .backspace
        case 1...26:
            return .ctrl(Character(UnicodeScalar(byte + 96)))
        case 32...126:
            return .character(Character(UnicodeScalar(byte)))
        default:
            return .unknown([byte])
        }
    }
}
