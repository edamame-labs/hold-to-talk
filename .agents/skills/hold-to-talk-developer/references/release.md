# Direct releases

Use the Edamame Labs LLC Developer ID for direct distribution. Keep signing material in the company Hold To Talk vault and GitHub Actions secrets. Never print secret values or distribute an ad-hoc build.
The separate App Store upload workflow is disabled. Its legacy personal signing configuration is unsuitable for company releases.

## Preflight and publish

1. Verify the requested version against tags, published releases, and running workflows. Confirm the intended commit is on remote `main`.
2. Run `swift test`, `make build`, and `APP_STORE=1 make build`. These local builds check assembly only.
3. For an explicitly requested release, replace X.Y.Z with the numeric version. Use one trigger. A pushed version tag also starts Release.

```bash
gh workflow run release.yml --ref main -f version=X.Y.Z
gh run list --workflow release.yml --limit 3 --json databaseId,headSha,status,conclusion,url
gh run watch "${RUN_ID:?Set RUN_ID to the matching release run ID}" --interval 20 --exit-status
```

Release stamps the version, signs and notarizes the app and DMG, checks the company identity, publishes GitHub assets, signs the Sparkle update, and commits the metadata to main.
If a later step fails, inspect already published assets before retrying. Avoid rebuilding a published version.

## Verify delivery

- Inspect `gh release view vX.Y.Z --json tagName,url,isDraft,isPrerelease,publishedAt,assets`. Check the versioned ZIP, versioned DMG, and identical stable `HoldToTalk.dmg` against published hashes.
- Extract the ZIP with `ditto -x -k`. Run `APPLE_TEAM_ID=GTVCCYH793 bash scripts/verify-company-signature.sh "<path>/Hold To Talk.app"` and `xcrun stapler validate` on both the app and DMG.
- Fetch main and tags. Fast-forward a clean local main when appropriate. Compare `docs/appcast.xml` with `https://holdtotalk.ai/appcast.xml` and verify version, URL, length, and ZIP signature against the embedded public key.
- Check `gh run list --workflow homebrew.yml` separately. After Release succeeds, Update Homebrew uses the company GitHub App and workload federation. Confirm the version and ZIP SHA-256 in `edamame-labs/homebrew-tap/Casks/holdtotalk.rb`.
- If only the tap failed, retry `gh workflow run homebrew.yml --ref main` and watch that run. It uses the latest published release. Keep the workflow path and main branch aligned with the app's trust policy.
