#!/usr/bin/env bash
# Aplica a marca ArcusDesk sobre o código do RustDesk antes de compilar.
# Roda na raiz do repositório, depois do checkout com submódulos.
# Falha se alguma troca não acontecer (sinal de que o código do RustDesk mudou).
set -euo pipefail

source "$(dirname "$0")/config.env"

troca() { # arquivo, padrão perl, substituição
  local arq="$1" de="$2" para="$3"
  # No runner Windows o checkout vem com CRLF: \n no padrão aceita \r\n também (feito no perl).
  if ! DE="$de" perl -0777 -ne 'BEGIN{($d=$ENV{DE})=~s/\\n/\\r?\\n/g} $f=1 if /$d/; END{exit($f?0:1)}' "$arq"; then
    echo "ERRO: padrão não encontrado em $arq: $de" >&2
    exit 1
  fi
  DE="$de" PARA="$para" perl -0777 -pi -e 'BEGIN{($d=$ENV{DE})=~s/\\n/\\r?\\n/g} s/$d/$ENV{PARA}/g' "$arq"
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
# Visualização padrão "Escala adaptativa" também no Windows/Mac (no RustDesk só o celular vem assim).
troca "$CFG" 'keys::OPTION_VIEW_STYLE => self\.get_string\(key, "original", vec!\["adaptive"\]\),' \
  'keys::OPTION_VIEW_STYLE => self.get_string(key, "adaptive", vec!["original"]),'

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
cp "$I/AppIcon.icns" flutter/macos/Runner/AppIcon.icns
# Logo no topo da janela (loadLogo procura assets/logo.png e, no tema escuro, assets/logo_dark.png).
cp "$I/logo_app.png"      flutter/assets/logo.png
cp "$I/logo_app_dark.png" flutter/assets/logo_dark.png
echo "ok  ícones e logos"

# Identidade Arcus: o azul do RustDesk vira o laranja Arcus (#F1613A).
C=flutter/lib/common.dart
troca "$C" 'static const Color accent = Color\(0xFF0071FF\);'   'static const Color accent = Color(0xFFF1613A);'
troca "$C" 'static const Color accent50 = Color\(0x770071FF\);' 'static const Color accent50 = Color(0x77F1613A);'
troca "$C" 'static const Color accent80 = Color\(0xAA0071FF\);' 'static const Color accent80 = Color(0xAAF1613A);'
troca "$C" 'static const Color idColor = Color\(0xFF00B6F0\);'  'static const Color idColor = Color(0xFFF1613A);'
troca "$C" 'static const Color button = Color\(0xFF2C8CFF\);'   'static const Color button = Color(0xFFF1613A);'
troca "$C" '  return Color\(0xFF2C8CFF\);\n\}'                  '  return Color(0xFFF1613A);
}'
troca "$C" 'primary: Colors\.blue, secondary: accent'           'primary: accent, secondary: accent'
troca "$C" 'primary: Colors\.blue,\n      secondary: accent,'   'primary: accent,
      secondary: accent,'
troca flutter/lib/desktop/pages/server_page.dart 'Color\(0xff00bfe1\),' 'Color(0xffF1613A),'
troca flutter/lib/desktop/pages/server_page.dart 'Color\(0xff0071ff\),' 'Color(0xffD64E28),'

# Sem o "Desenvolvido por RustDesk" (a AGPL exige o código aberto, que está no GitHub, não a frase).
troca "$C" 'if \(bind\.mainGetBuildinOption\(key: "hide-powered-by-me"\) == .Y.\) \{' 'if (true) {'

# macOS: o código procura /Applications/<APP_NAME>.app, então o bundle tem que ter o mesmo nome.
troca flutter/macos/Runner/Configs/AppInfo.xcconfig 'PRODUCT_NAME = RustDesk' \
  "PRODUCT_NAME = $ARCUSDESK_NOME"
troca flutter/macos/Runner/Configs/AppInfo.xcconfig 'PRODUCT_COPYRIGHT = [^\n]*' \
  "PRODUCT_COPYRIGHT = ArcusDesk, da Arcus Tecnologia, baseado no RustDesk (AGPL-3.0)"
troca flutter/macos/Runner.xcodeproj/project.pbxproj 'PRODUCT_BUNDLE_IDENTIFIER = com\.carriez\.rustdesk;' \
  "PRODUCT_BUNDLE_IDENTIFIER = $ARCUSDESK_BUNDLE_MAC;"
troca flutter/macos/Runner.xcodeproj/project.pbxproj 'RustDesk\.app' "$ARCUSDESK_NOME.app"
troca flutter/macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme 'BuildableName = "RustDesk\.app"' \
  "BuildableName = \"$ARCUSDESK_NOME.app\""
troca build.py 'Release/RustDesk\.app/Contents/MacOS/' "Release/$ARCUSDESK_NOME.app/Contents/MacOS/"

# O servidor vem embutido (não na opção custom-rendezvous-server), então o RustDesk acha que
# está no servidor público: mostra "configure seu próprio servidor" e esconde qualidade/FPS.
troca src/common.rs 'pub fn using_public_server\(\) -> bool \{\n    crate::get_custom_rendezvous_server\(get_option\("custom-rendezvous-server"\)\)\.is_empty\(\)\n\}' \
  'pub fn using_public_server() -> bool {
    false
}'

# Windows: o binário continua rustdesk.exe, mas a instalação procura <APP_NAME>.exe.
# O RustDesk só renomeia na atualização (rename_exe_cmd); fazemos o mesmo na 1ª instalação.
W=src/platform/windows.rs
troca "$W" '\{copy_exe\}\nreg add \{subkey\} /f\n' '{copy_exe}
{rename_exe}
reg add {subkey} /f
'
troca "$W" '        copy_exe = copy_exe_cmd\(&src_exe, &exe, &path\)\?,\n        import_config = get_import_config\(&exe\),' \
  '        copy_exe = copy_exe_cmd(&src_exe, &exe, &path)?,
        rename_exe = rename_exe_cmd(&src_exe, &path)?,
        import_config = get_import_config(&exe),'

# Em "Aplicativos instalados" o editor aparece como a empresa, não como o nome do programa.
troca "$W" 'reg add \{subkey\} /f /v Publisher /t REG_SZ /d \\"\{app_name\}\\"' \
  'reg add {subkey} /f /v Publisher /t REG_SZ /d \"Arcus Tecnologia LTDA\"'

# Card de instalação (modo portátil): cores Arcus e texto sem cara de erro.
troca flutter/lib/desktop/pages/desktop_home_page.dart 'Color\.fromARGB\(255, 226, 66, 188\),' \
  'Color.fromARGB(255, 241, 97, 58),'
troca flutter/lib/desktop/pages/desktop_home_page.dart 'Color\.fromARGB\(255, 244, 114, 124\),' \
  'Color.fromARGB(255, 214, 78, 40),'
# O card de instalação ganha um X: fechou, some até abrir o programa de novo.
troca flutter/lib/desktop/pages/desktop_home_page.dart '      if \(!bind\.mainIsInstalled\(\)\) \{\n        return buildInstallCard\(' \
  '      if (!bind.mainIsInstalled()) {
        if (isCardClosed) return const SizedBox();
        return buildInstallCard('
troca flutter/lib/desktop/pages/desktop_home_page.dart '          bind\.mainGotoInstall\(\);\n        \}\);' \
  '          bind.mainGotoInstall();
        }, closeButton: true);'
# Mac: o card do serviço (inicia com o sistema) também é opcional; ganha um X e texto claro.
troca flutter/lib/desktop/pages/desktop_home_page.dart '        return buildInstallCard\("", "install_daemon_tip", "Install", \(\) async \{\n          bind\.mainIsInstalledDaemon\(prompt: true\);\n        \}\);' \
  '        if (isCardClosed) return const SizedBox();
        return buildInstallCard("", "install_daemon_tip", "Install", () async {
          bind.mainIsInstalledDaemon(prompt: true);
        }, closeButton: true);'
troca src/lang/pt_BR.rs '\("install_daemon_tip", "[^"]*"\)' \
  '("install_daemon_tip", "Opcional: para o suporte acessar este Mac sempre, mesmo com o ArcusDesk fechado, clique em Instalar.")'
troca src/lang/pt_PT.rs '\("install_daemon_tip", "[^"]*"\)' \
  '("install_daemon_tip", "Opcional: para o suporte aceder a este Mac sempre, mesmo com o ArcusDesk fechado, clique em Instalar.")'
troca src/lang/en.rs '\("install_daemon_tip", "[^"]*"\)' \
  '("install_daemon_tip", "Optional: to let support reach this Mac at any time, even with ArcusDesk closed, click Install.")'
troca src/lang/pt_BR.rs '\("install_tip", "[^"]*"\)' \
  '("install_tip", "Opcional: para o suporte acessar este computador a qualquer hora, mesmo sem ninguém por perto, ou mexer em telas de administrador do Windows, clique em Instalar.")'
troca src/lang/pt_PT.rs '\("install_tip", "[^"]*"\)' \
  '("install_tip", "Opcional: para o suporte aceder a este computador a qualquer hora, mesmo sem ninguém por perto, ou a ecrãs de administrador do Windows, clique em Instalar.")'
troca src/lang/en.rs '\("install_tip", "[^"]*"\)' \
  '("install_tip", "Optional: to let support reach this computer at any time, even with nobody around, or handle Windows administrator prompts, click Install.")'

echo "Marca $ARCUSDESK_NOME aplicada (servidor $ARCUSDESK_SERVIDOR)."
