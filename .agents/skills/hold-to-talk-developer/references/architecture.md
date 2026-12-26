# Troubleshooting map

Start in `Sources/HoldToTalk/`. Search `Tests/HoldToTalkTests/` for the affected helper or behavior.
The repository's [architecture guide](../../../../AGENTS.md#architecture) lists component responsibilities.

| Symptom | Trace | Check |
| --- | --- | --- |
| Shortcut stops after an update | HoldToTalkApp → OnboardingResetHelper → DictationEngine → HotkeyManager | Check version and path changes, code identity, permission snapshots, and stale-grant recovery. Test regular and modifier-only keys. |
| Audio quality drops while idle | AudioInputDevice → AudioRecorder | Check the system input, Bluetooth prewarming guard, and device changes during recording. |
| Missing or repeated words | DictationEngine → Transcriber or CloudTranscriber | Separate capture and silence detection from recognition, normalization, and deduplication. |
| Cleanup changes the wrong language | DictationLanguageMode → CleanupProvider → DictationEngine | Check stored preferences and runtime eligibility for Superwhisper S1-mini. Preserve the original transcript on failure. |
| Text appears in the wrong app | DictationEngine → TextInserter | Check focus restoration, secure input, and clipboard restoration without logging dictated text. |
| Bundle fails to launch | Package.swift → Makefile → bundle contents | Verify llama.framework in both variants, Sparkle only in direct builds, and the runtime resource paths. |
| Updates are missing | HoldToTalkApp → AppUpdateDriver → appcast | Compare the installed version and public key with the published feed and ZIP. |
