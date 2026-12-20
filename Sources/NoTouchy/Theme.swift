import SwiftUI

enum Theme {
    static let cyan = Color(red: 0.20, green: 0.88, blue: 1.00)
    static let violet = Color(red: 0.56, green: 0.38, blue: 0.98)
    static let pink = Color(red: 1.00, green: 0.33, blue: 0.84)
    static let ink = Color(red: 0.016, green: 0.016, blue: 0.028)

    static let accent = LinearGradient(colors: [cyan, violet, pink],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)

    static func ring(_ angle: Double = 0) -> AngularGradient {
        AngularGradient(colors: [cyan, violet, pink, cyan], center: .center, angle: .degrees(angle))
    }
}

/// A little keyboard key, used in hints like "hold ⌘ + ⌘".
struct KeyCap: View {
    let label: String
    var tint: Color = .white

    init(_ label: String, tint: Color = .white) {
        self.label = label
        self.tint = tint
    }

    var body: some View {
        Text(label)
            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
            .foregroundStyle(tint.opacity(0.9))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(tint.opacity(0.09)))
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(tint.opacity(0.22), lineWidth: 1)
            )
    }
}

/// The app's mark: a gradient tile with bubbles.
struct AppGlyph: View {
    var size: CGFloat = 56

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
            .fill(Theme.accent)
            .overlay(
                Image(systemName: "bubbles.and.sparkles.fill")
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(.white)
            )
            .frame(width: size, height: size)
            .shadow(color: Theme.violet.opacity(0.45), radius: 14, y: 5)
    }
}

struct PulsingDot: View {
    var color: Color = Theme.cyan
    @State private var pulse = false

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 8, height: 8)
            .overlay(
                Circle()
                    .stroke(color, lineWidth: 2)
                    .scaleEffect(pulse ? 2.6 : 1)
                    .opacity(pulse ? 0 : 0.8)
            )
            .onAppear {
                withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { pulse = true }
            }
    }
}

/// Slight press-down feedback for custom buttons.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

func shortDuration(_ seconds: Int) -> String {
    if seconds == 0 { return "never" }
    if seconds < 60 { return "\(seconds)s" }
    if seconds % 60 == 0 { return "\(seconds / 60) min" }
    return "\(seconds / 60)m \(seconds % 60)s"
}

func clock(_ seconds: Int) -> String {
    String(format: "%d:%02d", seconds / 60, seconds % 60)
}
