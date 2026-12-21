; Adapted for FolderDock from the Inno Setup translation by Dauren Sarsenov.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Қазақ тілі
LanguageID=$043F
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Орнату
SetupWindowTitle=%1 бағдарламасын орнату
UninstallAppTitle=Жою
UninstallAppFullTitle=%1 бағдарламасын жою

; *** Misc. common
InformationTitle=Ақпарат
ConfirmTitle=Растау
ErrorTitle=Қате

; *** SetupLdr messages
SetupLdrStartupMessage=Компьютеріңізге %1 бағдарламасы орнатылады. Жалғастырғыңыз келе ме?
LdrCannotCreateTemp=Уақытша файл жасау мүмкін болмады. Орнату тоқтатылды
LdrCannotExecTemp=Уақытша қалтадағы файлды іске қосу мүмкін болмады. Орнату тоқтатылды
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nҚате %2: %3
SetupFileMissing=Орнату қалтасында «%1» файлы жоқ. Мәселені шешіңіз немесе бағдарламаның жаңа көшірмесін алыңыз.
SetupFileCorrupt=Орнату файлдары зақымдалған. Бағдарламаның жаңа көшірмесін алыңыз.
SetupFileCorruptOrWrongVer=Орнату файлдары зақымдалған немесе орнату бағдарламасының осы нұсқасымен үйлесімді емес. Мәселені шешіңіз немесе бағдарламаның жаңа көшірмесін алыңыз.
InvalidParameter=Пәрмен жолында жарамсыз параметр көрсетілді:%n%n%1
SetupAlreadyRunning=Орнату бағдарламасы іске қосылған.
WindowsVersionNotSupported=Бұл бағдарлама компьютеріңіздегі Windows нұсқасын қолдамайды.
WindowsServicePackRequired=Бұл бағдарламаға %1 жүйесінің Service Pack %2 жаңарту бумасы немесе одан кейінгі нұсқасы қажет.
NotOnThisPlatform=Бұл бағдарлама %1 платформасында жұмыс істемейді.
OnlyOnThisPlatform=Бұл бағдарламаны тек %1 платформасында іске қосуға болады.
OnlyOnTheseArchitectures=Бұл бағдарламаны төмендегі процессор архитектураларына арналған Windows нұсқаларына ғана орнатуға болады:%n%n%1
WinVersionTooLowError=Бұл бағдарламаға %1 жүйесінің %2 немесе одан кейінгі нұсқасы қажет.
WinVersionTooHighError=Бұл бағдарламаны %1 жүйесінің %2 немесе одан кейінгі нұсқасына орнату мүмкін емес.
AdminPrivilegesRequired=Бұл бағдарламаны орнату үшін жүйеге әкімші ретінде кіруіңіз керек.
PowerUserPrivilegesRequired=Бұл бағдарламаны орнату үшін жүйеге әкімші немесе «Power Users» тобының мүшесі ретінде кіруіңіз керек.
SetupAppRunningError=%1 бағдарламасы қазір жұмыс істеп тұр.%n%nБағдарламаның ашық тұрған барлық данасын жабыңыз. Жалғастыру үшін «Жарайды», шығу үшін «Бас тарту» түймесін басыңыз.
UninstallAppRunningError=%1 бағдарламасы қазір жұмыс істеп тұр.%n%nБағдарламаның ашық тұрған барлық данасын жабыңыз. Жалғастыру үшін «Жарайды», шығу үшін «Бас тарту» түймесін басыңыз.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Орнату режимін таңдау
PrivilegesRequiredOverrideInstruction=Орнату режимін таңдаңыз
PrivilegesRequiredOverrideText1=%1 бағдарламасын барлық пайдаланушы үшін (әкімші құқықтары қажет) немесе тек өзіңіз үшін орната аласыз.
PrivilegesRequiredOverrideText2=%1 бағдарламасын тек өзіңіз үшін немесе барлық пайдаланушы үшін (әкімші құқықтары қажет) орната аласыз.
PrivilegesRequiredOverrideAllUsers=&Барлық пайдаланушы үшін орнату
PrivilegesRequiredOverrideAllUsersRecommended=&Барлық пайдаланушы үшін орнату (ұсынылады)
PrivilegesRequiredOverrideCurrentUser=Тек &мен үшін орнату
PrivilegesRequiredOverrideCurrentUserRecommended=Тек &мен үшін орнату (ұсынылады)

; *** Misc. errors
ErrorCreatingDir=«%1» қалтасын жасау мүмкін болмады
ErrorTooManyFilesInDir=«%1» қалтасындағы файлдар саны тым көп болғандықтан, жаңа файл жасау мүмкін болмады

; *** Setup common messages
ExitSetupTitle=Орнату бағдарламасынан шығу
ExitSetupMessage=Орнату аяқталмады. Қазір шықсаңыз, бағдарлама орнатылмайды.%n%nОрнатуды аяқтау үшін орнату бағдарламасын кейін қайта іске қоса аласыз.%n%nОрнату бағдарламасынан шығасыз ба?
AboutSetupMenuItem=&Орнату бағдарламасы туралы...
AboutSetupTitle=Орнату бағдарламасы туралы
AboutSetupMessage=%1, %2 нұсқасы%n%3%n%n%1 веб-сайты:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< А&ртқа
ButtonNext=&Келесі >
ButtonInstall=&Орнату
ButtonOK=Жарайды
ButtonCancel=Бас тарту
ButtonYes=&Иә
ButtonYesToAll=&Барлығына иә
ButtonNo=&Жоқ
ButtonNoToAll=Ба&рлығына жоқ
ButtonFinish=А&яқтау
ButtonBrowse=&Шолу...
ButtonWizardBrowse=&Шолу...
ButtonNewFolder=&Жаңа қалта жасау

; *** "Select Language" dialog messages
SelectLanguageTitle=Орнату тілін таңдау
SelectLanguageLabel=Орнату кезінде қолданылатын тілді таңдаңыз.

; *** Common wizard text
ClickNext=Жалғастыру үшін «Келесі», орнату бағдарламасынан шығу үшін «Бас тарту» түймесін басыңыз.
BeveledLabel=
BrowseDialogTitle=Қалтаны таңдау
BrowseDialogLabel=Тізімнен қалтаны таңдап, «Жарайды» түймесін басыңыз.
NewFolderName=Жаңа қалта

; *** "Welcome" wizard page
WelcomeLabel1=[name] бағдарламасын орнату шеберіне%nқош келдіңіз
WelcomeLabel2=Компьютеріңізге [name/ver] орнатылады.%n%nЖалғастырмас бұрын басқа қолданбалардың барлығын жапқан жөн.

; *** "Password" wizard page
WizardPassword=Құпиясөз
PasswordLabel1=Орнату бағдарламасы құпиясөзбен қорғалған.
PasswordLabel3=Құпиясөзді енгізіп, «Келесі» түймесін басыңыз. Құпиясөзде бас және кіші әріптер ажыратылады.
PasswordEditLabel=&Құпиясөз:
IncorrectPassword=Құпиясөз қате. Қайталап көріңіз.

; *** "License Agreement" wizard page
WizardLicense=Лицензиялық келісім
LicenseLabel=Жалғастырмас бұрын төмендегі маңызды ақпаратты оқып шығыңыз.
LicenseLabel3=Лицензиялық келісімді оқып шығыңыз. Орнатуды жалғастыру үшін келісімнің шарттарын қабылдауыңыз керек.
LicenseAccepted=Келісімнің шарттарын қ&абылдаймын
LicenseNotAccepted=Келісімнің &шарттарын қабылдамаймын

; *** "Information" wizard pages
WizardInfoBefore=Ақпарат
InfoBeforeLabel=Жалғастырмас бұрын төмендегі маңызды ақпаратты оқып шығыңыз.
InfoBeforeClickLabel=Орнатуды жалғастыру үшін «Келесі» түймесін басыңыз.
WizardInfoAfter=Ақпарат
InfoAfterLabel=Жалғастырмас бұрын төмендегі маңызды ақпаратты оқып шығыңыз.
InfoAfterClickLabel=Орнатуды жалғастыру үшін «Келесі» түймесін басыңыз.

; *** "User Information" wizard page
WizardUserInfo=Пайдаланушы туралы ақпарат
UserInfoDesc=Өзіңіз туралы ақпаратты енгізіңіз.
UserInfoName=&Пайдаланушы аты:
UserInfoOrg=&Ұйым:
UserInfoSerial=&Сериялық нөмір:
UserInfoNameRequired=Атыңызды енгізіңіз.

; *** "Select Destination Location" wizard page
WizardSelectDir=Орнату қалтасын таңдау
SelectDirDesc=[name] бағдарламасын қай қалтаға орнатқыңыз келеді?
SelectDirLabel3=[name] бағдарламасы мына қалтаға орнатылады.
SelectDirBrowseLabel=Жалғастыру үшін «Келесі» түймесін басыңыз. Басқа қалтаны таңдау үшін «Шолу» түймесін басыңыз.
DiskSpaceGBLabel=Дискіде кем дегенде [gb] ГБ бос орын қажет.
DiskSpaceMBLabel=Дискіде кем дегенде [mb] МБ бос орын қажет.
CannotInstallToNetworkDrive=Бағдарламаны желілік дискіге орнату мүмкін емес.
CannotInstallToUNCPath=Бағдарламаны UNC жолымен көрсетілген қалтаға орнату мүмкін емес.
InvalidPath=Диск әрпімен басталатын толық жолды енгізіңіз, мысалы:%n%nC:\APP%n%nНемесе UNC жолын мына пішімде көрсетіңіз:%n%n\\server\share
InvalidDrive=Таңдалған диск немесе ортақ желілік ресурс жоқ немесе оған қол жеткізу мүмкін емес. Басқасын таңдаңыз.
DiskSpaceWarningTitle=Дискіде бос орын жеткіліксіз
DiskSpaceWarning=Орнату үшін кем дегенде %1 КБ бос орын қажет, ал таңдалған дискіде тек %2 КБ бос орын бар.%n%nСонда да жалғастырасыз ба?
DirNameTooLong=Қалта атауы немесе жолы тым ұзын.
InvalidDirName=Қалта атауы жарамсыз.
BadDirName32=Қалта атауында мына таңбаларды қолдануға болмайды:%n%n%1
DirExistsTitle=Қалта бұрыннан бар
DirExists=Мына қалта бұрыннан бар:%n%n%1%n%nБағдарламаны осы қалтаға орнатқыңыз келе ме?
DirDoesntExistTitle=Қалта жоқ
DirDoesntExist=Мына қалта жоқ:%n%n%1%n%nҚалтаны жасау керек пе?

; *** "Select Components" wizard page
WizardSelectComponents=Компоненттерді таңдау
SelectComponentsDesc=Қандай компоненттерді орнату керек?
SelectComponentsLabel2=Орнатқыңыз келетін компоненттерді белгілеңіз, ал қажет еместерінен белгіні алып тастаңыз. Жалғастыру үшін «Келесі» түймесін басыңыз.
FullInstallation=Толық орнату
CompactInstallation=Ықшам орнату
CustomInstallation=Таңдап орнату
NoUninstallWarningTitle=Бұрын орнатылған компоненттер
NoUninstallWarning=Компьютеріңізге мына компоненттер бұрын орнатылған:%n%n%1%n%nОлардан белгіні алып тастасаңыз да, бұл компоненттер жойылмайды.%n%nСонда да жалғастырасыз ба?
ComponentSize1=%1 КБ
ComponentSize2=%1 МБ
ComponentsDiskSpaceGBLabel=Таңдалған компоненттер үшін дискіде кем дегенде [gb] ГБ бос орын қажет.
ComponentsDiskSpaceMBLabel=Таңдалған компоненттер үшін дискіде кем дегенде [mb] МБ бос орын қажет.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Қосымша тапсырмаларды таңдау
SelectTasksDesc=Қандай қосымша тапсырмаларды орындау керек?
SelectTasksLabel2=[name] бағдарламасын орнату кезінде орындалатын қосымша тапсырмаларды таңдап, «Келесі» түймесін басыңыз.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=«Бастау» мәзіріндегі қалтаны таңдау
SelectStartMenuFolderDesc=Бағдарламаның төте жолдарын қайда жасау керек?
SelectStartMenuFolderLabel3=Бағдарламаның төте жолдары «Бастау» мәзіріндегі мына қалтада жасалады.
SelectStartMenuFolderBrowseLabel=Жалғастыру үшін «Келесі» түймесін басыңыз. Басқа қалтаны таңдау үшін «Шолу» түймесін басыңыз.
MustEnterGroupName=Қалта атауын енгізіңіз.
GroupNameTooLong=Қалта атауы немесе жолы тым ұзын.
InvalidGroupName=Қалта атауы жарамсыз.
BadGroupName=Қалта атауында мына таңбаларды қолдануға болмайды:%n%n%1
NoProgramGroupCheck2=«Бастау» мәзірінде &қалта жасамау

; *** "Ready to Install" wizard page
WizardReady=Орнатуға дайын
ReadyLabel1=[name] бағдарламасын компьютеріңізге орнатуға бәрі дайын.
ReadyLabel2a=Орнатуды жалғастыру үшін «Орнату» түймесін басыңыз. Параметрлерді қарап шығу немесе өзгерту үшін «Артқа» түймесін басыңыз.
ReadyLabel2b=Орнатуды жалғастыру үшін «Орнату» түймесін басыңыз.
ReadyMemoUserInfo=Пайдаланушы туралы ақпарат:
ReadyMemoDir=Орнату қалтасы:
ReadyMemoType=Орнату түрі:
ReadyMemoComponents=Таңдалған компоненттер:
ReadyMemoGroup=«Бастау» мәзіріндегі қалта:
ReadyMemoTasks=Қосымша тапсырмалар:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Файлдар жүктеп алынуда...
ButtonStopDownload=Жүктеп алуды &тоқтату
StopDownload=Жүктеп алуды тоқтатқыңыз келетініне сенімдісіз бе?
ErrorDownloadAborted=Жүктеп алу тоқтатылды
ErrorDownloadFailed=Жүктеп алу сәтсіз аяқталды: %1 %2
ErrorDownloadSizeFailed=Өлшемді анықтау мүмкін болмады: %1 %2
ErrorProgress=Орындалу көрсеткіші қате: орындалғаны %1, барлығы %2
ErrorFileSize=Файл өлшемі қате: күтілгені %1, нақтысы %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Файлдар мұрағаттан шығарылуда...
ButtonStopExtraction=Мұрағаттан шығаруды &тоқтату
StopExtraction=Мұрағаттан шығаруды тоқтатқыңыз келетініне сенімдісіз бе?
ErrorExtractionAborted=Мұрағаттан шығару тоқтатылды
ErrorExtractionFailed=Мұрағаттан шығару сәтсіз аяқталды: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Құпиясөз қате
ArchiveIsCorrupted=Мұрағат зақымдалған
ArchiveUnsupportedFormat=Мұрағат пішіміне қолдау көрсетілмейді

; *** "Preparing to Install" wizard page
WizardPreparing=Орнатуға дайындық
PreparingDesc=[name] бағдарламасын орнатуға дайындық жүруде.
PreviousInstallNotCompleted=Алдыңғы орнату немесе жою әрекеті аяқталмады. Бұл әрекетті аяқтау үшін компьютерді қайта іске қосыңыз.%n%nСодан кейін [name] бағдарламасын орнатуды аяқтау үшін орнату бағдарламасын қайта іске қосыңыз.
CannotContinue=Орнатуды жалғастыру мүмкін емес. Шығу үшін «Бас тарту» түймесін басыңыз.
ApplicationsFound=Мына қолданбалар орнату кезінде жаңартылатын файлдарды пайдаланып жатыр. Орнату бағдарламасына осы қолданбаларды автоматты түрде жабуға рұқсат берген жөн.
ApplicationsFound2=Мына қолданбалар орнату кезінде жаңартылатын файлдарды пайдаланып жатыр. Орнату бағдарламасына осы қолданбаларды автоматты түрде жабуға рұқсат берген жөн. Орнату аяқталғаннан кейін ол қолданбаларды қайта іске қосуға тырысады.
CloseApplications=Қолданбаларды &автоматты түрде жабу
DontCloseApplications=Қолданбаларды &жаппау
ErrorCloseApplications=Орнату бағдарламасы барлық қолданбаны автоматты түрде жаба алмады. Жалғастырмас бұрын жаңартылуы тиіс файлдарды пайдаланып жатқан барлық қолданбаны жабыңыз.
PrepareToInstallNeedsRestart=Орнату бағдарламасы компьютерді қайта іске қосуы керек. Компьютер қайта іске қосылғаннан кейін [name] бағдарламасын орнатуды аяқтау үшін орнату бағдарламасын қайта іске қосыңыз.%n%nКомпьютерді қазір қайта іске қосу керек пе?

; *** "Installing" wizard page
WizardInstalling=Орнату
InstallingLabel=[name] бағдарламасы компьютеріңізге орнатылғанша күтіңіз.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] бағдарламасын орнатуды аяқтау
FinishedLabelNoIcons=[name] бағдарламасы компьютеріңізге орнатылды.
FinishedLabel=[name] бағдарламасы компьютеріңізге орнатылды. Оны жасалған төте жолдар арқылы іске қосуға болады.
ClickFinish=Орнату бағдарламасынан шығу үшін «Аяқтау» түймесін басыңыз.
FinishedRestartLabel=[name] бағдарламасын орнатуды аяқтау үшін компьютерді қайта іске қосу керек. Қазір қайта іске қосқыңыз келе ме?
FinishedRestartMessage=[name] бағдарламасын орнатуды аяқтау үшін компьютерді қайта іске қосу керек.%n%nҚазір қайта іске қосқыңыз келе ме?
ShowReadmeCheck=README файлын оқу
YesRadio=&Иә, компьютерді қазір қайта іске қосу
NoRadio=&Жоқ, компьютерді кейін қайта іске қосамын
RunEntryExec=%1 бағдарламасын іске қосу
RunEntryShellExec=%1 файлын ашу

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Келесі диск қажет
SelectDiskLabel2=№%1 дискіні салып, «Жарайды» түймесін басыңыз.%n%nЕгер дискідегі файлдар төменде көрсетілген қалтадан басқа қалтада болса, дұрыс жолды енгізіңіз немесе «Шолу» түймесін басыңыз.
PathLabel=&Жол:
FileNotInDir2=«%2» қалтасында «%1» файлы табылмады. Дұрыс дискіні салыңыз немесе басқа қалтаны таңдаңыз.
SelectDirectoryLabel=Келесі дискінің орналасқан жерін көрсетіңіз.

; *** Installation phase messages
SetupAborted=Орнату аяқталмады.%n%nМәселені шешіп, орнату бағдарламасын қайта іске қосыңыз.
AbortRetryIgnoreSelectAction=Әрекетті таңдаңыз
AbortRetryIgnoreRetry=&Қайталап көру
AbortRetryIgnoreIgnore=Қатені &елемей жалғастыру
AbortRetryIgnoreCancel=Орнатудан бас тарту
RetryCancelSelectAction=Әрекетті таңдаңыз
RetryCancelRetry=&Қайталап көру
RetryCancelCancel=Бас тарту

; *** Installation status messages
StatusClosingApplications=Қолданбалар жабылуда...
StatusCreateDirs=Қалталар жасалуда...
StatusExtractFiles=Файлдар шығарылуда...
StatusDownloadFiles=Файлдар жүктеп алынуда...
StatusCreateIcons=Төте жолдар жасалуда...
StatusCreateIniEntries=INI файлдарында жазбалар жасалуда...
StatusCreateRegistryEntries=Тізілім жазбалары жасалуда...
StatusRegisterFiles=Файлдар тіркелуде...
StatusSavingUninstall=Бағдарламаны жою туралы ақпарат сақталуда...
StatusRunProgram=Орнату аяқталуда...
StatusRestartingApplications=Қолданбалар қайта іске қосылуда...
StatusRollback=Өзгерістерден бас тартылуда...

; *** Misc. errors
ErrorInternal2=Ішкі қате: %1
ErrorFunctionFailedNoCode=%1 орындалмады
ErrorFunctionFailed=%1 орындалмады. Қате коды: %2
ErrorFunctionFailedWithMessage=%1 орындалмады. Қате коды: %2.%n%3
ErrorExecutingProgram=Файлды іске қосу мүмкін болмады:%n%1

; *** Registry errors
ErrorRegOpenKey=Тізілім кілтін ашу кезінде қате пайда болды:%n%1\%2
ErrorRegCreateKey=Тізілім кілтін жасау кезінде қате пайда болды:%n%1\%2
ErrorRegWriteKey=Тізілім кілтіне жазу кезінде қате пайда болды:%n%1\%2

; *** INI errors
ErrorIniEntry=«%1» INI файлына жазба қосу мүмкін болмады.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Бұл файлды &өткізіп жіберу (ұсынылмайды)
FileAbortRetryIgnoreIgnoreNotRecommended=Қатені &елемей жалғастыру (ұсынылмайды)
SourceIsCorrupted=Бастапқы файл зақымдалған
SourceDoesntExist="%1" бастапқы файлы табылмады
SourceVerificationFailed=Бастапқы файлды тексеру сәтсіз аяқталды: %1
VerificationSignatureDoesntExist=«%1» қолтаңба файлы жоқ
VerificationSignatureInvalid=«%1» қолтаңба файлы жарамсыз
VerificationKeyNotFound=«%1» қолтаңба файлында белгісіз кілт пайдаланылады
VerificationFileNameIncorrect=Файл атауы қате
VerificationFileTagIncorrect=Файл тегі қате
VerificationFileSizeIncorrect=Файл өлшемі қате
VerificationFileHashIncorrect=Файлдың хэш мәні қате
ExistingFileReadOnly2=Бар файл тек оқуға арналғандықтан, оны ауыстыру мүмкін болмады.
ExistingFileReadOnlyRetry=«Тек оқуға арналған» төлсипатын &алып тастап, қайталап көру
ExistingFileReadOnlyKeepExisting=Бар файлды &сақтау
ErrorReadingExistingDest=Бар файлды оқу кезінде қате пайда болды:
FileExistsSelectAction=Әрекетті таңдаңыз
FileExists2=Бұл файл бұрыннан бар.
FileExistsOverwriteExisting=Бар файлды &ауыстыру
FileExistsKeepExisting=Бар файлды &сақтау
FileExistsOverwriteOrKeepAll=&Келесі қайшылықтарда да осы әрекетті орындау
ExistingFileNewerSelectAction=Әрекетті таңдаңыз
ExistingFileNewer2=Бар файл орнатылатын файлдан жаңарақ.
ExistingFileNewerOverwriteExisting=Бар файлды &ауыстыру
ExistingFileNewerKeepExisting=Бар файлды &сақтау (ұсынылады)
ExistingFileNewerOverwriteOrKeepAll=&Келесі қайшылықтарда да осы әрекетті орындау
ErrorChangingAttr=Бар файлдың төлсипаттарын өзгерту кезінде қате пайда болды:
ErrorCreatingTemp=Мақсатты қалтада файл жасау кезінде қате пайда болды:
ErrorReadingSource=Бастапқы файлды оқу кезінде қате пайда болды:
ErrorCopying=Файлды көшіру кезінде қате пайда болды:
ErrorDownloading=Файлды жүктеп алу кезінде қате пайда болды:
ErrorExtracting=Файлдарды мұрағаттан шығару кезінде қате пайда болды:
ErrorReplacingExistingFile=Бар файлды ауыстыру кезінде қате пайда болды:
ErrorRestartReplace=RestartReplace қатесі:
ErrorRenamingTemp=Мақсатты қалтадағы файлдың атауын өзгерту кезінде қате пайда болды:
ErrorRegisterServer=DLL/OCX тіркеу мүмкін емес: %1
ErrorRegSvr32Failed=RegSvr32 %1 кодын қайтарып, сәтсіз аяқталды
ErrorRegisterTypeLib=Түрлер кітапханасын тіркеу мүмкін болмады: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 биттік
UninstallDisplayNameMark64Bit=64 биттік
UninstallDisplayNameMarkAllUsers=Барлық пайдаланушылар
UninstallDisplayNameMarkCurrentUser=Ағымдағы пайдаланушы

; *** Post-installation errors
ErrorOpeningReadme=README файлын ашу кезінде қате пайда болды.
ErrorRestartingComputer=Орнату бағдарламасы компьютерді қайта іске қоса алмады. Компьютерді өзіңіз қайта іске қосыңыз.

; *** Uninstaller messages
UninstallNotFound=«%1» файлы табылмады. Бағдарламаны жою мүмкін емес.
UninstallOpenError=«%1» файлын ашу мүмкін болмады. Бағдарламаны жою мүмкін емес.
UninstallUnsupportedVer=Жою бағдарламасының бұл нұсқасы «%1» журнал файлының пішімін танымайды. Бағдарламаны жою мүмкін емес.
UninstallUnknownEntry=Жою журналынан белгісіз жазба (%1) табылды.
ConfirmUninstall=%1 бағдарламасын барлық компонентімен бірге толығымен жойғыңыз келе ме?
UninstallOnlyOnWin64=Бұл бағдарламаны тек 64 биттік Windows жүйесінде жоюға болады.
OnlyAdminCanUninstall=Бұл бағдарламаны тек әкімші құқықтары бар пайдаланушы жоя алады.
UninstallStatusLabel=%1 бағдарламасы компьютеріңізден жойылғанша күтіңіз.
UninstalledAll=%1 бағдарламасы компьютеріңізден толығымен жойылды.
UninstalledMost=%1 бағдарламасын жою аяқталды.%n%nКейбір элементтерді жою мүмкін болмады. Оларды өзіңіз жоя аласыз.
UninstalledAndNeedsRestart=%1 бағдарламасын жоюды аяқтау үшін компьютерді қайта іске қосу керек.%n%nҚазір қайта іске қосқыңыз келе ме?
UninstallDataCorrupted=«%1» файлы зақымдалған. Бағдарламаны жою мүмкін емес.

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Ортақ файлды жою керек пе?
ConfirmDeleteSharedFile2=Жүйе деректеріне сәйкес, төмендегі ортақ файлды енді ешбір бағдарлама пайдаланбайды. Бұл файлды жою керек пе?%n%nФайлды әлі де пайдаланатын бағдарламалар болса, оны жойғаннан кейін олар дұрыс жұмыс істемеуі мүмкін. Сенімді болмасаңыз, «Жоқ» түймесін басыңыз. Файлды жүйеде қалдырудың зияны жоқ.
SharedFileNameLabel=Файл атауы:
SharedFileLocationLabel=Орналасуы:
WizardUninstalling=Жою күйі
StatusUninstalling=%1 бағдарламасы жойылуда...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 бағдарламасы орнатылуда.
ShutdownBlockReasonUninstallingApp=%1 бағдарламасы жойылуда.

[CustomMessages]
NameAndVersion=%1, %2 нұсқасы
AdditionalIcons=Қосымша төте жолдар:
CreateDesktopIcon=&Жұмыс үстелінде төте жол жасау
CreateQuickLaunchIcon=Жылдам іске қосу &тақтасында төте жол жасау
ProgramOnTheWeb=%1 веб-сайты
UninstallProgram=%1 бағдарламасын жою
LaunchProgram=%1 бағдарламасын іске қосу
AssocFileExtension=%2 кеңейтімі бар файлдарды %1 бағдарламасымен &байланыстыру
AssocingFileExtension=%2 кеңейтімі бар файлдар %1 бағдарламасымен байланыстырылуда...
AutoStartProgramGroupDescription=Автоматты іске қосу:
AutoStartProgram=%1 бағдарламасын автоматты түрде іске қосу
AddonHostProgramNotFound=Таңдалған қалтадан %1 табылмады.%n%nСонда да жалғастырасыз ба?
ShortcutComment=FolderDock — тапсырмалар тақтасындағы қалталар
UpgradeWithoutElevation=Ағымдағы пайдаланушыға орнатылған нұсқаны жаңарту үшін орнату бағдарламасын әкімші құқықтарынсыз іске қосыңыз.
UninstallerMissing=Жүйеде тіркелген FolderDock жою бағдарламасы табылмады.
UninstallFailed=Алдыңғы нұсқаны жою мүмкін болмады (шығу коды %1).
UninstallTimeout=FolderDock бағдарламасының алдыңғы нұсқасын жою белгіленген уақытта аяқталмады.
