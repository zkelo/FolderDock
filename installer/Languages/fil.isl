; FolderDock translation based on the Inno Setup message catalog. See LICENSE.txt.

[LangOptions]
LanguageName=Filipino
LanguageID=$0464
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Pag-install
SetupWindowTitle=Pag-install ng %1
UninstallAppTitle=Pag-uninstall
UninstallAppFullTitle=Pag-uninstall ng %1

; *** Misc. common
InformationTitle=Impormasyon
ConfirmTitle=Kumpirmahin
ErrorTitle=Error

; *** SetupLdr messages
SetupLdrStartupMessage=Sisimulan na ang pag-install ng %1. Gusto mo bang magpatuloy?
LdrCannotCreateTemp=Hindi makagawa ng pansamantalang file. Itinigil ang pag-install
LdrCannotExecTemp=Hindi mapatakbo ang file sa pansamantalang folder. Itinigil ang pag-install
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nError %2: %3
SetupFileMissing=Wala ang file na %1 sa folder ng pag-install. Ayusin ang problema o kumuha ng bagong kopya ng programa.
SetupFileCorrupt=Sira ang mga file para sa pag-install. Kumuha ng bagong kopya ng programa.
SetupFileCorruptOrWrongVer=Sira ang mga file para sa pag-install o hindi tugma ang mga ito sa bersyong ito ng installer. Ayusin ang problema o kumuha ng bagong kopya ng programa.
InvalidParameter=May ipinasang di-wastong parameter sa command line:%n%n%1
SetupAlreadyRunning=Tumatakbo na ang installer.
WindowsVersionNotSupported=Hindi sinusuportahan ng programang ito ang bersyon ng Windows na gamit ng iyong computer.
WindowsServicePackRequired=Kailangan ng programang ito ang %1 Service Pack %2 o mas bago.
NotOnThisPlatform=Hindi tatakbo ang programang ito sa %1.
OnlyOnThisPlatform=Kailangang patakbuhin ang programang ito sa %1.
OnlyOnTheseArchitectures=Mai-install lang ang programang ito sa mga bersyon ng Windows na idinisenyo para sa mga sumusunod na arkitektura ng processor:%n%n%1
WinVersionTooLowError=Kailangan ng programang ito ang %1 bersyon %2 o mas bago.
WinVersionTooHighError=Hindi mai-install ang programang ito sa %1 bersyon %2 o mas bago.
AdminPrivilegesRequired=Kailangan mong mag-sign in bilang administrator para ma-install ang programang ito.
PowerUserPrivilegesRequired=Kailangan mong mag-sign in bilang administrator o miyembro ng grupong Power Users para ma-install ang programang ito.
SetupAppRunningError=Nakita ng installer na tumatakbo ang %1.%n%nIsara ang lahat ng bukas na window ng programang ito. I-click ang OK para magpatuloy o Kanselahin para lumabas.
UninstallAppRunningError=Nakita ng uninstaller na tumatakbo ang %1.%n%nIsara ang lahat ng bukas na window ng programang ito. I-click ang OK para magpatuloy o Kanselahin para lumabas.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Piliin ang paraan ng pag-install
PrivilegesRequiredOverrideInstruction=Para kanino mo gustong i-install ang programa?
PrivilegesRequiredOverrideText1=Puwedeng i-install ang %1 para sa lahat ng user (kailangan ng mga pahintulot ng administrator) o para lang sa iyo.
PrivilegesRequiredOverrideText2=Puwedeng i-install ang %1 para lang sa iyo o para sa lahat ng user (kailangan ng mga pahintulot ng administrator).
PrivilegesRequiredOverrideAllUsers=I-install para sa &lahat ng user
PrivilegesRequiredOverrideAllUsersRecommended=I-install para sa &lahat ng user (inirerekomenda)
PrivilegesRequiredOverrideCurrentUser=I-install para lang sa &akin
PrivilegesRequiredOverrideCurrentUserRecommended=I-install para lang sa &akin (inirerekomenda)

; *** Misc. errors
ErrorCreatingDir=Hindi magawa ng installer ang folder na "%1"
ErrorTooManyFilesInDir=Hindi makagawa ng file sa folder na "%1" dahil napakarami nang file sa loob nito

; *** Setup common messages
ExitSetupTitle=Lumabas sa installer
ExitSetupMessage=Hindi pa tapos ang pag-install. Kung lalabas ka ngayon, hindi mai-install ang programa.%n%nPuwede mong patakbuhin ulit ang installer sa ibang pagkakataon para matapos ang pag-install.%n%nLumabas sa installer?
AboutSetupMenuItem=&Tungkol sa installer...
AboutSetupTitle=Tungkol sa installer
AboutSetupMessage=%1 bersyon %2%n%3%n%nHome page ng %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Bumalik
ButtonNext=&Susunod >
ButtonInstall=&I-install
ButtonOK=OK
ButtonCancel=Kanselahin
ButtonYes=&Oo
ButtonYesToAll=Oo sa &lahat
ButtonNo=&Hindi
ButtonNoToAll=Hindi sa l&ahat
ButtonFinish=&Tapusin
ButtonBrowse=&Mag-browse...
ButtonWizardBrowse=Mag-b&rowse...
ButtonNewFolder=&Gumawa ng bagong folder

; *** "Select Language" dialog messages
SelectLanguageTitle=Piliin ang wika ng installer
SelectLanguageLabel=Piliin ang wikang gagamitin sa pag-install.

; *** Common wizard text
ClickNext=I-click ang Susunod para magpatuloy o Kanselahin para lumabas sa installer.
BeveledLabel=
BrowseDialogTitle=Maghanap ng folder
BrowseDialogLabel=Pumili ng folder sa listahan sa ibaba, pagkatapos ay i-click ang OK.
NewFolderName=Bagong Folder

; *** "Welcome" wizard page
WelcomeLabel1=Maligayang pagdating sa wizard sa pag-install ng [name]
WelcomeLabel2=Malapit nang magsimula ang pag-install ng [name/ver] sa iyong computer.%n%nInirerekomendang isara mo ang lahat ng iba pang app bago magpatuloy.

; *** "Password" wizard page
WizardPassword=Password
PasswordLabel1=Kailangan ng password para sa pag-install na ito.
PasswordLabel3=Ilagay ang password, pagkatapos ay i-click ang Susunod para magpatuloy. Mahalaga ang tamang paggamit ng malalaki at maliliit na titik sa password.
PasswordEditLabel=&Password:
IncorrectPassword=Mali ang inilagay mong password. Subukang muli.

; *** "License Agreement" wizard page
WizardLicense=Kasunduan sa lisensya
LicenseLabel=Basahin ang sumusunod na mahalagang impormasyon bago magpatuloy.
LicenseLabel3=Basahin ang sumusunod na kasunduan sa lisensya. Kailangan mong tanggapin ang mga tuntunin nito bago magpatuloy sa pag-install.
LicenseAccepted=&Tinatanggap ko ang kasunduan
LicenseNotAccepted=&Hindi ko tinatanggap ang kasunduan

; *** "Information" wizard pages
WizardInfoBefore=Impormasyon
InfoBeforeLabel=Basahin ang sumusunod na mahalagang impormasyon bago magpatuloy.
InfoBeforeClickLabel=Kapag handa ka nang magpatuloy sa pag-install, i-click ang Susunod.
WizardInfoAfter=Impormasyon
InfoAfterLabel=Basahin ang sumusunod na mahalagang impormasyon bago magpatuloy.
InfoAfterClickLabel=Kapag handa ka nang magpatuloy sa pag-install, i-click ang Susunod.

; *** "User Information" wizard page
WizardUserInfo=Impormasyon ng user
UserInfoDesc=Ilagay ang iyong impormasyon.
UserInfoName=&Pangalan ng user:
UserInfoOrg=&Organisasyon:
UserInfoSerial=Serial &number:
UserInfoNameRequired=Kailangan mong maglagay ng pangalan.

; *** "Select Destination Location" wizard page
WizardSelectDir=Piliin ang lokasyon ng pag-install
SelectDirDesc=Saan mo gustong i-install ang [name]?
SelectDirLabel3=Sa sumusunod na folder ilalagay ng installer ang [name].
SelectDirBrowseLabel=I-click ang Susunod para magpatuloy. Kung gusto mong pumili ng ibang folder, i-click ang Mag-browse.
DiskSpaceGBLabel=Kailangan ng hindi bababa sa [gb] GB na bakanteng espasyo sa disk.
DiskSpaceMBLabel=Kailangan ng hindi bababa sa [mb] MB na bakanteng espasyo sa disk.
CannotInstallToNetworkDrive=Hindi puwedeng mag-install sa network drive.
CannotInstallToUNCPath=Hindi puwedeng mag-install sa UNC path.
InvalidPath=Ilagay ang buong path kasama ang titik ng drive, gaya ng:%n%nC:\APP%n%no isang UNC path na ganito ang format:%n%n\\server\share
InvalidDrive=Wala o hindi ma-access ang pinili mong drive o UNC share. Pumili ng iba.
DiskSpaceWarningTitle=Kulang ang espasyo sa disk
DiskSpaceWarning=Kailangan ng hindi bababa sa %1 KB na bakanteng espasyo para sa pag-install, pero %2 KB lang ang bakante sa napiling drive.%n%nGusto mo pa rin bang magpatuloy?
DirNameTooLong=Masyadong mahaba ang pangalan o path ng folder.
InvalidDirName=Hindi wasto ang pangalan ng folder.
BadDirName32=Hindi puwedeng gamitin sa pangalan ng folder ang alinman sa mga sumusunod na character:%n%n%1
DirExistsTitle=Mayroon nang ganitong folder
DirExists=Mayroon nang folder na ito:%n%n%1%n%nGusto mo pa rin bang mag-install sa folder na ito?
DirDoesntExistTitle=Walang ganitong folder
DirDoesntExist=Wala pa ang folder na ito:%n%n%1%n%nGusto mo bang gawin ang folder na ito?

; *** "Select Components" wizard page
WizardSelectComponents=Pumili ng mga bahagi
SelectComponentsDesc=Aling mga bahagi ang gusto mong i-install?
SelectComponentsLabel2=Lagyan ng tsek ang mga bahaging gusto mong i-install at alisin ang tsek sa mga ayaw mo. I-click ang Susunod kapag handa ka nang magpatuloy.
FullInstallation=Kumpletong pag-install
CompactInstallation=Pag-install ng mahahalagang bahagi lang
CustomInstallation=Pasadyang pag-install
NoUninstallWarningTitle=May mga bahagi nang naka-install
NoUninstallWarning=Naka-install na sa iyong computer ang mga sumusunod na bahagi:%n%n%1%n%nHindi maa-uninstall ang mga ito kapag inalis mo ang tsek.%n%nGusto mo pa rin bang magpatuloy?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Kailangan ng hindi bababa sa [gb] GB na espasyo sa disk para sa mga napili mo.
ComponentsDiskSpaceMBLabel=Kailangan ng hindi bababa sa [mb] MB na espasyo sa disk para sa mga napili mo.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Pumili ng mga karagdagang gawain
SelectTasksDesc=Aling mga karagdagang gawain ang gusto mong isagawa?
SelectTasksLabel2=Piliin ang mga karagdagang gawaing gusto mong isagawa habang ini-install ang [name], pagkatapos ay i-click ang Susunod.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Pumili ng folder sa Start menu
SelectStartMenuFolderDesc=Saan mo gustong ilagay ang mga shortcut ng programa?
SelectStartMenuFolderLabel3=Gagawin ang mga shortcut ng programa sa sumusunod na folder sa Start menu.
SelectStartMenuFolderBrowseLabel=I-click ang Susunod para magpatuloy. Kung gusto mong pumili ng ibang folder, i-click ang Mag-browse.
MustEnterGroupName=Kailangan mong maglagay ng pangalan ng folder.
GroupNameTooLong=Masyadong mahaba ang pangalan o path ng folder.
InvalidGroupName=Hindi wasto ang pangalan ng folder.
BadGroupName=Hindi puwedeng gamitin sa pangalan ng folder ang alinman sa mga sumusunod na character:%n%n%1
NoProgramGroupCheck2=&Huwag gumawa ng folder sa Start menu

; *** "Ready to Install" wizard page
WizardReady=Handa nang mag-install
ReadyLabel1=Handa nang simulan ang pag-install ng [name] sa iyong computer.
ReadyLabel2a=I-click ang I-install para magpatuloy sa pag-install, o Bumalik para repasuhin o baguhin ang mga setting.
ReadyLabel2b=I-click ang I-install para magpatuloy sa pag-install.
ReadyMemoUserInfo=Impormasyon ng user:
ReadyMemoDir=Lokasyon ng pag-install:
ReadyMemoType=Uri ng pag-install:
ReadyMemoComponents=Mga napiling bahagi:
ReadyMemoGroup=Folder sa Start menu:
ReadyMemoTasks=Mga karagdagang gawain:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Dina-download ang mga file...
ButtonStopDownload=&Ihinto ang pag-download
StopDownload=Sigurado ka bang gusto mong ihinto ang pag-download?
ErrorDownloadAborted=Itinigil ang pag-download
ErrorDownloadFailed=Nabigo ang pag-download: %1 %2
ErrorDownloadSizeFailed=Hindi makuha ang laki ng file: %1 %2
ErrorProgress=Hindi wastong progreso: %1 sa %2
ErrorFileSize=Hindi wasto ang laki ng file. Inaasahan ang %1 pero %2 ang nakita

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Ine-extract ang mga file...
ButtonStopExtraction=&Ihinto ang pag-extract
StopExtraction=Sigurado ka bang gusto mong ihinto ang pag-extract?
ErrorExtractionAborted=Itinigil ang pag-extract
ErrorExtractionFailed=Nabigo ang pag-extract: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Mali ang password
ArchiveIsCorrupted=Sira ang archive
ArchiveUnsupportedFormat=Hindi sinusuportahan ang format ng archive

; *** "Preparing to Install" wizard page
WizardPreparing=Naghahanda sa pag-install
PreparingDesc=Naghahanda ang installer na i-install ang [name] sa iyong computer.
PreviousInstallNotCompleted=Hindi natapos ang naunang pag-install o pag-uninstall ng isang programa. Kailangan mong i-restart ang iyong computer para matapos iyon.%n%nPagkatapos mag-restart, patakbuhin ulit ang installer para matapos ang pag-install ng [name].
CannotContinue=Hindi maipagpatuloy ang pag-install. I-click ang Kanselahin para lumabas.
ApplicationsFound=Ginagamit ng mga sumusunod na app ang mga file na kailangang i-update ng installer. Inirerekomendang payagan mo ang installer na awtomatikong isara ang mga app na ito.
ApplicationsFound2=Ginagamit ng mga sumusunod na app ang mga file na kailangang i-update ng installer. Inirerekomendang payagan mo ang installer na awtomatikong isara ang mga app na ito. Pagkatapos ng pag-install, susubukan ng installer na buksan ulit ang mga app.
CloseApplications=&Awtomatikong isara ang mga app
DontCloseApplications=&Huwag isara ang mga app
ErrorCloseApplications=Hindi awtomatikong naisara ng installer ang lahat ng app. Bago magpatuloy, inirerekomendang isara mo ang lahat ng app na gumagamit ng mga file na kailangang i-update ng installer.
PrepareToInstallNeedsRestart=Kailangang i-restart ng installer ang iyong computer. Pagkatapos mag-restart, patakbuhin ulit ang installer para matapos ang pag-install ng [name].%n%nGusto mo bang mag-restart ngayon?

; *** "Installing" wizard page
WizardInstalling=Ini-install
InstallingLabel=Maghintay habang ini-install ang [name] sa iyong computer.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Pagtatapos ng pag-install ng [name]
FinishedLabelNoIcons=Naka-install na ang [name] sa iyong computer.
FinishedLabel=Naka-install na ang [name] sa iyong computer. Puwede mong buksan ang app gamit ang mga ginawang shortcut.
ClickFinish=I-click ang Tapusin para lumabas sa installer.
FinishedRestartLabel=Kailangang i-restart ang iyong computer para matapos ang pag-install ng [name]. Gusto mo bang mag-restart ngayon?
FinishedRestartMessage=Kailangang i-restart ang iyong computer para matapos ang pag-install ng [name].%n%nGusto mo bang mag-restart ngayon?
ShowReadmeCheck=Oo, gusto kong tingnan ang README file
YesRadio=&Oo, i-restart ang computer ngayon
NoRadio=&Hindi, ako na ang magre-restart ng computer mamaya
RunEntryExec=Patakbuhin ang %1
RunEntryShellExec=Tingnan ang %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Kailangan ang susunod na disk
SelectDiskLabel2=Ipasok ang Disk %1 at i-click ang OK.%n%nKung nasa ibang folder ang mga file sa disk na ito at wala sa ipinapakita sa ibaba, ilagay ang tamang path o i-click ang Mag-browse.
PathLabel=&Path:
FileNotInDir2=Hindi makita ang file na "%1" sa "%2". Ipasok ang tamang disk o pumili ng ibang folder.
SelectDirectoryLabel=Tukuyin ang lokasyon ng susunod na disk.

; *** Installation phase messages
SetupAborted=Hindi natapos ang pag-install.%n%nAyusin ang problema at patakbuhin ulit ang installer.
AbortRetryIgnoreSelectAction=Pumili ng gagawin
AbortRetryIgnoreRetry=&Subukang muli
AbortRetryIgnoreIgnore=&Balewalain ang error at magpatuloy
AbortRetryIgnoreCancel=Kanselahin ang pag-install
RetryCancelSelectAction=Pumili ng gagawin
RetryCancelRetry=&Subukang muli
RetryCancelCancel=Kanselahin

; *** Installation status messages
StatusClosingApplications=Isinasara ang mga app...
StatusCreateDirs=Ginagawa ang mga folder...
StatusExtractFiles=Ine-extract ang mga file...
StatusDownloadFiles=Dina-download ang mga file...
StatusCreateIcons=Ginagawa ang mga shortcut...
StatusCreateIniEntries=Ginagawa ang mga entry sa INI...
StatusCreateRegistryEntries=Ginagawa ang mga entry sa registry...
StatusRegisterFiles=Inirerehistro ang mga file...
StatusSavingUninstall=Sine-save ang impormasyon para sa pag-uninstall...
StatusRunProgram=Tinatapos ang pag-install...
StatusRestartingApplications=Muling binubuksan ang mga app...
StatusRollback=Ibinabalik sa dati ang mga binago...

; *** Misc. errors
ErrorInternal2=Internal na error: %1
ErrorFunctionFailedNoCode=Nabigo ang %1
ErrorFunctionFailed=Nabigo ang %1 (code %2)
ErrorFunctionFailedWithMessage=Nabigo ang %1 (code %2).%n%3
ErrorExecutingProgram=Hindi mapatakbo ang file:%n%1

; *** Registry errors
ErrorRegOpenKey=Nagka-error sa pagbukas ng registry key:%n%1\%2
ErrorRegCreateKey=Nagka-error sa paggawa ng registry key:%n%1\%2
ErrorRegWriteKey=Nagka-error sa pagsulat sa registry key:%n%1\%2

; *** INI errors
ErrorIniEntry=Nagka-error sa paggawa ng INI entry sa file na "%1".

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Laktawan ang file na ito (hindi inirerekomenda)
FileAbortRetryIgnoreIgnoreNotRecommended=&Balewalain ang error at magpatuloy (hindi inirerekomenda)
SourceIsCorrupted=Sira ang pinagmulang file
SourceDoesntExist=Walang pinagmulang file na "%1"
SourceVerificationFailed=Hindi ma-verify ang pinagmulang file: %1
VerificationSignatureDoesntExist=Walang signature file na "%1"
VerificationSignatureInvalid=Hindi wasto ang signature file na "%1"
VerificationKeyNotFound=Gumagamit ang signature file na "%1" ng hindi kilalang key
VerificationFileNameIncorrect=Mali ang pangalan ng file
VerificationFileTagIncorrect=Mali ang tag ng file
VerificationFileSizeIncorrect=Mali ang laki ng file
VerificationFileHashIncorrect=Mali ang hash ng file
ExistingFileReadOnly2=Hindi mapalitan ang kasalukuyang file dahil nakatakda ito sa read-only.
ExistingFileReadOnlyRetry=&Alisin ang katangiang read-only at subukang muli
ExistingFileReadOnlyKeepExisting=&Panatilihin ang kasalukuyang file
ErrorReadingExistingDest=Nagka-error habang binabasa ang kasalukuyang file:
FileExistsSelectAction=Pumili ng gagawin
FileExists2=Mayroon nang ganitong file.
FileExistsOverwriteExisting=&Palitan ang kasalukuyang file
FileExistsKeepExisting=P&anatilihin ang kasalukuyang file
FileExistsOverwriteOrKeepAll=&Gawin din ito sa mga susunod na salungatan
ExistingFileNewerSelectAction=Pumili ng gagawin
ExistingFileNewer2=Mas bago ang kasalukuyang file kaysa sa sinusubukang i-install.
ExistingFileNewerOverwriteExisting=&Palitan ang kasalukuyang file
ExistingFileNewerKeepExisting=P&anatilihin ang kasalukuyang file (inirerekomenda)
ExistingFileNewerOverwriteOrKeepAll=&Gawin din ito sa mga susunod na salungatan
ErrorChangingAttr=Nagka-error habang binabago ang mga katangian ng kasalukuyang file:
ErrorCreatingTemp=Nagka-error habang gumagawa ng file sa patutunguhang folder:
ErrorReadingSource=Nagka-error habang binabasa ang pinagmulang file:
ErrorCopying=Nagka-error habang kumokopya ng file:
ErrorDownloading=Nagka-error habang nagda-download ng file:
ErrorExtracting=Nagka-error habang nag-e-extract ng archive:
ErrorReplacingExistingFile=Nagka-error habang pinapalitan ang kasalukuyang file:
ErrorRestartReplace=Nabigo ang RestartReplace:
ErrorRenamingTemp=Nagka-error habang pinapalitan ang pangalan ng file sa patutunguhang folder:
ErrorRegisterServer=Hindi mairehistro ang DLL/OCX: %1
ErrorRegSvr32Failed=Nabigo ang RegSvr32. Exit code: %1
ErrorRegisterTypeLib=Hindi mairehistro ang type library: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bit
UninstallDisplayNameMark64Bit=64-bit
UninstallDisplayNameMarkAllUsers=Lahat ng user
UninstallDisplayNameMarkCurrentUser=Kasalukuyang user

; *** Post-installation errors
ErrorOpeningReadme=Nagka-error habang binubuksan ang README file.
ErrorRestartingComputer=Hindi na-restart ng installer ang computer. I-restart ito nang manu-mano.

; *** Uninstaller messages
UninstallNotFound=Walang file na "%1". Hindi makapag-uninstall.
UninstallOpenError=Hindi mabuksan ang file na "%1". Hindi makapag-uninstall
UninstallUnsupportedVer=Hindi nakikilala ng bersyong ito ng uninstaller ang format ng uninstall log na "%1". Hindi makapag-uninstall
UninstallUnknownEntry=May nakitang hindi kilalang entry (%1) sa uninstall log
ConfirmUninstall=Sigurado ka bang gusto mong ganap na alisin ang %1 at lahat ng bahagi nito?
UninstallOnlyOnWin64=Sa 64-bit na Windows lang puwedeng i-uninstall ang programang ito.
OnlyAdminCanUninstall=Ang mga user lang na may pahintulot ng administrator ang puwedeng mag-uninstall ng programang ito.
UninstallStatusLabel=Maghintay habang inaalis ang %1 sa iyong computer.
UninstalledAll=Matagumpay na naalis ang %1 sa iyong computer.
UninstalledMost=Tapos na ang pag-uninstall ng %1.%n%nMay ilang item na hindi naalis. Puwede mong alisin ang mga ito nang manu-mano.
UninstalledAndNeedsRestart=Kailangang i-restart ang iyong computer para matapos ang pag-uninstall ng %1.%n%nGusto mo bang mag-restart ngayon?
UninstallDataCorrupted=Sira ang file na "%1". Hindi makapag-uninstall

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Alisin ang nakabahaging file?
ConfirmDeleteSharedFile2=Ayon sa system, wala nang programang gumagamit ng sumusunod na nakabahaging file. Gusto mo bang alisin ito ng uninstaller?%n%nKung may mga programa pang gumagamit nito at aalisin ito, posibleng hindi gumana nang maayos ang mga programang iyon. Kung hindi ka sigurado, piliin ang Hindi. Walang masamang epekto kung iiwan ang file sa iyong system.
SharedFileNameLabel=Pangalan ng file:
SharedFileLocationLabel=Lokasyon:
WizardUninstalling=Katayuan ng pag-uninstall
StatusUninstalling=Ina-uninstall ang %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Ini-install ang %1.
ShutdownBlockReasonUninstallingApp=Ina-uninstall ang %1.

[CustomMessages]
NameAndVersion=%1 bersyon %2
AdditionalIcons=Mga karagdagang shortcut:
CreateDesktopIcon=Gumawa ng shortcut sa &desktop
CreateQuickLaunchIcon=Gumawa ng shortcut sa &Quick Launch
ProgramOnTheWeb=Website ng %1
UninstallProgram=I-uninstall ang %1
LaunchProgram=Buksan ang %1
AssocFileExtension=&Iugnay ang %1 sa extension ng file na %2
AssocingFileExtension=Iniuugnay ang %1 sa extension ng file na %2...
AutoStartProgramGroupDescription=Pagsisimula:
AutoStartProgram=Awtomatikong simulan ang %1
AddonHostProgramNotFound=Hindi makita ang %1 sa pinili mong folder.%n%nGusto mo pa rin bang magpatuloy?
ShortcutComment=FolderDock — mga folder sa taskbar
UpgradeWithoutElevation=Para i-upgrade ang bersyong naka-install para lang sa kasalukuyang user, patakbuhin ang installer nang walang mga pahintulot ng administrator.
UninstallerMissing=Hindi makita ang nakarehistrong uninstaller ng FolderDock.
UninstallFailed=Hindi maalis ang nakaraang bersyon (exit code %1).
UninstallTimeout=Hindi natapos sa itinakdang oras ang pag-uninstall ng nakaraang bersyon ng FolderDock.
