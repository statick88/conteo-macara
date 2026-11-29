; Build with Inno Setup 6.2+ on Windows: ISCC.exe installers\windows\conteo-macara.iss
#define ProductName "Conteo Macará"
#define PayloadDir "conteo-macara-payload"

[Setup]
AppId={{6309AB34-7468-4D5F-9570-559DA43E7C51}
AppName={#ProductName}
AppVersion=0.1.0
AppPublisher=Conteo
DefaultDirName={tmp}\{#PayloadDir}
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=Conteo-Macara-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
Uninstallable=no

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Messages]
spanish.WelcomeLabel1=Instalador local de Conteo Macará
spanish.WelcomeLabel2=Requiere Docker Desktop en ejecución. Solo usa HTTP en 127.0.0.1.

[Files]
; Explicit runtime allowlist: never package arbitrary local or untracked files.
Source: "..\..\Dockerfile"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\compose.yaml"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\requirements.txt"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\app.py"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\catalog_page.py"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\pilot-registration.html"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\pilot-panel.html"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\catalogs\*"; DestDir: "{tmp}\{#PayloadDir}\catalogs"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\fixtures\*"; DestDir: "{tmp}\{#PayloadDir}\fixtures"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\design\saraguro-actas\01-captura.html"; DestDir: "{tmp}\{#PayloadDir}\design\saraguro-actas"; Flags: ignoreversion
Source: "install.ps1"; DestDir: "{tmp}\{#PayloadDir}\installers\windows"; Flags: ignoreversion

[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  if CurStep = ssPostInstall then begin
    WizardForm.StatusLabel.Caption := 'Instalando Conteo Macará con Docker Desktop...';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
      '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{tmp}\{#PayloadDir}\installers\windows\install.ps1') + '"',
      '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('No se pudo iniciar el instalador de Conteo Macará.')
    else if ResultCode <> 0 then
      RaiseException(Format('La instalación de Conteo Macará falló (código %d).', [ResultCode]));
  end;
end;
