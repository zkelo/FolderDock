; Adapted for FolderDock from the Inno Setup translation by Alexandru Bogdan Munteanu.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Română
LanguageID=$0418
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Instalare
SetupWindowTitle=Instalare – %1
UninstallAppTitle=Dezinstalare
UninstallAppFullTitle=Dezinstalare %1

; *** Misc. common
InformationTitle=Informații
ConfirmTitle=Confirmare
ErrorTitle=Eroare

; *** SetupLdr messages
SetupLdrStartupMessage=Urmează să instalați %1. Doriți să continuați?
LdrCannotCreateTemp=Nu s-a putut crea un fișier temporar. Instalarea a fost întreruptă
LdrCannotExecTemp=Nu s-a putut executa fișierul din folderul temporar. Instalarea a fost întreruptă
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nEroarea %2: %3
SetupFileMissing=Fișierul %1 lipsește din folderul de instalare. Remediați problema sau obțineți o nouă copie a programului.
SetupFileCorrupt=Fișierele de instalare sunt deteriorate. Obțineți o nouă copie a programului.
SetupFileCorruptOrWrongVer=Fișierele de instalare sunt deteriorate sau incompatibile cu această versiune a programului de instalare. Remediați problema sau obțineți o nouă copie a programului.
InvalidParameter=În linia de comandă a fost specificat un parametru nevalid:%n%n%1
SetupAlreadyRunning=Programul de instalare rulează deja.
WindowsVersionNotSupported=Acest program nu este compatibil cu versiunea de Windows instalată pe computer.
WindowsServicePackRequired=Acest program necesită %1 cu Service Pack %2 sau o versiune mai recentă.
NotOnThisPlatform=Acest program nu poate rula pe %1.
OnlyOnThisPlatform=Acest program poate rula numai pe %1.
OnlyOnTheseArchitectures=Acest program se poate instala numai pe versiuni de Windows concepute pentru următoarele arhitecturi de procesor:%n%n%1
WinVersionTooLowError=Acest program necesită %1 versiunea %2 sau o versiune mai recentă.
WinVersionTooHighError=Acest program nu se poate instala pe %1 versiunea %2 sau pe o versiune mai recentă.
AdminPrivilegesRequired=Pentru a instala acest program, trebuie să vă conectați ca administrator.
PowerUserPrivilegesRequired=Pentru a instala acest program, trebuie să vă conectați ca administrator sau ca membru al grupului „Utilizatori avansați” (Power Users).
SetupAppRunningError=%1 rulează în prezent.%n%nÎnchideți toate instanțele programului, apoi selectați „OK” pentru a continua sau „Anulare” pentru a ieși din programul de instalare.
UninstallAppRunningError=%1 rulează în prezent.%n%nÎnchideți toate instanțele programului, apoi selectați „OK” pentru a continua sau „Anulare” pentru a ieși din programul de dezinstalare.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Alegerea modului de instalare
PrivilegesRequiredOverrideInstruction=Alegeți modul de instalare
PrivilegesRequiredOverrideText1=Puteți instala %1 pentru toți utilizatorii (sunt necesare drepturi de administrator) sau doar pentru dumneavoastră.
PrivilegesRequiredOverrideText2=Puteți instala %1 doar pentru dumneavoastră sau pentru toți utilizatorii (sunt necesare drepturi de administrator).
PrivilegesRequiredOverrideAllUsers=Instalați pentru &toți utilizatorii
PrivilegesRequiredOverrideAllUsersRecommended=Instalați pentru &toți utilizatorii (recomandat)
PrivilegesRequiredOverrideCurrentUser=Instalați doar pentru &mine
PrivilegesRequiredOverrideCurrentUserRecommended=Instalați doar pentru &mine (recomandat)

; *** Misc. errors
ErrorCreatingDir=Programul de instalare nu a putut crea folderul „%1”
ErrorTooManyFilesInDir=Nu s-a putut crea un fișier în folderul „%1” deoarece acesta conține prea multe fișiere

; *** Setup common messages
ExitSetupTitle=Ieșire din programul de instalare
ExitSetupMessage=Instalarea nu s-a încheiat. Dacă ieșiți acum, programul nu va fi instalat.%n%nPuteți porni din nou programul de instalare mai târziu pentru a finaliza instalarea.%n%nDoriți să ieșiți din programul de instalare?
AboutSetupMenuItem=&Despre programul de instalare...
AboutSetupTitle=Despre programul de instalare
AboutSetupMessage=%1, versiunea %2%n%3%n%nPagina de pornire a programului %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< Înap&oi
ButtonNext=Îna&inte >
ButtonInstall=&Instalați
ButtonOK=OK
ButtonCancel=Anulare
ButtonYes=&Da
ButtonYesToAll=Da pentru &toate
ButtonNo=&Nu
ButtonNoToAll=N&u pentru toate
ButtonFinish=&Finalizare
ButtonBrowse=&Răsfoire...
ButtonWizardBrowse=Ră&sfoire...
ButtonNewFolder=&Folder nou

; *** "Select Language" dialog messages
SelectLanguageTitle=Alegerea limbii de instalare
SelectLanguageLabel=Alegeți limba pe care doriți să o folosiți în timpul instalării.

; *** Common wizard text
ClickNext=Selectați „Înainte” pentru a continua sau „Anulare” pentru a ieși din programul de instalare.
BeveledLabel=
BrowseDialogTitle=Selectarea unui folder
BrowseDialogLabel=Selectați un folder din lista de mai jos, apoi apăsați pe „OK”.
NewFolderName=Folder nou

; *** "Welcome" wizard page
WelcomeLabel1=Bun venit la expertul de instalare pentru [name]
WelcomeLabel2=Pe acest computer se va instala [name/ver].%n%nVă recomandăm să închideți toate celelalte aplicații înainte de a continua.

; *** "Password" wizard page
WizardPassword=Parolă
PasswordLabel1=Această instalare este protejată prin parolă.
PasswordLabel3=Introduceți parola, apoi selectați „Înainte” pentru a continua. În parole se face distincție între literele mari și cele mici.
PasswordEditLabel=&Parolă:
IncorrectPassword=Parola introdusă este incorectă. Încercați din nou.

; *** "License Agreement" wizard page
WizardLicense=Contract de licență
LicenseLabel=Înainte de a continua, citiți informațiile importante de mai jos.
LicenseLabel3=Citiți contractul de licență de mai jos. Pentru a continua instalarea, trebuie să acceptați termenii acestui contract.
LicenseAccepted=&Accept termenii contractului
LicenseNotAccepted=&Nu accept termenii contractului

; *** "Information" wizard pages
WizardInfoBefore=Informații
InfoBeforeLabel=Înainte de a continua, citiți informațiile importante de mai jos.
InfoBeforeClickLabel=Când sunteți gata să continuați instalarea, selectați „Înainte”.
WizardInfoAfter=Informații
InfoAfterLabel=Înainte de a continua, citiți informațiile importante de mai jos.
InfoAfterClickLabel=Când sunteți gata să continuați instalarea, selectați „Înainte”.

; *** "User Information" wizard page
WizardUserInfo=Informații despre utilizator
UserInfoDesc=Introduceți datele dumneavoastră.
UserInfoName=&Nume de utilizator:
UserInfoOrg=Or&ganizație:
UserInfoSerial=Număr de &serie:
UserInfoNameRequired=Trebuie să introduceți un nume.

; *** "Select Destination Location" wizard page
WizardSelectDir=Alegerea folderului de destinație
SelectDirDesc=Unde doriți să instalați [name]?
SelectDirLabel3=[name] se va instala în folderul de mai jos.
SelectDirBrowseLabel=Pentru a continua, selectați „Înainte”. Pentru a alege un alt folder, selectați „Răsfoire”.
DiskSpaceGBLabel=Spațiu liber necesar pe disc: cel puțin [gb] GB.
DiskSpaceMBLabel=Spațiu liber necesar pe disc: cel puțin [mb] MB.
CannotInstallToNetworkDrive=Nu se poate instala programul pe o unitate de rețea.
CannotInstallToUNCPath=Nu se poate instala programul folosind o cale UNC.
InvalidPath=Introduceți o cale completă care să includă litera unității, de exemplu:%n%nC:\APP%n%nsau o cale UNC de forma:%n%n\\server\share
InvalidDrive=Unitatea sau resursa partajată UNC selectată nu există sau nu este accesibilă. Alegeți o altă locație.
DiskSpaceWarningTitle=Spațiu insuficient pe disc
DiskSpaceWarning=Pentru instalare sunt necesari cel puțin %1 KB de spațiu liber, însă pe unitatea selectată sunt disponibili doar %2 KB.%n%nDoriți totuși să continuați?
DirNameTooLong=Calea sau numele folderului depășește lungimea maximă permisă.
InvalidDirName=Numele folderului nu este valid.
BadDirName32=Numele folderelor nu pot conține niciunul dintre următoarele caractere:%n%n%1
DirExistsTitle=Folderul există deja
DirExists=Următorul folder există deja:%n%n%1%n%nDoriți totuși să instalați programul în acest folder?
DirDoesntExistTitle=Folderul nu există
DirDoesntExist=Următorul folder nu există:%n%n%1%n%nDoriți să creați acest folder?

; *** "Select Components" wizard page
WizardSelectComponents=Alegerea componentelor
SelectComponentsDesc=Ce componente doriți să instalați?
SelectComponentsLabel2=Bifați componentele pe care doriți să le instalați și debifați-le pe cele de care nu aveți nevoie. Pentru a continua, selectați „Înainte”.
FullInstallation=Instalare completă
CompactInstallation=Instalare compactă
CustomInstallation=Instalare personalizată
NoUninstallWarningTitle=Componente deja instalate
NoUninstallWarning=Următoarele componente sunt deja instalate pe computer:%n%n%1%n%nDacă le debifați, acestea nu vor fi dezinstalate.%n%nDoriți totuși să continuați?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Spațiu necesar pe disc pentru selecția curentă: cel puțin [gb] GB.
ComponentsDiskSpaceMBLabel=Spațiu necesar pe disc pentru selecția curentă: cel puțin [mb] MB.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Alegerea activităților suplimentare
SelectTasksDesc=Ce activități suplimentare doriți să se efectueze?
SelectTasksLabel2=Selectați activitățile suplimentare de efectuat în timpul instalării programului [name], apoi selectați „Înainte”.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Alegerea folderului din meniul Start
SelectStartMenuFolderDesc=Unde doriți să creați comenzile rapide ale programului?
SelectStartMenuFolderLabel3=Comenzile rapide ale programului vor fi create în următorul folder din meniul Start.
SelectStartMenuFolderBrowseLabel=Pentru a continua, selectați „Înainte”. Pentru a alege un alt folder, selectați „Răsfoire”.
MustEnterGroupName=Trebuie să introduceți un nume de folder.
GroupNameTooLong=Calea sau numele folderului depășește lungimea maximă permisă.
InvalidGroupName=Numele folderului nu este valid.
BadGroupName=Numele folderului nu poate conține niciunul dintre următoarele caractere:%n%n%1
NoProgramGroupCheck2=&Nu creați un folder în meniul Start

; *** "Ready to Install" wizard page
WizardReady=Pregătit pentru instalare
ReadyLabel1=Instalarea programului [name] pe acest computer poate începe.
ReadyLabel2a=Selectați „Instalați” pentru a începe instalarea sau „Înapoi” pentru a verifica ori modifica setările.
ReadyLabel2b=Selectați „Instalați” pentru a începe instalarea.
ReadyMemoUserInfo=Informații despre utilizator:
ReadyMemoDir=Folder de destinație:
ReadyMemoType=Tip de instalare:
ReadyMemoComponents=Componente selectate:
ReadyMemoGroup=Folder din meniul Start:
ReadyMemoTasks=Activități suplimentare:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Se descarcă fișierele...
ButtonStopDownload=O&priți descărcarea
StopDownload=Sigur doriți să opriți descărcarea?
ErrorDownloadAborted=Descărcarea a fost întreruptă
ErrorDownloadFailed=Descărcarea a eșuat: %1 %2
ErrorDownloadSizeFailed=Nu s-a putut determina dimensiunea fișierului: %1 %2
ErrorProgress=Valoare nevalidă a progresului: %1 din %2
ErrorFileSize=Dimensiune incorectă a fișierului. Dimensiunea așteptată: %1. Dimensiunea reală: %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Se extrag fișierele...
ButtonStopExtraction=O&priți extragerea
StopExtraction=Sigur doriți să opriți extragerea?
ErrorExtractionAborted=Extragerea a fost întreruptă
ErrorExtractionFailed=Extragerea a eșuat: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Parola este incorectă
ArchiveIsCorrupted=Arhiva este deteriorată
ArchiveUnsupportedFormat=Formatul arhivei nu este acceptat

; *** "Preparing to Install" wizard page
WizardPreparing=Pregătirea instalării
PreparingDesc=Se pregătește instalarea programului [name] pe acest computer.
PreviousInstallNotCompleted=Instalarea sau dezinstalarea unui alt program nu s-a încheiat. Pentru a finaliza operațiunea, trebuie să reporniți computerul.%n%nDupă repornire, rulați din nou programul de instalare pentru a finaliza instalarea aplicației [name].
CannotContinue=Instalarea nu poate continua. Selectați „Anulare” pentru a ieși.
ApplicationsFound=Următoarele aplicații folosesc fișiere care trebuie actualizate. Vă recomandăm să permiteți programului de instalare să închidă automat aceste aplicații.
ApplicationsFound2=Următoarele aplicații folosesc fișiere care trebuie actualizate. Vă recomandăm să permiteți programului de instalare să închidă automat aceste aplicații. La finalul instalării, programul va încerca să le repornească.
CloseApplications=Închideți &automat aplicațiile
DontCloseApplications=&Nu închideți aplicațiile
ErrorCloseApplications=Programul de instalare nu a putut închide automat toate aplicațiile. Înainte de a continua, vă recomandăm să închideți toate aplicațiile care folosesc fișiere ce trebuie actualizate.
PrepareToInstallNeedsRestart=Programul de instalare trebuie să repornească computerul. După repornire, rulați din nou programul de instalare pentru a finaliza instalarea aplicației [name].%n%nDoriți să reporniți computerul acum?

; *** "Installing" wizard page
WizardInstalling=Instalare în curs
InstallingLabel=Așteptați până când se termină instalarea programului [name] pe acest computer.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Finalizarea instalării programului [name]
FinishedLabelNoIcons=Programul [name] a fost instalat pe acest computer.
FinishedLabel=Programul [name] a fost instalat pe acest computer. Îl puteți porni folosind comenzile rapide create.
ClickFinish=Selectați „Finalizare” pentru a ieși din programul de instalare.
FinishedRestartLabel=Pentru a finaliza instalarea programului [name], trebuie să reporniți computerul. Doriți să îl reporniți acum?
FinishedRestartMessage=Pentru a finaliza instalarea programului [name], trebuie să reporniți computerul.%n%nDoriți să îl reporniți acum?
ShowReadmeCheck=Da, doresc să citesc fișierul README
YesRadio=&Da, reporniți computerul acum
NoRadio=&Nu, voi reporni computerul mai târziu
RunEntryExec=Rulați %1
RunEntryShellExec=Vizualizați %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Este necesar următorul disc
SelectDiskLabel2=Introduceți discul %1 și selectați „OK”.%n%nDacă fișierele de pe disc se află în alt folder decât cel afișat mai jos, introduceți calea corectă sau selectați „Răsfoire”.
PathLabel=&Cale:
FileNotInDir2=Fișierul „%1” nu a fost găsit în „%2”. Introduceți discul corect sau selectați alt folder.
SelectDirectoryLabel=Specificați locația următorului disc.

; *** Installation phase messages
SetupAborted=Instalarea nu s-a încheiat.%n%nRemediați problema și porniți din nou programul de instalare.
AbortRetryIgnoreSelectAction=Alegeți o acțiune
AbortRetryIgnoreRetry=Încercați din &nou
AbortRetryIgnoreIgnore=&Ignorați eroarea și continuați
AbortRetryIgnoreCancel=Anulați instalarea
RetryCancelSelectAction=Alegeți o acțiune
RetryCancelRetry=Încercați din &nou
RetryCancelCancel=Anulare

; *** Installation status messages
StatusClosingApplications=Se închid aplicațiile...
StatusCreateDirs=Se creează folderele...
StatusExtractFiles=Se extrag fișierele...
StatusDownloadFiles=Se descarcă fișierele...
StatusCreateIcons=Se creează comenzile rapide...
StatusCreateIniEntries=Se creează intrările în fișierele INI...
StatusCreateRegistryEntries=Se creează intrările în registry...
StatusRegisterFiles=Se înregistrează fișierele...
StatusSavingUninstall=Se salvează informațiile necesare pentru dezinstalare...
StatusRunProgram=Se finalizează instalarea...
StatusRestartingApplications=Se repornesc aplicațiile...
StatusRollback=Se anulează modificările...

; *** Misc. errors
ErrorInternal2=Eroare internă: %1
ErrorFunctionFailedNoCode=%1 a eșuat
ErrorFunctionFailed=%1 a eșuat (cod %2)
ErrorFunctionFailedWithMessage=%1 a eșuat (cod %2).%n%3
ErrorExecutingProgram=Nu s-a putut executa fișierul:%n%1

; *** Registry errors
ErrorRegOpenKey=Eroare la deschiderea cheii de registry:%n%1\%2
ErrorRegCreateKey=Eroare la crearea cheii de registry:%n%1\%2
ErrorRegWriteKey=Eroare la scrierea în cheia de registry:%n%1\%2

; *** INI errors
ErrorIniEntry=Eroare la crearea unei intrări INI în fișierul „%1”.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Omiteți acest fișier (nerecomandat)
FileAbortRetryIgnoreIgnoreNotRecommended=&Ignorați eroarea și continuați (nerecomandat)
SourceIsCorrupted=Fișierul sursă este deteriorat
SourceDoesntExist=Fișierul sursă „%1” nu există
SourceVerificationFailed=Verificarea fișierului sursă a eșuat: %1
VerificationSignatureDoesntExist=Fișierul de semnătură „%1” nu există
VerificationSignatureInvalid=Fișierul de semnătură „%1” nu este valid
VerificationKeyNotFound=Fișierul de semnătură „%1” folosește o cheie necunoscută
VerificationFileNameIncorrect=Numele fișierului este incorect
VerificationFileTagIncorrect=Eticheta fișierului este incorectă
VerificationFileSizeIncorrect=Dimensiunea fișierului este incorectă
VerificationFileHashIncorrect=Valoarea hash a fișierului este incorectă
ExistingFileReadOnly2=Fișierul existent nu a putut fi înlocuit deoarece are atributul „Doar în citire”.
ExistingFileReadOnlyRetry=&Eliminați atributul „Doar în citire” și încercați din nou
ExistingFileReadOnlyKeepExisting=&Păstrați fișierul existent
ErrorReadingExistingDest=A apărut o eroare la citirea fișierului existent:
FileExistsSelectAction=Alegeți o acțiune
FileExists2=Fișierul există deja.
FileExistsOverwriteExisting=&Suprascrieți fișierul existent
FileExistsKeepExisting=&Păstrați fișierul existent
FileExistsOverwriteOrKeepAll=&Aplicați aceeași alegere și la următoarele conflicte
ExistingFileNewerSelectAction=Alegeți o acțiune
ExistingFileNewer2=Fișierul existent este mai recent decât cel pe care programul de instalare încearcă să îl instaleze.
ExistingFileNewerOverwriteExisting=&Suprascrieți fișierul existent
ExistingFileNewerKeepExisting=&Păstrați fișierul existent (recomandat)
ExistingFileNewerOverwriteOrKeepAll=&Aplicați aceeași alegere și la următoarele conflicte
ErrorChangingAttr=A apărut o eroare la modificarea atributelor fișierului existent:
ErrorCreatingTemp=A apărut o eroare la crearea unui fișier în folderul de destinație:
ErrorReadingSource=A apărut o eroare la citirea fișierului sursă:
ErrorCopying=A apărut o eroare la copierea unui fișier:
ErrorDownloading=A apărut o eroare la descărcarea unui fișier:
ErrorExtracting=A apărut o eroare la extragerea unei arhive:
ErrorReplacingExistingFile=A apărut o eroare la înlocuirea fișierului existent:
ErrorRestartReplace=Operațiunea RestartReplace a eșuat:
ErrorRenamingTemp=A apărut o eroare la redenumirea unui fișier în folderul de destinație:
ErrorRegisterServer=Nu s-a putut înregistra fișierul DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 a eșuat cu codul de ieșire %1
ErrorRegisterTypeLib=Nu s-a putut înregistra biblioteca de tipuri: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 de biți
UninstallDisplayNameMark64Bit=64 de biți
UninstallDisplayNameMarkAllUsers=Toți utilizatorii
UninstallDisplayNameMarkCurrentUser=Utilizatorul curent

; *** Post-installation errors
ErrorOpeningReadme=A apărut o eroare la deschiderea fișierului README.
ErrorRestartingComputer=Programul de instalare nu a putut reporni computerul. Reporniți-l manual.

; *** Uninstaller messages
UninstallNotFound=Fișierul „%1” nu există. Dezinstalarea nu poate continua.
UninstallOpenError=Nu s-a putut deschide fișierul „%1”. Dezinstalarea nu poate continua
UninstallUnsupportedVer=Această versiune a programului de dezinstalare nu recunoaște formatul fișierului jurnal „%1”. Dezinstalarea nu poate continua
UninstallUnknownEntry=În jurnalul de dezinstalare s-a găsit o intrare necunoscută (%1)
ConfirmUninstall=Sigur doriți să eliminați complet programul %1 și toate componentele sale?
UninstallOnlyOnWin64=Acest program se poate dezinstala numai pe o versiune de Windows pe 64 de biți.
OnlyAdminCanUninstall=Pentru a dezinstala acest program, aveți nevoie de drepturi de administrator.
UninstallStatusLabel=Așteptați până când programul %1 este eliminat de pe computer.
UninstalledAll=Programul %1 a fost eliminat de pe computer.
UninstalledMost=Dezinstalarea programului %1 s-a încheiat.%n%nUnele elemente nu au putut fi eliminate. Le puteți elimina manual.
UninstalledAndNeedsRestart=Pentru a finaliza dezinstalarea programului %1, trebuie să reporniți computerul.%n%nDoriți să îl reporniți acum?
UninstallDataCorrupted=Fișierul „%1” este deteriorat. Dezinstalarea nu poate continua

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Ștergeți fișierul partajat?
ConfirmDeleteSharedFile2=Potrivit informațiilor furnizate de sistem, niciun program nu mai folosește următorul fișier partajat. Doriți să ștergeți acest fișier la dezinstalare?%n%nDacă alte programe încă îl folosesc, este posibil ca acestea să nu mai funcționeze corect după ștergerea lui. Dacă aveți îndoieli, selectați „Nu”. Puteți păstra fișierul pe computer fără niciun risc.
SharedFileNameLabel=Nume fișier:
SharedFileLocationLabel=Locație:
WizardUninstalling=Starea dezinstalării
StatusUninstalling=Se dezinstalează %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Se instalează %1.
ShutdownBlockReasonUninstallingApp=Se dezinstalează %1.

[CustomMessages]
NameAndVersion=%1, versiunea %2
AdditionalIcons=Comenzi rapide suplimentare:
CreateDesktopIcon=Creați o comandă rapidă pe &desktop
CreateQuickLaunchIcon=Creați o comandă rapidă în bara de &lansare rapidă
ProgramOnTheWeb=Site-ul web al programului %1
UninstallProgram=Dezinstalați %1
LaunchProgram=Porniți %1
AssocFileExtension=&Asociați programul %1 cu extensia de fișier %2
AssocingFileExtension=Se asociază programul %1 cu extensia de fișier %2...
AutoStartProgramGroupDescription=Pornire automată:
AutoStartProgram=Porniți automat programul %1
AddonHostProgramNotFound=Programul %1 nu a fost găsit în folderul selectat.%n%nDoriți totuși să continuați?
ShortcutComment=FolderDock — foldere în bara de activități
UpgradeWithoutElevation=Pentru a actualiza versiunea instalată doar pentru utilizatorul curent, porniți programul de instalare fără drepturi de administrator.
UninstallerMissing=Nu s-a găsit programul de dezinstalare înregistrat în sistem pentru FolderDock.
UninstallFailed=Nu s-a putut elimina versiunea anterioară (cod de ieșire %1).
UninstallTimeout=Dezinstalarea versiunii anterioare de FolderDock nu s-a încheiat la timp.
