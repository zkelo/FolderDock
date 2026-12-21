; Adapted for FolderDock from the Inno Setup translation by Milo Ivir, Elvis Gambiraža, Krunoslav Kanjuh.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Hrvatski
LanguageID=$041A
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Instalacija
SetupWindowTitle=Instalacija – %1
UninstallAppTitle=Deinstalacija
UninstallAppFullTitle=Deinstalacija programa %1

; *** Misc. common
InformationTitle=Informacije
ConfirmTitle=Potvrda
ErrorTitle=Pogreška

; *** SetupLdr messages
SetupLdrStartupMessage=Instalirat će se program %1. Želite li nastaviti?
LdrCannotCreateTemp=Nije moguće stvoriti privremenu datoteku. Instalacija je prekinuta
LdrCannotExecTemp=Nije moguće pokrenuti datoteku u privremenoj mapi. Instalacija je prekinuta
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nPogreška %2: %3
SetupFileMissing=U instalacijskoj mapi nedostaje datoteka %1. Otklonite problem ili nabavite novu kopiju programa.
SetupFileCorrupt=Instalacijske su datoteke oštećene. Nabavite novu kopiju programa.
SetupFileCorruptOrWrongVer=Instalacijske su datoteke oštećene ili nisu kompatibilne s ovom verzijom instalacijskog programa. Otklonite problem ili nabavite novu kopiju programa.
InvalidParameter=U naredbenom je retku naveden parametar koji nije valjan:%n%n%1
SetupAlreadyRunning=Instalacija je već pokrenuta.
WindowsVersionNotSupported=Program ne podržava verziju sustava Windows koju koristite.
WindowsServicePackRequired=Program zahtijeva %1 sa servisnim paketom %2 ili novijim.
NotOnThisPlatform=Program neće raditi na %1.
OnlyOnThisPlatform=Program se mora pokrenuti na %1.
OnlyOnTheseArchitectures=Program se može instalirati samo na verzije sustava Windows namijenjene sljedećim procesorskim arhitekturama:%n%n%1
WinVersionTooLowError=Program zahtijeva %1 (verziju %2 ili noviju).
WinVersionTooHighError=Program se ne može instalirati na %1 (verziju %2 ili noviju).
AdminPrivilegesRequired=Da biste instalirali ovaj program, morate biti prijavljeni kao administrator.
PowerUserPrivilegesRequired=Da biste instalirali ovaj program, morate biti prijavljeni kao administrator ili kao član grupe naprednih korisnika („Power Users”).
SetupAppRunningError=Program %1 već je pokrenut.%n%nZatvorite sve pokrenute instance tog programa, a zatim odaberite „U redu” za nastavak ili „Odustani” za prekid instalacije.
UninstallAppRunningError=Program %1 još je pokrenut.%n%nZatvorite sve pokrenute instance tog programa, a zatim odaberite „U redu” za nastavak ili „Odustani” za prekid deinstalacije.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Odabir načina instalacije
PrivilegesRequiredOverrideInstruction=Odaberite način instalacije
PrivilegesRequiredOverrideText1=Program %1 možete instalirati za sve korisnike (potrebne su administratorske ovlasti) ili samo za sebe.
PrivilegesRequiredOverrideText2=Program %1 možete instalirati samo za sebe ili za sve korisnike (potrebne su administratorske ovlasti).
PrivilegesRequiredOverrideAllUsers=Instaliraj za &sve korisnike
PrivilegesRequiredOverrideAllUsersRecommended=Instaliraj za &sve korisnike (preporučeno)
PrivilegesRequiredOverrideCurrentUser=Instaliraj samo za &mene
PrivilegesRequiredOverrideCurrentUserRecommended=Instaliraj samo za &mene (preporučeno)

; *** Misc. errors
ErrorCreatingDir=Nije moguće stvoriti mapu „%1”
ErrorTooManyFilesInDir=Nije moguće stvoriti datoteku u mapi „%1” jer mapa sadrži previše datoteka

; *** Setup common messages
ExitSetupTitle=Prekid instalacije
ExitSetupMessage=Instalacija nije dovršena. Ako sada izađete, program se neće instalirati.%n%nInstalacijski program možete ponovno pokrenuti kasnije da biste dovršili instalaciju.%n%nŽelite li prekinuti instalaciju?
AboutSetupMenuItem=&O instalacijskom programu...
AboutSetupTitle=O instalacijskom programu
AboutSetupMessage=%1, verzija %2%n%3%n%nPočetna stranica programa %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< Na&trag
ButtonNext=&Dalje >
ButtonInstall=&Instaliraj
ButtonOK=U redu
ButtonCancel=Odustani
ButtonYes=&Da
ButtonYesToAll=D&a za sve
ButtonNo=&Ne
ButtonNoToAll=N&e za sve
ButtonFinish=&Završi
ButtonBrowse=&Pregledaj...
ButtonWizardBrowse=Preg&ledaj...
ButtonNewFolder=&Stvori novu mapu

; *** "Select Language" dialog messages
SelectLanguageTitle=Odabir jezika instalacije
SelectLanguageLabel=Odaberite jezik koji želite koristiti tijekom instalacije.

; *** Common wizard text
ClickNext=Odaberite „Dalje” za nastavak ili „Odustani” za prekid instalacije.
BeveledLabel=
BrowseDialogTitle=Odabir mape
BrowseDialogLabel=Odaberite mapu na popisu u nastavku, a zatim kliknite „U redu”.
NewFolderName=Nova mapa

; *** "Welcome" wizard page
WelcomeLabel1=Dobro došli u čarobnjak za instalaciju programa [name]
WelcomeLabel2=Na računalo će se instalirati [name/ver].%n%nPrije nastavka preporučujemo da zatvorite sve ostale aplikacije.

; *** "Password" wizard page
WizardPassword=Lozinka
PasswordLabel1=Instalacija je zaštićena lozinkom.
PasswordLabel3=Unesite lozinku, a zatim kliknite „Dalje” za nastavak. Pri unosu lozinke razlikuju se velika i mala slova.
PasswordEditLabel=&Lozinka:
IncorrectPassword=Unesena lozinka nije točna. Pokušajte ponovno.

; *** "License Agreement" wizard page
WizardLicense=Licencni ugovor
LicenseLabel=Prije nastavka pročitajte sljedeće važne informacije.
LicenseLabel3=Pročitajte licencni ugovor u nastavku. Za nastavak instalacije morate prihvatiti njegove uvjete.
LicenseAccepted=&Prihvaćam ugovor
LicenseNotAccepted=&Ne prihvaćam ugovor

; *** "Information" wizard pages
WizardInfoBefore=Informacije
InfoBeforeLabel=Prije nastavka pročitajte sljedeće važne informacije.
InfoBeforeClickLabel=Kada budete spremni za nastavak instalacije, kliknite „Dalje”.
WizardInfoAfter=Informacije
InfoAfterLabel=Prije nastavka pročitajte sljedeće važne informacije.
InfoAfterClickLabel=Kada budete spremni za nastavak instalacije, kliknite „Dalje”.

; *** "User Information" wizard page
WizardUserInfo=Korisnički podaci
UserInfoDesc=Unesite svoje podatke.
UserInfoName=Korisničko &ime:
UserInfoOrg=&Organizacija:
UserInfoSerial=&Serijski broj:
UserInfoNameRequired=Morate unijeti ime.

; *** "Select Destination Location" wizard page
WizardSelectDir=Odabir odredišne mape
SelectDirDesc=Gdje želite instalirati [name]?
SelectDirLabel3=Program [name] instalirat će se u sljedeću mapu.
SelectDirBrowseLabel=Za nastavak kliknite „Dalje”. Za odabir druge mape kliknite „Pregledaj”.
DiskSpaceGBLabel=Potrebno je barem [gb] GB slobodnog prostora na disku.
DiskSpaceMBLabel=Potrebno je barem [mb] MB slobodnog prostora na disku.
CannotInstallToNetworkDrive=Program se ne može instalirati na mrežni pogon.
CannotInstallToUNCPath=Program se ne može instalirati putem UNC putanje.
InvalidPath=Unesite cijelu putanju sa slovom pogona, na primjer:%n%nC:\APP%n%nili UNC putanju u obliku:%n%n\\server\share
InvalidDrive=Odabrani pogon ili zajednički mrežni resurs (UNC) ne postoji ili nije dostupan. Odaberite drugo mjesto.
DiskSpaceWarningTitle=Nedovoljno prostora na disku
DiskSpaceWarning=Za instalaciju je potrebno najmanje %1 KB slobodnog prostora, a na odabranom je pogonu dostupno samo %2 KB.%n%nŽelite li ipak nastaviti?
DirNameTooLong=Naziv mape ili putanja premašuje dopuštenu duljinu.
InvalidDirName=Naziv mape nije valjan.
BadDirName32=Naziv mape ne smije sadržavati sljedeće znakove:%n%n%1
DirExistsTitle=Mapa već postoji
DirExists=Sljedeća mapa već postoji:%n%n%1%n%nŽelite li ipak instalirati program u tu mapu?
DirDoesntExistTitle=Mapa ne postoji
DirDoesntExist=Sljedeća mapa ne postoji:%n%n%1%n%nŽelite li je stvoriti?

; *** "Select Components" wizard page
WizardSelectComponents=Odabir komponenti
SelectComponentsDesc=Koje komponente želite instalirati?
SelectComponentsLabel2=Odaberite komponente koje želite instalirati i poništite odabir onih koje ne želite instalirati. Za nastavak kliknite „Dalje”.
FullInstallation=Potpuna instalacija
CompactInstallation=Kompaktna instalacija
CustomInstallation=Prilagođena instalacija
NoUninstallWarningTitle=Komponente su već instalirane
NoUninstallWarning=Na računalu su već instalirane sljedeće komponente:%n%n%1%n%nAko poništite odabir tih komponenti, one se neće deinstalirati.%n%nŽelite li ipak nastaviti?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Trenutačni odabir zahtijeva barem [gb] GB na disku.
ComponentsDiskSpaceMBLabel=Trenutačni odabir zahtijeva barem [mb] MB na disku.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Odabir dodatnih zadataka
SelectTasksDesc=Koje dodatne zadatke želite izvršiti?
SelectTasksLabel2=Odaberite dodatne zadatke koje treba izvršiti tijekom instalacije programa [name], a zatim kliknite „Dalje”.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Odabir mape na izborniku Start
SelectStartMenuFolderDesc=Gdje želite stvoriti prečace programa?
SelectStartMenuFolderLabel3=Prečaci programa stvorit će se u sljedećoj mapi na izborniku Start.
SelectStartMenuFolderBrowseLabel=Za nastavak kliknite „Dalje”. Za odabir druge mape kliknite „Pregledaj”.
MustEnterGroupName=Unesite naziv mape.
GroupNameTooLong=Naziv mape ili putanja premašuje dopuštenu duljinu.
InvalidGroupName=Naziv mape nije valjan.
BadGroupName=Naziv mape ne smije sadržavati sljedeće znakove:%n%n%1
NoProgramGroupCheck2=&Ne stvaraj mapu na izborniku Start

; *** "Ready to Install" wizard page
WizardReady=Sve je spremno za instalaciju
ReadyLabel1=Sada možete započeti instalaciju programa [name] na računalo.
ReadyLabel2a=Kliknite „Instaliraj” za početak instalacije ili „Natrag” ako želite pregledati ili promijeniti postavke.
ReadyLabel2b=Kliknite „Instaliraj” za početak instalacije.
ReadyMemoUserInfo=Korisnički podaci:
ReadyMemoDir=Odredišna mapa:
ReadyMemoType=Vrsta instalacije:
ReadyMemoComponents=Odabrane komponente:
ReadyMemoGroup=Mapa na izborniku Start:
ReadyMemoTasks=Dodatni zadaci:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Preuzimanje datoteka…
ButtonStopDownload=&Prekini preuzimanje
StopDownload=Želite li doista prekinuti preuzimanje?
ErrorDownloadAborted=Preuzimanje je prekinuto
ErrorDownloadFailed=Preuzimanje nije uspjelo: %1 %2
ErrorDownloadSizeFailed=Nije moguće utvrditi veličinu datoteke: %1 %2
ErrorProgress=Nevaljana vrijednost napretka: %1 od %2
ErrorFileSize=Neispravna veličina datoteke: očekivano %1, pronađeno %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Raspakiravanje datoteka…
ButtonStopExtraction=&Prekini raspakiravanje
StopExtraction=Želite li doista prekinuti raspakiravanje?
ErrorExtractionAborted=Raspakiravanje je prekinuto
ErrorExtractionFailed=Raspakiravanje nije uspjelo: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Lozinka je neispravna
ArchiveIsCorrupted=Arhiva je oštećena
ArchiveUnsupportedFormat=Format arhive nije podržan

; *** "Preparing to Install" wizard page
WizardPreparing=Priprema za instalaciju
PreparingDesc=Priprema se instalacija programa [name] na računalo.
PreviousInstallNotCompleted=Instalacija ili uklanjanje drugog programa nije dovršeno. Da biste dovršili taj postupak, morate ponovno pokrenuti računalo.%n%nNakon toga ponovno pokrenite instalacijski program da biste dovršili instalaciju programa [name].
CannotContinue=Nije moguće nastaviti instalaciju. Za izlaz kliknite „Odustani”.
ApplicationsFound=Sljedeće aplikacije koriste datoteke koje treba ažurirati. Preporučujemo da instalacijskom programu dopustite da automatski zatvori te aplikacije.
ApplicationsFound2=Sljedeće aplikacije koriste datoteke koje treba ažurirati. Preporučujemo da instalacijskom programu dopustite da automatski zatvori te aplikacije. Nakon dovršetka instalacije pokušat će ih ponovno pokrenuti.
CloseApplications=&Automatski zatvori aplikacije
DontCloseApplications=&Ne zatvaraj aplikacije
ErrorCloseApplications=Instalacijski program nije uspio automatski zatvoriti sve aplikacije. Prije nastavka preporučujemo da zatvorite sve aplikacije koje koriste datoteke koje treba ažurirati.
PrepareToInstallNeedsRestart=Potrebno je ponovno pokrenuti računalo. Nakon toga ponovno pokrenite instalacijski program da biste dovršili instalaciju programa [name].%n%nŽelite li sada ponovno pokrenuti računalo?

; *** "Installing" wizard page
WizardInstalling=Instaliranje
InstallingLabel=Pričekajte dok se program [name] instalira na računalo.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Dovršetak instalacije programa [name]
FinishedLabelNoIcons=Program [name] instaliran je na računalo.
FinishedLabel=Program [name] instaliran je na računalo. Možete ga pokrenuti pomoću stvorenih prečaca.
ClickFinish=Za izlaz iz instalacijskog programa kliknite „Završi”.
FinishedRestartLabel=Da biste dovršili instalaciju programa [name], morate ponovno pokrenuti računalo. Želite li to učiniti sada?
FinishedRestartMessage=Da biste dovršili instalaciju programa [name], morate ponovno pokrenuti računalo.%n%nŽelite li to učiniti sada?
ShowReadmeCheck=Da, želim pročitati datoteku README
YesRadio=&Da, odmah ponovno pokreni računalo
NoRadio=&Ne, kasnije ću ponovno pokrenuti računalo
RunEntryExec=Pokreni %1
RunEntryShellExec=Prikaži %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Potreban je sljedeći disk
SelectDiskLabel2=Umetnite disk %1 i kliknite „U redu”.%n%nAko se datoteke s tog diska nalaze u drugoj mapi od one prikazane u nastavku, unesite ispravnu putanju ili kliknite „Pregledaj”.
PathLabel=Pu&tanja:
FileNotInDir2=Datoteka „%1” nije pronađena u mapi „%2”. Umetnite odgovarajući disk ili odaberite drugu mapu.
SelectDirectoryLabel=Navedite mjesto sljedećeg diska.

; *** Installation phase messages
SetupAborted=Instalacija nije dovršena.%n%nOtklonite problem i ponovno pokrenite instalacijski program.
AbortRetryIgnoreSelectAction=Odaberite radnju
AbortRetryIgnoreRetry=&Pokušaj ponovno
AbortRetryIgnoreIgnore=&Zanemari pogrešku i nastavi
AbortRetryIgnoreCancel=Prekini instalaciju
RetryCancelSelectAction=Odaberite radnju
RetryCancelRetry=&Pokušaj ponovno
RetryCancelCancel=Odustani

; *** Installation status messages
StatusClosingApplications=Zatvaranje aplikacija…
StatusCreateDirs=Stvaranje mapa…
StatusExtractFiles=Raspakiravanje datoteka…
StatusDownloadFiles=Preuzimanje datoteka…
StatusCreateIcons=Stvaranje prečaca…
StatusCreateIniEntries=Stvaranje unosa u INI datotekama…
StatusCreateRegistryEntries=Stvaranje unosa u registru…
StatusRegisterFiles=Registriranje datoteka…
StatusSavingUninstall=Spremanje podataka za deinstalaciju…
StatusRunProgram=Dovršavanje instalacije…
StatusRestartingApplications=Ponovno pokretanje aplikacija…
StatusRollback=Poništavanje promjena…

; *** Misc. errors
ErrorInternal2=Interna pogreška: %1
ErrorFunctionFailedNoCode=Izvršavanje funkcije %1 nije uspjelo
ErrorFunctionFailed=Izvršavanje funkcije %1 nije uspjelo (kod %2)
ErrorFunctionFailedWithMessage=Izvršavanje funkcije %1 nije uspjelo (kod %2).%n%3
ErrorExecutingProgram=Nije moguće izvršiti datoteku:%n%1

; *** Registry errors
ErrorRegOpenKey=Pogreška pri otvaranju ključa registra:%n%1\%2
ErrorRegCreateKey=Pogreška pri stvaranju ključa registra:%n%1\%2
ErrorRegWriteKey=Pogreška pri pisanju u ključ registra:%n%1\%2

; *** INI errors
ErrorIniEntry=Pogreška pri stvaranju INI unosa u datoteci „%1”.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Pre&skoči ovu datoteku (ne preporučuje se)
FileAbortRetryIgnoreIgnoreNotRecommended=&Zanemari pogrešku i nastavi (ne preporučuje se)
SourceIsCorrupted=Izvorna datoteka je oštećena
SourceDoesntExist=Izvorna datoteka „%1” ne postoji
SourceVerificationFailed=Provjera izvorne datoteke nije uspjela: %1
VerificationSignatureDoesntExist=Datoteka potpisa „%1” ne postoji
VerificationSignatureInvalid=Datoteka potpisa „%1” nije valjana
VerificationKeyNotFound=Datoteka potpisa „%1” koristi nepoznati ključ
VerificationFileNameIncorrect=Naziv datoteke nije točan
VerificationFileTagIncorrect=Oznaka datoteke nije točna
VerificationFileSizeIncorrect=Veličina datoteke nije točna
VerificationFileHashIncorrect=Vrijednost sažetka datoteke nije točna
ExistingFileReadOnly2=Postojeću datoteku nije moguće zamijeniti jer je označena kao „Samo za čitanje”.
ExistingFileReadOnlyRetry=&Ukloni atribut „Samo za čitanje” i pokušaj ponovno
ExistingFileReadOnlyKeepExisting=&Zadrži postojeću datoteku
ErrorReadingExistingDest=Pogreška pri čitanju postojeće datoteke:
FileExistsSelectAction=Odaberite radnju
FileExists2=Datoteka već postoji.
FileExistsOverwriteExisting=&Zamijeni postojeću datoteku
FileExistsKeepExisting=Z&adrži postojeću datoteku
FileExistsOverwriteOrKeepAll=&Primijeni odabir i na sljedeće sukobe
ExistingFileNewerSelectAction=Odaberite radnju
ExistingFileNewer2=Postojeća je datoteka novija od one koja se pokušava instalirati.
ExistingFileNewerOverwriteExisting=&Zamijeni postojeću datoteku
ExistingFileNewerKeepExisting=Z&adrži postojeću datoteku (preporučeno)
ExistingFileNewerOverwriteOrKeepAll=&Primijeni odabir i na sljedeće sukobe
ErrorChangingAttr=Pogreška pri promjeni atributa postojeće datoteke:
ErrorCreatingTemp=Pogreška pri stvaranju datoteke u odredišnoj mapi:
ErrorReadingSource=Pogreška pri čitanju izvorne datoteke:
ErrorCopying=Pogreška pri kopiranju datoteke:
ErrorDownloading=Pogreška pri preuzimanju datoteke:
ErrorExtracting=Pogreška pri raspakiravanju arhive:
ErrorReplacingExistingFile=Pogreška pri zamjeni postojeće datoteke:
ErrorRestartReplace=Zamjena datoteke pri ponovnom pokretanju nije uspjela:
ErrorRenamingTemp=Pogreška pri preimenovanju datoteke u odredišnoj mapi:
ErrorRegisterServer=Nije moguće registrirati DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 nije uspio. Izlazni kod: %1
ErrorRegisterTypeLib=Nije moguće registrirati biblioteku tipova: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bitni
UninstallDisplayNameMark64Bit=64-bitni
UninstallDisplayNameMarkAllUsers=Svi korisnici
UninstallDisplayNameMarkCurrentUser=Trenutačni korisnik

; *** Post-installation errors
ErrorOpeningReadme=Pogreška pri otvaranju datoteke README.
ErrorRestartingComputer=Instalacijski program nije uspio ponovno pokrenuti računalo. Učinite to ručno.

; *** Uninstaller messages
UninstallNotFound=Datoteka „%1” ne postoji. Deinstalacija nije moguća.
UninstallOpenError=Datoteku „%1” nije moguće otvoriti. Deinstalacija nije moguća
UninstallUnsupportedVer=Ova verzija programa za deinstalaciju ne prepoznaje format datoteke zapisnika deinstalacije „%1”. Deinstalacija nije moguća
UninstallUnknownEntry=U zapisniku deinstalacije pronađen je nepoznat unos (%1)
ConfirmUninstall=Želite li doista u potpunosti ukloniti program %1 i sve njegove komponente?
UninstallOnlyOnWin64=Ovaj se program može deinstalirati samo u 64-bitnoj verziji sustava Windows.
OnlyAdminCanUninstall=Program može deinstalirati samo korisnik s administratorskim ovlastima.
UninstallStatusLabel=Pričekajte dok se program %1 uklanja s računala.
UninstalledAll=Program %1 uspješno je uklonjen s računala.
UninstalledMost=Deinstalacija programa %1 je dovršena.%n%nNeke stavke nije bilo moguće ukloniti. Možete ih ukloniti ručno.
UninstalledAndNeedsRestart=Da biste dovršili deinstalaciju programa %1, morate ponovno pokrenuti računalo.%n%nŽelite li to učiniti sada?
UninstallDataCorrupted=Datoteka „%1” je oštećena. Deinstalacija nije moguća

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Želite li ukloniti zajedničku datoteku?
ConfirmDeleteSharedFile2=Prema podacima sustava nijedan program više ne koristi sljedeću zajedničku datoteku. Želite li je ukloniti tijekom deinstalacije?%n%nAko neki programi i dalje koriste tu datoteku, nakon njezina uklanjanja možda neće ispravno raditi. Ako niste sigurni, odaberite „Ne”. Datoteku možete bez rizika ostaviti na računalu.
SharedFileNameLabel=Naziv datoteke:
SharedFileLocationLabel=Mjesto:
WizardUninstalling=Stanje deinstalacije
StatusUninstalling=Deinstalacija programa %1…

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Instalira se program %1.
ShutdownBlockReasonUninstallingApp=Deinstalira se program %1.

[CustomMessages]
NameAndVersion=%1, verzija %2
AdditionalIcons=Dodatni prečaci:
CreateDesktopIcon=Stvori prečac na &radnoj površini
CreateQuickLaunchIcon=Stvori prečac na traci za &brzo pokretanje
ProgramOnTheWeb=Web-mjesto programa %1
UninstallProgram=Deinstaliraj %1
LaunchProgram=Pokreni %1
AssocFileExtension=&Poveži program %1 s datotečnim nastavkom %2
AssocingFileExtension=Povezivanje programa %1 s datotečnim nastavkom %2…
AutoStartProgramGroupDescription=Automatsko pokretanje:
AutoStartProgram=Automatski pokreni %1
AddonHostProgramNotFound=Program %1 nije pronađen u odabranoj mapi.%n%nŽelite li ipak nastaviti?
ShortcutComment=FolderDock — mape na programskoj traci
UpgradeWithoutElevation=Da biste nadogradili program instaliran samo za trenutačnog korisnika, pokrenite instalacijski program bez administratorskih ovlasti.
UninstallerMissing=Nije pronađen registrirani program za deinstalaciju aplikacije FolderDock.
UninstallFailed=Prethodnu verziju nije moguće ukloniti (izlazni kod %1).
UninstallTimeout=Deinstalacija prethodne verzije programa FolderDock nije dovršena na vrijeme.
