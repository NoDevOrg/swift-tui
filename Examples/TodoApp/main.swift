import SwiftTUI
import Foundation

struct TodoItem: Identifiable {
    let id = UUID()
    var title: String
    var isDone: Bool = false
}

struct TodoApp: View {
    @State var items: [TodoItem] = [
        TodoItem(title: "Buy groceries"),
        TodoItem(title: "Write tests"),
        TodoItem(title: "Ship feature"),
    ]
    @State var newText = ""

    var body: some View {
        VStack(spacing: 1) {
            Text("Todos").bold()
            Divider()
            ScrollView {
                ForEach(0..<items.count, id: \.self) { i in
                    Toggle(items[i].title, isOn: Binding(
                        get: { items[i].isDone },
                        set: { items[i].isDone = $0 }
                    ))
                }
            }
            Divider()
            HStack(spacing: 1) {
                TextField("New todo", text: $newText)
                Button("Add") {
                    if !newText.isEmpty {
                        items.append(TodoItem(title: newText))
                        newText = ""
                    }
                }
                Button("Clear Done") {
                    items.removeAll { $0.isDone }
                }
            }
            Text("Tab: navigate  Ctrl+C: quit").dim()
        }
        .padding(1)
        .border(.rounded)
    }
}

let app = Application(rootView: TodoApp())
app.run()
