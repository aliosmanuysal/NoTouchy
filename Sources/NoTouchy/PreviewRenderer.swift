import AppKit
import SwiftUI

/// Renders the README screenshots offscreen. Nothing gets locked.
@MainActor
enum PreviewRenderer {
    static func render(to path: String) {
        _ = NSApplication.shared
        let dir = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let engine = LockEngine.shared

        save(ContentView(permissionOverride: true).environmentObject(engine),
             to: dir.appending(path: "main-window.png"))
        save(ContentView(permissionOverride: false).environmentObject(engine),
             to: dir.appending(path: "main-window-setup.png"))

        engine.setPreviewState(mode: .keyboard, absorbed: 1337, timeout: 0, remaining: 0)
        save(LockOverlayView(isPrimary: true).environmentObject(engine).frame(width: 1440, height: 900),
             to: dir.appending(path: "lock-keyboard.png"))

        engine.setPreviewState(mode: .everything, absorbed: 420, timeout: 60, remaining: 42, emergency: 0.45)
        save(LockOverlayView(isPrimary: true).environmentObject(engine).frame(width: 1440, height: 900),
             to: dir.appending(path: "lock-everything.png"))

    }

    private static func save<V: View>(_ view: V, to url: URL, scale: CGFloat = 2) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let image = renderer.cgImage,
              let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
            print("✗ could not render \(url.lastPathComponent)")
            return
        }
        do {
            try data.write(to: url)
            print("✓ \(url.path)")
        } catch {
            print("✗ \(url.lastPathComponent): \(error.localizedDescription)")
        }
    }
}
