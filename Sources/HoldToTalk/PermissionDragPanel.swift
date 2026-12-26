import AppKit
import SwiftUI

/// A file drag lets the user add the exact running bundle without navigating
/// a file picker. System Settings still owns every grant.
@MainActor
final class PermissionDragPanel {
    static let shared = PermissionDragPanel()
    private var panel: NSPanel?
    private var monitor: Task<Void, Never>?

    func dismiss() {
        monitor?.cancel()
        monitor = nil
        panel?.orderOut(nil)
        panel = nil
    }

    func show() {
        dismiss()
        guard Bundle.main.bundleURL.pathExtension == "app",
              let screen = NSScreen.main else { return }
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 378, height: 114),
                            styleMask: [.nonactivatingPanel, .borderless], backing: .buffered, defer: false)
        panel.isReleasedWhenClosed = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.contentView = NSHostingView(rootView: PermissionDragCard { self.dismiss() })
        let area = screen.visibleFrame
        panel.setFrameOrigin(NSPoint(x: area.midX - panel.frame.width / 2, y: area.minY + 24))
        self.panel = panel
        monitor = Task { @MainActor in
            for _ in 0..<240 {
                do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
                if checkPostEventAccess() { break }
                if isSystemSettingsApplication(NSWorkspace.shared.frontmostApplication) {
                    if !panel.isVisible { panel.orderFrontRegardless() }
                } else if panel.isVisible {
                    break
                }
            }
            dismiss()
        }
    }
}

private struct PermissionDragCard: View {
    let close: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "arrow.up").foregroundStyle(Color.accentColor)
                Text("Drag the app into the list, then turn it on.")
                    .font(.callout.weight(.medium))
                Spacer()
                Button(action: close) { Image(systemName: "xmark.circle.fill") }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Close drag helper")
            }
            HStack(spacing: 10) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath))
                    .resizable().frame(width: 32, height: 32)
                Text("Hold To Talk").font(.headline)
                Spacer()
                Image(systemName: "hand.draw").foregroundStyle(.secondary)
            }
            .padding(8)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
            .onDrag { NSItemProvider(object: Bundle.main.bundleURL as NSURL) }
            .accessibilityHint("You can also use the plus button in System Settings and select Hold To Talk in Applications.")
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

@MainActor
func requestTypingAccess() -> PermissionRequestResult {
    let result = requestPostEventAccess()
    if result == .openedSettings { PermissionDragPanel.shared.show() }
    return result
}
