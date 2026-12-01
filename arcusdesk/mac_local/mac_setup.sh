#!/usr/bin/env bash
# Prepara o build local do ArcusDesk para chip Apple (espelha o job aarch64 do workflow "ArcusDesk macOS").
set -euo pipefail
B=~/projects/arcusdesk-build-mac
mkdir -p "$B"
cd "$B"
echo "== $(date +%T) brew"
brew install llvm create-dmg pkg-config gnu-sed cmake ninja nasm > /tmp/arcusdesk_brew.txt 2>&1; tail -3 /tmp/arcusdesk_brew.txt

echo "== $(date +%T) rust 1.81"
if [ ! -x ~/.cargo/bin/rustup ]; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs -o rustup-init.sh
  sh rustup-init.sh -y --no-modify-path --profile minimal --default-toolchain 1.81 -c rustfmt
  rm rustup-init.sh
fi
~/.cargo/bin/rustup target add aarch64-apple-darwin --toolchain 1.81
~/.cargo/bin/rustc +1.81 -V

echo "== $(date +%T) flutter 3.44.9 (cópia própria, não mexe no ~/development/flutter)"
if [ ! -d flutter-sdk ]; then
  git clone -q --depth 1 --branch 3.44.9 https://github.com/flutter/flutter.git flutter-sdk
fi
sed -i '' 's/_setFramesEnabledState(false);/\/\/_setFramesEnabledState(false);/g' flutter-sdk/packages/flutter/lib/src/scheduler/binding.dart
grep -c '//_setFramesEnabledState(false);' flutter-sdk/packages/flutter/lib/src/scheduler/binding.dart
flutter-sdk/bin/flutter --version > /tmp/arcusdesk_flutter_ver.txt 2>&1; head -1 /tmp/arcusdesk_flutter_ver.txt

echo "== $(date +%T) vcpkg"
VC=$(grep -m1 'VCPKG_COMMIT_ID:' ~/projects/arcusdesk/.github/workflows/arcusdesk-macos.yml | cut -d'"' -f2)
if [ ! -d vcpkg ]; then
  git clone -q https://github.com/microsoft/vcpkg.git vcpkg
fi
git -C vcpkg checkout -q "$VC"
[ -x vcpkg/vcpkg ] || ./vcpkg/bootstrap-vcpkg.sh -disableMetrics | tail -1

echo "== $(date +%T) código"
if [ ! -d src ]; then
  git clone -q --depth 1 --branch arcusdesk --recurse-submodules --shallow-submodules https://github.com/arcussistemas/arcusdesk.git src
fi
git -C src log --oneline -1

echo "== $(date +%T) bridge (gerado pelo CI com Flutter 3.44)"
RUN=$(gh run list -R arcussistemas/arcusdesk --workflow arcusdesk-macos.yml -L 10 --json databaseId --jq '.[].databaseId' | while read r; do gh api repos/arcussistemas/arcusdesk/actions/runs/$r/artifacts --jq '.artifacts[] | select(.name=="bridge-artifact-flutter-3.44" and .expired==false) | .name' | grep -q . && { echo $r; break; }; done)
echo "bridge do run $RUN"
gh run download "$RUN" -R arcussistemas/arcusdesk -n bridge-artifact-flutter-3.44 -D src
ls src/src/bridge_generated*.rs src/flutter/lib/generated_bridge.dart
echo "== $(date +%T) PRONTO"
