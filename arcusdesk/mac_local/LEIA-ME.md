# Build do Mac (chip Apple) no Mac do escritório

Plano B para quando o GitHub não tem máquina Mac com chip Apple ("not acquired by Runner").
Espelha o job aarch64 do workflow "ArcusDesk macOS". Tudo fica em `~/projects/arcusdesk-build-mac`.

1. `bash arcusdesk/mac_local/mac_setup.sh`: instala as ferramentas (Homebrew, Rust 1.81, Flutter 3.44.9
   próprio, vcpkg) e baixa o código e a ponte Flutter–Rust do último build do GitHub. Só na 1ª vez,
   ou para trocar de versão (apague `~/projects/arcusdesk-build-mac/src` para baixar o código novo).
2. Com o ArcusCofre aberto: `bash arcusdesk/mac_local/mac_build.sh`. Compila, assina com o
   Developer ID da Arcus Tecnologia e notariza. Se o `create-dmg` falhar (precisa do Finder), rode
   `bash arcusdesk/mac_local/mac_dmg.sh`, que gera o .dmg com `hdiutil` e notariza.
3. Publique: `gh release upload arcusdesk-<versão> ~/projects/arcusdesk-build-mac/arcusdesk-<versão>-aarch64.dmg --clobber`
   e depois `bash arcusdesk/publicar_site.sh <versão>`.

Ajuste específico do Xcode 27: os pods precisam de MACOSX_DEPLOYMENT_TARGET >= 12 (o mac_build.sh
aplica no Podfile).
