import Carbon.HIToolbox
import SwiftUI

@main
enum Launcher {
    @MainActor
    static func main() {
        let args = CommandLine.arguments
        // `NoTouchy --render-previews <dir>` writes the README screenshots and exits.
        if let index = args.firstIndex(of: "--render-previews") {
            let dir = index + 1 < args.count ? args[index + 1] : "docs"
            PreviewRenderer.render(to: dir)
            return
        }
        NoTouchyApp.main()
    }
}

struct NoTouchyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @ObservedObject private var engine = LockEngine.shared

    var body: some Scene {
        Window("NoTouchy", id: "main") {
            ContentView()
                .environmentObject(engine)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)

        MenuBarExtra {
            MenuBarContent()
                .environmentObject(engine)
        } label: {
            Image(systemName: engine.isLocked ? "lock.fill" : "bubbles.and.sparkles")
        }
    }
}

private struct MenuBarContent: View {
    @EnvironmentObject private var engine: LockEngine
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        if engine.isLocked {
            Button("Unlock") { engine.unlock(reason: .user) }
        } else {
            Button("Lock Keyboard") {
                engine.lock(mode: .keyboard, timeout: Prefs.timeout(for: .keyboard))
            }
            Button("Lock Everything (\(shortDuration(Prefs.timeout(for: .everything))))") {
                engine.lock(mode: .everything, timeout: Prefs.timeout(for: .everything))
            }
        }
        Divider()
        Button("Open NoTouchy…") {
            openWindow(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }
        Button("Quit NoTouchy") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var hotKey: HotKey?
    private var signalSources: [DispatchSourceSignal] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        // ⌃⌥⌘L starts cleaning with whatever mode was last picked.
        hotKey = HotKey(keyCode: kVK_ANSI_L, modifiers: controlKey | optionKey | cmdKey) {
            let mode = Prefs.mode
            LockEngine.shared.lock(mode: mode, timeout: Prefs.timeout(for: mode))
        }

        // If someone kills us from a terminal, let go of everything on the way out.
        for sig in [SIGINT, SIGTERM, SIGHUP] {
            signal(sig, SIG_IGN)
            let source = DispatchSource.makeSignalSource(signal: sig, queue: .main)
            source.setEventHandler {
                MainActor.assumeIsolated { LockEngine.shared.unlock(reason: .system) }
                exit(0)
            }
            source.resume()
            signalSources.append(source)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        LockEngine.shared.unlock(reason: .system)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false // keep living in the menu bar
    }
}
