import SwiftTUI

struct StyledDashboard: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Dashboard").bold()
                Spacer()
                Text("v1.0").dim()
            }
            .padding(EdgeInsets(top: 0, leading: 1, bottom: 0, trailing: 1))

            Divider()

            VStack(spacing: 0) {
                Text("Status: Running").foregroundColor(.green)
                Text("Errors: 0").dim()
            }
            .padding(1)
        }
        .border(.rounded)
    }
}

let app = Application(rootView: StyledDashboard())
app.run()
