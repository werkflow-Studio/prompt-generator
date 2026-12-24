#!/bin/bash
# Baut die Mac-App (Apple-Chip und Intel), signiert sie mit der Developer ID,
# lässt die .dmg von Apple prüfen (Notarisierung) und heftet das Ergebnis an.
#
# Einmalig nötig:
#   1. Zertifikat „Developer ID Application" im Schlüsselbund
#      (Xcode → Settings → Accounts → Manage Certificates → +).
#   2. Zugang für die Prüfung, liegt danach nur im Schlüsselbund:
#      xcrun notarytool store-credentials prompt-generator --team-id 448SRPGH8R
#
# Aufruf: pnpm mac:signieren
set -euo pipefail
cd "$(dirname "$0")/.."

PROFIL="prompt-generator"
ZIEL="universal-apple-darwin"

IDENT="$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | head -1)"
if [ -z "$IDENT" ]; then
	echo "Kein Zertifikat „Developer ID Application“ im Schlüsselbund gefunden." >&2
	exit 1
fi
if ! xcrun notarytool history --keychain-profile "$PROFIL" >/dev/null 2>&1; then
	echo "Apple-Zugang „$PROFIL“ fehlt oder ist ungültig. Einrichten mit:" >&2
	echo "xcrun notarytool store-credentials $PROFIL --team-id 448SRPGH8R" >&2
	exit 1
fi

echo "Signiere mit: $IDENT"
DMG_ORDNER="src-tauri/target/$ZIEL/release/bundle/dmg"
rm -f "$DMG_ORDNER"/*.dmg
APPLE_SIGNING_IDENTITY="$IDENT" pnpm tauri build --target "$ZIEL" --bundles app,dmg
DMG="$(ls "$DMG_ORDNER"/*.dmg)"

echo "Apple prüft die Datei, das dauert meist einige Minuten."
ANTWORT="$(xcrun notarytool submit "$DMG" --keychain-profile "$PROFIL" --wait --output-format json)"
echo "$ANTWORT"
if ! grep -q '"status" *: *"Accepted"' <<<"$ANTWORT"; then
	ID="$(sed -n 's/.*"id" *: *"\([^"]*\)".*/\1/p' <<<"$ANTWORT" | head -1)"
	[ -n "$ID" ] && xcrun notarytool log "$ID" --keychain-profile "$PROFIL"
	echo "Apple hat die Datei nicht angenommen." >&2
	exit 1
fi
xcrun stapler staple "$DMG"

codesign --verify --deep --strict "src-tauri/target/$ZIEL/release/bundle/macos/Prompt-Generator.app"
xcrun stapler validate "$DMG"
spctl --assess --type open --context context:primary-signature --verbose "$DMG"
echo "Fertig: $DMG"
