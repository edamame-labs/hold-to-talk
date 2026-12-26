---
name: hold-to-talk-developer
description: Develop, test, and release the Hold To Talk macOS SwiftPM app. Use for dictation, onboarding, permission recovery, provider and model changes, bundle assembly, Sparkle updates, or Homebrew publishing in this repository.
---

# Hold To Talk Developer

Start with `git status --short --branch` at the repository root. Preserve unrelated changes.
Use [AGENTS.md](../../../AGENTS.md) for component ownership, build variants, and guardrails.
Keep the app SwiftPM-only, macOS 15+, and Apple Silicon only.

## Choose the relevant guide

- [Architecture](references/architecture.md) maps user-visible problems to the code and tests to inspect.
- [Commands](references/commands.md) covers local development, permission testing, and verification.
- [Privacy and security](references/privacy-security.md) covers credentials, network requests, audio, insertion, and model integrity.
- [Release](references/release.md) covers company signing, notarization, Sparkle, and the separate Homebrew workflow.

Add regression coverage for behavior changes. Run `swift test` for every non-documentation change.
Use a debug build for onboarding UI work. Preserve installed apps, permissions, and downloaded models unless a reset is requested.
Publish only on an explicit release request.
