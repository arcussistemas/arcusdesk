#!/usr/bin/env bash
# Publica a página e o .exe do ArcusDesk em https://desk.arcus.com.br
# Uso: bash arcusdesk/publicar_site.sh 1.5.3
# Pega o arcusdesk-<versão>-x86_64.exe do release arcusdesk-<versão> no GitHub,
# guarda o .exe anterior em /root/backup_arcusdesk_site_<data> e sobe tudo.
set -euo pipefail

VERSAO="${1:?informe a versão, ex.: 1.5.3}"
REPO=arcussistemas/arcusdesk
HOST=arcus-gestao
DESTINO=/var/www/arcusdesk
SITE="$(cd "$(dirname "$0")/site" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

gh release download "arcusdesk-$VERSAO" -R "$REPO" -p "arcusdesk-$VERSAO-x86_64.exe" -D "$TMP"
EXE="$TMP/arcusdesk-$VERSAO-x86_64.exe"
BYTES=$(stat -f %z "$EXE" 2>/dev/null || stat -c %s "$EXE")
TAMANHO=$(python3 -c "print(f'{$BYTES/1048576:.1f} MB'.replace('.', ','))")
SHA=$(shasum -a 256 "$EXE" | cut -d' ' -f1)
echo "versão $VERSAO, $TAMANHO, sha256 $SHA"

sed -e "s/__TAMANHO__/$TAMANHO/" -e "s/__VERSAO__/$VERSAO/" "$SITE/index.html" > "$TMP/index.html"
cp "$SITE/logo.png" "$SITE/icone.png" "$SITE/favicon.png" "$TMP/"
cp "$EXE" "$TMP/ArcusDesk.exe"
echo "$SHA  ArcusDesk.exe" > "$TMP/ArcusDesk.exe.sha256"

ssh "$HOST" "set -e; B=/root/backup_arcusdesk_site_\$(date +%Y%m%d_%H%M); mkdir -p \$B; cp -a $DESTINO/. \$B/ 2>/dev/null || true; echo backup=\$B; install -d -m 755 $DESTINO/download"
scp -q "$TMP/index.html" "$TMP/logo.png" "$TMP/icone.png" "$TMP/favicon.png" "$HOST:$DESTINO/"
scp -q "$TMP/ArcusDesk.exe" "$TMP/ArcusDesk.exe.sha256" "$HOST:$DESTINO/download/"
ssh "$HOST" "chmod 644 $DESTINO/*.* $DESTINO/download/*; rm -rf $DESTINO/previa; cd $DESTINO/download && sha256sum -c ArcusDesk.exe.sha256"
echo "Publicado: https://desk.arcus.com.br"
