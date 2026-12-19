; FolderDock — Inno Setup installer script.
; Compiled in CI with:
;   ISCC.exe installer\FolderDock.iss /DVersion=<semver> /DArch=<x64|arm64> /DSourceDir=<publish dir>

#ifndef Version
  #define Version "0.0.0"
#endif
#ifndef DisplayVersion
  #define DisplayVersion Version
#endif
#ifndef Arch
  #define Arch "x64"
#endif
#ifndef SourceDir
  #define SourceDir "..\bin\x64\Release\net8.0-windows10.0.19041.0\win-x64\publish"
#endif

#define MyAppName "FolderDock"
#define MyAppExe "FolderDock.exe"
#define MyAppPublisher "zkelo"
#define MyAppURL "https://github.com/zkelo/FolderDock"

[Setup]
AppId={{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}
AppName={#MyAppName}
AppVersion={#DisplayVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases

; Default to Program Files and let the user choose a different installation folder.
DefaultDirName={autopf}\{#MyAppName}
DisableDirPage=no

; Let the user choose a Start Menu folder or skip creating one.
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=no
AllowNoIcons=yes

; Show the MIT license agreement.
LicenseFile=..\LICENSE

; The installer uses this icon. The installed executable has its own embedded icon.
SetupIconFile=..\Assets\FolderDock.ico

OutputDir=..
OutputBaseFilename=FolderDock-Setup-{#Version}-{#Arch}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
UninstallDisplayIcon={app}\{#MyAppExe}
UninstallDisplayName={#MyAppName}

; SignPath checks product-name and product-version in the installer's version resources.
VersionInfoProductName={#MyAppName}
VersionInfoVersion={#Version}
VersionInfoProductVersion={#Version}
VersionInfoProductTextVersion={#DisplayVersion}

#if Arch == "arm64"
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
#else
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
#endif

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "ukrainian"; MessagesFile: "compiler:Languages\Ukrainian.isl"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"; Comment: "FolderDock — folders on the taskbar"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"

[Run]
; Only the initiating user can safely migrate their login preference after a move.
Filename: "{app}\{#MyAppExe}"; Parameters: "--migrate-startup-from ""{code:GetPreviousExecutable}"""; Flags: runasoriginaluser waituntilterminated; Check: InstallationMoved
Filename: "{app}\{#MyAppExe}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent
; A silent in-app update terminates the resident process. Restore it without
; showing the manager or changing the user's startup preference.
Filename: "{app}\{#MyAppExe}"; Parameters: "--background"; Flags: nowait runasoriginaluser skipifnotsilent

[Code]
// Silently uninstall the previous version before installing the new one.
// Inno Setup registers the uninstaller under the "<AppId>_is1" key.
const
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1';
  StartupRunKey = 'Software\Microsoft\Windows\CurrentVersion\Run';

var
  PreviousExecutable: String;

function GetPreviousExecutable(Param: String): String;
begin
  Result := PreviousExecutable;
end;

function InstallationMoved(): Boolean;
begin
  Result := (PreviousExecutable <> '') and
    (CompareText(PreviousExecutable, ExpandConstant('{app}\{#MyAppExe}')) <> 0);
end;

function KeepStartupRegistration(): Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 1 to ParamCount do
    if CompareText(ParamStr(Index), '/KEEPSTARTUP') = 0 then
    begin
      Result := True;
      Exit;
    end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Command, ExpectedCommand: String;
  ResultCode: Integer;
begin
  if CurUninstallStep <> usUninstall then
    Exit;

  // The prepared popup keeps FolderDock resident even with no visible window.
  // Release its executable/DLL handles before the uninstaller removes files.
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM {#MyAppExe}', '',
    SW_HIDE, ewWaitUntilTerminated, ResultCode);
  if KeepStartupRegistration() then
    Exit;

  // Remove only this installation's current-user registration. An upgrade
  // keeps it, including Windows' separate Startup Apps enable/disable choice.
  ExpectedCommand := '"' + ExpandConstant('{app}\{#MyAppExe}') + '" --background';
  if RegQueryStringValue(HKCU, StartupRunKey, 'FolderDock', Command) and
     (CompareText(Command, ExpectedCommand) = 0) then
  begin
    RegDeleteValue(HKCU, StartupRunKey, 'FolderDock');
    RegDeleteValue(HKCU, 'Software\FolderDock', 'StartupConfigured');
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Uninst: String;
  ResultCode, Waited: Integer;
begin
  Result := '';
  // HKA selects the registration for the chosen installation scope.
  if not RegQueryStringValue(HKA, UninstallKey, 'UninstallString', Uninst) then
    Exit;
  if not IsAdminInstallMode and IsAdmin then
  begin
    Result := 'Launch Setup without elevation to upgrade the current-user installation.';
    Exit;
  end;
  Uninst := RemoveQuotes(Uninst);
  if (Uninst = '') or not FileExists(Uninst) then
  begin
    Result := 'The registered FolderDock uninstaller could not be found.';
    Exit;
  end;

  // Close the running application to release its file locks.
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM {#MyAppExe}', '',
    SW_HIDE, ewWaitUntilTerminated, ResultCode);

  if not Exec(Uninst, '/VERYSILENT /NORESTART /SUPPRESSMSGBOXES /KEEPSTARTUP', '',
    SW_HIDE, ewWaitUntilTerminated, ResultCode) or (ResultCode <> 0) then
  begin
    Result := 'Failed to remove the previous version (exit code ' + IntToStr(ResultCode) + ').';
    Exit;
  end;

  // The uninstaller starts a temporary copy (_iu14D.tmp) and exits before removal finishes.
  // Wait up to 30 seconds for unins*.exe to disappear.
  Waited := 0;
  while FileExists(Uninst) and (Waited < 30000) do
  begin
    Sleep(250);
    Waited := Waited + 250;
  end;
  if FileExists(Uninst) then
    Result := 'The previous FolderDock uninstall did not finish in time.'
  else
    PreviousExecutable := AddBackslash(ExtractFileDir(Uninst)) + '{#MyAppExe}';
end;
