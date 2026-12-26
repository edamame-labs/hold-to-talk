# Permission System (macOS)

This app uses two macOS privacy permissions:

1. `Microphone` (`kTCCServiceMicrophone`)
2. `PostEvent` (`kTCCServicePostEvent`) — appears under Device Control and Data Access on macOS 27, or Accessibility on earlier versions

Hold to Talk does not explicitly request Input Monitoring. Regular hold
shortcuts are registered with macOS via the system hotkey API. Modifier-only
shortcuts use AppKit modifier-state events after the app is trusted in the
Accessibility pane.

## How Detection Works

Current checks are done in code (on launch, in onboarding, and when app becomes active):

- Microphone: `AVCaptureDevice.authorizationStatus(for: .audio)`
- PostEvent (keyboard access): `CGPreflightPostEventAccess()` or `AXIsProcessTrusted()`

Prompt APIs:

- Microphone: `AVCaptureDevice.requestAccess(for: .audio)`
- PostEvent (keyboard access): `CGRequestPostEventAccess()`

## Important macOS Limitation

The app **cannot** silently add itself to PostEvent.
Only macOS can grant these permissions after user approval in system UI.

## Granting and restoring access

Open **Settings → Permissions** in Hold To Talk. Grant Microphone first. For typing access, open System Settings and enable Hold To Talk. If the app is missing, drag the running copy from the floating helper into the list or click **+** and select it in Applications. The helper disappears when access is detected or you leave System Settings.

If an upgrade leaves the old copy enabled but access is still pending, remove its entry with **−**, add the current copy and enable it. Return to Hold To Talk to recheck. If necessary, reopen the app.

## Insertion checks

The app uses PostEvent to send text. When Accessibility is available, it also checks the identity of the focused window and element and the element’s secure text field subrole. It does not read field contents. Where those identities are unavailable, the app checks the target process, bundle and system secure input state.

## Clean User Test (from scratch)

Use this sequence to test onboarding exactly as a first-time user:

1. Remove the installed app plus app-specific state:
   - Preferred: `make test-reset`
   - `make reset-fresh-test`
   - `bash scripts/reset-fresh-test.sh`
   - If `/Applications/Hold To Talk.app` is admin-owned: `sudo APP_USER=$USER bash scripts/reset-fresh-test.sh --yes`
   - If the sandbox container under `~/Library/Containers/com.holdtotalk.app` survives with `Operation not permitted`, grant Full Disk Access to your terminal app and rerun
2. Install app into `/Applications`:
   - Use a signed release or `SIGNING_IDENTITY="Developer ID Application: …" make install` with the matching team.
3. Launch from `/Applications/Hold To Talk.app`

## Reset Commands

- `make test-reset`: full uninstall + app-state cleanup + TCC reset for first-run testing
- `make uninstall`: same as `make test-reset`
- `make permissions-reset`: same script, permissions-only mode; keeps the app and local state

## Why `/Applications` Matters

macOS privacy entries are tied to the signed app identity and path context.
Running from random build folders can create confusing permission behavior.
For reliable user-like testing, always launch from `/Applications`.
