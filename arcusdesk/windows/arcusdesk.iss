; Instalador do ArcusDesk para Windows (Inno Setup 6).
; Substitui o .exe autoextraível do RustDesk. Pede administrador uma vez, desempacota os arquivos numa
; pasta temporária e chama a instalação do próprio ArcusDesk (ArcusDesk.exe --silent-install), que:
; copia para C:\Program Files\ArcusDesk, instala o serviço (acesso sem ninguém do outro lado), cria um
; único atalho e uma única entrada em "Aplicativos instalados". O Inno não cria atalho nem desinstalador
; próprio, senão ficariam duas instalações (foi o problema da versão por usuário de 02/12/2026).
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
; {app} não é usado: a instalação de verdade é feita pelo ArcusDesk em Program Files.
DefaultDirName={autopf}\ArcusDesk
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
Uninstallable=no
CreateUninstallRegKey=no
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
SetupIconFile=..\icones\icon.ico
OutputDir={#OutputDir}
OutputBaseFilename=arcusdesk-{#AppVersion}-x86_64
Compression=lzma2/max
SolidCompression=yes
CloseApplications=no

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Messages]
ptbr.WelcomeLabel2=Este assistente vai instalar o [name/ver] neste computador.%n%nO ArcusDesk é o acesso remoto do suporte da Arcus Tecnologia. O técnico só entra com o ID e a senha que aparecem na sua tela, e você pode encerrar a conexão a qualquer momento.%n%nClique em Avançar para instalar.
ptbr.StatusRunProgram=Instalando o ArcusDesk...

[Files]
; Pasta própria dentro do temporário: a instalação do ArcusDesk copia a pasta inteira do ArcusDesk.exe.
Source: "{#SourceDir}\*"; DestDir: "{tmp}\pacote"; Flags: ignoreversion recursesubdirs createallsubdirs deleteafterinstall

[Run]
Filename: "{tmp}\pacote\ArcusDesk.exe"; Parameters: "--silent-install"; StatusMsg: "Instalando o ArcusDesk..."; Flags: waituntilterminated runhidden
Filename: "{autopf}\ArcusDesk\ArcusDesk.exe"; Description: "Abrir o ArcusDesk agora"; Flags: nowait postinstall skipifsilent runasoriginaluser

[Code]
// Remove a versão por usuário de 02/12/2026 (instalada em %LOCALAPPDATA%\Programs\ArcusDesk),
// para não ficar atalho e entrada duplicados nas máquinas que já testaram.
procedure CurStepChanged(CurStep: TSetupStep);
var
  Desinst: String;
  Res: Integer;
begin
  if CurStep = ssInstall then
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{6C1E2A57-3B7F-4C2E-9E0B-5A1D7C4F8A21}_is1', 'UninstallString', Desinst) then
      Exec(RemoveQuotes(Desinst), '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_HIDE, ewWaitUntilTerminated, Res);
end;
