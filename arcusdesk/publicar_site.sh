#!/usr/bin/env bash
# Publica a página e os instaladores do ArcusDesk em https://desk.arcus.com.br
# Uso: bash arcusdesk/publicar_site.sh 1.5.3
# Pega do release arcusdesk-<versão> no GitHub:
#   arcusdesk-<versão>-x86_64.exe    -> download/ArcusDesk.exe
#   arcusdesk-<versão>-aarch64.dmg   -> download/ArcusDesk-Mac-Apple.dmg
#   arcusdesk-<versão>-x86_64.dmg    -> download/ArcusDesk-Mac-Intel.dmg
# Antes de subir, copia o que está no ar para /root/backup_arcusdesk_site_<data>.
set -euo pipefail

VERSAO="${1:?informe a versão, ex.: 1.5.3}"
REPO=arcussistemas/arcusdesk
HOST=arcus-gestao
DESTINO=/var/www/arcusdesk
SITE="$(cd "$(dirname "$0")/site" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/download"

tamanho() {
  local bytes
  bytes=$(stat -f %z "$1" 2>/dev/null || stat -c %s "$1")
  python3 -c "print(f'{$bytes/1048576:.0f} MB')"
}

baixar() { # asset do release, nome publicado
  gh release download "arcusdesk-$VERSAO" -R "$REPO" -p "$1" -D "$TMP/gh" --clobber
  mv "$TMP/gh/$1" "$TMP/download/$2"
  tamanho "$TMP/download/$2"
}

TAM_WIN=$(baixar "arcusdesk-$VERSAO-x86_64.exe" ArcusDesk.exe)
TAM_MAC_ARM=$(baixar "arcusdesk-$VERSAO-aarch64.dmg" ArcusDesk-Mac-Apple.dmg)
TAM_MAC_INTEL=$(baixar "arcusdesk-$VERSAO-x86_64.dmg" ArcusDesk-Mac-Intel.dmg)
echo "Windows $TAM_WIN, Mac Apple $TAM_MAC_ARM, Mac Intel $TAM_MAC_INTEL"

(cd "$TMP/download" && shasum -a 256 ArcusDesk.exe ArcusDesk-Mac-Apple.dmg ArcusDesk-Mac-Intel.dmg > SHA256SUMS)
sed -e "s/__TAM_WIN__/$TAM_WIN/g" -e "s/__TAM_MAC_ARM__/$TAM_MAC_ARM/g" \
    -e "s/__TAM_MAC_INTEL__/$TAM_MAC_INTEL/g" -e "s/__VERSAO__/$VERSAO/g" \
    "$SITE/index.html" > "$TMP/index.html"
if grep -q "__" "$TMP/index.html"; then echo "ERRO: marcador sem preencher no index.html" >&2; exit 1; fi
cp "$SITE/logo.png" "$SITE/icone.png" "$SITE/favicon.png" "$TMP/"

ssh "$HOST" "set -e; B=/root/backup_arcusdesk_site_\$(date +%Y%m%d_%H%M); mkdir -p \$B; cp -a $DESTINO/. \$B/; echo backup=\$B; install -d -m 755 $DESTINO/download"
scp -q "$TMP/index.html" "$TMP/logo.png" "$TMP/icone.png" "$TMP/favicon.png" "$HOST:$DESTINO/"
scp -q "$TMP/download/"* "$HOST:$DESTINO/download/"
ssh "$HOST" "chmod 644 $DESTINO/*.* $DESTINO/download/*; rm -rf $DESTINO/previa $DESTINO/logo.svg; cd $DESTINO/download && sha256sum -c SHA256SUMS"
echo "Publicado: https://desk.arcus.com.br"
