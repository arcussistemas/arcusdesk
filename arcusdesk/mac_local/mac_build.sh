#!/usr/bin/env bash
# Build local do ArcusDesk para chip Apple, assinado (Developer ID da Arcus) e notarizado.
# Espelha o job aarch64 do workflow "ArcusDesk macOS". Requer mac_setup.sh concluído e o ArcusCofre aberto.
set -euo pipefail
B=~/projects/arcusdesk-build-mac
S=$B/src
COFRE=/Volumes/ArcusCofre/apple
VERSION=1.5.3
export PATH="$B/flutter-sdk/bin:$HOME/.cargo/bin:$(brew --prefix gnu-sed)/libexec/gnubin:$PATH"
export VCPKG_ROOT=$B/vcpkg
export MACOSX_DEPLOYMENT_TARGET=12.3
cd "$S"
rustup override set 1.81 >/dev/null

if [ ! -f .arcusdesk_preparado ]; then
  echo "== $(date +%T) patches 3.44, marca e alvo macOS 12.3"
  # Sem Swift Package Manager (igual ao CI), só neste projeto, sem mexer na config global do Flutter
  python3 - <<'EOF'
p='flutter/pubspec.yaml'; s=open(p).read()
if 'enable-swift-package-manager' not in s:
    s=s.replace('\nflutter:\n','\nflutter:\n  config:\n    enable-swift-package-manager: false\n',1)
    open(p,'w').write(s)
EOF
  bash .github/patches/apply_flutter_3.44_source_patches.sh
  bash arcusdesk/aplicar_marca.sh
  sed -i -e "s/MACOSX_DEPLOYMENT_TARGET\=[0-9]*.[0-9]*/MACOSX_DEPLOYMENT_TARGET=12.3/" build.py
  sed -i -e "s/platform :osx, '.*'/platform :osx, '12.3'/" flutter/macos/Podfile
  sed -i -e "s/osx_minimum_system_version = \"[0-9]*.[0-9]*\"/osx_minimum_system_version = \"12.3\"/" Cargo.toml
  sed -i -e "s/MACOSX_DEPLOYMENT_TARGET = [0-9]*.[0-9]*;/MACOSX_DEPLOYMENT_TARGET = 12.3;/" flutter/macos/Runner.xcodeproj/project.pbxproj
  python3 - <<'EOF2'
p='flutter/macos/Podfile'; s=open(p).read()
a="    flutter_additional_macos_build_settings(target)\n"
if "build_settings['MACOSX_DEPLOYMENT_TARGET']" not in s:
    s=s.replace(a, a+"    target.build_configurations.each { |c| c.build_settings['MACOSX_DEPLOYMENT_TARGET'] = '12.3' }\n"); open(p,'w').write(s)
EOF2
  touch .arcusdesk_preparado
fi

echo "== $(date +%T) vcpkg (ffmpeg, libvpx, aom, opus...)"
"$VCPKG_ROOT/vcpkg" install --x-install-root="$VCPKG_ROOT/installed" 2>&1 | tail -5

echo "== $(date +%T) build.py"
python3 ./build.py --flutter --hwcodec --unix-file-copy-paste --screencapturekit 2>&1 | tail -40

APP="$S/flutter/build/macos/Build/Products/Release/ArcusDesk.app"
test -d "$APP"
echo "== $(date +%T) app gerado: $APP"

echo "== $(date +%T) assinatura Developer ID (chaveiro temporário)"
KC="$B/assinatura.keychain-db"; KCP=$(openssl rand -hex 16)
rm -f "$KC"; security create-keychain -p "$KCP" "$KC"; security set-keychain-settings -lut 3600 "$KC"; security unlock-keychain -p "$KCP" "$KC"
security import "$COFRE/developer_id_app.p12" -k "$KC" -P "$(cat $COFRE/developer_id_p12_senha.txt)" -T /usr/bin/codesign >/dev/null
security set-key-partition-list -S apple-tool:,apple: -s -k "$KCP" "$KC" >/dev/null
ORIG=$(security list-keychains -d user | tr -d '"' | xargs); security list-keychains -d user -s "$KC" $ORIG
trap 'security list-keychains -d user -s $ORIG; security delete-keychain "$KC" 2>/dev/null || true' EXIT
ID="Developer ID Application: Arcus Tecnologia LTDA (KWUCP6WNLP)"
bash .github/scripts/sign-macos-app.sh "$APP" "$ID" ./flutter/macos/Runner/Release.entitlements

DMG="$B/arcusdesk-$VERSION-aarch64.dmg"; rm -f "$DMG"
create-dmg --volname "ArcusDesk" --icon "ArcusDesk.app" 200 190 --hide-extension "ArcusDesk.app" --window-size 800 400 --app-drop-link 600 185 "$DMG" "$APP" >/dev/null
codesign --force --timestamp --sign "$ID" "$DMG"

echo "== $(date +%T) notarização Apple"
xcrun notarytool submit "$DMG" --key "$COFRE/AuthKey_PM9NZ2H35S.p8" --key-id PM9NZ2H35S --issuer 900bf0f5-97f6-4fec-891d-919158224b66 --wait --timeout 45m | tee "$B/notary.log"
grep -q "status: Accepted" "$B/notary.log"
xcrun stapler staple "$DMG"
spctl --assess --type open --context context:primary-signature -v "$DMG"
echo "== $(date +%T) PRONTO: $DMG"
