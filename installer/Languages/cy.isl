; FolderDock translation based on the Inno Setup message catalog. See LICENSE.txt.

[LangOptions]
LanguageName=Cymraeg
LanguageID=$0452
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Gosod
SetupWindowTitle=Gosod - %1
UninstallAppTitle=Dadosod
UninstallAppFullTitle=Dadosod %1

; *** Misc. common
InformationTitle=Gwybodaeth
ConfirmTitle=Cadarnhau
ErrorTitle=Gwall

; *** SetupLdr messages
SetupLdrStartupMessage=Bydd hyn yn gosod %1. Hoffech chi fwrw ymlaen?
LdrCannotCreateTemp=Doedd dim modd creu ffeil dros dro. Rhoddwyd y gorau i’r gosod
LdrCannotExecTemp=Doedd dim modd rhedeg ffeil yn y cyfeiriadur dros dro. Rhoddwyd y gorau i’r gosod
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nGwall %2: %3
SetupFileMissing=Mae’r ffeil %1 ar goll o’r cyfeiriadur gosod. Cywirwch y broblem neu mynnwch gopi newydd o’r rhaglen.
SetupFileCorrupt=Mae’r ffeiliau gosod wedi’u llygru. Mynnwch gopi newydd o’r rhaglen.
SetupFileCorruptOrWrongVer=Mae’r ffeiliau gosod wedi’u llygru neu’n anghydnaws â’r fersiwn hon o’r gosodwr. Cywirwch y broblem neu mynnwch gopi newydd o’r rhaglen.
InvalidParameter=Cafwyd paramedr annilys ar y llinell orchymyn:%n%n%1
SetupAlreadyRunning=Mae’r gosodwr eisoes yn rhedeg.
WindowsVersionNotSupported=Nid yw’r rhaglen hon yn cefnogi’r fersiwn o Windows sy’n rhedeg ar eich cyfrifiadur.
WindowsServicePackRequired=Mae angen %1 gyda Phecyn Gwasanaeth %2 neu ddiweddarach ar y rhaglen hon.
NotOnThisPlatform=Ni fydd y rhaglen hon yn rhedeg ar %1.
OnlyOnThisPlatform=Rhaid rhedeg y rhaglen hon ar %1.
OnlyOnTheseArchitectures=Dim ond ar fersiynau o Windows sydd wedi’u cynllunio ar gyfer y pensaernïaethau prosesydd canlynol y gellir gosod y rhaglen hon:%n%n%1
WinVersionTooLowError=Mae angen %1 fersiwn %2 neu ddiweddarach ar y rhaglen hon.
WinVersionTooHighError=Does dim modd gosod y rhaglen hon ar %1 fersiwn %2 neu ddiweddarach.
AdminPrivilegesRequired=Rhaid i chi fewngofnodi fel gweinyddwr i osod y rhaglen hon.
PowerUserPrivilegesRequired=Rhaid i chi fewngofnodi fel gweinyddwr neu fel aelod o’r grŵp Power Users i osod y rhaglen hon.
SetupAppRunningError=Mae’r gosodwr wedi canfod bod %1 yn rhedeg ar hyn o bryd.%n%nCaewch bob copi ohono nawr, yna cliciwch ar Iawn i fwrw ymlaen neu ar Canslo i adael.
UninstallAppRunningError=Mae’r dadosodwr wedi canfod bod %1 yn rhedeg ar hyn o bryd.%n%nCaewch bob copi ohono nawr, yna cliciwch ar Iawn i fwrw ymlaen neu ar Canslo i adael.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Dewis y modd gosod
PrivilegesRequiredOverrideInstruction=Dewiswch y modd gosod
PrivilegesRequiredOverrideText1=Gallwch osod %1 ar gyfer pob defnyddiwr (mae angen breintiau gweinyddwr) neu ar eich cyfer chi yn unig.
PrivilegesRequiredOverrideText2=Gallwch osod %1 ar eich cyfer chi yn unig neu ar gyfer pob defnyddiwr (mae angen breintiau gweinyddwr).
PrivilegesRequiredOverrideAllUsers=Gosod ar gyfer &pob defnyddiwr
PrivilegesRequiredOverrideAllUsersRecommended=Gosod ar gyfer &pob defnyddiwr (argymhellir)
PrivilegesRequiredOverrideCurrentUser=Gosod ar fy nghyfer &i yn unig
PrivilegesRequiredOverrideCurrentUserRecommended=Gosod ar fy nghyfer &i yn unig (argymhellir)

; *** Misc. errors
ErrorCreatingDir=Doedd y gosodwr ddim yn gallu creu’r cyfeiriadur “%1”
ErrorTooManyFilesInDir=Doedd dim modd creu ffeil yn y cyfeiriadur “%1” gan fod gormod o ffeiliau ynddo

; *** Setup common messages
ExitSetupTitle=Gadael y gosodwr
ExitSetupMessage=Nid yw’r gosod wedi’i gwblhau. Os byddwch yn gadael nawr, ni fydd y rhaglen wedi’i gosod.%n%nGallwch redeg y gosodwr eto yn nes ymlaen i gwblhau’r gosod.%n%nGadael y gosodwr?
AboutSetupMenuItem=&Ynghylch y gosodwr...
AboutSetupTitle=Ynghylch y gosodwr
AboutSetupMessage=%1 fersiwn %2%n%3%n%nTudalen gartref %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< Yn ô&l
ButtonNext=&Nesaf >
ButtonInstall=&Gosod
ButtonOK=Iawn
ButtonCancel=Canslo
ButtonYes=&Ie
ButtonYesToAll=&Derbyn pob un
ButtonNo=&Na
ButtonNoToAll=&Gwrthod pob un
ButtonFinish=&Gorffen
ButtonBrowse=&Pori...
ButtonWizardBrowse=P&ori...
ButtonNewFolder=&Creu ffolder newydd

; *** "Select Language" dialog messages
SelectLanguageTitle=Dewis iaith y gosodwr
SelectLanguageLabel=Dewiswch yr iaith i’w defnyddio wrth osod.

; *** Common wizard text
ClickNext=Cliciwch ar Nesaf i fwrw ymlaen neu ar Canslo i adael y gosodwr.
BeveledLabel=
BrowseDialogTitle=Pori am ffolder
BrowseDialogLabel=Dewiswch ffolder o’r rhestr isod, yna cliciwch ar Iawn.
NewFolderName=Ffolder newydd

; *** "Welcome" wizard page
WelcomeLabel1=Croeso i ddewin gosod [name]
WelcomeLabel2=Bydd hyn yn gosod [name/ver] ar eich cyfrifiadur.%n%nRydym yn argymell eich bod yn cau pob ap arall cyn bwrw ymlaen.

; *** "Password" wizard page
WizardPassword=Cyfrinair
PasswordLabel1=Mae’r gosodiad hwn wedi’i ddiogelu â chyfrinair.
PasswordLabel3=Rhowch y cyfrinair, yna cliciwch ar Nesaf i fwrw ymlaen. Mae llythrennau bach a mawr yn wahanol mewn cyfrineiriau.
PasswordEditLabel=&Cyfrinair:
IncorrectPassword=Mae’r cyfrinair a roesoch yn anghywir. Rhowch gynnig arall arni.

; *** "License Agreement" wizard page
WizardLicense=Cytundeb trwydded
LicenseLabel=Darllenwch y wybodaeth bwysig ganlynol cyn bwrw ymlaen.
LicenseLabel3=Darllenwch y cytundeb trwydded canlynol. Rhaid i chi dderbyn telerau’r cytundeb hwn cyn bwrw ymlaen â’r gosod.
LicenseAccepted=Rwy’n &derbyn y cytundeb
LicenseNotAccepted=Nid &wyf yn derbyn y cytundeb

; *** "Information" wizard pages
WizardInfoBefore=Gwybodaeth
InfoBeforeLabel=Darllenwch y wybodaeth bwysig ganlynol cyn bwrw ymlaen.
InfoBeforeClickLabel=Pan fyddwch yn barod i fwrw ymlaen â’r gosod, cliciwch ar Nesaf.
WizardInfoAfter=Gwybodaeth
InfoAfterLabel=Darllenwch y wybodaeth bwysig ganlynol cyn bwrw ymlaen.
InfoAfterClickLabel=Pan fyddwch yn barod i fwrw ymlaen â’r gosod, cliciwch ar Nesaf.

; *** "User Information" wizard page
WizardUserInfo=Gwybodaeth am y defnyddiwr
UserInfoDesc=Rhowch eich manylion.
UserInfoName=Enw’r &defnyddiwr:
UserInfoOrg=&Sefydliad:
UserInfoSerial=&Rhif cyfresol:
UserInfoNameRequired=Rhaid i chi roi enw.

; *** "Select Destination Location" wizard page
WizardSelectDir=Dewis y gyrchfan
SelectDirDesc=Ble dylid gosod [name]?
SelectDirLabel3=Bydd y gosodwr yn gosod [name] yn y ffolder canlynol.
SelectDirBrowseLabel=Cliciwch ar Nesaf i fwrw ymlaen. I ddewis ffolder arall, cliciwch ar Pori.
DiskSpaceGBLabel=Mae angen o leiaf [gb] GB o le rhydd ar y ddisg.
DiskSpaceMBLabel=Mae angen o leiaf [mb] MB o le rhydd ar y ddisg.
CannotInstallToNetworkDrive=Does dim modd gosod ar yriant rhwydwaith.
CannotInstallToUNCPath=Does dim modd gosod mewn llwybr UNC.
InvalidPath=Rhaid i chi roi llwybr llawn sy’n cynnwys llythyren y gyriant, er enghraifft:%n%nC:\APP%n%nneu lwybr UNC yn y ffurf hon:%n%n\\server\share
InvalidDrive=Nid yw’r gyriant neu’r gyfran UNC a ddewisoch yn bodoli neu does dim modd cael mynediad ato. Dewiswch un arall.
DiskSpaceWarningTitle=Dim digon o le ar y ddisg
DiskSpaceWarning=Mae angen o leiaf %1 KB o le rhydd i osod, ond dim ond %2 KB sydd ar gael ar y gyriant a ddewiswyd.%n%nHoffech chi fwrw ymlaen beth bynnag?
DirNameTooLong=Mae enw’r ffolder neu’r llwybr yn rhy hir.
InvalidDirName=Nid yw enw’r ffolder yn ddilys.
BadDirName32=Ni chaniateir unrhyw un o’r nodau canlynol mewn enwau ffolderi:%n%n%1
DirExistsTitle=Mae’r ffolder eisoes yn bodoli
DirExists=Mae’r ffolder hwn eisoes yn bodoli:%n%n%1%n%nHoffech chi osod yn y ffolder hwnnw beth bynnag?
DirDoesntExistTitle=Nid yw’r ffolder yn bodoli
DirDoesntExist=Nid yw’r ffolder hwn yn bodoli:%n%n%1%n%nHoffech chi ei greu?

; *** "Select Components" wizard page
WizardSelectComponents=Dewis cydrannau
SelectComponentsDesc=Pa gydrannau dylid eu gosod?
SelectComponentsLabel2=Dewiswch y cydrannau yr hoffech eu gosod a dad-ddewiswch y lleill. Cliciwch ar Nesaf pan fyddwch yn barod i fwrw ymlaen.
FullInstallation=Gosodiad llawn
CompactInstallation=Gosodiad cryno
CustomInstallation=Gosodiad personol
NoUninstallWarningTitle=Mae’r cydrannau eisoes yn bodoli
NoUninstallWarning=Mae’r gosodwr wedi canfod bod y cydrannau canlynol eisoes wedi’u gosod ar eich cyfrifiadur:%n%n%1%n%nNi fydd dad-ddewis y cydrannau hyn yn eu dadosod.%n%nHoffech chi fwrw ymlaen beth bynnag?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Mae angen o leiaf [gb] GB o le ar y ddisg ar gyfer y dewis presennol.
ComponentsDiskSpaceMBLabel=Mae angen o leiaf [mb] MB o le ar y ddisg ar gyfer y dewis presennol.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Dewis tasgau ychwanegol
SelectTasksDesc=Pa dasgau ychwanegol dylid eu cyflawni?
SelectTasksLabel2=Dewiswch y tasgau ychwanegol yr hoffech i’r gosodwr eu cyflawni wrth osod [name], yna cliciwch ar Nesaf.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Dewis ffolder yn newislen Cychwyn
SelectStartMenuFolderDesc=Ble dylai’r gosodwr roi llwybrau byr y rhaglen?
SelectStartMenuFolderLabel3=Bydd y gosodwr yn creu llwybrau byr y rhaglen yn y ffolder canlynol yn newislen Cychwyn.
SelectStartMenuFolderBrowseLabel=Cliciwch ar Nesaf i fwrw ymlaen. I ddewis ffolder arall, cliciwch ar Pori.
MustEnterGroupName=Rhaid i chi roi enw ffolder.
GroupNameTooLong=Mae enw’r ffolder neu’r llwybr yn rhy hir.
InvalidGroupName=Nid yw enw’r ffolder yn ddilys.
BadGroupName=Ni chaniateir unrhyw un o’r nodau canlynol yn enw’r ffolder:%n%n%1
NoProgramGroupCheck2=&Peidio â chreu ffolder yn newislen Cychwyn

; *** "Ready to Install" wizard page
WizardReady=Yn barod i osod
ReadyLabel1=Mae’r gosodwr bellach yn barod i osod [name] ar eich cyfrifiadur.
ReadyLabel2a=Cliciwch ar Gosod i fwrw ymlaen â’r gosod neu ar Yn ôl i adolygu neu newid unrhyw osodiadau.
ReadyLabel2b=Cliciwch ar Gosod i fwrw ymlaen â’r gosod.
ReadyMemoUserInfo=Gwybodaeth am y defnyddiwr:
ReadyMemoDir=Cyrchfan:
ReadyMemoType=Math o osodiad:
ReadyMemoComponents=Cydrannau a ddewiswyd:
ReadyMemoGroup=Ffolder yn newislen Cychwyn:
ReadyMemoTasks=Tasgau ychwanegol:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Wrthi’n llwytho ffeiliau i lawr...
ButtonStopDownload=&Stopio’r llwytho i lawr
StopDownload=Ydych chi’n siŵr eich bod am stopio’r llwytho i lawr?
ErrorDownloadAborted=Rhoddwyd y gorau i’r llwytho i lawr
ErrorDownloadFailed=Methodd y llwytho i lawr: %1 %2
ErrorDownloadSizeFailed=Methwyd â chael y maint: %1 %2
ErrorProgress=Cynnydd annilys: %1 o %2
ErrorFileSize=Maint ffeil annilys: disgwylid %1 ond cafwyd %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Wrthi’n echdynnu ffeiliau...
ButtonStopExtraction=&Stopio’r echdynnu
StopExtraction=Ydych chi’n siŵr eich bod am stopio’r echdynnu?
ErrorExtractionAborted=Rhoddwyd y gorau i’r echdynnu
ErrorExtractionFailed=Methodd yr echdynnu: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Mae’r cyfrinair yn anghywir
ArchiveIsCorrupted=Mae’r archif wedi’i llygru
ArchiveUnsupportedFormat=Ni chefnogir fformat yr archif

; *** "Preparing to Install" wizard page
WizardPreparing=Paratoi i osod
PreparingDesc=Mae’r gosodwr yn paratoi i osod [name] ar eich cyfrifiadur.
PreviousInstallNotCompleted=Ni chwblhawyd y gwaith o osod neu dynnu rhaglen flaenorol. Bydd angen i chi ailgychwyn eich cyfrifiadur i gwblhau’r gwaith hwnnw.%n%nAr ôl ailgychwyn eich cyfrifiadur, rhedwch y gosodwr eto i orffen gosod [name].
CannotContinue=Does dim modd bwrw ymlaen â’r gosod. Cliciwch ar Canslo i adael.
ApplicationsFound=Mae’r apiau canlynol yn defnyddio ffeiliau y mae angen i’r gosodwr eu diweddaru. Rydym yn argymell eich bod yn caniatáu i’r gosodwr gau’r apiau hyn yn awtomatig.
ApplicationsFound2=Mae’r apiau canlynol yn defnyddio ffeiliau y mae angen i’r gosodwr eu diweddaru. Rydym yn argymell eich bod yn caniatáu i’r gosodwr gau’r apiau hyn yn awtomatig. Pan fydd y gosod wedi’i gwblhau, bydd y gosodwr yn ceisio ailgychwyn yr apiau.
CloseApplications=&Cau’r apiau’n awtomatig
DontCloseApplications=&Peidio â chau’r apiau
ErrorCloseApplications=Doedd y gosodwr ddim yn gallu cau pob ap yn awtomatig. Cyn bwrw ymlaen, rydym yn argymell eich bod yn cau pob ap sy’n defnyddio ffeiliau y mae angen i’r gosodwr eu diweddaru.
PrepareToInstallNeedsRestart=Rhaid i’r gosodwr ailgychwyn eich cyfrifiadur. Ar ôl ailgychwyn, rhedwch y gosodwr eto i orffen gosod [name].%n%nHoffech chi ailgychwyn nawr?

; *** "Installing" wizard page
WizardInstalling=Wrthi’n gosod
InstallingLabel=Arhoswch tra bo’r gosodwr yn gosod [name] ar eich cyfrifiadur.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Cwblhau dewin gosod [name]
FinishedLabelNoIcons=Mae [name] wedi’i osod ar eich cyfrifiadur.
FinishedLabel=Mae [name] wedi’i osod ar eich cyfrifiadur. Gallwch agor yr ap drwy ddewis y llwybrau byr a osodwyd.
ClickFinish=Cliciwch ar Gorffen i adael y gosodwr.
FinishedRestartLabel=Rhaid i’r gosodwr ailgychwyn eich cyfrifiadur i orffen gosod [name]. Hoffech chi ailgychwyn nawr?
FinishedRestartMessage=Rhaid i’r gosodwr ailgychwyn eich cyfrifiadur i orffen gosod [name].%n%nHoffech chi ailgychwyn nawr?
ShowReadmeCheck=Hoffwn weld y ffeil README
YesRadio=&Ie, ailgychwyn y cyfrifiadur nawr
NoRadio=&Na, byddaf yn ailgychwyn y cyfrifiadur yn nes ymlaen
RunEntryExec=Rhedeg %1
RunEntryShellExec=Gweld %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Mae angen y ddisg nesaf ar y gosodwr
SelectDiskLabel2=Rhowch ddisg %1 yn y gyriant a chliciwch ar Iawn.%n%nOs yw’r ffeiliau ar y ddisg hon mewn ffolder gwahanol i’r un isod, rhowch y llwybr cywir neu cliciwch ar Pori.
PathLabel=&Llwybr:
FileNotInDir2=Doedd dim modd dod o hyd i’r ffeil “%1” yn “%2”. Rhowch y ddisg gywir yn y gyriant neu dewiswch ffolder arall.
SelectDirectoryLabel=Nodwch leoliad y ddisg nesaf.

; *** Installation phase messages
SetupAborted=Ni chwblhawyd y gosod.%n%nCywirwch y broblem a rhedwch y gosodwr eto.
AbortRetryIgnoreSelectAction=Dewiswch weithred
AbortRetryIgnoreRetry=&Rhoi cynnig arall arni
AbortRetryIgnoreIgnore=&Anwybyddu’r gwall a bwrw ymlaen
AbortRetryIgnoreCancel=Canslo’r gosod
RetryCancelSelectAction=Dewiswch weithred
RetryCancelRetry=&Rhoi cynnig arall arni
RetryCancelCancel=Canslo

; *** Installation status messages
StatusClosingApplications=Wrthi’n cau apiau...
StatusCreateDirs=Wrthi’n creu cyfeiriaduron...
StatusExtractFiles=Wrthi’n echdynnu ffeiliau...
StatusDownloadFiles=Wrthi’n llwytho ffeiliau i lawr...
StatusCreateIcons=Wrthi’n creu llwybrau byr...
StatusCreateIniEntries=Wrthi’n creu cofnodion INI...
StatusCreateRegistryEntries=Wrthi’n creu cofnodion yn y gofrestrfa...
StatusRegisterFiles=Wrthi’n cofrestru ffeiliau...
StatusSavingUninstall=Wrthi’n cadw gwybodaeth dadosod...
StatusRunProgram=Wrthi’n gorffen gosod...
StatusRestartingApplications=Wrthi’n ailgychwyn apiau...
StatusRollback=Wrthi’n dadwneud newidiadau...

; *** Misc. errors
ErrorInternal2=Gwall mewnol: %1
ErrorFunctionFailedNoCode=Methodd %1
ErrorFunctionFailed=Methodd %1, cod %2
ErrorFunctionFailedWithMessage=Methodd %1, cod %2.%n%3
ErrorExecutingProgram=Doedd dim modd rhedeg y ffeil:%n%1

; *** Registry errors
ErrorRegOpenKey=Gwall wrth agor allwedd y gofrestrfa:%n%1\%2
ErrorRegCreateKey=Gwall wrth greu allwedd y gofrestrfa:%n%1\%2
ErrorRegWriteKey=Gwall wrth ysgrifennu at allwedd y gofrestrfa:%n%1\%2

; *** INI errors
ErrorIniEntry=Gwall wrth greu cofnod INI yn y ffeil “%1”.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Hepgor y ffeil hon (ni argymhellir hyn)
FileAbortRetryIgnoreIgnoreNotRecommended=&Anwybyddu’r gwall a bwrw ymlaen (ni argymhellir hyn)
SourceIsCorrupted=Mae’r ffeil ffynhonnell wedi’i llygru
SourceDoesntExist=Nid yw’r ffeil ffynhonnell “%1” yn bodoli
SourceVerificationFailed=Methodd y gwiriad o’r ffeil ffynhonnell: %1
VerificationSignatureDoesntExist=Nid yw’r ffeil llofnod “%1” yn bodoli
VerificationSignatureInvalid=Mae’r ffeil llofnod “%1” yn annilys
VerificationKeyNotFound=Mae’r ffeil llofnod “%1” yn defnyddio allwedd anhysbys
VerificationFileNameIncorrect=Mae enw’r ffeil yn anghywir
VerificationFileTagIncorrect=Mae tag y ffeil yn anghywir
VerificationFileSizeIncorrect=Mae maint y ffeil yn anghywir
VerificationFileHashIncorrect=Mae gwerth hash y ffeil yn anghywir
ExistingFileReadOnly2=Doedd dim modd disodli’r ffeil bresennol gan ei bod wedi’i marcio’n ddarllen yn unig.
ExistingFileReadOnlyRetry=&Tynnu’r briodoledd darllen yn unig a rhoi cynnig arall arni
ExistingFileReadOnlyKeepExisting=&Cadw’r ffeil bresennol
ErrorReadingExistingDest=Bu gwall wrth geisio darllen y ffeil bresennol:
FileExistsSelectAction=Dewiswch weithred
FileExists2=Mae’r ffeil eisoes yn bodoli.
FileExistsOverwriteExisting=&Trosysgrifo’r ffeil bresennol
FileExistsKeepExisting=&Cadw’r ffeil bresennol
FileExistsOverwriteOrKeepAll=&Gwneud hyn bob tro y bydd gwrthdaro
ExistingFileNewerSelectAction=Dewiswch weithred
ExistingFileNewer2=Mae’r ffeil bresennol yn fwy newydd na’r un y mae’r gosodwr yn ceisio ei gosod.
ExistingFileNewerOverwriteExisting=&Trosysgrifo’r ffeil bresennol
ExistingFileNewerKeepExisting=&Cadw’r ffeil bresennol (argymhellir)
ExistingFileNewerOverwriteOrKeepAll=&Gwneud hyn bob tro y bydd gwrthdaro
ErrorChangingAttr=Bu gwall wrth geisio newid priodoleddau’r ffeil bresennol:
ErrorCreatingTemp=Bu gwall wrth geisio creu ffeil yn y cyfeiriadur cyrchfan:
ErrorReadingSource=Bu gwall wrth geisio darllen y ffeil ffynhonnell:
ErrorCopying=Bu gwall wrth geisio copïo ffeil:
ErrorDownloading=Bu gwall wrth geisio llwytho ffeil i lawr:
ErrorExtracting=Bu gwall wrth geisio echdynnu archif:
ErrorReplacingExistingFile=Bu gwall wrth geisio disodli’r ffeil bresennol:
ErrorRestartReplace=Methodd RestartReplace:
ErrorRenamingTemp=Bu gwall wrth geisio ailenwi ffeil yn y cyfeiriadur cyrchfan:
ErrorRegisterServer=Doedd dim modd cofrestru’r DLL/OCX: %1
ErrorRegSvr32Failed=Methodd RegSvr32 gyda’r cod ymadael %1
ErrorRegisterTypeLib=Doedd dim modd cofrestru’r llyfrgell fathau: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 did
UninstallDisplayNameMark64Bit=64 did
UninstallDisplayNameMarkAllUsers=Pob defnyddiwr
UninstallDisplayNameMarkCurrentUser=Y defnyddiwr presennol

; *** Post-installation errors
ErrorOpeningReadme=Bu gwall wrth geisio agor y ffeil README.
ErrorRestartingComputer=Doedd y gosodwr ddim yn gallu ailgychwyn y cyfrifiadur. Ailgychwynnwch ef eich hun.

; *** Uninstaller messages
UninstallNotFound=Nid yw’r ffeil “%1” yn bodoli. Does dim modd dadosod.
UninstallOpenError=Doedd dim modd agor y ffeil “%1”. Does dim modd dadosod
UninstallUnsupportedVer=Nid yw’r fersiwn hon o’r dadosodwr yn adnabod fformat y ffeil cofnodi dadosod “%1”. Does dim modd dadosod
UninstallUnknownEntry=Cafwyd cofnod anhysbys (%1) yn y log dadosod
ConfirmUninstall=Ydych chi’n siŵr eich bod am dynnu %1 a’i holl gydrannau yn llwyr?
UninstallOnlyOnWin64=Dim ond ar Windows 64 did y gellir dadosod y gosodiad hwn.
OnlyAdminCanUninstall=Dim ond defnyddiwr â breintiau gweinyddwr sy’n gallu dadosod y gosodiad hwn.
UninstallStatusLabel=Arhoswch tra bo %1 yn cael ei dynnu oddi ar eich cyfrifiadur.
UninstalledAll=Tynnwyd %1 oddi ar eich cyfrifiadur yn llwyddiannus.
UninstalledMost=Mae’r gwaith o ddadosod %1 wedi’i gwblhau.%n%nDoedd dim modd tynnu rhai elfennau. Gallwch eu tynnu eich hun.
UninstalledAndNeedsRestart=Rhaid ailgychwyn eich cyfrifiadur i orffen dadosod %1.%n%nHoffech chi ailgychwyn nawr?
UninstallDataCorrupted=Mae’r ffeil “%1” wedi’i llygru. Does dim modd dadosod

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Tynnu ffeil a rennir?
ConfirmDeleteSharedFile2=Yn ôl y system, nid oes unrhyw raglen yn defnyddio’r ffeil a rennir ganlynol bellach. Hoffech chi i’r dadosodwr ei thynnu?%n%nOs byddwch yn tynnu’r ffeil ac mae rhai rhaglenni’n dal i’w defnyddio, efallai na fydd y rhaglenni hynny’n gweithio’n iawn. Os ydych chi’n ansicr, dewiswch Na. Ni fydd gadael y ffeil ar eich system yn gwneud unrhyw niwed.
SharedFileNameLabel=Enw’r ffeil:
SharedFileLocationLabel=Lleoliad:
WizardUninstalling=Statws dadosod
StatusUninstalling=Wrthi’n dadosod %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Wrthi’n gosod %1.
ShutdownBlockReasonUninstallingApp=Wrthi’n dadosod %1.

[CustomMessages]
NameAndVersion=%1 fersiwn %2
AdditionalIcons=Llwybrau byr ychwanegol:
CreateDesktopIcon=Creu llwybr byr ar y &bwrdd gwaith
CreateQuickLaunchIcon=Creu llwybr byr ar y bar Lansio &Cyflym
ProgramOnTheWeb=%1 ar y we
UninstallProgram=Dadosod %1
LaunchProgram=Agor %1
AssocFileExtension=&Cysylltu %1 â’r estyniad ffeil %2
AssocingFileExtension=Wrthi’n cysylltu %1 â’r estyniad ffeil %2...
AutoStartProgramGroupDescription=Cychwyn:
AutoStartProgram=Cychwyn %1 yn awtomatig
AddonHostProgramNotFound=Doedd dim modd dod o hyd i %1 yn y ffolder a ddewisoch.%n%nHoffech chi fwrw ymlaen beth bynnag?
ShortcutComment=FolderDock — ffolderi ar y bar tasgau
UpgradeWithoutElevation=I uwchraddio’r gosodiad ar gyfer y defnyddiwr presennol, rhedwch y gosodwr heb freintiau gweinyddwr.
UninstallerMissing=Doedd dim modd dod o hyd i’r dadosodwr cofrestredig ar gyfer FolderDock.
UninstallFailed=Methwyd â thynnu’r fersiwn flaenorol (cod ymadael %1).
UninstallTimeout=Ni chwblhawyd y gwaith o ddadosod y fersiwn flaenorol o FolderDock mewn pryd.
