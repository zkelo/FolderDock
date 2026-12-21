; Adapted for FolderDock from the Inno Setup translation by LiivaneLord and rix.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Eesti
LanguageID=$0425
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Paigaldamine
SetupWindowTitle=Paigaldamine – %1
UninstallAppTitle=Eemaldamine
UninstallAppFullTitle=Programmi %1 eemaldamine

; *** Misc. common
InformationTitle=Teave
ConfirmTitle=Kinnita
ErrorTitle=Viga

; *** SetupLdr messages
SetupLdrStartupMessage=Paigaldatakse %1. Kas soovid jätkata?
LdrCannotCreateTemp=Ei saanud luua ajutist faili. Paigaldamine katkestati
LdrCannotExecTemp=Ei saanud käivitada faili ajutises kataloogis. Paigaldamine katkestati
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nViga %2: %3
SetupFileMissing=Paigalduskaustas puudub fail „%1“. Kõrvalda probleem või hangi programmi uus koopia.
SetupFileCorrupt=Paigaldaja failid on rikutud. Palun hangi programmi uus koopia.
SetupFileCorruptOrWrongVer=Paigaldusfailid on rikutud või ei ühildu paigaldaja selle versiooniga. Kõrvalda probleem või hangi programmi uus koopia.
InvalidParameter=Käsureale anti vale parameeter:%n%n%1
SetupAlreadyRunning=Paigaldaja juba töötab.
WindowsVersionNotSupported=See programm ei toeta sinu arvutis kasutatavat Windowsi versiooni.
WindowsServicePackRequired=See programm vajab hoolduspaketti %1 Service Pack %2 või uuemat.
NotOnThisPlatform=See programm ei tööta platvormil %1.
OnlyOnThisPlatform=See programm tuleb käivitada platvormil %1.
OnlyOnTheseArchitectures=Seda programmi saab paigaldada ainult järgmiste protsessoriarhitektuuride jaoks loodud Windowsi versioonidesse:%n%n%1
WinVersionTooLowError=See programm vajab tarkvara %1 versiooni %2 või uuemat.
WinVersionTooHighError=Seda programmi ei saa paigaldada tarkvara %1 versiooni %2 ega uuemasse versiooni.
AdminPrivilegesRequired=Selle programmi paigaldamiseks pead olema administraatorina sisse logitud.
PowerUserPrivilegesRequired=Selle programmi paigaldamiseks pead olema sisse logitud administraatorina või rühma „Power Users“ liikmena.
SetupAppRunningError=Paigaldaja tuvastas, et %1 töötab praegu.%n%nSulge kõik programmi eksemplarid. Jätkamiseks klõpsa nuppu „OK“ või väljumiseks nuppu „Katkesta“.
UninstallAppRunningError=Eemaldaja tuvastas, et %1 töötab praegu.%n%nSulge kõik programmi eksemplarid. Jätkamiseks klõpsa nuppu „OK“ või väljumiseks nuppu „Katkesta“.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Paigaldusviisi valik
PrivilegesRequiredOverrideInstruction=Vali paigaldusviis
PrivilegesRequiredOverrideText1=Programmi %1 saab paigaldada kõigile kasutajatele (nõuab administraatoriõigusi) või ainult sulle.
PrivilegesRequiredOverrideText2=Programmi %1 saab paigaldada ainult sulle või kõigile kasutajatele (nõuab administraatoriõigusi).
PrivilegesRequiredOverrideAllUsers=Paigalda &kõigile kasutajatele
PrivilegesRequiredOverrideAllUsersRecommended=Paigalda &kõigile kasutajatele (soovitatav)
PrivilegesRequiredOverrideCurrentUser=Paigalda ainult &mulle
PrivilegesRequiredOverrideCurrentUserRecommended=Paigalda ainult &mulle (soovitatav)

; *** Misc. errors
ErrorCreatingDir=Paigaldaja ei saanud luua kataloogi "%1"
ErrorTooManyFilesInDir=Ei saanud luua faili kataloogi "%1", kuna seal on juba liiga palju faile

; *** Setup common messages
ExitSetupTitle=Välju paigaldajast
ExitSetupMessage=Paigaldamine pole lõpule jõudnud. Kui praegu väljud, jääb programm paigaldamata.%n%nPaigaldamise lõpuleviimiseks võid paigaldaja hiljem uuesti käivitada.%n%nKas soovid paigaldajast väljuda?
AboutSetupMenuItem=&Teave paigaldajast...
AboutSetupTitle=Teave paigaldajast
AboutSetupMessage=%1, versioon %2%n%3%n%nProgrammi %1 koduleht:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Tagasi
ButtonNext=&Edasi >
ButtonInstall=&Paigalda
ButtonOK=OK
ButtonCancel=Katkesta
ButtonYes=&Jah
ButtonYesToAll=J&ah kõigile
ButtonNo=&Ei
ButtonNoToAll=Ei &kõigile
ButtonFinish=&Valmis
ButtonBrowse=&Sirvi...
ButtonWizardBrowse=S&irvi...
ButtonNewFolder=&Loo uus kaust

; *** "Select Language" dialog messages
SelectLanguageTitle=Vali paigaldaja keel
SelectLanguageLabel=Vali keel, mida soovid kasutada paigaldamise käigus:

; *** Common wizard text
ClickNext=Jätkamiseks vajuta Edasi, paigaldajast väljumiseks vajuta Katkesta.
BeveledLabel=
BrowseDialogTitle=Sirvi kausta
BrowseDialogLabel=Vali allolevast nimekirjast kaust ja vajuta OK.
NewFolderName=Uus kaust

; *** "Welcome" wizard page
WelcomeLabel1=Tere tulemast programmi [name] paigaldusviisardisse
WelcomeLabel2=Sinu arvutisse paigaldatakse [name/ver].%n%nEnne jätkamist on soovitatav sulgeda kõik muud programmid.

; *** "Password" wizard page
WizardPassword=Parool
PasswordLabel1=See paigaldaja on kaitstud parooliga.
PasswordLabel3=Palun sisesta parool ja vajuta Edasi. Paroolid on tõstutundlikud.
PasswordEditLabel=&Parool:
IncorrectPassword=Sisestatud parool on vale. Palun proovi uuesti.

; *** "License Agreement" wizard page
WizardLicense=Litsentsileping
LicenseLabel=Enne jätkamist loe läbi järgmine oluline teave.
LicenseLabel3=Palun loe järgnevat litsentsilepingut. Paigaldamise jätkamiseks pead nõustuma selle lepingu tingimustega.
LicenseAccepted=Ma &nõustun lepinguga
LicenseNotAccepted=Ma &ei nõustu lepinguga

; *** "Information" wizard pages
WizardInfoBefore=Teave
InfoBeforeLabel=Enne jätkamist loe läbi järgmine oluline teave.
InfoBeforeClickLabel=Kui oled valmis jätkama paigaldamist, vajuta Edasi.
WizardInfoAfter=Teave
InfoAfterLabel=Enne jätkamist loe läbi järgmine oluline teave.
InfoAfterClickLabel=Kui oled valmis jätkama paigaldamist, vajuta Edasi.

; *** "User Information" wizard page
WizardUserInfo=Andmed kasutaja kohta
UserInfoDesc=Palun sisesta oma andmed.
UserInfoName=&Kasutaja nimi:
UserInfoOrg=&Organisatsioon:
UserInfoSerial=&Seerianumber:
UserInfoNameRequired=Pead sisestama nime.

; *** "Select Destination Location" wizard page
WizardSelectDir=Vali programmile kaust
SelectDirDesc=Kuhu [name] paigaldada?
SelectDirLabel3=Programm [name] paigaldatakse järgmisse kausta.
SelectDirBrowseLabel=Jätkamiseks vajuta Edasi. Kui soovid valida muu kausta, vajuta Sirvi.
DiskSpaceGBLabel=Programm vajab vähemalt [gb] GB vaba ruumi.
DiskSpaceMBLabel=Programm vajab vähemalt [mb] MB vaba ruumi.
CannotInstallToNetworkDrive=Programmi ei saa paigaldada võrgudraivile.
CannotInstallToUNCPath=Programmi ei saa paigaldada UNC-tee kaudu.
InvalidPath=Sisesta täielik tee koos draivitähisega, näiteks:%n%nC:\APP%n%nvõi UNC-tee järgmisel kujul:%n%n\\server\share
InvalidDrive=Valitud draivi või UNC-ühiskausta pole olemas või puudub sellele juurdepääs. Vali mõni teine.
DiskSpaceWarningTitle=Pole piisavalt ruumi
DiskSpaceWarning=Paigaldamiseks on vaja vähemalt %1 KB vaba ruumi, aga valitud draivil on vaba ainult %2 KB.%n%nKas soovid sellegipoolest jätkata?
DirNameTooLong=Kausta nimi või kaustatee on liiga pikk
InvalidDirName=Kausta nimi on vale.
BadDirName32=Kausta nimi ei tohi sisaldada järgmisi märke:%n%n%1
DirExistsTitle=Kaust on olemas
DirExists=Järgmine kaust on juba olemas:%n%n%1%n%nKas soovid programmi siiski sellesse kausta paigaldada?
DirDoesntExistTitle=Kaust puudub
DirDoesntExist=Järgmist kausta pole olemas:%n%n%1%n%nKas soovid selle luua?

; *** "Select Components" wizard page
WizardSelectComponents=Vali komponendid
SelectComponentsDesc=Millised komponendid paigaldada?
SelectComponentsLabel2=Vali komponendid, mida paigaldada; eemalda märgid komponentidelt, mida ei soovi paigaldada. Kui oled valmis jätkama, vajuta Edasi.
FullInstallation=Täielik paigaldamine
CompactInstallation=Kompaktne paigaldamine
CustomInstallation=Kohandatud paigaldamine
NoUninstallWarningTitle=Komponendid on juba olemas
NoUninstallWarning=Paigaldaja tuvastas, et järgnevad komponendid on sinu arvutis juba olemas:%n%n%1%n%nNende mittevalimine ei eemalda neid.%n%nKas soovid sellegipoolest jätkata?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Praegune valik vajab vähemalt [gb] GB vaba ruumi.
ComponentsDiskSpaceMBLabel=Praegune valik vajab vähemalt [mb] MB vaba ruumi.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Vali lisatoimingud
SelectTasksDesc=Milliseid lisatoiminguid teha?
SelectTasksLabel2=Vali programmi [name] paigaldamisel tehtavad lisatoimingud ja klõpsa nuppu „Edasi“.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Vali menüü Start kaust
SelectStartMenuFolderDesc=Kuhu luua programmi otseteed?
SelectStartMenuFolderLabel3=Paigaldaja loob programmi otseteed järgmisse menüü Start kausta.
SelectStartMenuFolderBrowseLabel=Jätkamiseks vajuta Edasi. Kui soovid valida muu kausta, vajuta Sirvi.
MustEnterGroupName=Pead sisestama kausta nime.
GroupNameTooLong=Kausta nimi või kaustatee on liiga pikk.
InvalidGroupName=Kausta nimi on vale.
BadGroupName=Kausta nimi ei tohi sisaldada järgmisi märke:%n%n%1
NoProgramGroupCheck2=&Ära loo menüüsse Start kausta

; *** "Ready to Install" wizard page
WizardReady=Valmis paigaldama
ReadyLabel1=Paigaldaja on valmis programmi [name] sinu arvutisse paigaldama.
ReadyLabel2a=Paigaldamise jätkamiseks vajuta Paigalda või vajuta Tagasi, et näha või muuta seadeid.
ReadyLabel2b=Paigaldamise jätkamiseks vajuta Paigalda.
ReadyMemoUserInfo=Kasutaja andmed:
ReadyMemoDir=Sihtkaust:
ReadyMemoType=Paigalduse tüüp:
ReadyMemoComponents=Valitud komponendid:
ReadyMemoGroup=Menüü Start kaust:
ReadyMemoTasks=Lisatoimingud:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Failide allalaadimine...
ButtonStopDownload=&Peata allalaadimine
StopDownload=Kas soovid kindlasti allalaadimise peatada?
ErrorDownloadAborted=Allalaadimine katkestati
ErrorDownloadFailed=Allalaadimine nurjus: %1 %2
ErrorDownloadSizeFailed=Suuruse tuvastamine nurjus: %1 %2
ErrorProgress=Vigane edenemisnäit: %1 / %2
ErrorFileSize=Vale failisuurus: oodati %1, leiti %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Failide lahtipakkimine...
ButtonStopExtraction=&Peata lahtipakkimine
StopExtraction=Kas soovid kindlasti lahtipakkimise peatada?
ErrorExtractionAborted=Lahtipakkimine katkestati
ErrorExtractionFailed=Lahtipakkimine nurjus: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Parool on vale
ArchiveIsCorrupted=Arhiiv on vigane
ArchiveUnsupportedFormat=Arhiivi vormingut ei toetata

; *** "Preparing to Install" wizard page
WizardPreparing=Paigaldamiseks valmistumine
PreparingDesc=Paigaldaja valmistub programmi [name] sinu arvutisse paigaldama.
PreviousInstallNotCompleted=Eelmise programmi paigaldamine või eemaldamine jäi pooleli. Selle lõpetamiseks tuleb arvuti taaskäivitada.%n%nPärast taaskäivitust käivita paigaldaja uuesti, et viia lõpule programmi [name] paigaldamine.
CannotContinue=Paigaldaja ei saa jätkata. Väljumiseks vajuta palun Katkesta.
ApplicationsFound=Järgnevad rakendused kasutavad faile, mida paigaldaja peab uuendama. Soovitatav on lubada paigaldajal need rakendused automaatselt sulgeda.
ApplicationsFound2=Järgmised rakendused kasutavad faile, mida paigaldaja peab värskendama. Soovitatav on lubada paigaldajal need rakendused automaatselt sulgeda. Pärast paigaldamist proovib paigaldaja need rakendused uuesti käivitada.
CloseApplications=&Sulge rakendused automaatselt
DontCloseApplications=Ära s&ulge rakendusi
ErrorCloseApplications=Paigaldaja ei saanud kõiki rakendusi automaatselt sulgeda. Enne jätkamist on soovitatav sulgeda kõik rakendused, mis kasutavad värskendamist vajavaid faile.
PrepareToInstallNeedsRestart=Paigaldusprogramm peab arvuti taaskäivitama. Pärast taaskäivitust käivita paigaldusprogramm uuesti, et viia lõpule programmi [name] paigaldamine.%n%nKas soovid arvuti kohe taaskäivitada?

; *** "Installing" wizard page
WizardInstalling=Paigaldamine
InstallingLabel=Palun oota, kuni [name] paigaldatakse sinu arvutisse.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Programmi [name] paigaldamise lõpetamine
FinishedLabelNoIcons=Programm [name] on sinu arvutisse paigaldatud.
FinishedLabel=Programm [name] on sinu arvutisse paigaldatud. Programmi saad käivitada loodud otseteede abil.
ClickFinish=Paigaldajast väljumiseks vajuta Valmis.
FinishedRestartLabel=Programmi [name] paigaldamise lõpetamiseks tuleb arvuti taaskäivitada. Kas soovid seda kohe teha?
FinishedRestartMessage=Programmi [name] paigaldamise lõpetamiseks tuleb arvuti taaskäivitada.%n%nKas soovid seda kohe teha?
ShowReadmeCheck=Jah, soovin vaadata faili README
YesRadio=&Jah, taaskäivita arvuti kohe
NoRadio=&Ei, taaskäivitan arvuti hiljem
RunEntryExec=Käivita %1
RunEntryShellExec=Vaata %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Paigaldaja vajab järgmist ketast
SelectDiskLabel2=Sisesta ketas %1 ja klõpsa nuppu „OK“.%n%nKui selle ketta failid asuvad allpool näidatust erinevas kaustas, sisesta õige tee või klõpsa nuppu „Sirvi“.
PathLabel=&Asukoht:
FileNotInDir2=Faili „%1“ ei leitud kaustast „%2“. Sisesta õige ketas või vali teine kaust.
SelectDirectoryLabel=Määra järgmise ketta asukoht.

; *** Installation phase messages
SetupAborted=Paigaldamist ei lõpetatud.%n%nPalun paranda viga ja käivita paigaldaja uuesti.
AbortRetryIgnoreSelectAction=Vali toiming
AbortRetryIgnoreRetry=&Proovi uuesti
AbortRetryIgnoreIgnore=&Eira viga ja jätka
AbortRetryIgnoreCancel=Katkesta paigaldamine
RetryCancelSelectAction=Vali toiming
RetryCancelRetry=&Proovi uuesti
RetryCancelCancel=Katkesta

; *** Installation status messages
StatusClosingApplications=Rakenduste sulgemine...
StatusCreateDirs=Kaustade loomine...
StatusExtractFiles=Failide lahtipakkimine...
StatusDownloadFiles=Failide allalaadimine...
StatusCreateIcons=Otseteede loomine...
StatusCreateIniEntries=INI kirjete loomine...
StatusCreateRegistryEntries=Registri kirjete loomine...
StatusRegisterFiles=Failide registreerimine...
StatusSavingUninstall=Eemaldamise teabe salvestamine...
StatusRunProgram=Paigaldamise lõpetamine...
StatusRestartingApplications=Rakenduste taaskäivitamine...
StatusRollback=Muudatuste tagasivõtmine...

; *** Misc. errors
ErrorInternal2=Sisemine viga: %1
ErrorFunctionFailedNoCode=%1 luhtus
ErrorFunctionFailed=%1 luhtus; kood %2
ErrorFunctionFailedWithMessage=%1 luhtus; kood %2.%n%3
ErrorExecutingProgram=Ei saanud käivitada faili:%n%1

; *** Registry errors
ErrorRegOpenKey=Ei saanud avada registri võtit:%n%1\%2
ErrorRegCreateKey=Ei saanud luua registri võtit:%n%1\%2
ErrorRegWriteKey=Registrivõtmesse kirjutamisel ilmnes viga:%n%1\%2

; *** INI errors
ErrorIniEntry=Viga INI kirje loomisel failis "%1".

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Jäta see fail vahele (pole soovitatav)
FileAbortRetryIgnoreIgnoreNotRecommended=&Eira viga ja jätka (pole soovitatav)
SourceIsCorrupted=Lähtefail on rikutud
SourceDoesntExist=Lähtefaili "%1" ei eksisteeri
SourceVerificationFailed=Lähtefaili kontrollimine nurjus: %1
VerificationSignatureDoesntExist=Allkirjafaili „%1“ pole olemas
VerificationSignatureInvalid=Allkirjafail „%1“ on vigane
VerificationKeyNotFound=Allkirjafail „%1“ kasutab tundmatut võtit
VerificationFileNameIncorrect=Faili nimi on vale
VerificationFileTagIncorrect=Faili silt on vale
VerificationFileSizeIncorrect=Faili suurus on vale
VerificationFileHashIncorrect=Faili räsi on vale
ExistingFileReadOnly2=Olemasolevat faili ei saanud asendada, sest see on märgitud kirjutuskaitstuks.
ExistingFileReadOnlyRetry=&Eemalda kirjutuskaitse ja proovi uuesti
ExistingFileReadOnlyKeepExisting=&Säilita olemasolev fail
ErrorReadingExistingDest=Faili lugemisel ilmnes viga:
FileExistsSelectAction=Vali toiming
FileExists2=Fail on juba olemas.
FileExistsOverwriteExisting=&Kirjuta olemasolev fail üle
FileExistsKeepExisting=&Säilita olemasolev fail
FileExistsOverwriteOrKeepAll=&Tee sama järgmiste konfliktide korral
ExistingFileNewerSelectAction=Vali toiming
ExistingFileNewer2=Olemasolev fail on uuem kui fail, mida paigaldusprogramm üritab paigaldada.
ExistingFileNewerOverwriteExisting=&Kirjuta olemasolev fail üle
ExistingFileNewerKeepExisting=&Säilita olemasolev fail (soovitatav)
ExistingFileNewerOverwriteOrKeepAll=&Tee sama järgmiste konfliktide korral
ErrorChangingAttr=Faili atribuutide muutmisel ilmnes viga:
ErrorCreatingTemp=Faili loomisel sihtkataloogi ilmnes viga:
ErrorReadingSource=Lähtefaili lugemisel ilmnes viga:
ErrorCopying=Faili kopeerimisel ilmnes viga:
ErrorDownloading=Faili allalaadimisel ilmnes viga:
ErrorExtracting=Arhiivi lahtipakkimisel ilmnes viga:
ErrorReplacingExistingFile=Olemasoleva faili asendamisel ilmnes viga:
ErrorRestartReplace=Toiming RestartReplace nurjus:
ErrorRenamingTemp=Faili nime muutmisel sihtkataloogis ilmnes viga:
ErrorRegisterServer=Ei saanud registreerida DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 luhtus koodiga %1
ErrorRegisterTypeLib=Tüübiteeki ei saanud registreerida: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bitine
UninstallDisplayNameMark64Bit=64-bitine
UninstallDisplayNameMarkAllUsers=Kõik kasutajad
UninstallDisplayNameMarkCurrentUser=Praegune kasutaja

; *** Post-installation errors
ErrorOpeningReadme=Faili README avamisel ilmnes viga.
ErrorRestartingComputer=Paigaldaja ei suutnud arvutit taaskäivitada. Palun tee seda käsitsi.

; *** Uninstaller messages
UninstallNotFound=Faili "%1" ei ole olemas. Ei saa eemaldada.
UninstallOpenError=Faili "%1" ei saanud avada. Ei saa eemaldada.
UninstallUnsupportedVer=Eemaldaja see versioon ei tunne eemaldamislogi „%1“ vormingut ära. Programmi ei saa eemaldada
UninstallUnknownEntry=Eemaldaja logis on tundmatu kirje (%1)
ConfirmUninstall=Kas soovid kindlasti programmi %1 ja kõik selle komponendid täielikult eemaldada?
UninstallOnlyOnWin64=Seda programmi saab eemaldada ainult 64-bitises Windowsis.
OnlyAdminCanUninstall=Seda programmi saab eemaldada ainult administraatoriõigustega kasutaja.
UninstallStatusLabel=Palun oota, kuni %1 eemaldatakse sinu arvutist.
UninstalledAll=%1 eemaldati sinu arvutist edukalt.
UninstalledMost=Programmi %1 eemaldamine on lõppenud.%n%nMõnda üksust ei saanud eemaldada. Need saad käsitsi eemaldada.
UninstalledAndNeedsRestart=Programmi %1 eemaldamise lõpetamiseks tuleb arvuti taaskäivitada.%n%nKas soovid seda kohe teha?
UninstallDataCorrupted="%1" fail on rikutud. Ei saa eemaldada

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Kas kustutan ühiskasutuses oleva faili?
ConfirmDeleteSharedFile2=Süsteem kinnitab, et ühiskasutuses olevat faili ei kasuta ükski teine programm. Kas soovid, et eemaldaja selle ühiskasutuses oleva faili kustutaks?%n%nKui mõni programm seda siiski veel kasutab, siis ei pruugi see enam korralikult töötada. Kui sa pole kindel, vali Ei. Faili allesjätmine ei tekita probleeme.
SharedFileNameLabel=Faili nimi:
SharedFileLocationLabel=Asukoht:
WizardUninstalling=Eemaldamise olek
StatusUninstalling=Programmi %1 eemaldamine...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Programmi %1 paigaldamine.
ShutdownBlockReasonUninstallingApp=Programmi %1 eemaldamine.

[CustomMessages]
NameAndVersion=%1, versioon %2
AdditionalIcons=Lisaotseteed:
CreateDesktopIcon=Loo otsetee &töölauale
CreateQuickLaunchIcon=Loo otsetee &kiirkäivitusribale
ProgramOnTheWeb=Programmi %1 veebisait
UninstallProgram=Eemalda %1
LaunchProgram=Käivita %1
AssocFileExtension=&Seosta programm %1 faililaiendiga %2
AssocingFileExtension=Programmi %1 seostamine faililaiendiga %2...
AutoStartProgramGroupDescription=Automaatne käivitamine:
AutoStartProgram=Käivita %1 automaatselt
AddonHostProgramNotFound=Valitud kaustast ei leitud programmi %1.%n%nKas soovid siiski jätkata?
ShortcutComment=FolderDock — kaustad tegumiribal
UpgradeWithoutElevation=Praegusele kasutajale paigaldatud programmi uuendamiseks käivita paigaldusprogramm ilma administraatoriõigusteta.
UninstallerMissing=FolderDocki registreeritud eemaldamisprogrammi ei leitud.
UninstallFailed=Eelmise versiooni eemaldamine nurjus (väljumiskood %1).
UninstallTimeout=FolderDocki eelmise versiooni eemaldamine ei lõppenud õigel ajal.
