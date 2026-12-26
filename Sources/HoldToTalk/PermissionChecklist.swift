import AppKit
import AVFoundation
import SwiftUI

enum PermissionRequirement: CaseIterable, Identifiable {
    case microphone, keyboardAccess

    var id: Self { self }

    var title: String {
        switch self {
        case .microphone: return "Microphone"
        case .keyboardAccess:
            if #available(macOS 27, *) { return "Device Control and Data Access" }
            return "Accessibility"
        }
    }
}

struct PermissionChecklistState: Equatable {
    let microphone: Bool
    let keyboard: Bool
    let afterUpdate: Bool

    var next: PermissionRequirement? {
        if !microphone { return .microphone }
        return keyboard ? nil : .keyboardAccess
    }

    var repairKeyboard: Bool { afterUpdate && !keyboard }

    func granted(_ item: PermissionRequirement) -> Bool {
        item == .microphone ? microphone : keyboard
    }
}

struct PermissionChecklist: View {
    let state: PermissionChecklistState
    let waiting: Bool
    let keyboardPrompted: Bool
    let request: (PermissionRequirement) -> Void

    var body: some View {
        VStack(spacing: 12) {
            ForEach(PermissionRequirement.allCases) { item in
                row(item)
            }
            if state.repairKeyboard {
                StalePermissionRecoveryView(maxWidth: nil)
            }
        }
    }

    private func row(_ item: PermissionRequirement) -> some View {
        let granted = state.granted(item)
        let active = state.next == item
        let mic = item == .microphone
        let repair = !mic && state.repairKeyboard
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        let restricted = mic && status == .restricted
        let settings = mic ? status == .denied : keyboardPrompted || repair
        return HStack(spacing: 14) {
            Image(systemName: mic ? "mic.fill" : "keyboard.fill")
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(active ? Color.accentColor : .secondary)
                .frame(width: 40, height: 40)
                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.headline)
                Text(restricted ? "Microphone access is restricted on this Mac."
                     : mic ? "Records your voice while you hold the shortcut."
                     : "Types your words into the active app.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .layoutPriority(1)
            Spacer(minLength: 0)
            if granted {
                Label("Allowed", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.callout.weight(.medium))
            } else if active && !restricted {
                Button(settings ? "Open Settings" : "Allow") { request(item) }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .disabled(waiting)
                    .accessibilityLabel("\(settings ? "Open Settings for" : "Allow") \(item.title)")
            } else {
                Text(restricted ? "Restricted" : "Next").foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.primary.opacity(0.07)))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
    }
}
