#!/usr/bin/env bash
# Archive, export a Developer ID–signed app, notarize, and staple.
# Prerequisites:
#   1. Apple Developer account with "Developer ID Application" certificate installed
#   2. App-specific password / API key stored for notarytool, e.g.:
#        xcrun notarytool store-credentials "DeveloperStorageNotary" \
#          --apple-id "you@example.com" --team-id "CYQ53H39DL" --password "app-specific-password"
#   3. Bundle ID app.developerstorage.mac registered (or change PRODUCT_BUNDLE_IDENTIFIER)
#
# Usage:
#   ./Scripts/distribute.sh
#   NOTARY_PROFILE=MyProfile ./Scripts/distribute.sh

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="ClearDevMac"
CONFIG="Release"
NOTARY_PROFILE="${NOTARY_PROFILE:-DeveloperStorageNotary}"
DERIVED="${ROOT}/build/Distribute"
ARCHIVE="${DERIVED}/DeveloperStorage.xcarchive"
EXPORT_DIR="${DERIVED}/Export"
EXPORT_PLIST="${DERIVED}/ExportOptions.plist"
APP_NAME="Developer Storage.app"
DMG_PATH="${DERIVED}/DeveloperStorage.dmg"
TEAM_ID="${DEVELOPMENT_TEAM:-CYQ53H39DL}"

mkdir -p "${DERIVED}"

cat > "${EXPORT_PLIST}" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>developer-id</string>
	<key>teamID</key>
	<string>${TEAM_ID}</string>
	<key>signingStyle</key>
	<string>automatic</string>
</dict>
</plist>
PLIST

echo "==> Archiving ${SCHEME} (${CONFIG})"
xcodebuild \
  -project "${ROOT}/ClearDevMac.xcodeproj" \
  -scheme "${SCHEME}" \
  -configuration "${CONFIG}" \
  -destination "generic/platform=macOS" \
  -archivePath "${ARCHIVE}" \
  archive

echo "==> Exporting Developer ID app"
rm -rf "${EXPORT_DIR}"
xcodebuild \
  -exportArchive \
  -archivePath "${ARCHIVE}" \
  -exportPath "${EXPORT_DIR}" \
  -exportOptionsPlist "${EXPORT_PLIST}"

APP_PATH="${EXPORT_DIR}/${APP_NAME}"
if [[ ! -d "${APP_PATH}" ]]; then
  echo "Expected app not found at ${APP_PATH}" >&2
  ls -la "${EXPORT_DIR}" >&2 || true
  exit 1
fi

echo "==> Submitting for notarization (profile: ${NOTARY_PROFILE})"
ZIP_PATH="${DERIVED}/DeveloperStorage.zip"
rm -f "${ZIP_PATH}"
/usr/bin/ditto -c -k --keepParent "${APP_PATH}" "${ZIP_PATH}"

xcrun notarytool submit "${ZIP_PATH}" \
  --keychain-profile "${NOTARY_PROFILE}" \
  --wait

echo "==> Stapling ticket"
xcrun stapler staple "${APP_PATH}"
xcrun stapler validate "${APP_PATH}"

echo "==> Building DMG"
rm -f "${DMG_PATH}"
hdiutil create \
  -volname "Developer Storage" \
  -srcfolder "${APP_PATH}" \
  -ov -format UDZO \
  "${DMG_PATH}"

echo ""
echo "Done."
echo "  App: ${APP_PATH}"
echo "  DMG: ${DMG_PATH}"
echo "Distribute the DMG (or the stapled .app). Users must grant Full Disk Access for accurate scans."
