#!/usr/bin/env bash
# Aplica a marca ArcusDesk sobre o código do RustDesk antes de compilar.
# Roda na raiz do repositório, depois do checkout com submódulos.
# Falha se alguma troca não acontecer (sinal de que o código do RustDesk mudou).
set -euo pipefail

source "$(dirname "$0")/config.env"

troca() { # arquivo, padrão perl, substituição
  local arq="$1" de="$2" para="$3"
  if ! DE="$de" perl -0777 -ne '$f=1 if /$ENV{DE}/; END{exit($f?0:1)}' "$arq"; then
    echo "ERRO: padrão não encontrado em $arq: $de" >&2
    exit 1
  fi
  DE="$de" PARA="$para" perl -0777 -pi -e 's/$ENV{DE}/$ENV{PARA}/g' "$arq"
  echo "ok  $arq"
}

CFG=libs/hbb_common/src/config.rs
troca "$CFG" 'pub const RENDEZVOUS_SERVERS: &\[&str\] = &\["[^"]*"\];' \
  "pub const RENDEZVOUS_SERVERS: &[&str] = &[\"$ARCUSDESK_SERVIDOR\"];"
troca "$CFG" 'pub const RS_PUB_KEY: &str = "[^"]*";' \
  "pub const RS_PUB_KEY: &str = \"$ARCUSDESK_CHAVE\";"
troca "$CFG" 'APP_NAME: RwLock<String> = RwLock::new\("RustDesk"' \
  "APP_NAME: RwLock<String> = RwLock::new(\"$ARCUSDESK_NOME\""
troca "$CFG" 'ORG: RwLock<String> = RwLock::new\("com.carriez"' \
  "ORG: RwLock<String> = RwLock::new(\"$ARCUSDESK_ORG\""

troca flutter/windows/runner/main.cpp 'std::wstring app_name = L"RustDesk";' \
  "std::wstring app_name = L\"$ARCUSDESK_NOME\";"
troca flutter/windows/runner/Runner.rc '"FileDescription", "RustDesk Remote Desktop"' \
  "\"FileDescription\", \"$ARCUSDESK_NOME - Acesso remoto Arcus\""
troca flutter/windows/runner/Runner.rc '"ProductName", "RustDesk"' \
  "\"ProductName\", \"$ARCUSDESK_NOME\""

# Ícones
I="$(dirname "$0")/icones"
cp "$I/icon.ico"     res/icon.ico
cp "$I/tray.ico"     res/tray-icon.ico
cp "$I/icon.ico"     flutter/windows/runner/resources/app_icon.ico
cp "$I/win_1024.png" res/icon.png
cp "$I/win_32.png"   res/32x32.png
cp "$I/win_64.png"   res/64x64.png
cp "$I/win_128.png"  res/128x128.png
cp "$I/win_256.png"  res/128x128@2x.png
cp "$I/mac_1024.png" res/mac-icon.png
cp "$I/icon.svg"     flutter/assets/icon.svg
echo "ok  ícones"

echo "Marca $ARCUSDESK_NOME aplicada (servidor $ARCUSDESK_SERVIDOR)."
