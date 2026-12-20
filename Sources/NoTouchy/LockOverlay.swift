import AppKit
import Combine
import SwiftUI

/// Puts a full-screen "clean mode" window on every display while locked.
/// The windows are only the UI: the actual blocking happens in `LockEngine`'s event tap.
@MainActor
final class OverlayController {
    static let shared = OverlayController()

    private var windows: [NSWindow] = []
    private weak var engine: LockEngine?
    private var screenObserver: NSObjectProtocol?
    private var cursorHidden = false

    private init() {}

    func show(engine: LockEngine) {
        self.engine = engine
        buildWindows(fadeIn: true)

        NSApp.activate(ignoringOtherApps: true)
        windows.first?.makeKeyAndOrderFront(nil)
        NSApp.presentationOptions = [.hideDock, .hideMenuBar, .disableProcessSwitching,
                                     .disableHideApplication, .disableAppleMenu]
        if engine.mode == .everything, !cursorHidden {
            NSCursor.hide()
            cursorHidden = true
        }

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.buildWindows(fadeIn: false) }
        }
    }

    func hide() {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
        screenObserver = nil
        NSApp.presentationOptions = []
        if cursorHidden {
            NSCursor.unhide()
            cursorHidden = false
        }

        let closing = windows
        windows = []
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.25
            closing.forEach { $0.animator().alphaValue = 0 }
        }, completionHandler: {
            closing.forEach { $0.orderOut(nil) }
        })
    }

    private func buildWindows(fadeIn: Bool) {
        guard let engine else { return }
        windows.forEach { $0.orderOut(nil) }
        windows = []

        for (index, screen) in NSScreen.screens.enumerated() {
            let window = OverlayWindow(contentRect: screen.frame, styleMask: .borderless,
                                       backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.level = .screenSaver
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
            window.backgroundColor = .black
            window.isOpaque = true
            window.hasShadow = false
            window.animationBehavior = .none
            window.contentView = FirstMouseHostingView(
                rootView: LockOverlayView(isPrimary: index == 0).environmentObject(engine)
            )
            window.setFrame(screen.frame, display: false)
            window.alphaValue = fadeIn ? 0 : 1
            window.orderFrontRegardless()
            windows.append(window)
        }

        if fadeIn {
            let opening = windows
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.3
                opening.forEach { $0.animator().alphaValue = 1 }
            }
        }
    }
}

private final class OverlayWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

/// Lets the very first click land on the unlock button, even if NoTouchy wasn't the active app.
private final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

// MARK: - Overlay UI

struct LockOverlayView: View {
    @EnvironmentObject private var engine: LockEngine
    let isPrimary: Bool

    /// A white screen shows different smudges than a black one.
    @State private var lightScreen = false
    @State private var startedAt = Date()

    private var fg: Color { lightScreen ? .black : .white }

    private static let quips = [
        "go ahead, smash it.",
        "wipe like nobody's watching.",
        "your keys can't hurt anyone now.",
        "dust has left the chat.",
        "scrub-a-dub-dub.",
        "crumbs: evicted.",
        "spill-proof (emotionally).",
        "this is a no-typing zone.",
    ]

    var body: some View {
        ZStack {
            (lightScreen ? Color.white : Theme.ink)
                .ignoresSafeArea()
            if isPrimary {
                primary
            } else {
                secondary
            }
        }
        .animation(.easeInOut(duration: 0.35), value: lightScreen)
    }

    private var primary: some View {
        VStack(spacing: 0) {
            statusPill
                .padding(.top, 56)
            Spacer(minLength: 20)
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Theme.violet.opacity(lightScreen ? 0.12 : 0.22), .clear],
                                         center: .center, startRadius: 0, endRadius: 230))
                    .frame(width: 460, height: 460)
                RippleField(trigger: engine.smashes)
                counter
            }
            .frame(height: 320)
            quip
                .padding(.top, 4)
            Spacer(minLength: 20)
            unlockControl
            Spacer().frame(height: 40)
            emergencyHint
                .padding(.bottom, 44)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(fg)
        .overlay(alignment: .topTrailing) {
            if engine.mode == .keyboard {
                flipButton.padding(28)
            }
        }
    }

    private var secondary: some View {
        VStack(spacing: 6) {
            Text("NoTouchy")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.accent)
                .opacity(0.7)
            Text("clean mode")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(fg.opacity(0.35))
        }
    }

    private var statusPill: some View {
        HStack(spacing: 10) {
            PulsingDot()
            Text("CLEAN MODE")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .tracking(2)
            Text("·").opacity(0.4)
            Text(engine.mode == .keyboard ? "keyboard locked" : "keyboard + trackpad locked")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .opacity(0.7)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(Capsule().fill(fg.opacity(0.06)))
        .overlay(Capsule().strokeBorder(fg.opacity(0.1), lineWidth: 1))
    }

    private var counter: some View {
        VStack(spacing: 2) {
            Text("\(engine.absorbed)")
                .font(.system(size: 96, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.accent)
                .contentTransition(.numericText(value: Double(engine.absorbed)))
                .animation(.snappy(duration: 0.25), value: engine.absorbed)
            Text(engine.absorbed == 1 ? "key absorbed" : "keys absorbed")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .opacity(0.5)
        }
    }

    private var quip: some View {
        TimelineView(.periodic(from: startedAt, by: 4.5)) { context in
            let index = Int(context.date.timeIntervalSince(startedAt) / 4.5) % Self.quips.count
            Text(Self.quips[max(0, index)])
                .font(.system(size: 19, weight: .medium, design: .rounded))
                .opacity(0.7)
        }
    }

    @ViewBuilder
    private var unlockControl: some View {
        switch engine.mode {
        case .keyboard:
            VStack(spacing: 14) {
                HoldToUnlockButton(tint: fg) { engine.unlock(reason: .user) }
                Text(engine.timeout > 0
                     ? "press & hold with the trackpad · auto-unlock in \(clock(engine.remaining))"
                     : "press & hold with the trackpad")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .opacity(0.45)
            }
        case .everything:
            VStack(spacing: 14) {
                CountdownRing(remaining: engine.remaining, total: engine.timeout, tint: fg)
                Text("trackpad is locked too · sit back and wipe")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .opacity(0.45)
            }
        }
    }

    private var emergencyHint: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Text("emergency exit: hold")
                KeyCap("left ⌘", tint: fg)
                Text("+")
                KeyCap("right ⌘", tint: fg)
                Text("for 3 s")
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .opacity(engine.emergencyProgress > 0 ? 0.95 : 0.4)

            Capsule()
                .fill(fg.opacity(0.08))
                .frame(width: 240, height: 4)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: 240 * engine.emergencyProgress)
                }
                .opacity(engine.emergencyProgress > 0 ? 1 : 0)
        }
    }

    private var flipButton: some View {
        Button {
            lightScreen.toggle()
        } label: {
            Label(lightScreen ? "dark screen" : "light screen", systemImage: "circle.lefthalf.filled")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .padding(.horizontal, 12)
                .frame(height: 30)
                .background(Capsule().fill(fg.opacity(0.06)))
                .overlay(Capsule().strokeBorder(fg.opacity(0.12), lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle())
        .foregroundStyle(fg.opacity(0.7))
        .help("Flip the screen color to spot different smudges")
    }
}

/// Press and hold for `duration` seconds to fire. A quick tap or a wipe across the trackpad won't do it.
struct HoldToUnlockButton: View {
    var duration: Double = 1.5
    var tint: Color = .white
    let action: () -> Void

    @State private var progress: CGFloat = 0
    @State private var pressing = false

    var body: some View {
        ZStack {
            Circle().fill(tint.opacity(pressing ? 0.14 : 0.06))
            Circle().strokeBorder(tint.opacity(0.12), lineWidth: 6)
            Circle()
                .inset(by: 3)
                .trim(from: 0, to: progress)
                .stroke(Theme.ring(), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 6) {
                Image(systemName: pressing ? "lock.open.fill" : "lock.fill")
                    .font(.system(size: 26, weight: .bold))
                    .contentTransition(.symbolEffect(.replace))
                Text("hold to\nunlock")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .opacity(0.8)
            }
            .foregroundStyle(tint)
        }
        .frame(width: 128, height: 128)
        .scaleEffect(pressing ? 0.95 : 1)
        .animation(.snappy(duration: 0.2), value: pressing)
        .contentShape(Circle())
        .onLongPressGesture(minimumDuration: duration, maximumDistance: 40) {
            action()
        } onPressingChanged: { isPressing in
            pressing = isPressing
            withAnimation(isPressing ? .linear(duration: duration) : .easeOut(duration: 0.25)) {
                progress = isPressing ? 1 : 0
            }
        }
    }
}

struct CountdownRing: View {
    let remaining: Int
    let total: Int
    var tint: Color = .white

    var body: some View {
        let fraction = total > 0 ? CGFloat(remaining) / CGFloat(total) : 0
        ZStack {
            Circle().strokeBorder(tint.opacity(0.1), lineWidth: 6)
            Circle()
                .inset(by: 3)
                .trim(from: 0, to: fraction)
                .stroke(Theme.ring(), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: remaining)
            VStack(spacing: 2) {
                Text(clock(remaining))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy, value: remaining)
                Text("until unlock")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .opacity(0.5)
            }
            .foregroundStyle(tint)
        }
        .frame(width: 140, height: 140)
    }
}

/// One expanding ring per blocked key press.
struct RippleField: View {
    let trigger: PassthroughSubject<Void, Never>

    private struct Ripple: Identifiable {
        let id = UUID()
        let angle = Double.random(in: 0..<360)
    }

    @State private var ripples: [Ripple] = []

    var body: some View {
        ZStack {
            ForEach(ripples) { ripple in
                RippleRing(angle: ripple.angle)
            }
        }
        .allowsHitTesting(false)
        .onReceive(trigger) { _ in
            let ripple = Ripple()
            ripples.append(ripple)
            if ripples.count > 16 { ripples.removeFirst(ripples.count - 16) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                ripples.removeAll { $0.id == ripple.id }
            }
        }
    }
}

private struct RippleRing: View {
    let angle: Double
    @State private var expanded = false

    var body: some View {
        Circle()
            .strokeBorder(Theme.ring(angle), lineWidth: 3)
            .frame(width: 240, height: 240)
            .scaleEffect(expanded ? 2.3 : 0.75)
            .opacity(expanded ? 0 : 0.85)
            .onAppear {
                withAnimation(.easeOut(duration: 1.2)) { expanded = true }
            }
    }
}
