# Code signing policy

Windows builds are currently unsigned; signing with a commercial code signing certificate in the name of
Arcus Tecnologia LTDA is being set up. macOS builds are signed with the Developer ID of Arcus Tecnologia LTDA
and notarized by Apple.

## Project

ArcusDesk is a remote desktop application used by Arcus Tecnologia support staff to help its
customers, with the customer's explicit permission (the customer gives the ID and one-time
password shown on screen, and can end the session at any time). It is a visible GitHub fork of
[RustDesk](https://github.com/rustdesk/rustdesk) (AGPL-3.0), which publishes signed builds.
ArcusDesk keeps the AGPL-3.0 license for all of its code and adds no proprietary component.

The ArcusDesk changes live in the [`arcusdesk/`](arcusdesk/) folder and in the
[`ArcusDesk Windows`](.github/workflows/arcusdesk-windows.yml) and
[`ArcusDesk macOS`](.github/workflows/arcusdesk-macos.yml) workflows:

- `arcusdesk/aplicar_marca.sh` applies the name, icons, colors and the connection server
  (`desk.arcus.com.br`) on top of the upstream source before building;
- every release is built by GitHub Actions from the source code in this repository, on the
  `arcusdesk` branch, which is based on upstream release tags (currently `1.5.3`).

Download page: <https://arcusdesk.com.br>

## Team roles

- Committers and reviewers: [repository owner](https://github.com/arcussistemas)
- Approvers: [repository owner](https://github.com/arcussistemas)

Every signing request is approved manually by an approver. All team members use multi-factor
authentication on GitHub and on the signing service.

## Privacy policy

This program will not transfer any information to other networked systems unless specifically
requested by the user or the person installing or operating it.

When a remote session is started, ArcusDesk connects only to the Arcus Tecnologia server
(`desk.arcus.com.br`), which brokers and relays the connection between the two computers. The
server does not record the screen, keyboard, or files of the session.
