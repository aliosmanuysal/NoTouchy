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

        // Social preview / README hero. Uses the icon and the main window rendered above.
        let banner = Banner(icon: NSImage(contentsOf: dir.appending(path: "icon.png")),
                            window: NSImage(contentsOf: dir.appending(path: "main-window.png")))
        save(banner, to: dir.appending(path: "banner.png"), scale: 1)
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

/// 1280×640 image for the README header and GitHub's social preview.
private struct Banner: View {
    let icon: NSImage?
    let window: NSImage?

    var body: some View {
        ZStack {
            Theme.ink
            Circle()
                .fill(Theme.violet.opacity(0.38))
                .frame(width: 720, height: 720)
                .blur(radius: 170)
                .offset(x: 380, y: -140)
            Circle()
                .fill(Theme.cyan.opacity(0.22))
                .frame(width: 520, height: 520)
                .blur(radius: 150)
                .offset(x: -480, y: 270)

            HStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 14) {
                    if let icon {
                        Image(nsImage: icon)
                            .resizable()
                            .frame(width: 168, height: 168)
                            .padding(.leading, -20)
                    }
                    Text("NoTouchy")
                        .font(.system(size: 96, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.accent)
                    Text("clean your mac without it freaking out.")
                        .font(.system(size: 30, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.78))
                    HStack(spacing: 10) {
                        chip("free")
                        chip("open source")
                        chip("macOS 14+")
                    }
                    .padding(.top, 10)
                }
                Spacer(minLength: 0)
                if let window {
                    Image(nsImage: window)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 540)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .strokeBorder(.white.opacity(0.14), lineWidth: 1.5)
                        )
                        .shadow(color: .black.opacity(0.6), radius: 40, y: 20)
                        .rotationEffect(.degrees(4))
                }
            }
            .padding(.horizontal, 84)
        }
        .frame(width: 1280, height: 640)
        .clipped()
    }

    private func chip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 20, weight: .bold, design: .rounded))
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 16)
            .frame(height: 38)
            .background(Capsule().fill(.white.opacity(0.08)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 1))
    }
}
