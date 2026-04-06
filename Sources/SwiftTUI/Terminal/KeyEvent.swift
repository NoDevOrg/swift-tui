/// A parsed keyboard event from terminal input.
public enum KeyEvent: Equatable, Sendable {
    case character(Character)
    case up, down, left, right
    case enter
    case escape
    case tab
    case shiftTab
    case backspace
    case delete
    case home, end
    case pageUp, pageDown
    case ctrl(Character)
    case unknown([UInt8])
}
