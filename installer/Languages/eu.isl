; Adapted for FolderDock from the Inno Setup translation by Xabier Aramendi, Marimar.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Euskara
LanguageID=$042D
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Instalazioa
SetupWindowTitle=Instalazioa - %1
UninstallAppTitle=Desinstalazioa
UninstallAppFullTitle=Desinstalazioa - %1

; *** Misc. common
InformationTitle=Informazioa
ConfirmTitle=Berretsi
ErrorTitle=Errorea

; *** SetupLdr messages
SetupLdrStartupMessage=%1 instalatuko da. Jarraitu nahi duzu?
LdrCannotCreateTemp=Ezin izan da sortu aldi baterako fitxategia. Instalazioa eten da
LdrCannotExecTemp=Ezin izan da exekutatu fitxategia aldi baterako karpetan. Instalazioa eten da
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%n%2 errorea: %3
SetupFileMissing=%1 fitxategia falta da instalazio-karpetan. Konpondu arazoa edo eskuratu programaren beste kopia bat.
SetupFileCorrupt=Instalazio-fitxategiak hondatuta daude. Eskuratu programaren beste kopia bat.
SetupFileCorruptOrWrongVer=Instalazio-fitxategiak hondatuta daude edo ez dira bateragarriak instalatzailearen bertsio honekin. Konpondu arazoa edo eskuratu programaren beste kopia bat.
InvalidParameter=Balio ez duen parametro bat eman da komando-lerroan:%n%n%1
SetupAlreadyRunning=Instalatzailea abian da dagoeneko.
WindowsVersionNotSupported=Programa hau ez da bateragarria ordenagailuan erabiltzen ari zaren Windows bertsioarekin.
WindowsServicePackRequired=Programa honek %1 Service Pack %2 edo berriagoa behar du.
NotOnThisPlatform=Programa hau ezin da exekutatu plataforma honetan: %1.
OnlyOnThisPlatform=Programa hau plataforma honetan soilik exekuta daiteke: %1.
OnlyOnTheseArchitectures=Programa hau prozesadore-arkitektura hauetarako diseinatutako Windows bertsioetan soilik instala daiteke:%n%n%1
WinVersionTooLowError=Programa honek %1 sistemaren %2 bertsioa edo berriagoa behar du.
WinVersionTooHighError=Programa hau ezin da instalatu %1 sistemaren %2 bertsioan edo berriagoetan.
AdminPrivilegesRequired=Programa hau instalatzeko, administratzaile gisa hasi behar duzu saioa.
PowerUserPrivilegesRequired=Programa hau instalatzeko, administratzaile gisa edo Power Users taldeko kide gisa hasi behar duzu saioa.
SetupAppRunningError=Instalatzaileak hauteman du %1 abian dela.%n%nItxi programaren instantzia guztiak. Ondoren, egin klik «Ados» botoian jarraitzeko edo «Utzi» botoian irteteko.
UninstallAppRunningError=Desinstalatzaileak hauteman du %1 abian dela.%n%nItxi programaren instantzia guztiak. Ondoren, egin klik «Ados» botoian jarraitzeko edo «Utzi» botoian irteteko.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Aukeratu instalazio modua
PrivilegesRequiredOverrideInstruction=Aukeratu norentzat instalatu
PrivilegesRequiredOverrideText1=%1 erabiltzaile guztientzat instala dezakezu (administratzaile-baimenak behar dira) edo zuretzat bakarrik.
PrivilegesRequiredOverrideText2=%1 zuretzat bakarrik instala dezakezu edo erabiltzaile guztientzat (administratzaile-baimenak behar dira).
PrivilegesRequiredOverrideAllUsers=Instalatu &erabiltzaile guztientzat
PrivilegesRequiredOverrideAllUsersRecommended=Instalatu &erabiltzaile guztientzat (gomendatua)
PrivilegesRequiredOverrideCurrentUser=Instalatu &niretzat bakarrik
PrivilegesRequiredOverrideCurrentUserRecommended=Instalatu &niretzat bakarrik (gomendatua)

; *** Misc. errors
ErrorCreatingDir=Instalatzaileak ezin izan du sortu «%1» karpeta
ErrorTooManyFilesInDir=Ezin izan da fitxategirik sortu «%1» karpetan, fitxategi gehiegi dituelako

; *** Setup common messages
ExitSetupTitle=Irten instalatzailetik
ExitSetupMessage=Instalazioa ez da amaitu. Orain irteten bazara, programa ez da instalatuko.%n%nInstalazioa amaitzeko, instalatzailea berriro exekuta dezakezu geroago.%n%nInstalatzailetik irten nahi duzu?
AboutSetupMenuItem=&Instalatzaileari buruz...
AboutSetupTitle=Instalatzaileari buruz
AboutSetupMessage=%1, %2 bertsioa%n%3%n%n%1 programaren hasierako orria:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Atzera
ButtonNext=&Hurrengoa >
ButtonInstall=&Instalatu
ButtonOK=Ados
ButtonCancel=Utzi
ButtonYes=&Bai
ButtonYesToAll=Bai &guztiei
ButtonNo=&Ez
ButtonNoToAll=E&z guztiei
ButtonFinish=A&maitu
ButtonBrowse=&Arakatu...
ButtonWizardBrowse=A&rakatu...
ButtonNewFolder=&Sortu karpeta berria

; *** "Select Language" dialog messages
SelectLanguageTitle=Aukeratu instalazioaren hizkuntza
SelectLanguageLabel=Aukeratu instalazioan erabiliko den hizkuntza.

; *** Common wizard text
ClickNext=Egin klik «Hurrengoa» botoian jarraitzeko edo «Utzi» botoian instalatzailetik irteteko.
BeveledLabel=
BrowseDialogTitle=Bilatu karpeta bat
BrowseDialogLabel=Hautatu karpeta bat beheko zerrendan eta egin klik «Ados» botoian.
NewFolderName=Karpeta berria

; *** "Welcome" wizard page
WelcomeLabel1=Ongi etorri [name] instalatzeko morroira
WelcomeLabel2=[name/ver] instalatuko da ordenagailuan.%n%nJarraitu aurretik gainerako aplikazio guztiak ixtea gomendatzen da.

; *** "Password" wizard page
WizardPassword=Pasahitza
PasswordLabel1=Instalazio hau pasahitz bidez babestuta dago.
PasswordLabel3=Idatzi pasahitza eta egin klik «Hurrengoa» botoian jarraitzeko. Pasahitzetan letra larriak eta xeheak bereizten dira.
PasswordEditLabel=&Pasahitza:
IncorrectPassword=Idatzi duzun pasahitza ez da zuzena. Saiatu berriro.

; *** "License Agreement" wizard page
WizardLicense=Lizentzia-kontratua
LicenseLabel=Jarraitu aurretik, irakurri beheko informazio garrantzitsua.
LicenseLabel3=Irakurri beheko lizentzia-kontratua. Instalazioarekin jarraitzeko, kontratu honen baldintzak onartu behar dituzu.
LicenseAccepted=Kontratua &onartzen dut
LicenseNotAccepted=&Ez dut kontratua onartzen

; *** "Information" wizard pages
WizardInfoBefore=Informazioa
InfoBeforeLabel=Jarraitu aurretik, irakurri beheko informazio garrantzitsua.
InfoBeforeClickLabel=Instalazioarekin jarraitzeko prest zaudenean, egin klik «Hurrengoa» botoian.
WizardInfoAfter=Informazioa
InfoAfterLabel=Jarraitu aurretik, irakurri beheko informazio garrantzitsua.
InfoAfterClickLabel=Instalazioarekin jarraitzeko prest zaudenean, egin klik «Hurrengoa» botoian.

; *** "User Information" wizard page
WizardUserInfo=Erabiltzailearen datuak
UserInfoDesc=Sartu zure datuak.
UserInfoName=&Erabiltzaile-izena:
UserInfoOrg=E&rakundea:
UserInfoSerial=&Serie-zenbakia:
UserInfoNameRequired=Izen bat idatzi behar duzu.

; *** "Select Destination Location" wizard page
WizardSelectDir=Aukeratu helburuko karpeta
SelectDirDesc=Non instalatu nahi duzu [name]?
SelectDirLabel3=Instalatzaileak beheko karpetan instalatuko du [name].
SelectDirBrowseLabel=Egin klik «Hurrengoa» botoian jarraitzeko. Beste karpeta bat aukeratzeko, egin klik «Arakatu» botoian.
DiskSpaceGBLabel=Gutxienez [gb] GB libre behar dira diskoan.
DiskSpaceMBLabel=Gutxienez [mb] MB libre behar dira diskoan.
CannotInstallToNetworkDrive=Ezin da programa sareko unitate batean instalatu.
CannotInstallToUNCPath=Ezin da programa UNC bide-izen batean instalatu.
InvalidPath=Idatzi bide-izen osoa, unitatearen letra barne. Adibidez:%n%nC:\APP%n%nEdo idatzi UNC bide-izen bat formatu honetan:%n%n\\server\share
InvalidDrive=Hautatutako unitatea edo UNC baliabide partekatua ez dago erabilgarri edo ezin da atzitu. Hautatu beste bat.
DiskSpaceWarningTitle=Ez dago nahikoa leku diskoan
DiskSpaceWarning=Instalatzeko, gutxienez %1 KB libre behar dira, baina hautatutako unitatean %2 KB baino ez daude libre.%n%nHala ere, jarraitu nahi duzu?
DirNameTooLong=Karpetaren izena edo bide-izena luzeegia da.
InvalidDirName=Karpetaren izena ez da baliozkoa.
BadDirName32=Karpeta-izenetan ezin da karaktere hauetako bat ere erabili:%n%n%1
DirExistsTitle=Karpeta badago lehendik
DirExists=Karpeta hau badago lehendik:%n%n%1%n%nHala ere, karpeta horretan instalatu nahi duzu?
DirDoesntExistTitle=Karpeta ez dago
DirDoesntExist=Karpeta hau ez dago:%n%n%1%n%nSortu nahi duzu?

; *** "Select Components" wizard page
WizardSelectComponents=Hautatu osagaiak
SelectComponentsDesc=Zein osagai instalatu nahi dituzu?
SelectComponentsLabel2=Hautatu instalatu nahi dituzun osagaiak eta desautatu gainerakoak. Jarraitzeko prest zaudenean, egin klik «Hurrengoa» botoian.
FullInstallation=Instalazio osoa
CompactInstallation=Instalazio trinkoa
CustomInstallation=Instalazio pertsonalizatua
NoUninstallWarningTitle=Osagaiak instalatuta daude
NoUninstallWarning=Instalatzaileak hauteman du osagai hauek dagoeneko instalatuta daudela ordenagailuan:%n%n%1%n%nOsagai horiek desautatuta ere, ez dira desinstalatuko.%n%nHala ere, jarraitu nahi duzu?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Uneko hautapenerako gutxienez [gb] GB behar dira diskoan.
ComponentsDiskSpaceMBLabel=Uneko hautapenerako gutxienez [mb] MB behar dira diskoan.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Hautatu zeregin gehigarriak
SelectTasksDesc=Zein zeregin gehigarri egin behar dira?
SelectTasksLabel2=Hautatu [name] instalatzean instalatzaileak egin beharreko zeregin gehigarriak eta egin klik «Hurrengoa» botoian.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Aukeratu Hasi menuko karpeta
SelectStartMenuFolderDesc=Non sortu behar ditu instalatzaileak programaren lasterbideak?
SelectStartMenuFolderLabel3=Instalatzaileak Hasi menuko karpeta honetan sortuko ditu programaren lasterbideak.
SelectStartMenuFolderBrowseLabel=Egin klik «Hurrengoa» botoian jarraitzeko. Beste karpeta bat aukeratzeko, egin klik «Arakatu» botoian.
MustEnterGroupName=Karpetaren izena idatzi behar duzu.
GroupNameTooLong=Karpetaren izena edo bide-izena luzeegia da.
InvalidGroupName=Karpetaren izena ez da baliozkoa.
BadGroupName=Karpetaren izenean ezin da karaktere hauetako bat ere erabili:%n%n%1
NoProgramGroupCheck2=&Ez sortu karpetarik Hasi menuan

; *** "Ready to Install" wizard page
WizardReady=Instalatzeko prest
ReadyLabel1=Instalatzailea prest dago [name] ordenagailuan instalatzen hasteko.
ReadyLabel2a=Egin klik «Instalatu» botoian instalazioarekin jarraitzeko. Ezarpenak berrikusi edo aldatu nahi badituzu, egin klik «Atzera» botoian.
ReadyLabel2b=Egin klik «Instalatu» botoian instalazioarekin jarraitzeko.
ReadyMemoUserInfo=Erabiltzailearen datuak:
ReadyMemoDir=Helburuko karpeta:
ReadyMemoType=Instalazio mota:
ReadyMemoComponents=Hautatutako osagaiak:
ReadyMemoGroup=Hasi menuko karpeta:
ReadyMemoTasks=Zeregin gehigarriak:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Fitxategiak deskargatzen...
ButtonStopDownload=&Gelditu deskarga
StopDownload=Ziur deskarga gelditu nahi duzula?
ErrorDownloadAborted=Deskarga eten da
ErrorDownloadFailed=Deskargak huts egin du: %1 %2
ErrorDownloadSizeFailed=Ezin izan da lortu tamaina: %1 %2
ErrorProgress=Aurrerapen-balioa ez da zuzena: %1 / %2
ErrorFileSize=Fitxategiaren tamaina ez da zuzena. Espero zen tamaina: %1. Aurkitutakoa: %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Fitxategiak erauzten...
ButtonStopExtraction=&Gelditu erauzketa
StopExtraction=Ziur erauzketa gelditu nahi duzula?
ErrorExtractionAborted=Erauzketa eten da
ErrorExtractionFailed=Erauzketak huts egin du: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Pasahitza ez da zuzena
ArchiveIsCorrupted=Artxiboa hondatuta dago
ArchiveUnsupportedFormat=Ez da onartzen artxiboaren formatua

; *** "Preparing to Install" wizard page
WizardPreparing=Instalazioa prestatzen
PreparingDesc=Instalatzailea [name] ordenagailuan instalatzeko prestatzen ari da.
PreviousInstallNotCompleted=Aurreko programa baten instalazioa edo desinstalazioa ez da amaitu. Prozesu hori amaitzeko, ordenagailua berrabiarazi behar duzu.%n%nOrdenagailua berrabiarazi ondoren, exekutatu berriro instalatzailea [name] instalatzen amaitzeko.
CannotContinue=Instalatzaileak ezin du jarraitu. Egin klik «Utzi» botoian irteteko.
ApplicationsFound=Instalatzaileak eguneratu behar dituen fitxategiak erabiltzen ari dira beheko aplikazioak. Instalatzaileari aplikazio horiek automatikoki ixten uztea gomendatzen da.
ApplicationsFound2=Instalatzaileak eguneratu behar dituen fitxategiak erabiltzen ari dira beheko aplikazioak. Instalatzaileari aplikazio horiek automatikoki ixten uztea gomendatzen da. Instalazioa amaitutakoan, instalatzailea aplikazioak berrabiarazten saiatuko da.
CloseApplications=Itxi aplikazioak auto&matikoki
DontCloseApplications=&Ez itxi aplikazioak
ErrorCloseApplications=Instalatzaileak ezin izan ditu aplikazio guztiak automatikoki itxi. Jarraitu aurretik, eguneratu beharreko fitxategiak erabiltzen ari diren aplikazio guztiak ixtea gomendatzen da.
PrepareToInstallNeedsRestart=Instalatzaileak ordenagailua berrabiarazi behar du. Berrabiarazi ondoren, exekutatu berriro instalatzailea [name] instalatzen amaitzeko.%n%nOrdenagailua orain berrabiarazi nahi duzu?

; *** "Installing" wizard page
WizardInstalling=Instalatzen
InstallingLabel=Itxaron [name] ordenagailuan instalatu arte.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] instalatzeko morroiaren azken urratsa
FinishedLabelNoIcons=[name] instalatu da ordenagailuan.
FinishedLabel=[name] instalatu da ordenagailuan. Aplikazioa abiarazteko, hautatu sortutako lasterbideetako bat.
ClickFinish=Egin klik «Amaitu» botoian instalatzailetik irteteko.
FinishedRestartLabel=[name] instalatzen amaitzeko, instalatzaileak ordenagailua berrabiarazi behar du. Orain berrabiarazi nahi duzu?
FinishedRestartMessage=[name] instalatzen amaitzeko, instalatzaileak ordenagailua berrabiarazi behar du.%n%nOrain berrabiarazi nahi duzu?
ShowReadmeCheck=Bai, README fitxategia ikusi nahi dut
YesRadio=&Bai, berrabiarazi ordenagailua orain
NoRadio=&Ez, geroago berrabiaraziko dut ordenagailua
RunEntryExec=Exekutatu %1
RunEntryShellExec=Ikusi %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Instalatzaileak hurrengo diskoa behar du
SelectDiskLabel2=Sartu %1 diskoa eta egin klik «Ados» botoian.%n%nDisko honetako fitxategiak behean adierazitako karpetan egon beharrean beste batean badaude, idatzi bide-izen zuzena edo egin klik «Arakatu» botoian.
PathLabel=&Bide-izena:
FileNotInDir2=Ezin izan da aurkitu «%1» fitxategia «%2» karpetan. Sartu disko egokia edo hautatu beste karpeta bat.
SelectDirectoryLabel=Zehaztu hurrengo diskoaren kokalekua.

; *** Installation phase messages
SetupAborted=Instalazioa ez da amaitu.%n%nKonpondu arazoa eta exekutatu berriro instalatzailea.
AbortRetryIgnoreSelectAction=Hautatu ekintza bat
AbortRetryIgnoreRetry=Saiatu &berriro
AbortRetryIgnoreIgnore=&Ez ikusi erroreari eta jarraitu
AbortRetryIgnoreCancel=Utzi bertan behera instalazioa
RetryCancelSelectAction=Hautatu ekintza bat
RetryCancelRetry=Saiatu &berriro
RetryCancelCancel=Utzi

; *** Installation status messages
StatusClosingApplications=Aplikazioak ixten...
StatusCreateDirs=Karpetak sortzen...
StatusExtractFiles=Fitxategiak erauzten...
StatusDownloadFiles=Fitxategiak deskargatzen...
StatusCreateIcons=Lasterbideak sortzen...
StatusCreateIniEntries=INI sarrerak sortzen...
StatusCreateRegistryEntries=Erregistroko sarrerak sortzen...
StatusRegisterFiles=Fitxategiak erregistratzen...
StatusSavingUninstall=Desinstalatzeko informazioa gordetzen...
StatusRunProgram=Instalazioa amaitzen...
StatusRestartingApplications=Aplikazioak berrabiarazten...
StatusRollback=Aldaketak desegiten...

; *** Misc. errors
ErrorInternal2=Barne-errorea: %1
ErrorFunctionFailedNoCode=%1 eragiketak huts egin du
ErrorFunctionFailed=%1 eragiketak huts egin du. Kodea: %2
ErrorFunctionFailedWithMessage=%1 eragiketak huts egin du. Kodea: %2.%n%3
ErrorExecutingProgram=Ezin izan da exekutatu fitxategia:%n%1

; *** Registry errors
ErrorRegOpenKey=Errorea erregistroko gakoa irekitzean:%n%1\%2
ErrorRegCreateKey=Errorea erregistroko gakoa sortzean:%n%1\%2
ErrorRegWriteKey=Errorea erregistroko gakoan idaztean:%n%1\%2

; *** INI errors
ErrorIniEntry=Errorea «%1» fitxategian INI sarrera sortzean.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Saltatu fitxategi hau (ez da gomendatzen)
FileAbortRetryIgnoreIgnoreNotRecommended=&Ez ikusi erroreari eta jarraitu (ez da gomendatzen)
SourceIsCorrupted=Iturburuko fitxategia hondatuta dago
SourceDoesntExist=Ez dago «%1» izeneko iturburu-fitxategirik
SourceVerificationFailed=Ezin izan da egiaztatu iturburuko fitxategia: %1
VerificationSignatureDoesntExist=Ez dago «%1» izeneko sinadura-fitxategirik
VerificationSignatureInvalid=«%1» sinadura-fitxategia ez da baliozkoa
VerificationKeyNotFound=«%1» sinadura-fitxategiak gako ezezagun bat erabiltzen du
VerificationFileNameIncorrect=Fitxategiaren izena ez da zuzena
VerificationFileTagIncorrect=Fitxategiaren etiketa ez da zuzena
VerificationFileSizeIncorrect=Fitxategiaren tamaina ez da zuzena
VerificationFileHashIncorrect=Fitxategiaren hash balioa ez da zuzena
ExistingFileReadOnly2=Ezin izan da ordeztu lehendik dagoen fitxategia, irakurtzeko soilik markatuta dagoelako.
ExistingFileReadOnlyRetry=&Kendu «Irakurtzeko soilik» atributua eta saiatu berriro
ExistingFileReadOnlyKeepExisting=&Mantendu lehendik dagoen fitxategia
ErrorReadingExistingDest=Errore bat gertatu da lehendik dagoen fitxategia irakurtzean:
FileExistsSelectAction=Hautatu ekintza bat
FileExists2=Fitxategia badago lehendik.
FileExistsOverwriteExisting=&Gainidatzi lehendik dagoen fitxategia
FileExistsKeepExisting=&Mantendu lehendik dagoen fitxategia
FileExistsOverwriteOrKeepAll=&Egin gauza bera hurrengo gatazketan
ExistingFileNewerSelectAction=Hautatu ekintza bat
ExistingFileNewer2=Lehendik dagoen fitxategia instalatzaileak instalatu nahi duena baino berriagoa da.
ExistingFileNewerOverwriteExisting=&Gainidatzi lehendik dagoen fitxategia
ExistingFileNewerKeepExisting=&Mantendu lehendik dagoen fitxategia (gomendatua)
ExistingFileNewerOverwriteOrKeepAll=&Egin gauza bera hurrengo gatazketan
ErrorChangingAttr=Errore bat gertatu da lehendik dagoen fitxategiaren atributuak aldatzean:
ErrorCreatingTemp=Errore bat gertatu da helburuko karpetan fitxategi bat sortzean:
ErrorReadingSource=Errore bat gertatu da iturburuko fitxategia irakurtzean:
ErrorCopying=Errore bat gertatu da fitxategi bat kopiatzean:
ErrorDownloading=Errore bat gertatu da fitxategi bat deskargatzean:
ErrorExtracting=Errore bat gertatu da artxibo batetik fitxategiak erauztean:
ErrorReplacingExistingFile=Errore bat gertatu da lehendik dagoen fitxategia ordeztean:
ErrorRestartReplace=RestartReplace eragiketak huts egin du:
ErrorRenamingTemp=Errore bat gertatu da helburuko karpetan fitxategi bati izena aldatzean:
ErrorRegisterServer=Ezin izan da erregistratu DLL/OCX fitxategia: %1
ErrorRegSvr32Failed=RegSvr32 eragiketak huts egin du. Irteera-kodea: %1
ErrorRegisterTypeLib=Ezin izan da erregistratu mota-liburutegia: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 bitekoa
UninstallDisplayNameMark64Bit=64 bitekoa
UninstallDisplayNameMarkAllUsers=Erabiltzaile guztiak
UninstallDisplayNameMarkCurrentUser=Uneko erabiltzailea

; *** Post-installation errors
ErrorOpeningReadme=Errore bat gertatu da README fitxategia irekitzean.
ErrorRestartingComputer=Instalatzaileak ezin izan du ordenagailua berrabiarazi. Berrabiarazi eskuz.

; *** Uninstaller messages
UninstallNotFound=Ez dago «%1» izeneko fitxategirik. Ezin da programa desinstalatu.
UninstallOpenError=Ezin izan da ireki «%1» fitxategia. Ezin da programa desinstalatu
UninstallUnsupportedVer=Desinstalatzailearen bertsio honek ez du ezagutzen «%1» desinstalazio-egunkariaren formatua. Ezin da programa desinstalatu
UninstallUnknownEntry=Sarrera ezezagun bat (%1) aurkitu da desinstalazio-egunkarian
ConfirmUninstall=Ziur %1 eta haren osagai guztiak erabat kendu nahi dituzula?
UninstallOnlyOnWin64=Programa hau 64 biteko Windows bertsioetan soilik desinstala daiteke.
OnlyAdminCanUninstall=Administratzaile-baimenak dituzten erabiltzaileek soilik desinstala dezakete programa hau.
UninstallStatusLabel=Itxaron %1 ordenagailutik kendu arte.
UninstalledAll=%1 behar bezala kendu da ordenagailutik.
UninstalledMost=%1 desinstalatzen amaitu da.%n%nEzin izan dira elementu batzuk kendu. Eskuz ken ditzakezu.
UninstalledAndNeedsRestart=%1 desinstalatzen amaitzeko, ordenagailua berrabiarazi behar duzu.%n%nOrain berrabiarazi nahi duzu?
UninstallDataCorrupted=«%1» fitxategia hondatuta dago. Ezin da programa desinstalatu

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Fitxategi partekatua kendu nahi duzu?
ConfirmDeleteSharedFile2=Sistemaren arabera, jada ez dago fitxategi partekatu hau erabiltzen duen programarik. Desinstalatzaileak fitxategia kentzea nahi duzu?%n%nOraindik programaren batek fitxategia erabiltzen badu eta kentzen baduzu, baliteke programa horrek behar bezala ez funtzionatzea. Ziur ez bazaude, aukeratu «Ez». Fitxategia sisteman uzteak ez du kalterik egingo.
SharedFileNameLabel=Fitxategiaren izena:
SharedFileLocationLabel=Kokalekua:
WizardUninstalling=Desinstalazioaren egoera
StatusUninstalling=%1 desinstalatzen...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 instalatzen.
ShutdownBlockReasonUninstallingApp=%1 desinstalatzen.

[CustomMessages]
NameAndVersion=%1, %2 bertsioa
AdditionalIcons=Lasterbide gehigarriak:
CreateDesktopIcon=Sortu lasterbidea &mahaigainean
CreateQuickLaunchIcon=Sortu lasterbidea abiarazte a&zkarreko barran
ProgramOnTheWeb=%1 sarean
UninstallProgram=Desinstalatu %1
LaunchProgram=Abiarazi %1
AssocFileExtension=&Lotu %1 eta %2 fitxategi-luzapena
AssocingFileExtension=%1 eta %2 fitxategi-luzapena lotzen...
AutoStartProgramGroupDescription=Abioa:
AutoStartProgram=Abiarazi %1 automatikoki
AddonHostProgramNotFound=Ezin izan da aurkitu %1 hautatutako karpetan.%n%nHala ere, jarraitu nahi duzu?
ShortcutComment=FolderDock — karpetak ataza-barran
UpgradeWithoutElevation=Uneko erabiltzailearentzat instalatutako bertsioa eguneratzeko, abiarazi instalatzailea administratzaile-baimenik gabe.
UninstallerMissing=Ezin izan da aurkitu Windows-en erregistratutako FolderDock-en desinstalatzailea.
UninstallFailed=Ezin izan da aurreko bertsioa kendu (irteera-kodea: %1).
UninstallTimeout=FolderDock-en aurreko bertsioa desinstalatzeko denbora agortu da.
