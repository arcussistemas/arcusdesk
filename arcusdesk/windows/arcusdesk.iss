; Instalador do ArcusDesk para Windows (Inno Setup 6).
; Substitui o .exe autoextraível do RustDesk: em vez de extrair e rodar um .exe escondido em AppData,
; instala de forma visível em %LOCALAPPDATA%\Programs\ArcusDesk (sem pedir administrador), cria atalho,
; aparece em "Aplicativos instalados" e abre o ArcusDesk no fim.
; O acesso sem ninguém do outro lado (serviço do Windows) continua sendo instalado pelo botão
; "Instalar" de dentro do app.
;
; Compilado no workflow "ArcusDesk Windows":
;   ISCC.exe /DAppVersion=1.5.3 /DSourceDir=<pasta com ArcusDesk.exe e DLLs> /DOutputDir=<saída> arcusdesk.iss

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\rustdesk"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\SignOutput"
#endif

[Setup]
AppId={{6C1E2A57-3B7F-4C2E-9E0B-5A1D7C4F8A21}
AppName=ArcusDesk
AppVersion={#AppVersion}
AppVerName=ArcusDesk {#AppVersion}
AppPublisher=Arcus Tecnologia LTDA
AppPublisherURL=https://arcusdesk.com.br
AppSupportURL=https://wa.me/553496951756
AppCopyright=Arcus Tecnologia LTDA. ArcusDesk é baseado no RustDesk (AGPL-3.0).
VersionInfoCompany=Arcus Tecnologia LTDA
VersionInfoDescription=Instalador do ArcusDesk (acesso remoto do suporte Arcus)
VersionInfoProductName=ArcusDesk
VersionInfoVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\ArcusDesk
DisableDirPage=yes
DisableProgramGroupPage=yes
DefaultGroupName=ArcusDesk
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
SetupIconFile=..\icones\icon.ico
UninstallDisplayIcon={app}\ArcusDesk.exe
UninstallDisplayName=ArcusDesk
OutputDir={#OutputDir}
OutputBaseFilename=arcusdesk-{#AppVersion}-x86_64
Compression=lzma2/max
SolidCompression=yes
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
ptbr.WelcomeLabel2=Este assistente vai instalar o [name/ver] neste computador.%n%nO ArcusDesk é o acesso remoto do suporte da Arcus Tecnologia. O técnico só entra com o ID e a senha que aparecem na sua tela, e você pode encerrar a conexão a qualquer momento.

[Tasks]
Name: "atalho"; Description: "Criar atalho na Área de Trabalho"; GroupDescription: "Atalhos:"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\ArcusDesk"; Filename: "{app}\ArcusDesk.exe"
Name: "{userdesktop}\ArcusDesk"; Filename: "{app}\ArcusDesk.exe"; Tasks: atalho

[Run]
Filename: "{app}\ArcusDesk.exe"; Description: "Abrir o ArcusDesk agora"; Flags: nowait postinstall skipifsilent
