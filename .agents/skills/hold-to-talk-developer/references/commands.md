# Development and verification

Run commands from the repository root on Apple Silicon with macOS 15 or newer.

| Task | Command |
| --- | --- |
| Prepare native frameworks on a fresh checkout | `make setup` |
| Compile Swift targets | `swift build` |
| Launch a debug bundle with onboarding controls | `make run` |
| Run the full test suite | `swift test` |
| Check release bundle assembly | `make build` |
| Check App Store conditionals and Sparkle exclusion | `APP_STORE=1 make build` |
| Check documentation edits | `git diff --check` |

Both build variants use the same bundle path. Inspect each before building the next.
The end-to-end Superwhisper S1-mini tests skip when weights are absent. Report any skipped coverage.

## Permission testing

Use debug Skip Permissions for layout work. To test actual grants, check the installed version and signing identity first.
If installation is requested, use the stable company identity.

```bash
SIGNING_IDENTITY="Developer ID Application: Edamame Labs LLC (GTVCCYH793)" make install
```

An ad-hoc install can invalidate the notarized app's grants. For stale permissions after a move or update, test removal and re-addition through the recovery UI.
Only reset grants with `make permissions-reset` when requested. A full `make fresh-install` also removes installations, preferences, and downloaded models before reinstalling. Set the same signing identity for that command.
