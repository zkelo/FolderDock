; Adapted for FolderDock from the Inno Setup translation by Zorgaats.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Latviski
LanguageID=$0426
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Instalēšana
SetupWindowTitle=Instalēšana — %1
UninstallAppTitle=Atinstalēšana
UninstallAppFullTitle=Atinstalēšana — %1

; *** Misc. common
InformationTitle=Informācija
ConfirmTitle=Apstiprināt
ErrorTitle=Kļūda

; *** SetupLdr messages
SetupLdrStartupMessage=Datorā tiks instalēta programma %1. Vai vēlaties turpināt?
LdrCannotCreateTemp=Neizdevās izveidot pagaidu failu. Instalēšana pārtraukta
LdrCannotExecTemp=Neizdevās palaist failu pagaidu mapē. Instalēšana pārtraukta
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nKļūda %2: %3
SetupFileMissing=Instalēšanas mapē trūkst faila “%1”. Novērsiet problēmu vai lejupielādējiet jaunu programmas kopiju.
SetupFileCorrupt=Instalēšanas faili ir bojāti. Lejupielādējiet jaunu programmas kopiju.
SetupFileCorruptOrWrongVer=Instalēšanas faili ir bojāti vai nav saderīgi ar šo instalēšanas programmas versiju. Novērsiet problēmu vai lejupielādējiet jaunu programmas kopiju.
InvalidParameter=Komandrindā norādīts nederīgs parametrs:%n%n%1
SetupAlreadyRunning=Instalēšanas programma jau darbojas.
WindowsVersionNotSupported=Šī programma neatbalsta datorā izmantoto Windows versiju.
WindowsServicePackRequired=Šai programmai nepieciešama %1 Service Pack %2 vai jaunāka versija.
NotOnThisPlatform=Šī programma nedarbojas sistēmā %1.
OnlyOnThisPlatform=Šo programmu var palaist tikai sistēmā %1.
OnlyOnTheseArchitectures=Šo programmu var instalēt tikai tajās Windows versijās, kas paredzētas šādām procesoru arhitektūrām:%n%n%1
WinVersionTooLowError=Šai programmai nepieciešama %1 versija %2 vai jaunāka.
WinVersionTooHighError=Šo programmu nevar instalēt sistēmas %1 versijā %2 vai jaunākā versijā.
AdminPrivilegesRequired=Lai instalētu šo programmu, jāpierakstās kā administratoram.
PowerUserPrivilegesRequired=Lai instalētu šo programmu, jāpierakstās kā administratoram vai grupas “Power Users” dalībniekam.
SetupAppRunningError=Instalēšanas programma konstatēja, ka %1 pašlaik darbojas.%n%nAizveriet visus šīs programmas eksemplārus. Lai turpinātu, noklikšķiniet uz “Labi”, vai, lai izietu, uz “Atcelt”.
UninstallAppRunningError=Atinstalēšanas programma konstatēja, ka %1 pašlaik darbojas.%n%nAizveriet visus šīs programmas eksemplārus. Lai turpinātu, noklikšķiniet uz “Labi”, vai, lai izietu, uz “Atcelt”.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Instalēšanas režīma izvēle
PrivilegesRequiredOverrideInstruction=Izvēlieties instalēšanas režīmu
PrivilegesRequiredOverrideText1=Programmu %1 var instalēt visiem lietotājiem (nepieciešamas administratora tiesības) vai tikai jums.
PrivilegesRequiredOverrideText2=Programmu %1 var instalēt tikai jums vai visiem lietotājiem (nepieciešamas administratora tiesības).
PrivilegesRequiredOverrideAllUsers=Instalēt &visiem lietotājiem
PrivilegesRequiredOverrideAllUsersRecommended=Instalēt &visiem lietotājiem (ieteicams)
PrivilegesRequiredOverrideCurrentUser=Instalēt tikai &man
PrivilegesRequiredOverrideCurrentUserRecommended=Instalēt tikai &man (ieteicams)

; *** Misc. errors
ErrorCreatingDir=Nevar izveidot mapi "%1"
ErrorTooManyFilesInDir=Mapē “%1” ir pārāk daudz failu, tāpēc nevar izveidot jaunu failu

; *** Setup common messages
ExitSetupTitle=Iziet no instalēšanas programmas
ExitSetupMessage=Instalēšana nav pabeigta. Ja tagad iziesit, programma netiks instalēta.%n%nLai pabeigtu instalēšanu, vēlāk varat vēlreiz palaist instalēšanas programmu.%n%nVai iziet no instalēšanas programmas?
AboutSetupMenuItem=&Par instalēšanas programmu...
AboutSetupTitle=Par instalēšanas programmu
AboutSetupMessage=%1, versija %2%n%3%n%n%1 sākumlapa:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Atpakaļ
ButtonNext=&Tālāk >
ButtonInstall=&Instalēt
ButtonOK=Labi
ButtonCancel=Atcelt
ButtonYes=&Jā
ButtonYesToAll=Jā &visiem
ButtonNo=&Nē
ButtonNoToAll=Nē v&isiem
ButtonFinish=&Pabeigt
ButtonBrowse=Pā&rlūkot...
ButtonWizardBrowse=Pārlū&kot...
ButtonNewFolder=I&zveidot jaunu mapi

; *** "Select Language" dialog messages
SelectLanguageTitle=Instalēšanas valodas izvēle
SelectLanguageLabel=Izvēlieties valodu, kuru izmantot instalēšanas laikā.

; *** Common wizard text
ClickNext=Lai turpinātu, noklikšķiniet uz “Tālāk”. Lai izietu no instalēšanas programmas, noklikšķiniet uz “Atcelt”.
BeveledLabel=
BrowseDialogTitle=Pārlūkot mapi
BrowseDialogLabel=Tālāk esošajā sarakstā atlasiet mapi un noklikšķiniet uz “Labi”.
NewFolderName=Jauna mape

; *** "Welcome" wizard page
WelcomeLabel1=Laipni lūdzam [name] instalēšanas vednī!
WelcomeLabel2=Jūsu datorā tiks instalēta programma [name/ver].%n%nPirms turpināt, ieteicams aizvērt visas pārējās programmas.

; *** "Password" wizard page
WizardPassword=Parole
PasswordLabel1=Instalēšana ir aizsargāta ar paroli.
PasswordLabel3=Lūdzu, ievadiet paroli, tad spiediet "Tālāk", lai turpinātu. Parole ir reģistrjūtīga.
PasswordEditLabel=&Parole:
IncorrectPassword=Jūsu ievadītā parole ir nepareiza. Lūdzu, mēģiniet vēlreiz.

; *** "License Agreement" wizard page
WizardLicense=Licences līgums
LicenseLabel=Pirms turpināt, izlasiet tālāk norādīto svarīgo informāciju.
LicenseLabel3=Izlasiet tālāk norādīto licences līgumu. Lai turpinātu instalēšanu, jāpiekrīt šī līguma noteikumiem.
LicenseAccepted=Es &piekrītu līguma noteikumiem
LicenseNotAccepted=Es &nepiekrītu līguma noteikumiem

; *** "Information" wizard pages
WizardInfoBefore=Informācija
InfoBeforeLabel=Pirms turpināt, izlasiet tālāk norādīto svarīgo informāciju.
InfoBeforeClickLabel=Kad vēlaties turpināt instalēšanu, noklikšķiniet uz “Tālāk”.
WizardInfoAfter=Informācija
InfoAfterLabel=Pirms turpināt, izlasiet tālāk norādīto svarīgo informāciju.
InfoAfterClickLabel=Kad vēlaties turpināt instalēšanu, noklikšķiniet uz “Tālāk”.

; *** "User Information" wizard page
WizardUserInfo=Lietotāja informācija
UserInfoDesc=Lūdzu, ievadiet datus par sevi.
UserInfoName=&Lietotāja vārds:
UserInfoOrg=&Organizācija:
UserInfoSerial=&Sērijas numurs:
UserInfoNameRequired=Jums ir jāievada savs vārds.

; *** "Select Destination Location" wizard page
WizardSelectDir=Instalēšanas mapes izvēle
SelectDirDesc=Kur instalēt programmu [name]?
SelectDirLabel3=Programma [name] tiks instalēta šajā mapē.
SelectDirBrowseLabel=Lai turpinātu, spiediet "Tālāk". Ja vēlaties norādīt citu mapi, spiediet "Pārlūkot".
DiskSpaceGBLabel=Diskā nepieciešams vismaz [gb] GB brīvas vietas.
DiskSpaceMBLabel=Diskā nepieciešams vismaz [mb] MB brīvas vietas.
CannotInstallToNetworkDrive=Programmu nevar instalēt tīkla diskā.
CannotInstallToUNCPath=Programmu nevar instalēt, izmantojot UNC ceļu.
InvalidPath=Ievadiet pilnu ceļu ar diska burtu, piemēram:%n%nC:\APP%n%nvai UNC ceļu šādā formātā:%n%n\\server\share
InvalidDrive=Atlasītais disks vai UNC koplietojums nepastāv vai nav pieejams. Izvēlieties citu.
DiskSpaceWarningTitle=Diskā nepietiek vietas
DiskSpaceWarning=Instalēšanai nepieciešams vismaz %1 KB brīvas vietas, bet atlasītajā diskā ir pieejami tikai %2 KB.%n%nVai tomēr vēlaties turpināt?
DirNameTooLong=Mapes nosaukums vai ceļš ir pārāk garš.
InvalidDirName=Mapes nosaukums nav derīgs.
BadDirName32=Mapes nosaukumā nedrīkst būt šādi simboli: %n%n%1
DirExistsTitle=Mape jau pastāv
DirExists=Šī mape jau pastāv:%n%n%1%n%nVai tomēr vēlaties instalēt programmu šajā mapē?
DirDoesntExistTitle=Mape nepastāv
DirDoesntExist=Šāda mape nepastāv:%n%n%1%n%nVai vēlaties to izveidot?

; *** "Select Components" wizard page
WizardSelectComponents=Atlasiet komponentus
SelectComponentsDesc=Kurus komponentus vēlaties instalēt?
SelectComponentsLabel2=Atzīmējiet instalējamos komponentus un noņemiet atzīmi tiem, ko nevēlaties instalēt. Lai turpinātu, noklikšķiniet uz “Tālāk”.
FullInstallation=Pilna instalēšana
CompactInstallation=Kompakta instalēšana
CustomInstallation=Pielāgota instalēšana
NoUninstallWarningTitle=Komponenti jau ir instalēti
NoUninstallWarning=Jūsu datorā jau ir instalēti šādi komponenti:%n%n%1%n%nNoņemot atzīmi šiem komponentiem, tie netiks atinstalēti.%n%nVai tomēr vēlaties turpināt?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Atlasītajiem komponentiem diskā nepieciešams vismaz [gb] GB vietas.
ComponentsDiskSpaceMBLabel=Atlasītajiem komponentiem diskā nepieciešams vismaz [mb] MB vietas.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Izvēlieties papildu uzdevumus
SelectTasksDesc=Kuri papildu uzdevumi jāveic?
SelectTasksLabel2=Izvēlieties papildu uzdevumus, kas jāveic programmas [name] instalēšanas laikā, un noklikšķiniet uz “Tālāk”.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Izvēlieties izvēlnes “Sākt” mapi
SelectStartMenuFolderDesc=Kur izveidot programmas saīsnes?
SelectStartMenuFolderLabel3=Programmas saīsnes tiks izveidotas šajā izvēlnes “Sākt” mapē.
SelectStartMenuFolderBrowseLabel=Lai turpinātu, spiediet "Tālāk". Ja vēlaties norādīt citu mapi, spiediet "Pārlūkot".
MustEnterGroupName=Ievadiet mapes nosaukumu.
GroupNameTooLong=Mapes nosaukums vai ceļš ir pārāk garš.
InvalidGroupName=Mapes nosaukums nav derīgs.
BadGroupName=Mapes nosaukumā nedrīkst būt neviena no šīm rakstzīmēm:%n%n%1
NoProgramGroupCheck2=&Neveidot mapi izvēlnē “Sākt”

; *** "Ready to Install" wizard page
WizardReady=Gatavs instalēšanai
ReadyLabel1=Instalēšanas programma ir gatava sākt programmas [name] instalēšanu jūsu datorā.
ReadyLabel2a=Lai turpinātu instalēšanu, noklikšķiniet uz “Instalēt”. Lai pārskatītu vai mainītu iestatījumus, noklikšķiniet uz “Atpakaļ”.
ReadyLabel2b=Lai turpinātu instalēšanu, noklikšķiniet uz “Instalēt”.
ReadyMemoUserInfo=Lietotāja informācija:
ReadyMemoDir=Instalēšanas mape:
ReadyMemoType=Instalēšanas veids:
ReadyMemoComponents=Izvēlētie komponenti:
ReadyMemoGroup=Izvēlnes “Sākt” mape:
ReadyMemoTasks=Papildu uzdevumi:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Failu lejupielāde...
ButtonStopDownload=&Pārtraukt lejupielādi
StopDownload=Vai tiešām vēlaties pārtraukt lejupielādi?
ErrorDownloadAborted=Lejupielāde pārtraukta
ErrorDownloadFailed=Lejupielādes kļūda: %1 %2
ErrorDownloadSizeFailed=Neizdevās noteikt faila lielumu: %1 %2
ErrorProgress=Nederīgs progresa rādījums: %1 no %2
ErrorFileSize=Kļūdains faila izmērs: tika gaidīts %1, iegūts %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Failu izpakošana...
ButtonStopExtraction=&Pārtraukt izpakošanu
StopExtraction=Vai tiešām vēlaties pārtraukt izpakošanu?
ErrorExtractionAborted=Izpakošana pārtraukta
ErrorExtractionFailed=Neizdevās izpakot failus: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Parole nav pareiza
ArchiveIsCorrupted=Arhīvs ir bojāts
ArchiveUnsupportedFormat=Arhīva formāts netiek atbalstīts

; *** "Preparing to Install" wizard page
WizardPreparing=Sagatavošanās instalēšanai
PreparingDesc=Instalēšanas programma gatavojas instalēt [name] jūsu datorā.
PreviousInstallNotCompleted=Iepriekšējās programmas instalēšana vai atinstalēšana netika pabeigta. Lai to pabeigtu, dators ir jārestartē.%n%nPēc datora restartēšanas vēlreiz palaidiet instalēšanas programmu, lai pabeigtu [name] instalēšanu.
CannotContinue=Instalēšanu nevar turpināt. Lai izietu, noklikšķiniet uz “Atcelt”.
ApplicationsFound=Tālāk norādītās programmas izmanto failus, kas instalēšanas laikā jāatjaunina. Ieteicams ļaut instalēšanas programmai automātiski aizvērt šīs programmas.
ApplicationsFound2=Tālāk norādītās programmas izmanto failus, kas instalēšanas laikā jāatjaunina. Ieteicams ļaut instalēšanas programmai automātiski aizvērt šīs programmas. Pēc instalēšanas tā mēģinās šīs programmas palaist vēlreiz.
CloseApplications=&Automātiski aizvērt šīs programmas
DontCloseApplications=&Neaizvērt šīs programmas
ErrorCloseApplications=Neizdevās automātiski aizvērt visas programmas. Pirms turpināt, ieteicams aizvērt visas programmas, kas izmanto atjaunināmos failus.
PrepareToInstallNeedsRestart=Instalēšanas programmai jārestartē dators. Pēc restartēšanas vēlreiz palaidiet instalēšanas programmu, lai pabeigtu [name] instalēšanu.%n%nVai restartēt datoru tagad?

; *** "Installing" wizard page
WizardInstalling=Instalēšana
InstallingLabel=Lūdzu, uzgaidiet, kamēr datorā tiek instalēta programma [name].

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Programmas [name] instalēšana ir pabeigta
FinishedLabelNoIcons=Programma [name] ir instalēta jūsu datorā.
FinishedLabel=Programma [name] ir instalēta jūsu datorā. To var palaist, izmantojot izveidotās saīsnes.
ClickFinish=Lai aizvērtu instalēšanas programmu, noklikšķiniet uz “Pabeigt”.
FinishedRestartLabel=Lai pabeigtu [name] instalēšanu, dators ir jārestartē. Vai restartēt datoru tagad?
FinishedRestartMessage=Lai pabeigtu [name] instalēšanu, dators ir jārestartē.%n%nVai restartēt datoru tagad?
ShowReadmeCheck=Jā, vēlos apskatīt README failu
YesRadio=&Jā, restartēt datoru tagad
NoRadio=&Nē, datoru restartēšu vēlāk
RunEntryExec=Palaist %1
RunEntryShellExec=Apskatīt %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Instalēšanai nepieciešams nākamais disks
SelectDiskLabel2=Ievietojiet disku %1 un noklikšķiniet uz “Labi”.%n%nJa šī diska faili atrodas citā mapē, ievadiet pareizo ceļu vai noklikšķiniet uz “Pārlūkot”.
PathLabel=&Ceļš:
FileNotInDir2=Fails “%1” mapē “%2” netika atrasts. Ievietojiet pareizo disku vai izvēlieties citu mapi.
SelectDirectoryLabel=Lūdzu, norādiet nākamā diska atrašanās vietu.

; *** Installation phase messages
SetupAborted=Instalēšana netika pabeigta.%n%nNovērsiet problēmu un vēlreiz palaidiet instalēšanas programmu.
AbortRetryIgnoreSelectAction=Izvēlieties darbību
AbortRetryIgnoreRetry=Mēģināt no &jauna
AbortRetryIgnoreIgnore=&Ignorēt kļūdu un turpināt
AbortRetryIgnoreCancel=Atcelt instalēšanu
RetryCancelSelectAction=Izvēlieties darbību
RetryCancelRetry=Mēģināt no &jauna
RetryCancelCancel=Atcelt

; *** Installation status messages
StatusClosingApplications=Programmu aizvēršana...
StatusCreateDirs=Mapju izveidošana...
StatusExtractFiles=Failu izpakošana...
StatusDownloadFiles=Failu lejupielāde...
StatusCreateIcons=Saīšņu izveide...
StatusCreateIniEntries=INI ierakstu izveide...
StatusCreateRegistryEntries=Reģistra ierakstu izveide...
StatusRegisterFiles=Failu reģistrēšana...
StatusSavingUninstall=Atinstalēšanas informācijas saglabāšana...
StatusRunProgram=Instalēšanas pabeigšana...
StatusRestartingApplications=Programmu restartēšana...
StatusRollback=Izmaiņu atsaukšana...

; *** Misc. errors
ErrorInternal2=Iekšēja kļūda: %1
ErrorFunctionFailedNoCode=%1 neizdevās
ErrorFunctionFailed=%1 neizdevās, kods %2
ErrorFunctionFailedWithMessage=%1 neizdevās, kods %2.%n%3
ErrorExecutingProgram=Neizdevās palaist failu:%n%1

; *** Registry errors
ErrorRegOpenKey=Kļūda, atverot reģistra atslēgu:%n%1\%2
ErrorRegCreateKey=Kļūda, izveidojot reģistra atslēgu:%n%1\%2
ErrorRegWriteKey=Kļūda, rakstot reģistra atslēgā:%n%1\%2

; *** INI errors
ErrorIniEntry=Izveidojot INI ierakstu failā “%1”, radās kļūda.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=I&zlaist šo failu (nav ieteicams)
FileAbortRetryIgnoreIgnoreNotRecommended=&Ignorēt kļūdu un turpināt (nav ieteicams)
SourceIsCorrupted=Avota fails ir bojāts
SourceDoesntExist=Avota fails “%1” nepastāv
SourceVerificationFailed=Neizdevās pārbaudīt avota failu: %1
VerificationSignatureDoesntExist=Paraksta fails “%1” nepastāv
VerificationSignatureInvalid=Paraksta fails “%1” nav derīgs
VerificationKeyNotFound=Paraksta failā “%1” izmantota nezināma atslēga
VerificationFileNameIncorrect=Faila nosaukums ir nepareizs
VerificationFileTagIncorrect=Faila tags ir nepareizs
VerificationFileSizeIncorrect=Faila lielums ir nepareizs
VerificationFileHashIncorrect=Faila jaucējvērtība ir nepareiza
ExistingFileReadOnly2=Esošo failu nevarēja aizstāt, jo tas ir atzīmēts kā tikai lasāms.
ExistingFileReadOnlyRetry=&Noņemt atribūtu “Tikai lasāms” un mēģināt vēlreiz
ExistingFileReadOnlyKeepExisting=&Paturēt esošo failu
ErrorReadingExistingDest=Lasot esošo failu, radās kļūda:
FileExistsSelectAction=Izvēlieties darbību
FileExists2=Fails jau pastāv.
FileExistsOverwriteExisting=&Aizstāt esošo failu
FileExistsKeepExisting=&Saglabāt esošo failu
FileExistsOverwriteOrKeepAll=A&tkārtot darbību visiem turpmākajiem konfliktiem
ExistingFileNewerSelectAction=Izvēlieties darbību
ExistingFileNewer2=Esošais fails ir jaunāks par failu, kuru instalēšanas programma mēģina instalēt.
ExistingFileNewerOverwriteExisting=&Aizstāt esošo failu
ExistingFileNewerKeepExisting=&Saglabāt esošo failu (ieteicams)
ExistingFileNewerOverwriteOrKeepAll=A&tkārtot darbību visiem turpmākajiem konfliktiem
ErrorChangingAttr=Mainot esošā faila atribūtus, radās kļūda:
ErrorCreatingTemp=Veidojot failu mērķa mapē, radās kļūda:
ErrorReadingSource=Lasot avota failu, radās kļūda:
ErrorCopying=Kopējot failu, radās kļūda:
ErrorDownloading=Lejupielādējot failu, radās kļūda:
ErrorExtracting=Radusies kļūda, izpakojot arhīvu:
ErrorReplacingExistingFile=Aizstājot esošo failu, radās kļūda:
ErrorRestartReplace=Neizdevās izpildīt RestartReplace:
ErrorRenamingTemp=Pārdēvējot failu mērķa mapē, radās kļūda:
ErrorRegisterServer=Neizdevās reģistrēt DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 darbība neizdevās, izejas kods %1
ErrorRegisterTypeLib=Neizdevās reģistrēt tipu bibliotēku: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 biti
UninstallDisplayNameMark64Bit=64 biti
UninstallDisplayNameMarkAllUsers=Visi lietotāji
UninstallDisplayNameMarkCurrentUser=Pašreizējais lietotājs

; *** Post-installation errors
ErrorOpeningReadme=Atverot README failu, radās kļūda.
ErrorRestartingComputer=Instalēšanas programmai neizdevās restartēt datoru. Restartējiet to manuāli.

; *** Uninstaller messages
UninstallNotFound=Fails “%1” nepastāv. Programmu nevar atinstalēt.
UninstallOpenError=Neizdevās atvērt failu “%1”. Programmu nevar atinstalēt
UninstallUnsupportedVer=Šī atinstalēšanas programmas versija neatpazīst atinstalēšanas žurnālfaila “%1” formātu. Programmu nevar atinstalēt
UninstallUnknownEntry=Atinstalēšanas žurnālā atrasts nezināms ieraksts (%1)
ConfirmUninstall=Vai tiešām vēlaties pilnībā noņemt programmu %1 un visus tās komponentus?
UninstallOnlyOnWin64=Šo programmu var atinstalēt tikai Windows 64 bitu versijā.
OnlyAdminCanUninstall=Programmu var atinstalēt tikai lietotājs ar administratora tiesībām.
UninstallStatusLabel=Lūdzu, uzgaidiet, kamēr no datora tiek noņemta programma %1.
UninstalledAll=Programma %1 ir sekmīgi noņemta no datora.
UninstalledMost=Programmas %1 atinstalēšana ir pabeigta.%n%nDažus vienumus neizdevās noņemt. Tos varat noņemt manuāli.
UninstalledAndNeedsRestart=Lai pabeigtu programmas %1 atinstalēšanu, dators ir jārestartē.%n%nVai restartēt datoru tagad?
UninstallDataCorrupted=Fails “%1” ir bojāts. Programmu nevar atinstalēt

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Vai noņemt koplietojamo failu?
ConfirmDeleteSharedFile2=Saskaņā ar sistēmas informāciju neviena programma vairs neizmanto šo koplietojamo failu. Vai vēlaties to noņemt?%n%nJa kāda programma tomēr vēl izmanto šo failu, pēc tā noņemšanas tā var nedarboties pareizi. Ja neesat pārliecināts, izvēlieties “Nē”. Failu var droši atstāt datorā.
SharedFileNameLabel=Faila nosaukums:
SharedFileLocationLabel=Atrašanās vieta:
WizardUninstalling=Atinstalēšanas statuss
StatusUninstalling=Notiek programmas %1 atinstalēšana...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Notiek programmas %1 instalēšana.
ShutdownBlockReasonUninstallingApp=Notiek programmas %1 atinstalēšana.

[CustomMessages]
NameAndVersion=%1, versija %2
AdditionalIcons=Papildu saīsnes:
CreateDesktopIcon=Izveidot saīsni &darbvirsmā
CreateQuickLaunchIcon=Izveidot saīsni ātrās &palaišanas joslā
ProgramOnTheWeb=Programmas %1 tīmekļa vietne
UninstallProgram=Atinstalēt %1
LaunchProgram=Palaist %1
AssocFileExtension=&Saistīt programmu %1 ar faila paplašinājumu %2
AssocingFileExtension=Programma %1 tiek saistīta ar faila paplašinājumu %2...
AutoStartProgramGroupDescription=Automātiskā palaišana:
AutoStartProgram=Automātiski palaist programmu %1
AddonHostProgramNotFound=Atlasītajā mapē neizdevās atrast programmu %1.%n%nVai tomēr vēlaties turpināt?
ShortcutComment=FolderDock — mapes uzdevumjoslā
UpgradeWithoutElevation=Lai jauninātu pašreizējam lietotājam instalēto programmu, palaidiet instalēšanas programmu bez administratora tiesībām.
UninstallerMissing=Neizdevās atrast reģistrēto FolderDock atinstalēšanas programmu.
UninstallFailed=Neizdevās noņemt iepriekšējo versiju (izejas kods %1).
UninstallTimeout=Iepriekšējās FolderDock versijas atinstalēšana netika pabeigta laikā.
