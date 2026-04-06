import SwiftTUI

enum Role {
    case user
    case assistant
}

struct Message {
    let role: Role
    let content: String
}

struct AgentChat: View {
    @State var messages: [Message] = [
        Message(role: .assistant, content: "Welcome! I'm a coding agent. Ask me anything about your codebase, or request changes. (This is a UI demo — responses are canned.)")
    ]
    @State var inputText = ""
    @State var responseIndex = 0

    let responses = [
        "I've analyzed your request. Let me search through the codebase for relevant files.",
        "I found 3 files that match. I'll make the changes now.",
        "Done! I've updated the code. Here's what I changed:\n- Modified the function signature\n- Added error handling\n- Updated the tests",
        "Let me think about that... I'd suggest refactoring this into smaller functions.",
        "I've read through the file. The issue is on line 42 — there's an off-by-one error in the loop bounds.",
        "Good question! The architecture uses a layered approach with clear separation of concerns.",
        "I'll run the tests to verify everything still works correctly.",
        "All 12 tests pass. The changes look good. Want me to commit?",
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Agent Chat").bold().foregroundColor(.cyan)
                Spacer()
                Text("demo").dim()
            }
            .frame(height: 1)
            .padding(EdgeInsets(top: 0, leading: 1, bottom: 0, trailing: 1))

            Divider()

            ScrollView {
                ForEach(0..<messages.count, id: \.self) { i in
                    HStack(spacing: 1) {
                        Text(messages[i].role == .user ? "you>" : "agent>")
                            .bold()
                            .foregroundColor(messages[i].role == .user ? .cyan : .green)
                        Text(messages[i].content)
                    }
                }
            }

            Divider()

            HStack(spacing: 1) {
                TextField("Ask anything...", text: $inputText)
                Button("Send") {
                    sendMessage()
                }
            }

            Text("Tab: navigate  Enter: send  Ctrl+C: quit").dim()
        }
        .padding(1)
        .border(.rounded)
        .onSubmit {
            sendMessage()
        }
    }

    func sendMessage() {
        guard !inputText.isEmpty else { return }
        messages.append(Message(role: .user, content: inputText))
        let response = responses[responseIndex % responses.count]
        messages.append(Message(role: .assistant, content: response))
        responseIndex += 1
        inputText = ""
    }
}

let app = Application(rootView: AgentChat())
app.run()
