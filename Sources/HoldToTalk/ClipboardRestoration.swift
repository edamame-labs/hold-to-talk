import AppKit

/// A newer paste must never save the previous transient transcript as the
/// user's clipboard. Restore the previous snapshot before taking another.
@MainActor
final class ClipboardRestoration {
    static let shared = ClipboardRestoration(pasteboard: .general)
    private let pasteboard: NSPasteboard
    private var pending: Task<Void, Never>?
    private var restore: (() -> Void)?

    init(pasteboard: NSPasteboard) {
        self.pasteboard = pasteboard
    }

    func restoreIfUnchanged() {
        pending?.cancel()
        pending = nil
        restore?()
        restore = nil
    }

    func stage(_ text: String, canWrite: () -> Bool) -> Bool {
        restoreIfUnchanged()
        let original = pasteboard.changeCount
        var saved: [NSPasteboardItem] = []
        for item in pasteboard.pasteboardItems ?? [] {
            let copy = NSPasteboardItem()
            for type in item.types {
                guard let data = item.data(forType: type), copy.setData(data, forType: type) else { return false }
            }
            saved.append(copy)
        }
        guard canWrite(), pasteboard.changeCount == original else { return false }
        pasteboard.clearContents()
        let written = pasteboard.setString(text, forType: .string)
        let count = pasteboard.changeCount
        restore = { [pasteboard] in
            guard pasteboard.changeCount == count else { return }
            pasteboard.clearContents()
            if !saved.isEmpty { pasteboard.writeObjects(saved) }
        }
        guard written else {
            restoreIfUnchanged()
            return false
        }
        pending = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
            guard !Task.isCancelled else { return }
            self?.restoreIfUnchanged()
        }
        return true
    }
}
