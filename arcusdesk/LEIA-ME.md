# ArcusDesk

Acesso remoto da Arcus Sistemas. É o RustDesk (AGPL-3.0, https://github.com/rustdesk/rustdesk)
com a marca Arcus e apontando para o servidor próprio da Arcus. Este repositório é público
por exigência da licença AGPL.

## Como funciona

- `config.env`: nome, servidor e chave pública do servidor.
- `aplicar_marca.sh`: troca nome, servidor, chave e ícones no código do RustDesk antes de compilar.
- `icones/`: ícones do ArcusDesk (gerados a partir da logo Arcus).
- `.github/workflows/arcusdesk-windows.yml`: build do Windows x64. Para rodar, vá em Actions,
  "ArcusDesk Windows" e clique em "Run workflow". O `.exe` sai no release `arcusdesk-<versão>`.

## Servidor

RustDesk Server OSS (hbbs e hbbr) em desk.arcusweb.com.br (178.128.72.32, registro A no Cloudflare SEM proxy), como serviços systemd
`arcusdesk-hbbs` e `arcusdesk-hbbr`. Portas TCP 21115 a 21119 e UDP 21116. Só aceita
clientes com a chave deste build (opção `-k _`).

## Atualizar a versão do RustDesk

1. Trazer a nova tag do RustDesk para esta branch (merge ou rebase).
2. Rodar `bash arcusdesk/aplicar_marca.sh` numa cópia limpa. Se algum padrão não for
   encontrado, o script para e mostra qual. Ajuste o padrão no script.
3. Atualizar `TAG_NAME` no workflow e rodar o build.
