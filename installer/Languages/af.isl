; Adapted for FolderDock from the Inno Setup translation by Leon Odendaal.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Afrikaans
LanguageID=$0436
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Installasie
SetupWindowTitle=Installasie – %1
UninstallAppTitle=Verwydering
UninstallAppFullTitle=Verwyder %1

; *** Misc. common
InformationTitle=Inligting
ConfirmTitle=Bevestig
ErrorTitle=Fout

; *** SetupLdr messages
SetupLdrStartupMessage=%1 sal geïnstalleer word. Wil jy voortgaan?
LdrCannotCreateTemp=Kon nie ’n tydelike lêer skep nie. Die installasie is gestaak
LdrCannotExecTemp=Kon nie die lêer in die tydelike vouer uitvoer nie. Die installasie is gestaak
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nFout %2: %3
SetupFileMissing=Die lêer %1 ontbreek in die installasievouer. Stel die probleem reg of kry ’n nuwe kopie van die program.
SetupFileCorrupt=Die installasielêers is beskadig. Kry ’n nuwe kopie van die program.
SetupFileCorruptOrWrongVer=Die installasielêers is beskadig of werk nie met hierdie weergawe van die installeerder nie. Stel die probleem reg of kry ’n nuwe kopie van die program.
InvalidParameter=Die volgende parameter op die opdragreël is ongeldig:%n%n%1
SetupAlreadyRunning=Die installeerder loop reeds.
WindowsVersionNotSupported=Hierdie program ondersteun nie die Windows-weergawe op jou rekenaar nie.
WindowsServicePackRequired=Hierdie program vereis %1 Service Pack %2 of nuwer.
NotOnThisPlatform=Hierdie program werk nie op %1 nie.
OnlyOnThisPlatform=Hierdie program kan net op %1 loop.
OnlyOnTheseArchitectures=Jy kan hierdie program net installeer op weergawes van Windows wat vir die volgende verwerkerargitekture ontwerp is:%n%n%1
WinVersionTooLowError=Hierdie program vereis weergawe %2 van %1 of nuwer.
WinVersionTooHighError=Jy kan hierdie program nie op weergawe %2 van %1 of nuwer installeer nie.
AdminPrivilegesRequired=Jy moet as administrateur aangemeld wees om hierdie program te installeer.
PowerUserPrivilegesRequired=Jy moet as administrateur of as lid van die groep “Power Users” aangemeld wees om hierdie program te installeer.
SetupAppRunningError=Die installeerder het bespeur dat %1 reeds loop.%n%nSluit alle lopende kopieë van die program. Klik dan op Goed om voort te gaan of op Kanselleer om die installeerder te sluit.
UninstallAppRunningError=Die verwyderingsprogram het bespeur dat %1 steeds loop.%n%nSluit alle lopende kopieë van die program. Klik dan op Goed om voort te gaan of op Kanselleer om die verwyderingsprogram te sluit.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Kies ’n installasiemodus
PrivilegesRequiredOverrideInstruction=Vir wie wil jy die program installeer?
PrivilegesRequiredOverrideText1=Jy kan %1 vir alle gebruikers installeer (dit vereis administrateurregte) of net vir jouself.
PrivilegesRequiredOverrideText2=Jy kan %1 net vir jouself installeer of vir alle gebruikers (dit vereis administrateurregte).
PrivilegesRequiredOverrideAllUsers=Installeer vir &alle gebruikers
PrivilegesRequiredOverrideAllUsersRecommended=Installeer vir &alle gebruikers (aanbeveel)
PrivilegesRequiredOverrideCurrentUser=Installeer net vir &my
PrivilegesRequiredOverrideCurrentUserRecommended=Installeer net vir &my (aanbeveel)

; *** Misc. errors
ErrorCreatingDir=Die installeerder kon nie die vouer “%1” skep nie
ErrorTooManyFilesInDir=Kon nie ’n lêer in die vouer “%1” skep nie omdat dit reeds te veel lêers bevat

; *** Setup common messages
ExitSetupTitle=Sluit die installeerder
ExitSetupMessage=Die installasie is nog nie voltooi nie. As jy die installeerder nou sluit, sal die program nie geïnstalleer word nie.%n%nJy kan die installeerder later weer begin om die installasie te voltooi.%n%nWil jy die installeerder sluit?
AboutSetupMenuItem=&Meer oor die installeerder...
AboutSetupTitle=Meer oor die installeerder
AboutSetupMessage=%1 weergawe %2%n%3%n%nTuisblad van %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Terug
ButtonNext=&Volgende >
ButtonInstall=&Installeer
ButtonOK=Goed
ButtonCancel=Kanselleer
ButtonYes=&Ja
ButtonYesToAll=Ja vir &alles
ButtonNo=&Nee
ButtonNoToAll=N&ee vir alles
ButtonFinish=&Voltooi
ButtonBrowse=&Blaai...
ButtonWizardBrowse=B&laai...
ButtonNewFolder=&Skep nuwe vouer

; *** "Select Language" dialog messages
SelectLanguageTitle=Kies die installasietaal
SelectLanguageLabel=Kies die taal wat jy tydens die installasie wil gebruik.

; *** Common wizard text
ClickNext=Klik op Volgende om voort te gaan of op Kanselleer om die installeerder te sluit.
BeveledLabel=
BrowseDialogTitle=Kies ’n vouer
BrowseDialogLabel=Kies ’n vouer in die lys hieronder en klik op Goed.
NewFolderName=Nuwe vouer

; *** "Welcome" wizard page
WelcomeLabel1=Welkom by die installasieassistent vir [name]
WelcomeLabel2=Die installeerder sal [name/ver] op jou rekenaar installeer.%n%nOns beveel aan dat jy alle ander toepassings sluit voordat jy voortgaan.

; *** "Password" wizard page
WizardPassword=Wagwoord
PasswordLabel1=Hierdie installasie word met ’n wagwoord beskerm.
PasswordLabel3=Voer die wagwoord in en klik op Volgende om voort te gaan. Hoofletters en kleinletters maak ’n verskil.
PasswordEditLabel=&Wagwoord:
IncorrectPassword=Die wagwoord wat jy ingevoer het, is verkeerd. Probeer weer.

; *** "License Agreement" wizard page
WizardLicense=Lisensieooreenkoms
LicenseLabel=Lees die volgende belangrike inligting voordat jy voortgaan.
LicenseLabel3=Lees die volgende lisensieooreenkoms. Jy moet die bepalings van die ooreenkoms aanvaar voordat jy met die installasie kan voortgaan.
LicenseAccepted=Ek &aanvaar die ooreenkoms
LicenseNotAccepted=Ek aanvaar &nie die ooreenkoms nie

; *** "Information" wizard pages
WizardInfoBefore=Inligting
InfoBeforeLabel=Lees die volgende belangrike inligting voordat jy voortgaan.
InfoBeforeClickLabel=Klik op Volgende wanneer jy gereed is om met die installasie voort te gaan.
WizardInfoAfter=Inligting
InfoAfterLabel=Lees die volgende belangrike inligting voordat jy voortgaan.
InfoAfterClickLabel=Klik op Volgende wanneer jy gereed is om met die installasie voort te gaan.

; *** "User Information" wizard page
WizardUserInfo=Gebruikersinligting
UserInfoDesc=Voer jou besonderhede in.
UserInfoName=&Gebruikersnaam:
UserInfoOrg=&Organisasie:
UserInfoSerial=&Reeksnommer:
UserInfoNameRequired=Jy moet ’n naam invoer.

; *** "Select Destination Location" wizard page
WizardSelectDir=Kies die installasievouer
SelectDirDesc=Waar wil jy [name] installeer?
SelectDirLabel3=[name] sal in die volgende vouer geïnstalleer word.
SelectDirBrowseLabel=Klik op Volgende om voort te gaan. Klik op Blaai om ’n ander vouer te kies.
DiskSpaceGBLabel=Minstens [gb] GB vrye skyfspasie word vereis.
DiskSpaceMBLabel=Minstens [mb] MB vrye skyfspasie word vereis.
CannotInstallToNetworkDrive=Jy kan nie die program op ’n netwerkskyf installeer nie.
CannotInstallToUNCPath=Jy kan nie die program by ’n UNC-pad installeer nie.
InvalidPath=Voer ’n volledige pad met ’n skyfletter in, byvoorbeeld:%n%nC:\APP%n%nof gebruik ’n UNC-pad in die volgende formaat:%n%n\\server\share
InvalidDrive=Die skyf of gedeelde UNC-ligging wat jy gekies het, bestaan nie of is ontoeganklik. Kies ’n ander een.
DiskSpaceWarningTitle=Onvoldoende skyfspasie
DiskSpaceWarning=Die installasie vereis minstens %1 KB vrye skyfspasie, maar net %2 KB is op die gekose skyf beskikbaar.%n%nWil jy tog voortgaan?
DirNameTooLong=Die vouernaam of pad is te lank.
InvalidDirName=Die vouernaam is ongeldig.
BadDirName32=Vouername mag nie een van die volgende karakters bevat nie:%n%n%1
DirExistsTitle=Die vouer bestaan reeds
DirExists=Die volgende vouer bestaan reeds:%n%n%1%n%nWil jy die program tog in dié vouer installeer?
DirDoesntExistTitle=Die vouer bestaan nie
DirDoesntExist=Die volgende vouer bestaan nie:%n%n%1%n%nWil jy die vouer skep?

; *** "Select Components" wizard page
WizardSelectComponents=Kies komponente
SelectComponentsDesc=Watter komponente wil jy installeer?
SelectComponentsLabel2=Merk die komponente wat jy wil installeer en verwyder die regmerkies by die ander. Klik op Volgende wanneer jy gereed is om voort te gaan.
FullInstallation=Volledige installasie
CompactInstallation=Kompakte installasie
CustomInstallation=Pasgemaakte installasie
NoUninstallWarningTitle=Komponente is reeds geïnstalleer
NoUninstallWarning=Die volgende komponente is reeds op jou rekenaar geïnstalleer:%n%n%1%n%nAs jy die regmerkies by dié komponente weghaal, sal die komponente steeds geïnstalleer bly.%n%nWil jy tog voortgaan?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Jou keuse vereis minstens [gb] GB skyfspasie.
ComponentsDiskSpaceMBLabel=Jou keuse vereis minstens [mb] MB skyfspasie.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Kies bykomende take
SelectTasksDesc=Watter bykomende take moet uitgevoer word?
SelectTasksLabel2=Kies die bykomende take wat die installeerder tydens die installasie van [name] moet uitvoer en klik dan op Volgende.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Kies ’n vouer in die Begin-kieslys
SelectStartMenuFolderDesc=Waar moet die installeerder die kortpaaie vir die program plaas?
SelectStartMenuFolderLabel3=Die installeerder sal die kortpaaie vir die program in die volgende vouer in die Begin-kieslys skep.
SelectStartMenuFolderBrowseLabel=Klik op Volgende om voort te gaan. Klik op Blaai om ’n ander vouer te kies.
MustEnterGroupName=Jy moet ’n vouernaam invoer.
GroupNameTooLong=Die vouernaam of pad is te lank.
InvalidGroupName=Die vouernaam is ongeldig.
BadGroupName=Die vouernaam mag nie een van die volgende karakters bevat nie:%n%n%1
NoProgramGroupCheck2=&Moenie ’n vouer in die Begin-kieslys skep nie

; *** "Ready to Install" wizard page
WizardReady=Gereed om te installeer
ReadyLabel1=Die installeerder is nou gereed om [name] op jou rekenaar te installeer.
ReadyLabel2a=Klik op Installeer om voort te gaan of op Terug om jou instellings na te gaan of te verander.
ReadyLabel2b=Klik op Installeer om met die installasie voort te gaan.
ReadyMemoUserInfo=Gebruikersinligting:
ReadyMemoDir=Installasievouer:
ReadyMemoType=Installasietipe:
ReadyMemoComponents=Gekose komponente:
ReadyMemoGroup=Vouer in die Begin-kieslys:
ReadyMemoTasks=Bykomende take:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Laai tans lêers af...
ButtonStopDownload=&Staak aflaai
StopDownload=Is jy seker jy wil die aflaai staak?
ErrorDownloadAborted=Aflaai gestaak
ErrorDownloadFailed=Kon nie aflaai nie: %1 %2
ErrorDownloadSizeFailed=Kon nie die aflaaigrootte bepaal nie: %1 %2
ErrorProgress=Ongeldige vordering: %1 van %2
ErrorFileSize=Ongeldige lêergrootte: %1 verwag, %2 gevind

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Pak tans lêers uit...
ButtonStopExtraction=&Staak uitpak
StopExtraction=Is jy seker jy wil ophou om die lêers uit te pak?
ErrorExtractionAborted=Uitpak gestaak
ErrorExtractionFailed=Kon nie die lêers uitpak nie: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Die wagwoord is verkeerd
ArchiveIsCorrupted=Die argief is beskadig
ArchiveUnsupportedFormat=Die argiefformaat word nie ondersteun nie

; *** "Preparing to Install" wizard page
WizardPreparing=Voorbereiding vir installasie
PreparingDesc=Die installeerder berei voor om [name] op jou rekenaar te installeer.
PreviousInstallNotCompleted=Die installasie of verwydering van ’n ander program is nog nie voltooi nie. Jy moet jou rekenaar herbegin om dié proses te voltooi.%n%nBegin die installeerder weer nadat jou rekenaar herbegin het om die installasie van [name] te voltooi.
CannotContinue=Die installeerder kan nie voortgaan nie. Klik op Kanselleer om dit te sluit.
ApplicationsFound=Die volgende toepassings gebruik lêers wat die installeerder moet opdateer. Ons beveel aan dat jy die installeerder toelaat om dié toepassings outomaties te sluit.
ApplicationsFound2=Die volgende toepassings gebruik lêers wat die installeerder moet opdateer. Ons beveel aan dat jy die installeerder toelaat om dié toepassings outomaties te sluit. Ná die installasie sal die installeerder probeer om die toepassings weer te begin.
CloseApplications=&Sluit die toepassings outomaties
DontCloseApplications=&Moenie die toepassings sluit nie
ErrorCloseApplications=Die installeerder kon nie al die toepassings outomaties sluit nie. Voordat jy voortgaan, sluit alle toepassings wat lêers gebruik wat die installeerder moet opdateer.
PrepareToInstallNeedsRestart=Die installeerder moet jou rekenaar herbegin. Begin die installeerder daarna weer om die installasie van [name] te voltooi.%n%nWil jy jou rekenaar nou herbegin?

; *** "Installing" wizard page
WizardInstalling=Besig om te installeer
InstallingLabel=Wag terwyl die installeerder [name] op jou rekenaar installeer.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Voltooi die installasie van [name]
FinishedLabelNoIcons=[name] is op jou rekenaar geïnstalleer.
FinishedLabel=[name] is op jou rekenaar geïnstalleer. Gebruik die nuwe kortpaaie om die toepassing te begin.
ClickFinish=Klik op Voltooi om die installeerder te sluit.
FinishedRestartLabel=Die installeerder moet jou rekenaar herbegin om die installasie van [name] te voltooi. Wil jy jou rekenaar nou herbegin?
FinishedRestartMessage=Die installeerder moet jou rekenaar herbegin om die installasie van [name] te voltooi.%n%nWil jy jou rekenaar nou herbegin?
ShowReadmeCheck=Ja, ek wil die README-lêer sien
YesRadio=&Ja, herbegin die rekenaar nou
NoRadio=&Nee, ek sal die rekenaar later herbegin
RunEntryExec=Voer %1 uit
RunEntryShellExec=Bekyk %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Die installeerder benodig die volgende skyf
SelectDiskLabel2=Plaas skyf %1 in die skyfaandrywer en klik op Goed.%n%nAs die lêers op dié skyf in ’n ander vouer is as die een hieronder, voer die regte pad in of klik op Blaai.
PathLabel=&Pad:
FileNotInDir2=Kon nie die lêer “%1” in “%2” vind nie. Plaas die regte skyf in die skyfaandrywer of kies ’n ander vouer.
SelectDirectoryLabel=Gee die ligging van die volgende skyf aan.

; *** Installation phase messages
SetupAborted=Die installasie is nie voltooi nie.%n%nStel die probleem reg en begin die installeerder weer.
AbortRetryIgnoreSelectAction=Kies ’n handeling
AbortRetryIgnoreRetry=&Probeer weer
AbortRetryIgnoreIgnore=&Ignoreer die fout en gaan voort
AbortRetryIgnoreCancel=Kanselleer die installasie
RetryCancelSelectAction=Kies ’n handeling
RetryCancelRetry=&Probeer weer
RetryCancelCancel=Kanselleer

; *** Installation status messages
StatusClosingApplications=Sluit toepassings...
StatusCreateDirs=Skep vouers...
StatusExtractFiles=Pak lêers uit...
StatusDownloadFiles=Laai lêers af...
StatusCreateIcons=Skep kortpaaie...
StatusCreateIniEntries=Skep INI-inskrywings...
StatusCreateRegistryEntries=Skep registerinskrywings...
StatusRegisterFiles=Registreer lêers...
StatusSavingUninstall=Stoor inligting vir verwydering...
StatusRunProgram=Voltooi installasie...
StatusRestartingApplications=Herbegin toepassings...
StatusRollback=Maak veranderinge ongedaan...

; *** Misc. errors
ErrorInternal2=Interne fout: %1
ErrorFunctionFailedNoCode=%1 het misluk
ErrorFunctionFailed=%1 het misluk (kode %2)
ErrorFunctionFailedWithMessage=%1 het misluk (kode %2).%n%3
ErrorExecutingProgram=Kon nie die volgende lêer uitvoer nie:%n%1

; *** Registry errors
ErrorRegOpenKey=Kon nie die volgende registersleutel oopmaak nie:%n%1\%2
ErrorRegCreateKey=Kon nie die volgende registersleutel skep nie:%n%1\%2
ErrorRegWriteKey=Kon nie na die volgende registersleutel skryf nie:%n%1\%2

; *** INI errors
ErrorIniEntry=Kon nie die INI-inskrywing in die lêer “%1” skep nie.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Slaan hierdie lêer oor (nie aanbeveel nie)
FileAbortRetryIgnoreIgnoreNotRecommended=&Ignoreer die fout en gaan voort (nie aanbeveel nie)
SourceIsCorrupted=Die bronlêer is beskadig
SourceDoesntExist=Die bronlêer “%1” bestaan nie
SourceVerificationFailed=Kon nie die bronlêer verifieer nie: %1
VerificationSignatureDoesntExist=Die handtekeninglêer “%1” bestaan nie
VerificationSignatureInvalid=Die handtekeninglêer “%1” is ongeldig
VerificationKeyNotFound=Die handtekeninglêer “%1” gebruik ’n onbekende sleutel
VerificationFileNameIncorrect=Die lêernaam is verkeerd
VerificationFileTagIncorrect=Die lêermerker is verkeerd
VerificationFileSizeIncorrect=Die lêergrootte is verkeerd
VerificationFileHashIncorrect=Die lêer se hutswaarde is verkeerd
ExistingFileReadOnly2=Kon nie die bestaande lêer vervang nie omdat dit as leesalleen gemerk is.
ExistingFileReadOnlyRetry=&Verwyder die leesalleenkenmerk en probeer weer
ExistingFileReadOnlyKeepExisting=&Behou die bestaande lêer
ErrorReadingExistingDest=Kon nie die bestaande lêer lees nie:
FileExistsSelectAction=Kies ’n handeling
FileExists2=Die lêer bestaan reeds.
FileExistsOverwriteExisting=&Oorskryf die bestaande lêer
FileExistsKeepExisting=&Behou die bestaande lêer
FileExistsOverwriteOrKeepAll=&Gebruik dieselfde keuse vir die volgende konflikte
ExistingFileNewerSelectAction=Kies ’n handeling
ExistingFileNewer2=Die bestaande lêer is nuwer as die een wat die installeerder probeer installeer.
ExistingFileNewerOverwriteExisting=&Oorskryf die bestaande lêer
ExistingFileNewerKeepExisting=&Behou die bestaande lêer (aanbeveel)
ExistingFileNewerOverwriteOrKeepAll=&Gebruik dieselfde keuse vir die volgende konflikte
ErrorChangingAttr=Kon nie die kenmerke van die bestaande lêer verander nie:
ErrorCreatingTemp=Kon nie ’n lêer in die bestemmingsvouer skep nie:
ErrorReadingSource=Kon nie die bronlêer lees nie:
ErrorCopying=Kon nie ’n lêer kopieer nie:
ErrorDownloading=Kon nie ’n lêer aflaai nie:
ErrorExtracting=Kon nie ’n argief uitpak nie:
ErrorReplacingExistingFile=Kon nie die bestaande lêer vervang nie:
ErrorRestartReplace=RestartReplace het misluk:
ErrorRenamingTemp=Kon nie ’n lêer in die bestemmingsvouer hernoem nie:
ErrorRegisterServer=Kon nie die DLL of OCX registreer nie: %1
ErrorRegSvr32Failed=RegSvr32 het met uitgangskode %1 misluk
ErrorRegisterTypeLib=Kon nie die tipebiblioteek registreer nie: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bis
UninstallDisplayNameMark64Bit=64-bis
UninstallDisplayNameMarkAllUsers=Alle gebruikers
UninstallDisplayNameMarkCurrentUser=Huidige gebruiker

; *** Post-installation errors
ErrorOpeningReadme=Kon nie die README-lêer oopmaak nie.
ErrorRestartingComputer=Die installeerder kon nie die rekenaar herbegin nie. Herbegin dit self.

; *** Uninstaller messages
UninstallNotFound=Die lêer “%1” bestaan nie. Die program kan nie verwyder word nie.
UninstallOpenError=Kon nie die lêer “%1” oopmaak nie. Die program kan nie verwyder word nie
UninstallUnsupportedVer=Hierdie weergawe van die verwyderingsprogram herken nie die formaat van die verwyderingsloglêer “%1” nie. Die program kan nie verwyder word nie
UninstallUnknownEntry=Die verwyderingslog bevat ’n onbekende inskrywing (%1)
ConfirmUninstall=Is jy seker jy wil %1 en al die komponente daarvan heeltemal verwyder?
UninstallOnlyOnWin64=Jy kan hierdie program net op ’n 64-bis-weergawe van Windows verwyder.
OnlyAdminCanUninstall=Net ’n gebruiker met administrateurregte kan hierdie program verwyder.
UninstallStatusLabel=Wag terwyl %1 van jou rekenaar verwyder word.
UninstalledAll=%1 is suksesvol van jou rekenaar verwyder.
UninstalledMost=Die verwydering van %1 is voltooi.%n%nSommige items kon nie verwyder word nie. Jy kan dit self verwyder.
UninstalledAndNeedsRestart=Jy moet jou rekenaar herbegin om die verwydering van %1 te voltooi.%n%nWil jy jou rekenaar nou herbegin?
UninstallDataCorrupted=Die lêer “%1” is beskadig. Die program kan nie verwyder word nie

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Verwyder gedeelde lêer?
ConfirmDeleteSharedFile2=Volgens die stelsel gebruik geen program meer die volgende gedeelde lêer nie. Wil jy die lêer verwyder?%n%nAs enige programme die lêer steeds gebruik en jy dit verwyder, sal dié programme dalk nie meer reg werk nie. Kies Nee as jy onseker is. Dit is veilig om die lêer op jou rekenaar te laat.
SharedFileNameLabel=Lêernaam:
SharedFileLocationLabel=Ligging:
WizardUninstalling=Vordering van verwydering
StatusUninstalling=Verwyder tans %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 word geïnstalleer.
ShutdownBlockReasonUninstallingApp=%1 word verwyder.

[CustomMessages]
NameAndVersion=%1 weergawe %2
AdditionalIcons=Bykomende kortpaaie:
CreateDesktopIcon=Skep ’n kortpad op die &werkskerm
CreateQuickLaunchIcon=Skep ’n kortpad op die &Kitsbeginbalk
ProgramOnTheWeb=%1 op die web
UninstallProgram=Verwyder %1
LaunchProgram=Begin %1
AssocFileExtension=&Koppel %1 aan die lêeruitbreiding %2
AssocingFileExtension=Koppel %1 aan die lêeruitbreiding %2...
AutoStartProgramGroupDescription=Opstart:
AutoStartProgram=Begin %1 outomaties
AddonHostProgramNotFound=Kon nie %1 in die gekose vouer vind nie.%n%nWil jy tog voortgaan?
ShortcutComment=FolderDock — vouers op die taakbalk
UpgradeWithoutElevation=Begin die installeerder sonder administrateurregte om die installasie vir die huidige gebruiker op te gradeer.
UninstallerMissing=Kon nie die geregistreerde verwyderingsprogram vir FolderDock vind nie.
UninstallFailed=Kon nie die vorige weergawe verwyder nie (uitgangskode %1).
UninstallTimeout=Die verwydering van die vorige weergawe van FolderDock is nie betyds voltooi nie.
