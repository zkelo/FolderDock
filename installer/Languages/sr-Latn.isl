; Adapted for FolderDock from the Inno Setup translation by Davor Nikolić and Rancher.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Srpski (latinica)
LanguageID=$241A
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
ErrorTitle=Greška

; *** SetupLdr messages
SetupLdrStartupMessage=Program %1 će biti instaliran. Želite li da nastavite?
LdrCannotCreateTemp=Nije moguće napraviti privremenu datoteku. Instalacija je prekinuta
LdrCannotExecTemp=Nije moguće pokrenuti datoteku u privremenoj fascikli. Instalacija je prekinuta
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nGreška %2: %3
SetupFileMissing=Datoteka %1 nedostaje u instalacionoj fascikli. Ispravite problem ili nabavite novi primerak programa.
SetupFileCorrupt=Instalacione datoteke su oštećene. Nabavite novi primerak programa.
SetupFileCorruptOrWrongVer=Instalacione datoteke su oštećene ili nisu kompatibilne sa ovom verzijom instalacionog programa. Otklonite problem ili nabavite novi primerak programa.
InvalidParameter=U komandnoj liniji je naveden neispravan parametar:%n%n%1
SetupAlreadyRunning=Instalacija je već pokrenuta.
WindowsVersionNotSupported=Program ne podržava verziju sistema Windows koju koristite.
WindowsServicePackRequired=Program zahteva %1 sa servisnim paketom %2 ili novijim.
NotOnThisPlatform=Program neće raditi na %1.
OnlyOnThisPlatform=Program se mora pokrenuti na %1.
OnlyOnTheseArchitectures=Program može da se instalira samo na verzijama sistema Windows namenjenim sledećim arhitekturama procesora:%n%n%1
WinVersionTooLowError=Program zahteva %1 verziju %2 ili noviju.
WinVersionTooHighError=Program nije moguće instalirati na %1 verziju %2 ili noviju.
AdminPrivilegesRequired=Morate biti prijavljeni kao administrator da biste instalirali program.
PowerUserPrivilegesRequired=Morate biti prijavljeni kao administrator ili kao član grupe „Power Users“ da biste instalirali ovaj program.
SetupAppRunningError=Program %1 je već pokrenut.%n%nZatvorite sve pokrenute instance tog programa, pa izaberite „U redu“ za nastavak ili „Otkaži“ za prekid instalacije.
UninstallAppRunningError=Program %1 je i dalje pokrenut.%n%nZatvorite sve pokrenute instance tog programa, pa izaberite „U redu“ za nastavak ili „Otkaži“ za prekid deinstalacije.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Izbor načina instalacije
PrivilegesRequiredOverrideInstruction=Izaberite način instalacije
PrivilegesRequiredOverrideText1=Program %1 možete da instalirate za sve korisnike (potrebna su administratorska prava) ili samo za sebe.
PrivilegesRequiredOverrideText2=Program %1 možete da instalirate samo za sebe ili za sve korisnike (potrebna su administratorska prava).
PrivilegesRequiredOverrideAllUsers=Instaliraj za &sve korisnike
PrivilegesRequiredOverrideAllUsersRecommended=Instaliraj za &sve korisnike (preporučeno)
PrivilegesRequiredOverrideCurrentUser=Instaliraj samo za &mene
PrivilegesRequiredOverrideCurrentUserRecommended=Instaliraj samo za &mene (preporučeno)

; *** Misc. errors
ErrorCreatingDir=Nije moguće napraviti fasciklu „%1“
ErrorTooManyFilesInDir=Nije moguće napraviti datoteku u fascikli „%1“ jer sadrži previše datoteka

; *** Setup common messages
ExitSetupTitle=Prekid instalacije
ExitSetupMessage=Instalacija nije završena. Ako sada izađete, program neće biti instaliran.%n%nInstalacioni program možete ponovo da pokrenete kasnije da biste dovršili instalaciju.%n%nŽelite li da prekinete instalaciju?
AboutSetupMenuItem=&O instalacionom programu...
AboutSetupTitle=Podaci o instalacionom programu
AboutSetupMessage=%1, verzija %2%n%3%n%nPočetna stranica programa %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Nazad
ButtonNext=&Dalje >
ButtonInstall=&Instaliraj
ButtonOK=U redu
ButtonCancel=Otkaži
ButtonYes=&Da
ButtonYesToAll=D&a za sve
ButtonNo=&Ne
ButtonNoToAll=N&e za sve
ButtonFinish=&Završi
ButtonBrowse=&Izaberi...
ButtonWizardBrowse=I&zaberi...
ButtonNewFolder=&Napravi novu fasciklu

; *** "Select Language" dialog messages
SelectLanguageTitle=Izbor jezika instalacije
SelectLanguageLabel=Izaberite jezik koji će se koristiti tokom instalacije.

; *** Common wizard text
ClickNext=Izaberite „Dalje“ za nastavak ili „Otkaži“ za prekid instalacije.
BeveledLabel=
BrowseDialogTitle=Izbor fascikle
BrowseDialogLabel=Izaberite fasciklu sa spiska ispod, a zatim kliknite na „U redu“.
NewFolderName=Nova fascikla

; *** "Welcome" wizard page
WelcomeLabel1=Dobro došli u čarobnjak za instalaciju programa [name]
WelcomeLabel2=Na računar će biti instaliran program [name/ver].%n%nPreporučujemo da zatvorite sve druge aplikacije pre nego što nastavite.

; *** "Password" wizard page
WizardPassword=Lozinka
PasswordLabel1=Instalacija je zaštićena lozinkom.
PasswordLabel3=Unesite lozinku, a zatim izaberite „Dalje“ da biste nastavili. Pri unosu lozinke razlikuju se velika i mala slova.
PasswordEditLabel=&Lozinka:
IncorrectPassword=Navedena lozinka nije ispravna. Pokušajte ponovo.

; *** "License Agreement" wizard page
WizardLicense=Ugovor o licenci
LicenseLabel=Pažljivo pročitajte sledeće važne informacije pre nego što nastavite.
LicenseLabel3=Pročitajte ugovor o licenci u nastavku. Da biste nastavili instalaciju, morate da prihvatite uslove ugovora.
LicenseAccepted=&Prihvatam ugovor
LicenseNotAccepted=N&e prihvatam ugovor

; *** "Information" wizard pages
WizardInfoBefore=Informacije
InfoBeforeLabel=Pažljivo pročitajte sledeće važne informacije pre nego što nastavite.
InfoBeforeClickLabel=Kada budete spremni da nastavite instalaciju, kliknite na „Dalje“.
WizardInfoAfter=Informacije
InfoAfterLabel=Pažljivo pročitajte sledeće važne informacije pre nego što nastavite.
InfoAfterClickLabel=Kada budete spremni da nastavite instalaciju, kliknite na „Dalje“.

; *** "User Information" wizard page
WizardUserInfo=Korisnički podaci
UserInfoDesc=Unesite svoje podatke.
UserInfoName=&Ime korisnika:
UserInfoOrg=&Organizacija:
UserInfoSerial=&Serijski broj:
UserInfoNameRequired=Morate uneti ime korisnika.

; *** "Select Destination Location" wizard page
WizardSelectDir=Izbor odredišne fascikle
SelectDirDesc=Gde želite da instalirate program [name]?
SelectDirLabel3=Program [name] će biti instaliran u sledeću fasciklu.
SelectDirBrowseLabel=Za nastavak kliknite na „Dalje“. Za izbor druge fascikle kliknite na „Izaberi...“.
DiskSpaceGBLabel=Potrebno je najmanje [gb] GB slobodnog prostora na disku.
DiskSpaceMBLabel=Potrebno je najmanje [mb] MB slobodnog prostora na disku.
CannotInstallToNetworkDrive=Nije moguće instalirati program na mrežni disk.
CannotInstallToUNCPath=Nije moguće instalirati program pomoću UNC putanje.
InvalidPath=Unesite punu putanju sa slovom diska, na primer:%n%nC:\APP%n%nili UNC putanju u obliku:%n%n\\server\share
InvalidDrive=Izabrani disk ili deljeni mrežni resurs (UNC) ne postoji ili nije dostupan. Izaberite drugu lokaciju.
DiskSpaceWarningTitle=Nedovoljno prostora na disku
DiskSpaceWarning=Za instalaciju je potrebno najmanje %1 KB slobodnog prostora, a na izabranom disku ima samo %2 KB.%n%nŽelite li ipak da nastavite?
DirNameTooLong=Naziv fascikle ili putanja premašuje dozvoljenu dužinu.
InvalidDirName=Naziv fascikle nije ispravan.
BadDirName32=Naziv fascikle ne sme sadržati nijedan od sledećih znakova:%n%n%1
DirExistsTitle=Fascikla već postoji
DirExists=Sledeća fascikla već postoji:%n%n%1%n%nŽelite li ipak da instalirate program u nju?
DirDoesntExistTitle=Fascikla ne postoji
DirDoesntExist=Sledeća fascikla ne postoji:%n%n%1%n%nŽelite li da je napravite?

; *** "Select Components" wizard page
WizardSelectComponents=Izbor komponenti
SelectComponentsDesc=Koje komponente želite da instalirate?
SelectComponentsLabel2=Izaberite komponente koje želite da instalirate, a poništite izbor onih koje ne želite. Kliknite na „Dalje“ kada budete spremni da nastavite.
FullInstallation=Puna instalacija
CompactInstallation=Kompaktna instalacija
CustomInstallation=Prilagođena instalacija
NoUninstallWarningTitle=Komponente su već instalirane
NoUninstallWarning=Na računaru su već instalirane sledeće komponente:%n%n%1%n%nAko poništite izbor ovih komponenti, one neće biti deinstalirane.%n%nŽelite li ipak da nastavite?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Izabrane stavke zahtevaju najmanje [gb] GB prostora na disku.
ComponentsDiskSpaceMBLabel=Izabrane stavke zahtevaju najmanje [mb] MB prostora na disku.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Izbor dodatnih zadataka
SelectTasksDesc=Koje dodatne zadatke treba izvršiti?
SelectTasksLabel2=Izaberite dodatne zadatke koje treba izvršiti tokom instalacije programa [name], a zatim kliknite na „Dalje“.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Izbor fascikle u meniju „Start“
SelectStartMenuFolderDesc=Gde treba postaviti prečice programa?
SelectStartMenuFolderLabel3=Prečice do programa biće napravljene u sledećoj fascikli u meniju „Start“.
SelectStartMenuFolderBrowseLabel=Za nastavak kliknite na „Dalje“. Za izbor druge fascikle kliknite na „Izaberi...“.
MustEnterGroupName=Morate navesti naziv fascikle.
GroupNameTooLong=Naziv fascikle ili putanja premašuje dozvoljenu dužinu.
InvalidGroupName=Naziv fascikle nije ispravan.
BadGroupName=Naziv fascikle ne sme sadržati nijedan od sledećih znakova:%n%n%1
NoProgramGroupCheck2=N&e pravi fasciklu u meniju „Start“

; *** "Ready to Install" wizard page
WizardReady=Sve je spremno za instalaciju
ReadyLabel1=Sada možete da započnete instalaciju programa [name] na računar.
ReadyLabel2a=Kliknite na „Instaliraj“ da započnete instalaciju ili na „Nazad“ ako želite da pregledate ili promenite pojedine postavke.
ReadyLabel2b=Kliknite na „Instaliraj“ da započnete instalaciju.
ReadyMemoUserInfo=Korisnički podaci:
ReadyMemoDir=Odredišna fascikla:
ReadyMemoType=Vrsta instalacije:
ReadyMemoComponents=Izabrane komponente:
ReadyMemoGroup=Fascikla u meniju „Start“:
ReadyMemoTasks=Dodatni zadaci:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Preuzimanje datoteka...
ButtonStopDownload=&Zaustavi preuzimanje
StopDownload=Da li ste sigurni da želite da zaustavite preuzimanje?
ErrorDownloadAborted=Preuzimanje je prekinuto
ErrorDownloadFailed=Preuzimanje nije uspelo: %1 %2
ErrorDownloadSizeFailed=Nije moguće utvrditi veličinu datoteke: %1 %2
ErrorProgress=Neispravna vrednost napretka: %1 od %2
ErrorFileSize=Neispravna veličina datoteke: očekivano %1, pronađeno %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Raspakivanje datoteka...
ButtonStopExtraction=&Zaustavi raspakivanje
StopExtraction=Da li ste sigurni da želite da zaustavite raspakivanje?
ErrorExtractionAborted=Raspakivanje je prekinuto
ErrorExtractionFailed=Raspakivanje nije uspelo: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Lozinka je netačna
ArchiveIsCorrupted=Arhiva je oštećena
ArchiveUnsupportedFormat=Format arhive nije podržan

; *** "Preparing to Install" wizard page
WizardPreparing=Priprema za instalaciju
PreparingDesc=Priprema se instalacija programa [name] na računar.
PreviousInstallNotCompleted=Instalacija ili uklanjanje drugog programa nije dovršeno. Da biste dovršili taj postupak, morate ponovo da pokrenete računar.%n%nZatim ponovo pokrenite instalacioni program da biste dovršili instalaciju programa [name].
CannotContinue=Nije moguće nastaviti instalaciju. Kliknite na „Otkaži“ da izađete.
ApplicationsFound=Sledeće aplikacije koriste datoteke koje treba ažurirati. Preporučujemo da dozvolite instalacionom programu da automatski zatvori te aplikacije.
ApplicationsFound2=Sledeće aplikacije koriste datoteke koje treba ažurirati. Preporučujemo da dozvolite instalacionom programu da automatski zatvori te aplikacije. Kada se instalacija završi, pokušaće ponovo da ih pokrene.
CloseApplications=&Automatski zatvori aplikacije
DontCloseApplications=Ne &zatvaraj aplikacije
ErrorCloseApplications=Instalacioni program nije uspeo automatski da zatvori sve aplikacije. Pre nego što nastavite, preporučujemo da zatvorite sve aplikacije koje koriste datoteke koje treba ažurirati.
PrepareToInstallNeedsRestart=Potrebno je ponovo pokrenuti računar. Zatim ponovo pokrenite instalacioni program da biste dovršili instalaciju programa [name].%n%nŽelite li sada da ponovo pokrenete računar?

; *** "Installing" wizard page
WizardInstalling=Instaliranje
InstallingLabel=Sačekajte da se [name] instalira na računar.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Završetak instalacije programa [name]
FinishedLabelNoIcons=Program [name] je instaliran na računar.
FinishedLabel=Program [name] je instaliran na računar. Možete da ga pokrenete pomoću napravljenih prečica.
ClickFinish=Kliknite na „Završi“ da biste zatvorili instalacioni program.
FinishedRestartLabel=Da biste dovršili instalaciju programa [name], morate ponovo da pokrenete računar. Želite li to da uradite sada?
FinishedRestartMessage=Da biste dovršili instalaciju programa [name], morate ponovo da pokrenete računar.%n%nŽelite li to da uradite sada?
ShowReadmeCheck=Da, želim da pročitam datoteku README
YesRadio=&Da, odmah ponovo pokreni računar
NoRadio=Ne, &kasnije ću ponovo pokrenuti računar
RunEntryExec=Pokreni %1
RunEntryShellExec=Pogledaj %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Instalacionom programu je potreban sledeći disk
SelectDiskLabel2=Ubacite disk %1 i kliknite na „U redu“.%n%nAko se datoteke sa tog diska nalaze u drugoj fascikli od one prikazane ispod, unesite ispravnu putanju ili kliknite na „Izaberi...“.
PathLabel=Pu&tanja:
FileNotInDir2=Datoteka „%1“ nije pronađena u fascikli „%2“. Ubacite odgovarajući disk ili izaberite drugu fasciklu.
SelectDirectoryLabel=Izaberite putanju do sledećeg diska.

; *** Installation phase messages
SetupAborted=Instalacija nije završena.%n%nIspravite problem i pokrenite je ponovo.
AbortRetryIgnoreSelectAction=Izaberite radnju
AbortRetryIgnoreRetry=&Pokušaj ponovo
AbortRetryIgnoreIgnore=&Zanemari grešku i nastavi
AbortRetryIgnoreCancel=Otkaži instalaciju
RetryCancelSelectAction=Izaberite radnju
RetryCancelRetry=&Pokušaj ponovo
RetryCancelCancel=Otkaži

; *** Installation status messages
StatusClosingApplications=Zatvaranje aplikacija...
StatusCreateDirs=Pravljenje fascikli...
StatusExtractFiles=Raspakivanje datoteka...
StatusDownloadFiles=Preuzimanje datoteka...
StatusCreateIcons=Pravljenje prečica...
StatusCreateIniEntries=Dodavanje unosa u INI datoteke...
StatusCreateRegistryEntries=Dodavanje unosa u registar...
StatusRegisterFiles=Registracija datoteka...
StatusSavingUninstall=Čuvanje podataka za deinstalaciju...
StatusRunProgram=Završavanje instalacije...
StatusRestartingApplications=Ponovno pokretanje aplikacija...
StatusRollback=Poništavanje izmena...

; *** Misc. errors
ErrorInternal2=Unutrašnja greška: %1
ErrorFunctionFailedNoCode=Izvršavanje funkcije %1 nije uspelo
ErrorFunctionFailed=Izvršavanje funkcije %1 nije uspelo (kod %2)
ErrorFunctionFailedWithMessage=Izvršavanje funkcije %1 nije uspelo (kod %2).%n%3
ErrorExecutingProgram=Nije moguće pokrenuti datoteku:%n%1

; *** Registry errors
ErrorRegOpenKey=Greška pri otvaranju ključa u registru:%n%1\%2
ErrorRegCreateKey=Greška pri pravljenju ključa u registru:%n%1\%2
ErrorRegWriteKey=Greška pri upisivanju u ključ registra:%n%1\%2

; *** INI errors
ErrorIniEntry=Greška pri pravljenju INI unosa u datoteci „%1“.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Pre&skoči ovu datoteku (ne preporučuje se)
FileAbortRetryIgnoreIgnoreNotRecommended=&Zanemari grešku i nastavi (ne preporučuje se)
SourceIsCorrupted=Izvorna datoteka je oštećena
SourceDoesntExist=Izvorna datoteka „%1“ ne postoji
SourceVerificationFailed=Provera izvorne datoteke nije uspela: %1
VerificationSignatureDoesntExist=Datoteka potpisa „%1“ ne postoji
VerificationSignatureInvalid=Datoteka potpisa „%1“ je nevažeća
VerificationKeyNotFound=Datoteka potpisa „%1“ koristi nepoznat ključ
VerificationFileNameIncorrect=Naziv datoteke nije tačan
VerificationFileTagIncorrect=Oznaka datoteke nije tačna
VerificationFileSizeIncorrect=Veličina datoteke nije tačna
VerificationFileHashIncorrect=Heš datoteke nije tačan
ExistingFileReadOnly2=Postojeća datoteka ne može da se zameni jer je označena kao „samo za čitanje“.
ExistingFileReadOnlyRetry=&Ukloni atribut „Samo za čitanje“ i pokušaj ponovo
ExistingFileReadOnlyKeepExisting=&Zadrži postojeću datoteku
ErrorReadingExistingDest=Došlo je do greške pri čitanju postojeće datoteke:
FileExistsSelectAction=Izaberite radnju
FileExists2=Datoteka već postoji.
FileExistsOverwriteExisting=&Zameni postojeću datoteku
FileExistsKeepExisting=Z&adrži postojeću datoteku
FileExistsOverwriteOrKeepAll=&Primeni isti izbor i na sledeće sukobe
ExistingFileNewerSelectAction=Izaberite radnju
ExistingFileNewer2=Postojeća datoteka je novija od one koju instalacioni program pokušava da instalira.
ExistingFileNewerOverwriteExisting=&Zameni postojeću datoteku
ExistingFileNewerKeepExisting=Z&adrži postojeću datoteku (preporučeno)
ExistingFileNewerOverwriteOrKeepAll=&Primeni isti izbor i na sledeće sukobe
ErrorChangingAttr=Došlo je do greške pri izmeni atributa postojeće datoteke:
ErrorCreatingTemp=Došlo je do greške pri pravljenju datoteke u odredišnoj fascikli:
ErrorReadingSource=Došlo je do greške pri čitanju izvorne datoteke:
ErrorCopying=Došlo je do greške pri kopiranju datoteke:
ErrorDownloading=Došlo je do greške pri preuzimanju datoteke:
ErrorExtracting=Došlo je do greške pri raspakivanju arhive:
ErrorReplacingExistingFile=Došlo je do greške pri zameni postojeće datoteke:
ErrorRestartReplace=Zamena datoteke pri ponovnom pokretanju nije uspela:
ErrorRenamingTemp=Došlo je do greške pri preimenovanju datoteke u odredišnoj fascikli:
ErrorRegisterServer=Nije moguće registrovati DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 nije uspeo. Izlazni kôd: %1
ErrorRegisterTypeLib=Nije moguće registrovati biblioteku tipova: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bitni
UninstallDisplayNameMark64Bit=64-bitni
UninstallDisplayNameMarkAllUsers=Svi korisnici
UninstallDisplayNameMarkCurrentUser=Trenutni korisnik

; *** Post-installation errors
ErrorOpeningReadme=Došlo je do greške pri otvaranju datoteke README.
ErrorRestartingComputer=Instalacioni program nije mogao ponovo da pokrene računar. Uradite to ručno.

; *** Uninstaller messages
UninstallNotFound=Datoteka „%1“ ne postoji. Deinstalacija nije moguća.
UninstallOpenError=Datoteka „%1“ ne može da se otvori. Deinstalacija nije moguća
UninstallUnsupportedVer=Ova verzija programa za deinstalaciju ne prepoznaje format datoteke evidencije deinstalacije „%1“. Deinstalacija nije moguća
UninstallUnknownEntry=U evidenciji deinstalacije pronađen je nepoznat unos (%1)
ConfirmUninstall=Da li ste sigurni da želite u potpunosti da deinstalirate program %1 i sve njegove komponente?
UninstallOnlyOnWin64=Ovaj program možete da deinstalirate samo na 64-bitnoj verziji sistema Windows.
OnlyAdminCanUninstall=Za deinstalaciju ovog programa potrebna su administratorska prava.
UninstallStatusLabel=Sačekajte da se %1 deinstalira sa računara.
UninstalledAll=Program %1 je uspešno deinstaliran sa računara.
UninstalledMost=Program %1 je deinstaliran.%n%nNeke stavke nije bilo moguće ukloniti. Možete da ih uklonite ručno.
UninstalledAndNeedsRestart=Da biste dovršili deinstalaciju programa %1, morate ponovo da pokrenete računar.%n%nŽelite li to da uradite sada?
UninstallDataCorrupted=Datoteka „%1“ je oštećena. Deinstalacija nije moguća

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Ukloniti deljenu datoteku?
ConfirmDeleteSharedFile2=Prema podacima sistema, nijedan program više ne koristi sledeću deljenu datoteku. Želite li da je uklonite tokom deinstalacije?%n%nAko neki programi i dalje koriste ovu datoteku, nakon njenog uklanjanja možda neće raditi ispravno. Ako niste sigurni, izaberite „Ne“. Datoteku možete bez rizika da ostavite na računaru.
SharedFileNameLabel=Naziv datoteke:
SharedFileLocationLabel=Lokacija:
WizardUninstalling=Stanje deinstalacije
StatusUninstalling=Deinstalacija programa %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Instalira se program %1.
ShutdownBlockReasonUninstallingApp=Deinstalira se program %1.

[CustomMessages]
NameAndVersion=%1, verzija %2
AdditionalIcons=Dodatne prečice:
CreateDesktopIcon=Napravi prečicu na &radnoj površini
CreateQuickLaunchIcon=Napravi prečicu na traci za &brzo pokretanje
ProgramOnTheWeb=Veb-sajt programa %1
UninstallProgram=Deinstaliraj %1
LaunchProgram=Pokreni %1
AssocFileExtension=&Poveži program %1 sa oznakom tipa datoteke %2
AssocingFileExtension=Povezivanje programa %1 sa oznakom tipa datoteke %2...
AutoStartProgramGroupDescription=Automatsko pokretanje:
AutoStartProgram=Automatski pokreni %1
AddonHostProgramNotFound=Program %1 nije pronađen u izabranoj fascikli.%n%nŽelite li ipak da nastavite?
ShortcutComment=FolderDock — fascikle na traci zadataka
UpgradeWithoutElevation=Da biste nadogradili program instaliran samo za trenutnog korisnika, pokrenite instalacioni program bez administratorskih prava.
UninstallerMissing=Nije pronađen registrovani program za deinstalaciju aplikacije FolderDock.
UninstallFailed=Uklanjanje prethodne verzije nije uspelo (izlazni kod %1).
UninstallTimeout=Deinstalacija prethodne verzije programa FolderDock nije završena na vreme.
