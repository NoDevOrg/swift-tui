import SwiftTUI

let app = Application { buffer in
    let text = "Hello, World!"
    let subtitle = "Press q to quit"
    let style = Style(foreground: .green, bold: true)
    let subtitleStyle = Style(foreground: .brightBlack)

    // Center horizontally and vertically
    let textX = max(0, (buffer.width - DisplayWidth.of(text)) / 2)
    let subtitleX = max(0, (buffer.width - DisplayWidth.of(subtitle)) / 2)
    let centerY = buffer.height / 2

    buffer.write(x: textX, y: centerY, string: text, style: style)
    buffer.write(x: subtitleX, y: centerY + 1, string: subtitle, style: subtitleStyle)
}

app.run()
