import SwiftTUI

struct Dashboard: View {
    var body: some View {
        VStack(spacing: 1) {
            Text("Dashboard", style: Style(foreground: .green, bold: true))
            Divider()
            Text("Status: Running", style: Style(foreground: .green))
            Text("Uptime: 42 min")
            Spacer()
            HStack {
                Text("Left Column", style: Style(foreground: .cyan))
                Spacer()
                Text("Right Column", style: Style(foreground: .yellow))
            }
            Spacer()
            Text("Press q to quit", style: Style(foreground: .brightBlack))
        }
    }
}

let app = Application(rootView: Dashboard())
app.run()
