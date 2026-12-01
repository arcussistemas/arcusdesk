#!/usr/bin/env bash
# Gera o .dmg (hdiutil, sem Finder), assina e notariza o ArcusDesk.app já assinado pelo mac_build.sh.
set -euo pipefail
B=~/projects/arcusdesk-build-mac
COFRE=/Volumes/ArcusCofre/apple
APP="$B/src/flutter/build/macos/Build/Products/Release/ArcusDesk.app"
DMG="$B/arcusdesk-1.5.3-aarch64.dmg"
ID="Developer ID Application: Arcus Tecnologia LTDA (KWUCP6WNLP)"
codesign --verify --deep --strict "$APP"
KC="$B/assinatura.keychain-db"; KCP=$(openssl rand -hex 16)
rm -f "$KC"; security create-keychain -p "$KCP" "$KC"; security set-keychain-settings -lut 3600 "$KC"; security unlock-keychain -p "$KCP" "$KC"
security import "$COFRE/developer_id_app.p12" -k "$KC" -P "$(cat $COFRE/developer_id_p12_senha.txt)" -T /usr/bin/codesign >/dev/null
security set-key-partition-list -S apple-tool:,apple: -s -k "$KCP" "$KC" >/dev/null
ORIG=$(security list-keychains -d user | tr -d '"' | xargs); security list-keychains -d user -s "$KC" $ORIG
trap 'security list-keychains -d user -s $ORIG; security delete-keychain "$KC" 2>/dev/null || true; rm -rf "$B/dmg_staging"' EXIT
echo "== $(date +%T) dmg"
rm -rf "$B/dmg_staging" "$DMG"; mkdir -p "$B/dmg_staging"
ditto "$APP" "$B/dmg_staging/ArcusDesk.app"
ln -s /Applications "$B/dmg_staging/Applications"
hdiutil create -volname "ArcusDesk" -srcfolder "$B/dmg_staging" -ov -format UDZO "$DMG" >/dev/null
codesign --force --timestamp --sign "$ID" "$DMG"
echo "== $(date +%T) notarização Apple"
xcrun notarytool submit "$DMG" --key "$COFRE/AuthKey_PM9NZ2H35S.p8" --key-id PM9NZ2H35S --issuer 900bf0f5-97f6-4fec-891d-919158224b66 --wait --timeout 45m | tee "$B/notary.log"
grep -q "status: Accepted" "$B/notary.log"
xcrun stapler staple "$DMG"
spctl --assess --type open --context context:primary-signature -v "$DMG"
echo "== $(date +%T) PRONTO: $DMG"
