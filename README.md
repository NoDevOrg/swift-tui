# SwiftTUI

A SwiftUI-inspired terminal UI framework for Swift 6.3+. Zero dependencies.

![AgentChat example](example.png)

## Features

- **Declarative views** -- `View` protocol with `@ViewBuilder` (variadic generics)
- **Layout** -- `VStack`, `HStack`, `ZStack` with alignment and spacing
- **Styling** -- padding, borders, colors (16/256/RGB), bold, italic, underline
- **Reactivity** -- `@State`, `@Binding`, automatic re-rendering on change
- **Input** -- full ANSI key parsing, `TextField`, `Button`, `Toggle`
- **Focus** -- Tab/Shift-Tab navigation with focus ring
- **Scrolling** -- `ScrollView` with keyboard nav and scroll indicator
- **Environment** -- `@Environment` for propagating values down the view tree

## Quick Start

```swift
import SwiftTUI

struct Hello: View {
    @State var count = 0

    var body: some View {
        VStack {
            Text("Count: \(count)").bold()
            HStack {
                Button("-1") { count -= 1 }
                Button("+1") { count += 1 }
            }
        }
        .padding(1)
        .border(.rounded)
    }
}

let app = Application(rootView: Hello())
app.run()
```

## Examples

Run any example with `swift run <Name>`:

| Example | Description |
|---|---|
| `HelloWorld` | Styled text in alternate screen buffer |
| `StaticLayout` | VStack/HStack/Text/Spacer/Divider composition |
| `StyledLayout` | Borders, padding, colors, text decorations |
| `Counter` | Arrow keys increment/decrement with live updates |
| `FormDemo` | TextField, Toggle, Button with Tab navigation |
| `TodoApp` | Add/remove/scroll/toggle todo items |
| `AgentChat` | Coding agent chat UI with scrolling transcript |

## Requirements

- Swift 6.3+
- macOS 14+
