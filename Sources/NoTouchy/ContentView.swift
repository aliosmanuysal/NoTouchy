import SwiftUI

/// The main window: pick a mode, pick a timer, start cleaning.
struct ContentView: View {
    @EnvironmentObject private var engine: LockEngine
    @StateObject private var permission: PermissionWatcher

    @AppStorage(Prefs.modeKey) private var modeRaw = LockMode.keyboard.rawValue
    @AppStorage(Prefs.timeoutKey(.keyboard)) private var keyboardTimeout = LockMode.keyboard.defaultTimeout
    @AppStorage(Prefs.timeoutKey(.everything)) private var everythingTimeout = LockMode.everything.defaultTimeout
    @AppStorage(Prefs.lifetimeKey) private var lifetime = 0
    @AppStorage(Prefs.soundsKey) private var sounds = true

    init(permissionOverride: Bool? = nil) {
        _permission = StateObject(wrappedValue: PermissionWatcher(override: permissionOverride))
    }

    private var mode: LockMode { LockMode(rawValue: modeRaw) ?? .keyboard }

    private var timeout: Binding<Int> {
        mode == .keyboard ? $keyboardTimeout : $everythingTimeout
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            header
            if !permission.trusted {
                PermissionCard { permission.request() }
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            modeSection
            timeoutSection
            startSection
            footer
        }
        .padding(.horizontal, 28)
        .padding(.top, 40)
        .padding(.bottom, 24)
        .frame(width: 480)
        .background(Backdrop())
        .preferredColorScheme(.dark)
        .animation(.snappy, value: permission.trusted)
        .animation(.snappy, value: modeRaw)
    }

    // MARK: Sections

    private var header: some View {
        HStack(spacing: 14) {
            AppGlyph(size: 56)
            VStack(alignment: .leading, spacing: 1) {
                Text("NoTouchy")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.accent)
                Text("clean your mac without it freaking out.")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
    }

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("what should go numb?")
            HStack(spacing: 12) {
                ForEach(LockMode.allCases) { option in
                    ModeCard(mode: option, selected: option == mode) { modeRaw = option.rawValue }
                }
            }
        }
    }

    private var timeoutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(mode == .keyboard ? "auto-unlock" : "unlock after")
            HStack(spacing: 8) {
                ForEach(mode.timeoutOptions, id: \.self) { option in
                    ChoicePill(label: shortDuration(option), selected: timeout.wrappedValue == option) {
                        timeout.wrappedValue = option
                    }
                }
            }
        }
    }

    private var startSection: some View {
        VStack(spacing: 12) {
            Button {
                engine.lock(mode: mode, timeout: timeout.wrappedValue)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                    Text("Start cleaning")
                }
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Capsule().fill(Theme.accent))
                .overlay(Capsule().strokeBorder(.white.opacity(0.25), lineWidth: 1))
                .shadow(color: Theme.violet.opacity(0.55), radius: 20, y: 8)
                .contentShape(Capsule())
            }
            .buttonStyle(PressableStyle())
            .keyboardShortcut(.defaultAction)

            HStack(spacing: 6) {
                Text("or press")
                KeyCap("⌃ ⌥ ⌘ L")
                Text("from anywhere")
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.5))
            .frame(maxWidth: .infinity)

            if let error = engine.lastError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(red: 1, green: 0.55, blue: 0.45))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 12) {
            Rectangle().fill(.white.opacity(0.08)).frame(height: 1)

            HStack(spacing: 6) {
                Image(systemName: "lifepreserver")
                    .foregroundStyle(Theme.cyan)
                Text("emergency exit: hold")
                KeyCap("left ⌘")
                Text("+")
                KeyCap("right ⌘")
                Text("for 3 s")
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.65))

            HStack {
                Text("🫧 \(lifetime.formatted()) keys absorbed all-time")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                Spacer()
                Button {
                    sounds.toggle()
                } label: {
                    Image(systemName: sounds ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: 28, height: 22)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(sounds ? "Sounds on" : "Sounds off")
            }
        }
    }
}

// MARK: - Pieces

private struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .tracking(1.4)
            .foregroundStyle(.white.opacity(0.45))
    }
}

private struct ModeCard: View {
    let mode: LockMode
    let selected: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Image(systemName: mode.symbol)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(selected ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(.white.opacity(0.7)))
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 16))
                        .foregroundStyle(selected ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(.white.opacity(0.22)))
                }
                .frame(height: 26)
                Text(mode.title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(mode.blurb)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 142, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.white.opacity(selected ? 0.09 : hovering ? 0.06 : 0.035))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(selected ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(.white.opacity(0.08)),
                                  lineWidth: selected ? 1.5 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .onHover { hovering = $0 }
    }
}

private struct ChoicePill: View {
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(selected ? 1 : 0.65))
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(Capsule().fill(.white.opacity(selected ? 0.13 : 0.04)))
                .overlay(
                    Capsule().strokeBorder(selected ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(.white.opacity(0.08)),
                                           lineWidth: selected ? 1.5 : 1)
                )
                .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle())
    }
}

private struct PermissionCard: View {
    let action: () -> Void
    private let amber = Color(red: 1.0, green: 0.72, blue: 0.28)

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 22))
                .foregroundStyle(amber)
            VStack(alignment: .leading, spacing: 6) {
                Text("one-time setup")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("NoTouchy needs Accessibility access to block keys. Turn it on in System Settings → Privacy & Security → Accessibility.")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: action) {
                    Text("Grant access")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 14)
                        .frame(height: 28)
                        .background(Capsule().fill(amber))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressableStyle())
                .padding(.top, 2)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(amber.opacity(0.1)))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(amber.opacity(0.35), lineWidth: 1))
    }
}

private struct Backdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.10, green: 0.06, blue: 0.21),
                                    Color(red: 0.02, green: 0.02, blue: 0.05)],
                           startPoint: .top, endPoint: .bottom)
            Circle()
                .fill(Theme.cyan.opacity(0.22))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: 190, y: -280)
            Circle()
                .fill(Theme.pink.opacity(0.16))
                .frame(width: 320, height: 320)
                .blur(radius: 100)
                .offset(x: -210, y: 300)
        }
        .clipped()
        .ignoresSafeArea()
    }
}
