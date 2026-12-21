; Adapted for FolderDock from the Inno Setup translation by Robertas Rimas, Rolandas Rudomanskis, Dalius Gužauskas.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Lietuvių
LanguageID=$0427
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Diegimas
SetupWindowTitle=Diegimas - %1
UninstallAppTitle=Pašalinimas
UninstallAppFullTitle=„%1“ pašalinimas

; *** Misc. common
InformationTitle=Informacija
ConfirmTitle=Patvirtinimas
ErrorTitle=Klaida

; *** SetupLdr messages
SetupLdrStartupMessage=Bus įdiegta programa „%1“. Ar norite tęsti?
LdrCannotCreateTemp=Nepavyko sukurti laikinojo failo. Diegimas nutrauktas
LdrCannotExecTemp=Nepavyko paleisti failo laikinajame aplanke. Diegimas nutrauktas
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nKlaida %2: %3
SetupFileMissing=Diegimo aplanke nėra failo „%1“. Išspręskite problemą arba atsisiųskite naują programos kopiją.
SetupFileCorrupt=Diegimo failai sugadinti. Atsisiųskite naują programos kopiją.
SetupFileCorruptOrWrongVer=Diegimo failai sugadinti arba nesuderinami su šia diegimo programos versija. Išspręskite problemą arba atsisiųskite naują programos kopiją.
InvalidParameter=Komandų eilutėje nurodytas netinkamas parametras:%n%n%1
SetupAlreadyRunning=Diegimo programa jau yra paleista.
WindowsVersionNotSupported=Ši programa nepalaiko jūsų kompiuteryje naudojamos „Windows“ versijos.
WindowsServicePackRequired=Ši programa reikalauja %1 Service Pack %2 ar vėlesnės versijos.
NotOnThisPlatform=Ši programa negali būti paleista %1 aplinkoje.
OnlyOnThisPlatform=Šią programą reikia paleisti „%1“ aplinkoje.
OnlyOnTheseArchitectures=Šią programą galima įdiegti tik tose „Windows“ versijose, kurios skirtos toliau nurodytoms procesorių architektūroms:%n%n%1
WinVersionTooLowError=Šiai programai reikia „%1“ %2 arba naujesnės versijos.
WinVersionTooHighError=Šios programos negalima įdiegti „%1“ %2 arba naujesnėje versijoje.
AdminPrivilegesRequired=Norėdami įdiegti šią programą, prisijunkite administratoriaus teisėmis.
PowerUserPrivilegesRequired=Norėdami įdiegti šią programą, prisijunkite kaip administratorius arba grupės „Power Users“ narys.
SetupAppRunningError=Diegimo programa aptiko, kad yra paleista „%1“.%n%nDabar uždarykite visas paleistas šios programos kopijas ir, jei norite tęsti, paspauskite „Gerai“ arba „Atšaukti“, jei norite išeiti.
UninstallAppRunningError=Pašalinimo programa aptiko, kad yra paleista „%1“.%n%nDabar uždarykite visas paleistas šios programos kopijas ir, jei norite tęsti, paspauskite „Gerai“ arba „Atšaukti“, jei norite išeiti.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Diegimo režimo pasirinkimas
PrivilegesRequiredOverrideInstruction=Pasirinkite diegimo režimą
PrivilegesRequiredOverrideText1=%1 gali būti įdiegta visiems naudotojams (reikalingos administratoriaus teisės) arba tik jums.
PrivilegesRequiredOverrideText2=„%1“ galima įdiegti tik jums arba visiems naudotojams (reikalingos administratoriaus teisės).
PrivilegesRequiredOverrideAllUsers=Įdiegti &visiems naudotojams
PrivilegesRequiredOverrideAllUsersRecommended=Įdiegti &visiems naudotojams (rekomenduojama)
PrivilegesRequiredOverrideCurrentUser=Įdiegti tik &man
PrivilegesRequiredOverrideCurrentUserRecommended=Įdiegti tik &man (rekomenduojama)

; *** Misc. errors
ErrorCreatingDir=Diegimo programa negali sukurti katalogo „%1“
ErrorTooManyFilesInDir=Neįmanoma sukurti failo „%1“ kataloge, nes jame per daug failų

; *** Setup common messages
ExitSetupTitle=Uždaryti diegimo programą
ExitSetupMessage=Diegimas nebaigtas. Jei baigsite dabar, programa nebus įdiegta.%n%nJūs galite paleisti diegimo programą kitą kartą, kad pabaigtumėte diegimą.%n%nUždaryti diegimo programą?
AboutSetupMenuItem=&Apie diegimo programą...
AboutSetupTitle=Apie diegimo programą
AboutSetupMessage=%1 %2%n%3%n%n%1 puslapis internete:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Atgal
ButtonNext=&Pirmyn >
ButtonInstall=Į&diegti
ButtonOK=Gerai
ButtonCancel=Atšaukti
ButtonYes=&Taip
ButtonYesToAll=Taip &visiems
ButtonNo=&Ne
ButtonNoToAll=N&e visiems
ButtonFinish=&Baigti
ButtonBrowse=&Nurodyti...
ButtonWizardBrowse=Nu&rodyti...
ButtonNewFolder=&Sukurti naują aplanką

; *** "Select Language" dialog messages
SelectLanguageTitle=Pasirinkite diegimo programos kalbą
SelectLanguageLabel=Pasirinkite diegimo metu naudojamą kalbą.

; *** Common wizard text
ClickNext=Paspauskite „Pirmyn“, jei norite tęsti, arba „Atšaukti“, jei norite išeiti iš diegimo programos.
BeveledLabel=
BrowseDialogTitle=Nurodykite aplanką
BrowseDialogLabel=Pasirinkite aplanką iš sąrašo ir paspauskite „Gerai“.
NewFolderName=Naujas aplankas

; *** "Welcome" wizard page
WelcomeLabel1=Sveiki! Čia „[name]“ diegimo programa
WelcomeLabel2=Diegimo programa įdiegs „[name/ver]“ Jūsų kompiuteryje.%n%nPrieš tęsiant diegimą, rekomenduojama uždaryti visas kitas programas.

; *** "Password" wizard page
WizardPassword=Slaptažodis
PasswordLabel1=Šis diegimas yra apsaugotas slaptažodžiu.
PasswordLabel3=Įveskite slaptažodį ir spauskite „Pirmyn“, jei norite tęsti diegimą. Slaptažodžiuose didžiosios ir mažosios raidės vertinamos skirtingai.
PasswordEditLabel=&Slaptažodis:
IncorrectPassword=Įvestas slaptažodis yra neteisingas. Pabandykite iš naujo.

; *** "License Agreement" wizard page
WizardLicense=Licencinė sutartis
LicenseLabel=Perskaitykite šią svarbią informaciją prieš tęsiant diegimą.
LicenseLabel3=Perskaitykite toliau pateiktą licencinę sutartį. Norėdami tęsti diegimą, turite sutikti su šios sutarties sąlygomis.
LicenseAccepted=&Sutinku su sutarties sąlygomis
LicenseNotAccepted=&Nesutinku su sutarties sąlygomis

; *** "Information" wizard pages
WizardInfoBefore=Informacija
InfoBeforeLabel=Perskaitykite šią svarbią informaciją prieš tęsiant diegimą.
InfoBeforeClickLabel=Kai būsite pasirengę tęsti diegimą, spustelėkite „Pirmyn“.
WizardInfoAfter=Informacija
InfoAfterLabel=Perskaitykite šią svarbią informaciją prieš tęsiant diegimą.
InfoAfterClickLabel=Kai būsite pasirengę tęsti diegimą, spustelėkite „Pirmyn“.

; *** "User Information" wizard page
WizardUserInfo=Informacija apie naudotoją
UserInfoDesc=Įveskite naudotojo duomenis.
UserInfoName=&Naudotojo vardas:
UserInfoOrg=&Organizacija:
UserInfoSerial=&Serijinis numeris:
UserInfoNameRequired=Jūs privalote įvesti vardą.

; *** "Select Destination Location" wizard page
WizardSelectDir=Pasirinkite diegimo vietą
SelectDirDesc=Kur turi būti įdiegta „[name]“?
SelectDirLabel3=Diegimo programa įdiegs „[name]“ į nurodytą aplanką.
SelectDirBrowseLabel=Norėdami tęsti diegimą spauskite „Pirmyn“. Jei norite pasirinkti kitą aplanką, spauskite „Nurodyti“.
DiskSpaceGBLabel=Diske reikia bent [gb] GB laisvos vietos.
DiskSpaceMBLabel=Diske reikia bent [mb] MB laisvos vietos.
CannotInstallToNetworkDrive=Diegimo programa negali diegti į tinklinį diską.
CannotInstallToUNCPath=Diegimo programa negali diegti į UNC kelią.
InvalidPath=Įveskite visą kelią su disko raide, pavyzdžiui:%n%nC:\APP%n%narba UNC kelią tokiu formatu:%n%n\\server\share
InvalidDrive=Diskas ar UNC bendrinys, kurį nurodėte, neegzistuoja arba yra neprieinamas. Nurodykite kitą.
DiskSpaceWarningTitle=Nepakanka laisvos vietos diske
DiskSpaceWarning=Diegimui reikia bent %1 KB laisvos vietos, bet nurodytame diske yra tik %2 KB laisvos vietos.%n%nVis tiek norite tęsti?
DirNameTooLong=Aplanko pavadinimas ar kelias iki jo per ilgas.
InvalidDirName=Aplanko pavadinimas netinkamas.
BadDirName32=Aplanko pavadinime negali būti šių simbolių:%n%n%1
DirExistsTitle=Toks aplankas yra
DirExists=Aplankas:%n%n%1%n%njau yra. Vis tiek norite diegti programą tame aplanke?
DirDoesntExistTitle=Tokio aplanko nėra
DirDoesntExist=Aplanko:%n%n%1%n%nnėra. Norite, kad aplankas būtų sukurtas?

; *** "Select Components" wizard page
WizardSelectComponents=Komponentų pasirinkimas
SelectComponentsDesc=Kurie komponentai turi būti įdiegti?
SelectComponentsLabel2=Pažymėkite norimus įdiegti komponentus ir išvalykite nepageidaujamų komponentų žymės langelius. Norėdami tęsti, spustelėkite „Pirmyn“.
FullInstallation=Visiškas diegimas
CompactInstallation=Kompaktiškas diegimas
CustomInstallation=Pasirinktinis diegimas
NoUninstallWarningTitle=Komponentai jau įdiegti
NoUninstallWarning=Jūsų kompiuteryje jau įdiegti šie komponentai:%n%n%1%n%nJei panaikinsite šių komponentų žymėjimą, jie nebus pašalinti.%n%nAr vis tiek norite tęsti?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Pasirinktiems komponentams diske reikia bent [gb] GB vietos.
ComponentsDiskSpaceMBLabel=Pasirinktiems komponentams diske reikia bent [mb] MB vietos.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Nurodykite papildomus veiksmus
SelectTasksDesc=Kokius papildomus veiksmus reikia atlikti?
SelectTasksLabel2=Nurodykite papildomus veiksmus, kuriuos diegimo programa turės atlikti „[name]“ diegimo metu, tada spauskite „Pirmyn“.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Pasirinkite meniu „Pradėti“ aplanką
SelectStartMenuFolderDesc=Kur diegimo programa turėtų sukurti nuorodas?
SelectStartMenuFolderLabel3=Programos nuorodos bus sukurtos šiame meniu „Pradėti“ aplanke.
SelectStartMenuFolderBrowseLabel=Norėdami tęsti diegimą spauskite „Pirmyn“. Jei norite pasirinkti kitą aplanką, spauskite „Nurodyti“.
MustEnterGroupName=Jūs privalote įvesti aplanko pavadinimą.
GroupNameTooLong=Aplanko pavadinimas ar kelias iki jo per ilgas.
InvalidGroupName=Aplanko pavadinimas netinkamas.
BadGroupName=Aplanko pavadinime negali būti šių simbolių:%n%n%1
NoProgramGroupCheck2=&Nekurti aplanko meniu „Pradėti“

; *** "Ready to Install" wizard page
WizardReady=Pasirengta diegimui
ReadyLabel1=Diegimo programa dabar pasirengusi diegti „[name]“ Jūsų kompiuteryje.
ReadyLabel2a=Spauskite „Įdiegti“, jei norite tęsti diegimą, arba „Atgal“, jeigu norite peržiūrėti nustatymus arba juos pakeisti.
ReadyLabel2b=Spauskite „Įdiegti“, jei norite tęsti diegimą.
ReadyMemoUserInfo=Naudotojo informacija:
ReadyMemoDir=Diegimo vieta:
ReadyMemoType=Diegimo tipas:
ReadyMemoComponents=Pasirinkti komponentai:
ReadyMemoGroup=Meniu „Pradėti“ aplankas:
ReadyMemoTasks=Papildomi veiksmai:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Atsisiunčiami failai...
ButtonStopDownload=&Stabdyti atsisiuntimą
StopDownload=Ar tikrai norite sustabdyti atsisiuntimą?
ErrorDownloadAborted=Atsisiuntimas nutrauktas
ErrorDownloadFailed=Nepavyko atsisiųsti: %1 %2
ErrorDownloadSizeFailed=Nepavyko gauti dydžio: %1 %2
ErrorProgress=Netinkama eiga: %1 iš %2
ErrorFileSize=Neteisingas failo dydis: numatytas %1, rastas %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Išpakuojami failai...
ButtonStopExtraction=&Stabdyti išpakavimą
StopExtraction=Ar tikrai norite sustabdyti išpakavimą?
ErrorExtractionAborted=Išpakavimas nutrauktas
ErrorExtractionFailed=Nepavyko išpakuoti: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Slaptažodis neteisingas
ArchiveIsCorrupted=Archyvas sugadintas
ArchiveUnsupportedFormat=Nepalaikomas archyvo formatas

; *** "Preparing to Install" wizard page
WizardPreparing=Pasirengimas diegimui
PreparingDesc=Diegimo programa rengiasi diegti „[name]“ Jūsų kompiuteryje.
PreviousInstallNotCompleted=Ankstesnės programos diegimas arba šalinimas nebaigtas. Kad šis procesas būtų baigtas, reikia iš naujo paleisti kompiuterį.%n%nKai kompiuteris bus paleistas iš naujo, dar kartą paleiskite diegimo programą, kad baigtumėte diegti „[name]“.
CannotContinue=Diegimas negali būti tęsiamas. Paspauskite „Atšaukti“, kad išeitumėte.
ApplicationsFound=Šios programos naudoja failus, kurie turi būti perrašyti diegimo metu. Rekomenduojama leisti diegimo programai automatiškai uždaryti šias programas.
ApplicationsFound2=Šios programos naudoja failus, kurie turi būti perrašyti diegimo metu. Rekomenduojama leisti diegimo programai automatiškai uždaryti šias programas. Po to, kai diegimas bus baigtas, diegimo programa bandys iš naujo paleisti šias programas.
CloseApplications=Automatiškai &uždaryti programas
DontCloseApplications=&Neuždaryti programų
ErrorCloseApplications=Diegimo programai nepavyko automatiškai uždaryti visų programų. Prieš tęsiant diegimą, rekomenduojama uždaryti visas programas, naudojančias failus, kurie turi būti perrašyti diegimo metu.
PrepareToInstallNeedsRestart=Diegimo programai reikia iš naujo paleisti kompiuterį. Tada dar kartą paleiskite diegimo programą, kad baigtumėte diegti „[name]“.%n%nAr paleisti kompiuterį iš naujo dabar?

; *** "Installing" wizard page
WizardInstalling=Vyksta diegimas
InstallingLabel=Palaukite, kol diegimo programa įdiegs „[name]“ Jūsų kompiuteryje.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=„[name]“ diegimas baigtas
FinishedLabelNoIcons=Programa „[name]“ įdiegta jūsų kompiuteryje.
FinishedLabel=Programa „[name]“ įdiegta jūsų kompiuteryje. Ją galite paleisti naudodami sukurtas nuorodas.
ClickFinish=Norėdami uždaryti diegimo programą, spustelėkite „Baigti“.
FinishedRestartLabel=Norint baigti diegti „[name]“, reikia iš naujo paleisti kompiuterį. Ar paleisti jį iš naujo dabar?
FinishedRestartMessage=Norint baigti diegti „[name]“, reikia iš naujo paleisti kompiuterį.%n%nAr paleisti jį iš naujo dabar?
ShowReadmeCheck=Taip, aš norėčiau perskaityti „README“ failą
YesRadio=&Taip, paleisti kompiuterį iš naujo dabar
NoRadio=&Ne, kompiuterį iš naujo paleisiu vėliau
RunEntryExec=Vykdyti „%1“
RunEntryShellExec=Peržiūrėti „%1“

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Diegimo programai reikia kito disko
SelectDiskLabel2=Įdėkite diską %1 ir spauskite „Gerai“.%n%nJeigu reikiami failai gali būti rasti kitame aplanke, nei pavaizduota žemiau, įveskite teisingą kelią arba spauskite „Nurodyti“.
PathLabel=&Kelias:
FileNotInDir2=„%1“ failas nerastas „%2“ aplanke. Įdėkite teisingą diską arba pasirinkite kitą aplanką.
SelectDirectoryLabel=Nurodykite kito disko vietą.

; *** Installation phase messages
SetupAborted=Diegimas nebaigtas.%n%nIšspręskite problemą ir dar kartą paleiskite diegimo programą.
AbortRetryIgnoreSelectAction=Pasirinkite veiksmą
AbortRetryIgnoreRetry=Bandy&ti vėl
AbortRetryIgnoreIgnore=&Ignoruoti klaidą ir tęsti
AbortRetryIgnoreCancel=Atšaukti diegimą
RetryCancelSelectAction=Pasirinkite veiksmą
RetryCancelRetry=Bandy&ti vėl
RetryCancelCancel=Atšaukti

; *** Installation status messages
StatusClosingApplications=Uždaromos programos...
StatusCreateDirs=Kuriami aplankai...
StatusExtractFiles=Išpakuojami failai...
StatusDownloadFiles=Atsisiunčiami failai...
StatusCreateIcons=Kuriamos nuorodos...
StatusCreateIniEntries=Kuriami INI įrašai...
StatusCreateRegistryEntries=Kuriami registro įrašai...
StatusRegisterFiles=Registruojami failai...
StatusSavingUninstall=Įrašoma informacija, reikalinga programai pašalinti...
StatusRunProgram=Baigiamas diegimas...
StatusRestartingApplications=Iš naujo paleidžiamos programos...
StatusRollback=Anuliuojami pakeitimai...

; *** Misc. errors
ErrorInternal2=Vidinė klaida: %1
ErrorFunctionFailedNoCode=%1 nepavyko
ErrorFunctionFailed=%1 nepavyko; kodas %2
ErrorFunctionFailedWithMessage=%1 nepavyko; kodas %2.%n%3
ErrorExecutingProgram=Nepavyko paleisti failo:%n%1

; *** Registry errors
ErrorRegOpenKey=Klaida atidarant registro raktą:%n%1\%2
ErrorRegCreateKey=Klaida sukuriant registro raktą:%n%1\%2
ErrorRegWriteKey=Klaida rašant registro raktą:%n%1\%2

; *** INI errors
ErrorIniEntry=Klaida rašant INI įrašą „%1“ faile.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Pralei&sti šį failą (nerekomenduojama)
FileAbortRetryIgnoreIgnoreNotRecommended=&Ignoruoti klaidą ir tęsti (nerekomenduojama)
SourceIsCorrupted=Pradinis failas sugadintas
SourceDoesntExist=Pradinio failo „%1“ nėra
SourceVerificationFailed=Nepavyko patikrinti pradinio failo: %1
VerificationSignatureDoesntExist=Parašo failo „%1“ nėra
VerificationSignatureInvalid=Parašo failas „%1“ netinkamas
VerificationKeyNotFound=Parašo failas „%1“ naudoja nežinomą raktą
VerificationFileNameIncorrect=Neteisingas failo vardas
VerificationFileTagIncorrect=Neteisinga failo žymė
VerificationFileSizeIncorrect=Neteisingas failo dydis
VerificationFileHashIncorrect=Netinkama failo maišos reikšmė
ExistingFileReadOnly2=Esamas failas yra pažymėtas „Tik skaitymui“, todėl negali būti pakeistas.
ExistingFileReadOnlyRetry=Pašalinkite at&ributą „Tik skaitymui“ ir bandykite vėl
ExistingFileReadOnlyKeepExisting=Pali&kti esamą failą
ErrorReadingExistingDest=Skaitant esamą failą įvyko klaida:
FileExistsSelectAction=Pasirinkite veiksmą
FileExists2=Toks failas jau yra.
FileExistsOverwriteExisting=&Perrašyti esamą failą
FileExistsKeepExisting=Pali&kti esamą failą
FileExistsOverwriteOrKeepAll=&Daryti taip ir esant kitiems konfliktams
ExistingFileNewerSelectAction=Pasirinkite veiksmą
ExistingFileNewer2=Esamas failas yra naujesnis už tą, kurį diegimo programa bando įrašyti.
ExistingFileNewerOverwriteExisting=&Perrašyti esamą failą
ExistingFileNewerKeepExisting=Pali&kti esamą failą (rekomenduojama)
ExistingFileNewerOverwriteOrKeepAll=&Daryti taip ir esant kitiems konfliktams
ErrorChangingAttr=Keičiant esamo failo atributus įvyko klaida:
ErrorCreatingTemp=Kuriant failą pasirinktame kataloge įvyko klaida:
ErrorReadingSource=Skaitant pradinį failą įvyko klaida:
ErrorCopying=Kopijuojant failą įvyko klaida:
ErrorDownloading=Atsisiunčiant failą įvyko klaida:
ErrorExtracting=Išpakuojant archyvą įvyko klaida:
ErrorReplacingExistingFile=Perrašant esamą failą įvyko klaida:
ErrorRestartReplace=Nepavyko atlikti veiksmo „RestartReplace“:
ErrorRenamingTemp=Pervadinant failą pasirinktame kataloge įvyko klaida:
ErrorRegisterServer=Nepavyko užregistruoti DLL/OCX bibliotekos: „%1“
ErrorRegSvr32Failed=RegSvr32 nepavyko; išėjimo kodas %1
ErrorRegisterTypeLib=Nepavyko užregistruoti tipų bibliotekos: „%1“

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 bitų
UninstallDisplayNameMark64Bit=64 bitų
UninstallDisplayNameMarkAllUsers=Visiems naudotojams
UninstallDisplayNameMarkCurrentUser=Esamam naudotojui

; *** Post-installation errors
ErrorOpeningReadme=Bandant atidaryti „README“ failą įvyko klaida.
ErrorRestartingComputer=Diegimo programai nepavyko iš naujo paleisti kompiuterio. Paleiskite jį iš naujo patys.

; *** Uninstaller messages
UninstallNotFound=„%1“ failo nėra. Pašalinti neįmanoma.
UninstallOpenError=„%1“ failas negali būti atidarytas. Pašalinti neįmanoma
UninstallUnsupportedVer=Pašalinimo žurnalo failas „%1“ yra šiai pašalinimo programos versijai nesuprantamo formato. Pašalinti neįmanoma
UninstallUnknownEntry=Nežinomas įrašas (%1) rastas pašalinimo žurnalo faile
ConfirmUninstall=Ar tikrai norite visiškai pašalinti „%1“ ir visus šios programos komponentus?
UninstallOnlyOnWin64=Šią programą galima pašalinti tik 64 bitų „Windows“ sistemoje.
OnlyAdminCanUninstall=Tik administratoriaus teises turintis naudotojas gali pašalinti programą.
UninstallStatusLabel=Palaukite, kol „%1“ bus pašalinta iš Jūsų kompiuterio.
UninstalledAll=„%1“ buvo sėkmingai pašalinta iš Jūsų kompiuterio.
UninstalledMost=„%1“ pašalinimas baigtas.%n%nKai kurie elementai nebuvo ištrinti - juos galite pašalinti rankiniu būdu.
UninstalledAndNeedsRestart=Norint baigti šalinti „%1“, reikia iš naujo paleisti kompiuterį.%n%nAr paleisti jį iš naujo dabar?
UninstallDataCorrupted=„%1“ failas yra sugadintas. Programos pašalinti neįmanoma

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Ištrinti bendrąjį failą?
ConfirmDeleteSharedFile2=Aptikta, kad šio bendrojo failo nebenaudoja jokia programa. Norite ištrinti šį bendrąjį failą?%n%nJeigu kurios nors programos naudoja šį failą, ir jis bus ištrintas, tos programos gali veikti neteisingai. Jeigu nesate tikras - spauskite „Ne“. Failo palikimas Jūsų kompiuteryje nesukels jokių problemų.
SharedFileNameLabel=Failo vardas:
SharedFileLocationLabel=Vieta:
WizardUninstalling=Pašalinimo eiga
StatusUninstalling=Šalinama „%1“...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Diegiama „%1“.
ShutdownBlockReasonUninstallingApp=Šalinama „%1“.

[CustomMessages]
NameAndVersion=„%1“ versija %2
AdditionalIcons=Papildomos nuorodos:
CreateDesktopIcon=Sukurti nuorodą &darbalaukyje
CreateQuickLaunchIcon=Sukurti nuorodą &greitosios paleisties juostoje
ProgramOnTheWeb=„%1“ svetainė
UninstallProgram=Pašalinti „%1“
LaunchProgram=Paleisti „%1“
AssocFileExtension=&Susieti programą „%1“ su failo plėtiniu %2
AssocingFileExtension=Programa „%1“ siejama su failo plėtiniu %2...
AutoStartProgramGroupDescription=Automatinis paleidimas:
AutoStartProgram=Automatiškai paleisti „%1“
AddonHostProgramNotFound=Pasirinktame aplanke nepavyko rasti programos „%1“.%n%nAr vis tiek norite tęsti?
ShortcutComment=FolderDock — aplankai užduočių juostoje
UpgradeWithoutElevation=Norėdami atnaujinti dabartiniam naudotojui įdiegtą programą, paleiskite diegimo programą be administratoriaus teisių.
UninstallerMissing=Nepavyko rasti užregistruotos „FolderDock“ šalinimo programos.
UninstallFailed=Nepavyko pašalinti ankstesnės versijos (išėjimo kodas %1).
UninstallTimeout=Nepavyko laiku baigti šalinti ankstesnės „FolderDock“ versijos.
