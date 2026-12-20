import AppKit
import Combine
import CoreGraphics
import IOKit.pwr_mgt

/// What gets locked.
enum LockMode: String, CaseIterable, Identifiable {
    /// Keys are blocked, the trackpad stays usable so you can press & hold the unlock button.
    case keyboard
    /// Keys *and* trackpad/mouse are blocked. Unlocks itself when the timer runs out.
    case everything

    var id: String { rawValue }

    var title: String {
        switch self {
        case .keyboard: "Keyboard"
        case .everything: "Everything"
        }
    }

    var blurb: String {
        switch self {
        case .keyboard: "keys go numb, trackpad stays awake. press & hold the on-screen button to unlock."
        case .everything: "keys + trackpad both locked. unlocks itself when the timer's up."
        }
    }

    var symbol: String {
        switch self {
        case .keyboard: "keyboard"
        case .everything: "hand.raised.slash"
        }
    }

    /// Auto-unlock choices in seconds. `0` means "never" (only allowed in keyboard mode).
    var timeoutOptions: [Int] {
        switch self {
        case .keyboard: [0, 60, 120, 300]
        case .everything: [30, 60, 120, 300]
        }
    }

    var defaultTimeout: Int {
        switch self {
        case .keyboard: 0
        case .everything: 60
        }
    }
}

enum UnlockReason {
    case user, timer, emergency, system
}

/// Shared preference keys, used by both SwiftUI (`@AppStorage`) and the engine.
enum Prefs {
    static let modeKey = "lockMode"
    static let soundsKey = "sounds"
    static let lifetimeKey = "lifetimeAbsorbed"
    static func timeoutKey(_ mode: LockMode) -> String { "timeout.\(mode.rawValue)" }

    static var mode: LockMode {
        LockMode(rawValue: UserDefaults.standard.string(forKey: modeKey) ?? "") ?? .keyboard
    }

    static func timeout(for mode: LockMode) -> Int {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: timeoutKey(mode)) != nil else { return mode.defaultTimeout }
        let value = defaults.integer(forKey: timeoutKey(mode))
        return mode.timeoutOptions.contains(value) ? value : mode.defaultTimeout
    }

    static var soundsOn: Bool {
        UserDefaults.standard.object(forKey: soundsKey) as? Bool ?? true
    }

    static func addToLifetime(_ count: Int) {
        guard count > 0 else { return }
        let defaults = UserDefaults.standard
        defaults.set(defaults.integer(forKey: lifetimeKey) + count, forKey: lifetimeKey)
    }
}

/// Raw event type numbers. Some of these (system-defined, gestures) have no `CGEventType` case.
private enum EventKind {
    static let keyDown: UInt32 = 10
    static let keyUp: UInt32 = 11
    static let flagsChanged: UInt32 = 12
    /// NX_SYSDEFINED: media, volume, brightness and keyboard-backlight keys arrive as these.
    static let systemDefined: UInt32 = 14

    static let keyboard: [UInt32] = [keyDown, keyUp, flagsChanged, systemDefined]

    /// Clicks, moves, drags, scrolls, tablet, plus trackpad gestures (rotate, begin/end gesture,
    /// gesture, magnify, swipe, smart magnify, quick look, pressure, direct touch).
    static let pointer: Set<UInt32> = [1, 2, 3, 4, 5, 6, 7, 22, 23, 24, 25, 26, 27,
                                       18, 19, 20, 29, 30, 31, 32, 33, 34, 37]

    static func mask<S: Sequence>(_ types: S) -> CGEventMask where S.Element == UInt32 {
        types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << CGEventMask($1)) }
    }
}

/// Device-dependent modifier bits (IOLLEvent.h). They tell left and right keys apart.
private enum DeviceModifier {
    static let leftCommand: UInt64 = 0x0000_0008
    static let rightCommand: UInt64 = 0x0000_0010
    /// Left/right control, shift, command, option.
    static let all: UInt64 = 0x0000_207F
}

private enum KeyCode {
    static let leftCommand: CGKeyCode = 55
    static let rightCommand: CGKeyCode = 54
}

/// The heart of NoTouchy: a CGEventTap that swallows input while cleaning mode is on.
///
/// Safety notes:
/// - The tap lives inside this process. If NoTouchy crashes or is killed, macOS removes the tap
///   and the keyboard works again immediately.
/// - Holding BOTH ⌘ keys (and nothing else) for 3 seconds always unlocks.
/// - "Everything" mode always has a timer.
@MainActor
final class LockEngine: ObservableObject {
    static let shared = LockEngine()
    static let emergencyHold: TimeInterval = 3

    @Published private(set) var isLocked = false
    @Published private(set) var mode: LockMode = .keyboard
    @Published private(set) var absorbed = 0
    @Published private(set) var timeout = 0
    @Published private(set) var remaining = 0
    @Published private(set) var emergencyProgress: Double = 0
    @Published var lastError: String?

    /// Fires once per blocked key press. The overlay turns these into ripples.
    let smashes = PassthroughSubject<Void, Never>()

    private var tap: CFMachPort?
    private var tapSource: CFRunLoopSource?
    private var armTimer: Timer?
    private var countdownTimer: Timer?
    private var emergencyTimer: Timer?
    private var deadline: Date?
    private var emergencyStart: Date?
    private var keysDown = Set<Int64>()
    private var lastModifierCount = 0
    private var lastCapsLock = false
    private var capsLockAtStart: Bool?
    private var sleepAssertion: IOPMAssertionID = 0
    private var cursorFrozen = false

    private init() {}

    // MARK: Lock / unlock

    func lock(mode: LockMode, timeout: Int) {
        guard !isLocked else { return }
        lastError = nil

        guard Permissions.isTrusted else {
            lastError = "NoTouchy needs Accessibility access first. Hit “Grant access”, flip the switch, then try again."
            Permissions.request()
            return
        }

        self.mode = mode
        self.timeout = mode == .everything ? max(timeout, 10) : max(timeout, 0)
        absorbed = 0
        emergencyProgress = 0
        keysDown.removeAll()
        isLocked = true

        OverlayController.shared.show(engine: self)
        Sound.play("Pop")
        if self.timeout > 0 { startCountdown() }

        // If the lock was started with a shortcut (⌃⌥⌘L), wait for those keys to come up before
        // blocking. Otherwise their key-up events would be eaten and macOS would think they're stuck.
        let started = Date()
        let timer = Timer(timeInterval: 0.05, repeats: true) { [weak self] timer in
            MainActor.assumeIsolated {
                guard let self else { timer.invalidate(); return }
                let held = CGEventSource.flagsState(.hidSystemState)
                    .intersection([.maskCommand, .maskShift, .maskControl, .maskAlternate])
                if held.isEmpty || Date().timeIntervalSince(started) > 2 {
                    timer.invalidate()
                    self.armTimer = nil
                    self.arm()
                }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        armTimer = timer
    }

    func unlock(reason: UnlockReason = .user) {
        guard isLocked else { return }

        armTimer?.invalidate()
        armTimer = nil
        countdownTimer?.invalidate()
        countdownTimer = nil
        deadline = nil
        cancelEmergency()
        removeTap()

        if cursorFrozen {
            CGAssociateMouseAndMouseCursorPosition(1)
            cursorFrozen = false
        }
        // Caps Lock toggles in hardware even when its event is swallowed, so put it back.
        if let wasOn = capsLockAtStart, CapsLock.isOn != wasOn {
            CapsLock.set(wasOn)
        }
        capsLockAtStart = nil
        allowSleep()

        Prefs.addToLifetime(absorbed)
        isLocked = false
        OverlayController.shared.hide()
        if reason != .system { Sound.play("Glass") }
    }

    private func arm() {
        guard isLocked else { return }
        guard installTap() else {
            unlock(reason: .system)
            lastError = "Couldn't start the key blocker. Check that NoTouchy is allowed in System Settings → Privacy & Security → Accessibility."
            return
        }
        capsLockAtStart = CapsLock.isOn
        let flags = CGEventSource.flagsState(.hidSystemState)
        lastModifierCount = Self.modifierCount(flags)
        lastCapsLock = flags.contains(.maskAlphaShift)

        if mode == .everything {
            CGAssociateMouseAndMouseCursorPosition(0)
            cursorFrozen = true
        }
        preventSleep()
    }

    // MARK: Event tap

    private func installTap() -> Bool {
        var types = Set(EventKind.keyboard)
        if mode == .everything { types.formUnion(EventKind.pointer) }
        let mask = EventKind.mask(types)
        let me = Unmanaged.passUnretained(self).toOpaque()

        // The HID tap sits closest to the hardware; fall back to the session tap if it isn't allowed.
        let created = CGEvent.tapCreate(tap: .cghidEventTap, place: .headInsertEventTap,
                                        options: .defaultTap, eventsOfInterest: mask,
                                        callback: noTouchyTapCallback, userInfo: me)
            ?? CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                 options: .defaultTap, eventsOfInterest: mask,
                                 callback: noTouchyTapCallback, userInfo: me)
        guard let created else { return false }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: created, enable: true)
        tap = created
        tapSource = source
        return true
    }

    private func removeTap() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let tapSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), tapSource, .commonModes)
        }
        tap = nil
        tapSource = nil
    }

    /// Called for every event the tap sees. Returns `true` to swallow it.
    fileprivate func shouldBlock(type: CGEventType, event: CGEvent) -> Bool {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            // macOS switches taps off if they ever stall. Switch it straight back on.
            if isLocked, let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return false
        }
        guard isLocked else { return false }

        switch type.rawValue {
        case EventKind.keyDown:
            keysDown.insert(event.getIntegerValueField(.keyboardEventKeycode))
            if event.getIntegerValueField(.keyboardEventAutorepeat) == 0 { smash() }
            cancelEmergency()
            return true

        case EventKind.keyUp:
            keysDown.remove(event.getIntegerValueField(.keyboardEventKeycode))
            checkEmergency(event.flags)
            return true

        case EventKind.flagsChanged:
            let flags = event.flags
            let count = Self.modifierCount(flags)
            let caps = flags.contains(.maskAlphaShift)
            if count > lastModifierCount || caps != lastCapsLock { smash() }
            lastModifierCount = count
            lastCapsLock = caps
            checkEmergency(flags)
            return true

        case EventKind.systemDefined:
            let aux = Self.auxKeyState(event)
            if aux.isAuxKey {
                if aux.isDown { smash() }
                return true
            }
            // Other system-defined events (e.g. extra mouse button info) only matter in full lock.
            return mode == .everything

        default:
            return mode == .everything && EventKind.pointer.contains(type.rawValue)
        }
    }

    private func smash() {
        absorbed += 1
        smashes.send(())
    }

    private static func modifierCount(_ flags: CGEventFlags) -> Int {
        (flags.rawValue & DeviceModifier.all).nonzeroBitCount + (flags.contains(.maskSecondaryFn) ? 1 : 0)
    }

    /// Media / volume / brightness keys are system-defined events with subtype 8.
    private static func auxKeyState(_ event: CGEvent) -> (isAuxKey: Bool, isDown: Bool) {
        guard let ns = NSEvent(cgEvent: event), ns.type == .systemDefined, ns.subtype.rawValue == 8 else {
            return (false, false)
        }
        let state = (ns.data1 & 0x0000_FF00) >> 8
        return (true, state == 0x0A)
    }

    // MARK: Emergency exit (hold left ⌘ + right ⌘)

    private func checkEmergency(_ flags: CGEventFlags) {
        let raw = flags.rawValue
        let bothCommands = raw & DeviceModifier.leftCommand != 0 && raw & DeviceModifier.rightCommand != 0
        let otherModifiers = !flags.intersection([.maskShift, .maskControl, .maskAlternate]).isEmpty
        // Drop keys whose key-up we may have missed.
        keysDown = keysDown.filter { CGEventSource.keyState(.hidSystemState, key: CGKeyCode(truncatingIfNeeded: $0)) }

        if bothCommands && !otherModifiers && keysDown.isEmpty {
            beginEmergency()
        } else {
            cancelEmergency()
        }
    }

    private func beginEmergency() {
        guard emergencyTimer == nil else { return }
        emergencyStart = Date()
        let timer = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tickEmergency() }
        }
        RunLoop.main.add(timer, forMode: .common)
        emergencyTimer = timer
    }

    private func tickEmergency() {
        guard let start = emergencyStart else { return }
        let stillHeld = CGEventSource.keyState(.hidSystemState, key: KeyCode.leftCommand)
            && CGEventSource.keyState(.hidSystemState, key: KeyCode.rightCommand)
        guard stillHeld else { cancelEmergency(); return }

        let progress = min(1, Date().timeIntervalSince(start) / Self.emergencyHold)
        emergencyProgress = progress
        if progress >= 1 { unlock(reason: .emergency) }
    }

    private func cancelEmergency() {
        emergencyTimer?.invalidate()
        emergencyTimer = nil
        emergencyStart = nil
        if emergencyProgress != 0 { emergencyProgress = 0 }
    }

    // MARK: Countdown

    private func startCountdown() {
        deadline = Date().addingTimeInterval(TimeInterval(timeout))
        remaining = timeout
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tickCountdown() }
        }
        RunLoop.main.add(timer, forMode: .common)
        countdownTimer = timer
    }

    private func tickCountdown() {
        guard let deadline else { return }
        let left = deadline.timeIntervalSinceNow
        let seconds = max(0, Int(left.rounded(.up)))
        if seconds != remaining { remaining = seconds }
        if left <= 0 { unlock(reason: .timer) }
    }

    // MARK: Display sleep

    private func preventSleep() {
        guard sleepAssertion == 0 else { return }
        IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                    IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                    "NoTouchy clean mode" as CFString,
                                    &sleepAssertion)
    }

    private func allowSleep() {
        guard sleepAssertion != 0 else { return }
        IOPMAssertionRelease(sleepAssertion)
        sleepAssertion = 0
    }

    // MARK: Screenshots

    /// Puts fake state in place so the README screenshots can be rendered without locking anything.
    func setPreviewState(mode: LockMode, absorbed: Int, timeout: Int, remaining: Int, emergency: Double = 0) {
        self.mode = mode
        self.absorbed = absorbed
        self.timeout = timeout
        self.remaining = remaining
        self.emergencyProgress = emergency
    }
}

/// C callback for the event tap. It runs on the main run loop, where the tap's source was added.
private func noTouchyTapCallback(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent,
                                 refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    guard let refcon else { return Unmanaged.passUnretained(event) }
    let engine = Unmanaged<LockEngine>.fromOpaque(refcon).takeUnretainedValue()
    let block = MainActor.assumeIsolated { engine.shouldBlock(type: type, event: event) }
    return block ? nil : Unmanaged.passUnretained(event)
}

enum Sound {
    static func play(_ name: String) {
        guard Prefs.soundsOn else { return }
        NSSound(named: NSSound.Name(name))?.play()
    }
}
