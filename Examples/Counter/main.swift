import SwiftTUI

struct Counter: View {
    @State var count = 0

    var body: some View {
        VStack(spacing: 1) {
            Spacer()
            Text("Count: \(count)")
                .bold()
                .foregroundColor(.green)
                .frame(width: 30, alignment: .center)
            Text("↑/↓ to change, Ctrl+C to quit")
                .dim()
                .frame(width: 30, alignment: .center)
            Spacer()
        }
        .onKeyPress { key in
            if key == .up { count += 1 }
            if key == .down { count -= 1 }
        }
    }
}

let app = Application(rootView: Counter())
app.run()
