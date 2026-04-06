import SwiftTUI

struct RegistrationForm: View {
    @State var name = ""
    @State var email = ""
    @State var acceptTerms = false
    @State var submitted = false

    var body: some View {
        VStack(spacing: 1) {
            Text("User Registration").bold()
            Divider()
            HStack {
                Text("Name:  ")
                TextField("Enter name", text: $name)
            }
            HStack {
                Text("Email: ")
                TextField("Enter email", text: $email)
            }
            Toggle("Accept terms", isOn: $acceptTerms)
            HStack(spacing: 2) {
                Button("Submit") {
                    submitted = true
                }
                Button("Cancel") {
                    name = ""
                    email = ""
                    acceptTerms = false
                    submitted = false
                }
            }
            if submitted {
                Divider()
                Text("Submitted: \(name), \(email)")
                    .foregroundColor(.green)
            }
            Spacer()
            Text("Tab to navigate, Ctrl+C to quit").dim()
        }
        .padding(1)
        .border(.rounded)
    }
}

let app = Application(rootView: RegistrationForm())
app.run()
