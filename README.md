# Developer Storage

Educational macOS storage explorer for **Apple** and **Android** developers. It measures well-known tool folders, explains what they are and what happens if you delete them, then cleans only with confirmation.

This is **not** a generic “CleanMyMac” clone. Transparency comes first.

## Screenshots

### Light

<p align="center">
  <img src="docs/screenshots/dashboard-light.jpg" alt="Dashboard — light mode" width="720" />
</p>

<p align="center">
  <img src="docs/screenshots/consumers-light.jpg" alt="Top consumers and safety legend — light mode" width="720" />
</p>

### Dark

<p align="center">
  <img src="docs/screenshots/dashboard-dark.jpg" alt="Dashboard — dark mode" width="720" />
</p>

<p align="center">
  <img src="docs/screenshots/detail-dark.jpg" alt="Item detail (CoreSimulator) — dark mode" width="720" />
</p>

## Requirements

- macOS 14.0+
- Xcode 15+ to build from source
- **Full Disk Access** for accurate sizes and cleaning under `~/Library`, `~/.gradle`, and `~/.android`

## Why not the Mac App Store?

The Mac App Store requires App Sandbox. Developer Storage needs broad filesystem access (Full Disk Access) to do its job. Distribution is **Developer ID + notarization** (see `Scripts/distribute.sh`).

## Features

- Catalog of Xcode, Simulator, SwiftPM, CocoaPods, Gradle, Android SDK/AVD, and related caches
- Risk levels with clear safety copy
- Clean with confirmation (and read-only mode)
- Before/after results and cleaning history
- Export report (JSON/CSV)
- Command palette (⌘K)
- Menu bar extra
- Localizations: English, Portuguese (Brazil), Spanish, French, Simplified Chinese

## Build

```bash
cd ClearDevMac   # if you are in a parent folder
open ClearDevMac.xcodeproj
```

Or from the CLI:

```bash
xcodebuild -project ClearDevMac.xcodeproj -scheme ClearDevMac -configuration Debug -destination 'platform=macOS' build
```

## Distribute (notarized DMG)

1. Install a **Developer ID Application** certificate.
2. Store Notary credentials:

```bash
xcrun notarytool store-credentials "DeveloperStorageNotary" \
  --apple-id "you@example.com" \
  --team-id "YOUR_TEAM_ID" \
  --password "app-specific-password"
```

3. Run:

```bash
./Scripts/distribute.sh
```

## Support the developer

If Developer Storage helped free space on your Mac:

**[GitHub Sponsors](https://github.com/sponsors/Lucas-P0ntes)**

## License

[MIT](LICENSE) © Lucas Pontes
