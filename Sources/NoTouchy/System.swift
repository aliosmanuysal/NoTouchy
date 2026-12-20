import AppKit
import ApplicationServices
import Carbon.HIToolbox
import IOKit
import IOKit.hidsystem

/// Accessibility permission: needed to block keys with an event tap.
enum Permissions {
    static var isTrusted: Bool { AXIsProcessTrusted() }

    /// Shows the system prompt (which also adds NoTouchy to the list) and opens the right settings pane.
    static func request() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}

/// Watches the permission so the UI updates the moment the switch is flipped in System Settings.
@MainActor
final class PermissionWatcher: ObservableObject {
    @Published private(set) var trusted: Bool
    private var timer: Timer?

    init(override: Bool? = nil) {
        trusted = override ?? Permissions.isTrusted
        guard override == nil else { return }
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let now = Permissions.isTrusted
                if now != self.trusted { self.trusted = now }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func request() { Permissions.request() }
}

/// Caps Lock keeps toggling in hardware even when its key event is swallowed.
/// NoTouchy remembers the state at lock time and restores it afterwards.
enum CapsLock {
    static var isOn: Bool {
        CGEventSource.flagsState(.hidSystemState).contains(.maskAlphaShift)
    }

    static func set(_ on: Bool) {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(kIOHIDSystemClass))
        guard service != IO_OBJECT_NULL else { return }
        defer { IOObjectRelease(service) }

        var connect: io_connect_t = 0
        guard IOServiceOpen(service, mach_task_self_, UInt32(kIOHIDParamConnectType), &connect) == KERN_SUCCESS else { return }
        defer { IOServiceClose(connect) }
        IOHIDSetModifierLockState(connect, Int32(kIOHIDCapsLockState), on)
    }
}

/// A system-wide shortcut via Carbon. Needs no permission at all.
@MainActor
final class HotKey {
    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private let action: () -> Void

    init?(keyCode: Int, modifiers: Int, action: @escaping () -> Void) {
        self.action = action
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let me = Unmanaged.passUnretained(self).toOpaque()
        guard InstallEventHandler(GetApplicationEventTarget(), hotKeyHandler, 1, &spec, me, &handlerRef) == noErr else {
            return nil
        }
        let id = EventHotKeyID(signature: OSType(0x4E54_4348), id: 1) // 'NTCH'
        guard RegisterEventHotKey(UInt32(keyCode), UInt32(modifiers), id, GetApplicationEventTarget(), 0, &hotKeyRef) == noErr else {
            RemoveEventHandler(handlerRef)
            return nil
        }
    }

    fileprivate func fire() { action() }
}

private func hotKeyHandler(_ next: EventHandlerCallRef?, _ event: EventRef?, _ userData: UnsafeMutableRawPointer?) -> OSStatus {
    guard let userData else { return OSStatus(eventNotHandledErr) }
    let hotKey = Unmanaged<HotKey>.fromOpaque(userData).takeUnretainedValue()
    MainActor.assumeIsolated { hotKey.fire() }
    return noErr
}
