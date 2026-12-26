import AppKit

/// Remember identity only. Never read titles, field values or selected text.
struct DictationFocus {
    let window: AXUIElement?
    let field: AXUIElement?

    static func capture(pid: pid_t) -> Self {
        guard AXIsProcessTrusted() else { return Self(window: nil, field: nil) }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.1)
        func element(_ attribute: String) -> AXUIElement? {
            var value: CFTypeRef?
            guard AXUIElementCopyAttributeValue(app, attribute as CFString, &value) == .success,
                  let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
            return (value as! AXUIElement) // CF type checked above.
        }
        return Self(window: element(kAXFocusedWindowAttribute), field: element(kAXFocusedUIElementAttribute))
    }

    // PostEvent-only clients retain the existing process and bundle checks.
    func matches(_ current: Self) -> Bool {
        if let window, current.window != window { return false }
        if let field, current.field != field { return false }
        return true
    }

    var subrole: String? {
        guard let field else { return nil }
        AXUIElementSetMessagingTimeout(field, 0.1)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(field, kAXSubroleAttribute as CFString, &value) == .success else {
            return nil
        }
        return value as? String
    }
}
