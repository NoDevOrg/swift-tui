import Testing
@testable import SwiftTUI

private struct TestThemeKey: EnvironmentKey {
    static let defaultValue = "light"
}

@Suite("Environment Tests")
struct EnvironmentTests {
    @Test func defaultEnvironmentValue() {
        let env = EnvironmentValues()
        #expect(env.isEnabled == true)
        #expect(env.foregroundColor == nil)
    }

    @Test func setEnvironmentValue() {
        var env = EnvironmentValues()
        env.isEnabled = false
        #expect(env.isEnabled == false)
    }

    @Test func environmentModifierSetsValue() {
        var buffer = Buffer(width: 20, height: 1)
        var capturedValue = true

        // Create a view that reads the environment
        struct EnvReader: View {
            typealias Body = Never
            let capture: (Bool) -> Void

            func sizeThatFits(_ proposal: SizeProposal) -> Size2D {
                Size2D(width: 1, height: 1)
            }

            func render(into buffer: inout Buffer, region: Region, context: RenderContext) {
                capture(context.environmentValues.isEnabled)
            }
        }

        let view = EnvReader { capturedValue = $0 }
            .environment(\.isEnabled, false)

        let region = Region(row: 0, col: 0, width: 20, height: 1)
        let env = EnvironmentValues()
        RenderEnvironment.current = env
        view.render(into: &buffer, region: region, context: RenderContext(environmentValues: env))

        #expect(capturedValue == false)
    }

    @Test func customEnvironmentKey() {
        var env = EnvironmentValues()
        #expect(env[TestThemeKey.self] == "light")
        env[TestThemeKey.self] = "dark"
        #expect(env[TestThemeKey.self] == "dark")
    }
}
