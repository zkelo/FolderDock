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
Name: "english"; MessagesFile: "compiler:Default.isl,Languages\en-US.isl"
Name: "afrikaans"; MessagesFile: "Languages\af.isl"
Name: "amharic"; MessagesFile: "Languages\am.isl"
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl,Languages\ar.isl"
Name: "armenian"; MessagesFile: "compiler:Languages\Armenian.isl,Languages\hy.isl"
Name: "azerbaijan"; MessagesFile: "Languages\az-Latn.isl"
Name: "basque"; MessagesFile: "Languages\eu.isl"
Name: "belarusian"; MessagesFile: "Languages\be.isl"
Name: "bengali"; MessagesFile: "Languages\bn.isl"
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl,Languages\pt-BR.isl"
Name: "bulgarian"; MessagesFile: "compiler:Languages\Bulgarian.isl,Languages\bg.isl"
Name: "burmese"; MessagesFile: "Languages\my.isl"
Name: "catalan"; MessagesFile: "compiler:Languages\Catalan.isl,Languages\ca.isl"
Name: "chinesesimplified"; MessagesFile: "Languages\zh-Hans.isl"
Name: "chinesetraditional"; MessagesFile: "Languages\zh-Hant.isl"
Name: "corsican"; MessagesFile: "compiler:Languages\Corsican.isl,Languages\co.isl"
Name: "croatian"; MessagesFile: "Languages\hr.isl"
Name: "czech"; MessagesFile: "compiler:Languages\Czech.isl,Languages\cs.isl"
Name: "danish"; MessagesFile: "compiler:Languages\Danish.isl,Languages\da.isl"
Name: "dutch"; MessagesFile: "compiler:Languages\Dutch.isl,Languages\nl.isl"
Name: "estonian"; MessagesFile: "Languages\et.isl"
Name: "farsi"; MessagesFile: "Languages\fa.isl"
Name: "filipino"; MessagesFile: "Languages\fil.isl"
Name: "finnish"; MessagesFile: "compiler:Languages\Finnish.isl,Languages\fi.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl,Languages\fr.isl"
Name: "galician"; MessagesFile: "Languages\gl.isl"
Name: "georgian"; MessagesFile: "Languages\ka.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl,Languages\de.isl"
Name: "greek"; MessagesFile: "Languages\el.isl"
Name: "gujarati"; MessagesFile: "Languages\gu.isl"
Name: "hausa"; MessagesFile: "Languages\ha-Latn.isl"
Name: "hebrew"; MessagesFile: "compiler:Languages\Hebrew.isl,Languages\he.isl"
Name: "hindi"; MessagesFile: "Languages\hi.isl"
Name: "hungarian"; MessagesFile: "compiler:Languages\Hungarian.isl,Languages\hu.isl"
Name: "icelandic"; MessagesFile: "Languages\is.isl"
Name: "igbo"; MessagesFile: "Languages\ig.isl"
Name: "indonesian"; MessagesFile: "Languages\id.isl"
Name: "irish"; MessagesFile: "Languages\ga.isl"
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl,Languages\it.isl"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl,Languages\ja.isl"
Name: "javanese"; MessagesFile: "Languages\jv-Latn.isl"
Name: "kannada"; MessagesFile: "Languages\kn.isl"
Name: "kazakh"; MessagesFile: "Languages\kk.isl"
Name: "khmer"; MessagesFile: "Languages\km.isl"
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl,Languages\ko.isl"
Name: "latvian"; MessagesFile: "Languages\lv.isl"
Name: "lithuanian"; MessagesFile: "Languages\lt.isl"
Name: "malayalam"; MessagesFile: "Languages\ml.isl"
Name: "malaysian"; MessagesFile: "Languages\ms.isl"
Name: "marathi"; MessagesFile: "Languages\mr.isl"
Name: "nepali"; MessagesFile: "Languages\ne.isl"
Name: "norwegian"; MessagesFile: "compiler:Languages\Norwegian.isl,Languages\nb.isl"
Name: "odia"; MessagesFile: "Languages\or.isl"
Name: "pashto"; MessagesFile: "Languages\ps.isl"
Name: "polish"; MessagesFile: "compiler:Languages\Polish.isl,Languages\pl.isl"
Name: "portuguese"; MessagesFile: "compiler:Languages\Portuguese.isl,Languages\pt-PT.isl"
Name: "punjabi"; MessagesFile: "Languages\pa-IN.isl"
Name: "romanian"; MessagesFile: "Languages\ro.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl,Languages\ru.isl"
Name: "serbiancyrillic"; MessagesFile: "Languages\sr-Cyrl.isl"
Name: "serbianlatin"; MessagesFile: "Languages\sr-Latn.isl"
Name: "sinhala"; MessagesFile: "Languages\si.isl"
Name: "slovak"; MessagesFile: "compiler:Languages\Slovak.isl,Languages\sk.isl"
Name: "slovenian"; MessagesFile: "compiler:Languages\Slovenian.isl,Languages\sl.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl,Languages\es.isl"
Name: "swahili"; MessagesFile: "Languages\sw.isl"
Name: "swedish"; MessagesFile: "compiler:Languages\Swedish.isl,Languages\sv.isl"
Name: "tamil"; MessagesFile: "compiler:Languages\Tamil.isl,Languages\ta.isl"
Name: "telugu"; MessagesFile: "Languages\te.isl"
Name: "thai"; MessagesFile: "compiler:Languages\Thai.isl,Languages\th.isl"
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl,Languages\tr.isl"
Name: "ukrainian"; MessagesFile: "compiler:Languages\Ukrainian.isl,Languages\uk.isl"
Name: "urdu"; MessagesFile: "Languages\ur.isl"
Name: "uzbek"; MessagesFile: "Languages\uz-Latn.isl"
Name: "vietnamese"; MessagesFile: "Languages\vi.isl"
Name: "welsh"; MessagesFile: "Languages\cy.isl"
Name: "yoruba"; MessagesFile: "Languages\yo.isl"
Name: "zulu"; MessagesFile: "Languages\zu.isl"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"; Comment: "{cm:ShortcutComment}"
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
    Result := CustomMessage('UpgradeWithoutElevation');
    Exit;
  end;
  Uninst := RemoveQuotes(Uninst);
  if (Uninst = '') or not FileExists(Uninst) then
  begin
    Result := CustomMessage('UninstallerMissing');
    Exit;
  end;

  // Close the running application to release its file locks.
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM {#MyAppExe}', '',
    SW_HIDE, ewWaitUntilTerminated, ResultCode);

  if not Exec(Uninst, '/VERYSILENT /NORESTART /SUPPRESSMSGBOXES /KEEPSTARTUP', '',
    SW_HIDE, ewWaitUntilTerminated, ResultCode) or (ResultCode <> 0) then
  begin
    Result := FmtMessage(CustomMessage('UninstallFailed'), [IntToStr(ResultCode)]);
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
    Result := CustomMessage('UninstallTimeout')
  else
    PreviousExecutable := AddBackslash(ExtractFileDir(Uninst)) + '{#MyAppExe}';
end;
