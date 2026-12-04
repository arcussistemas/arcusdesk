#!/usr/bin/env bash
# Publica a página e os instaladores do ArcusDesk em https://arcusdesk.com.br
# Uso: bash arcusdesk/publicar_site.sh 1.5.3
# Pega do release arcusdesk-<versão> no GitHub:
#   arcusdesk-<versão>-x86_64.exe    -> download/ArcusDesk-Instalador.exe (não pode ser ArcusDesk.exe: a instalação faz taskkill /IM ArcusDesk.exe e mataria o próprio instalador)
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

TAM_WIN=$(baixar "arcusdesk-$VERSAO-x86_64.exe" ArcusDesk-Instalador.exe)
ARQUIVOS="ArcusDesk-Instalador.exe"
# O Mac entra quando os dois .dmg existirem no release; até lá a página sai só com o Windows.
ASSETS=$(gh release view "arcusdesk-$VERSAO" -R "$REPO" --json assets --jq '.assets[].name')
if grep -qx "arcusdesk-$VERSAO-aarch64.dmg" <<<"$ASSETS" && grep -qx "arcusdesk-$VERSAO-x86_64.dmg" <<<"$ASSETS"; then
  TAM_MAC_ARM=$(baixar "arcusdesk-$VERSAO-aarch64.dmg" ArcusDesk-Mac-Apple.dmg)
  TAM_MAC_INTEL=$(baixar "arcusdesk-$VERSAO-x86_64.dmg" ArcusDesk-Mac-Intel.dmg)
  ARQUIVOS="$ARQUIVOS ArcusDesk-Mac-Apple.dmg ArcusDesk-Mac-Intel.dmg"
  echo "Windows $TAM_WIN, Mac Apple $TAM_MAC_ARM, Mac Intel $TAM_MAC_INTEL"
  cp "$SITE/index.html" "$TMP/base.html"
else
  TAM_MAC_ARM=x; TAM_MAC_INTEL=x
  echo "Windows $TAM_WIN (Mac ainda não está no release: página sai só com Windows)"
  perl -0777 -pe 's/[ \t]*<!--MAC-->.*?<!--\/MAC-->\n?//gs' "$SITE/index.html" > "$TMP/base.html"
fi

(cd "$TMP/download" && shasum -a 256 $ARQUIVOS > SHA256SUMS)
sed -e "s/__TAM_WIN__/$TAM_WIN/g" -e "s/__TAM_MAC_ARM__/$TAM_MAC_ARM/g" \
    -e "s/__TAM_MAC_INTEL__/$TAM_MAC_INTEL/g" -e "s/__VERSAO__/$VERSAO/g" -e "s/__REV__/$(date +%Y%m%d%H%M)/g" \
    "$TMP/base.html" > "$TMP/index.html"
if grep -q "__" "$TMP/index.html"; then echo "ERRO: marcador sem preencher no index.html" >&2; exit 1; fi
cp "$SITE/logo.png" "$SITE/icone.png" "$SITE/favicon.png" "$SITE/og.jpg" "$TMP/"

ssh "$HOST" "set -e; B=/root/backup_arcusdesk_site_\$(date +%Y%m%d_%H%M); mkdir -p \$B; cp -a $DESTINO/. \$B/; echo backup=\$B; install -d -m 755 $DESTINO/download"
scp -q "$TMP/index.html" "$TMP/logo.png" "$TMP/icone.png" "$TMP/favicon.png" "$TMP/og.jpg" "$HOST:$DESTINO/"
(cd "$TMP/download" && scp -q $ARQUIVOS SHA256SUMS "$HOST:$DESTINO/download/")
ssh "$HOST" "chmod 644 $DESTINO/*.* $DESTINO/download/*; rm -rf $DESTINO/previa $DESTINO/logo.svg $DESTINO/download/ArcusDesk.exe; cd $DESTINO/download && sha256sum -c SHA256SUMS"
echo "Publicado: https://arcusdesk.com.br"
