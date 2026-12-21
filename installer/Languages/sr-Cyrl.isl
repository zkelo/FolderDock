; Adapted for FolderDock from the Inno Setup translation by Davor Nikolić and Rancher.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Српски (ћирилица)
LanguageID=$281A
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Инсталација
SetupWindowTitle=Инсталација – %1
UninstallAppTitle=Деинсталација
UninstallAppFullTitle=Деинсталација програма %1

; *** Misc. common
InformationTitle=Информације
ConfirmTitle=Потврда
ErrorTitle=Грешка

; *** SetupLdr messages
SetupLdrStartupMessage=Програм %1 ће бити инсталиран. Желите ли да наставите?
LdrCannotCreateTemp=Није могуће направити привремену датотеку. Инсталација је прекинута
LdrCannotExecTemp=Није могуће покренути датотеку у привременој фасцикли. Инсталација је прекинута
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nГрешка %2: %3
SetupFileMissing=Датотека %1 недостаје у инсталационој фасцикли. Исправите проблем или набавите нови примерак програма.
SetupFileCorrupt=Инсталационе датотеке су оштећене. Набавите нови примерак програма.
SetupFileCorruptOrWrongVer=Инсталационе датотеке су оштећене или нису компатибилне са овом верзијом инсталационог програма. Отклоните проблем или набавите нови примерак програма.
InvalidParameter=У командној линији је наведен неисправан параметар:%n%n%1
SetupAlreadyRunning=Инсталација је већ покренута.
WindowsVersionNotSupported=Програм не подржава верзију система Windows коју користите.
WindowsServicePackRequired=Програм захтева %1 са сервисним пакетом %2 или новијим.
NotOnThisPlatform=Програм неће радити на %1.
OnlyOnThisPlatform=Програм се мора покренути на %1.
OnlyOnTheseArchitectures=Програм може да се инсталира само на верзијама система Windows намењеним следећим архитектурама процесора:%n%n%1
WinVersionTooLowError=Програм захтева %1 верзију %2 или новију.
WinVersionTooHighError=Програм није могуће инсталирати на %1 верзију %2 или новију.
AdminPrivilegesRequired=Морате бити пријављени као администратор да бисте инсталирали програм.
PowerUserPrivilegesRequired=Морате бити пријављени као администратор или као члан групе „Power Users“ да бисте инсталирали овај програм.
SetupAppRunningError=Програм %1 је већ покренут.%n%nЗатворите све покренуте инстанце тог програма, па изаберите „У реду“ за наставак или „Откажи“ за прекид инсталације.
UninstallAppRunningError=Програм %1 је и даље покренут.%n%nЗатворите све покренуте инстанце тог програма, па изаберите „У реду“ за наставак или „Откажи“ за прекид деинсталације.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Избор начина инсталације
PrivilegesRequiredOverrideInstruction=Изаберите начин инсталације
PrivilegesRequiredOverrideText1=Програм %1 можете да инсталирате за све кориснике (потребна су администраторска права) или само за себе.
PrivilegesRequiredOverrideText2=Програм %1 можете да инсталирате само за себе или за све кориснике (потребна су администраторска права).
PrivilegesRequiredOverrideAllUsers=Инсталирај за &све кориснике
PrivilegesRequiredOverrideAllUsersRecommended=Инсталирај за &све кориснике (препоручено)
PrivilegesRequiredOverrideCurrentUser=Инсталирај само за &мене
PrivilegesRequiredOverrideCurrentUserRecommended=Инсталирај само за &мене (препоручено)

; *** Misc. errors
ErrorCreatingDir=Није могуће направити фасциклу „%1“
ErrorTooManyFilesInDir=Није могуће направити датотеку у фасцикли „%1“ јер садржи превише датотека

; *** Setup common messages
ExitSetupTitle=Прекид инсталације
ExitSetupMessage=Инсталација није завршена. Ако сада изађете, програм неће бити инсталиран.%n%nИнсталациони програм можете поново да покренете касније да бисте довршили инсталацију.%n%nЖелите ли да прекинете инсталацију?
AboutSetupMenuItem=&О инсталационом програму...
AboutSetupTitle=Подаци о инсталационом програму
AboutSetupMessage=%1, верзија %2%n%3%n%nПочетна страница програма %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Назад
ButtonNext=&Даље >
ButtonInstall=&Инсталирај
ButtonOK=У реду
ButtonCancel=Откажи
ButtonYes=&Да
ButtonYesToAll=Д&а за све
ButtonNo=&Не
ButtonNoToAll=Н&е за све
ButtonFinish=&Заврши
ButtonBrowse=&Изабери...
ButtonWizardBrowse=И&забери...
ButtonNewFolder=&Направи нову фасциклу

; *** "Select Language" dialog messages
SelectLanguageTitle=Избор језика инсталације
SelectLanguageLabel=Изаберите језик који ће се користити током инсталације.

; *** Common wizard text
ClickNext=Изаберите „Даље“ за наставак или „Откажи“ за прекид инсталације.
BeveledLabel=
BrowseDialogTitle=Избор фасцикле
BrowseDialogLabel=Изаберите фасциклу са списка испод, а затим кликните на „У реду“.
NewFolderName=Нова фасцикла

; *** "Welcome" wizard page
WelcomeLabel1=Добро дошли у чаробњак за инсталацију програма [name]
WelcomeLabel2=На рачунар ће бити инсталиран програм [name/ver].%n%nПрепоручујемо да затворите све друге апликације пре него што наставите.

; *** "Password" wizard page
WizardPassword=Лозинка
PasswordLabel1=Инсталација је заштићена лозинком.
PasswordLabel3=Унесите лозинку, а затим изаберите „Даље“ да бисте наставили. При уносу лозинке разликују се велика и мала слова.
PasswordEditLabel=&Лозинка:
IncorrectPassword=Наведена лозинка није исправна. Покушајте поново.

; *** "License Agreement" wizard page
WizardLicense=Уговор о лиценци
LicenseLabel=Пажљиво прочитајте следеће важне информације пре него што наставите.
LicenseLabel3=Прочитајте уговор о лиценци у наставку. Да бисте наставили инсталацију, морате да прихватите услове уговора.
LicenseAccepted=&Прихватам уговор
LicenseNotAccepted=Н&е прихватам уговор

; *** "Information" wizard pages
WizardInfoBefore=Информације
InfoBeforeLabel=Пажљиво прочитајте следеће важне информације пре него што наставите.
InfoBeforeClickLabel=Када будете спремни да наставите инсталацију, кликните на „Даље“.
WizardInfoAfter=Информације
InfoAfterLabel=Пажљиво прочитајте следеће важне информације пре него што наставите.
InfoAfterClickLabel=Када будете спремни да наставите инсталацију, кликните на „Даље“.

; *** "User Information" wizard page
WizardUserInfo=Кориснички подаци
UserInfoDesc=Унесите своје податке.
UserInfoName=&Име корисника:
UserInfoOrg=&Организација:
UserInfoSerial=&Серијски број:
UserInfoNameRequired=Морате унети име корисника.

; *** "Select Destination Location" wizard page
WizardSelectDir=Избор одредишне фасцикле
SelectDirDesc=Где желите да инсталирате програм [name]?
SelectDirLabel3=Програм [name] ће бити инсталиран у следећу фасциклу.
SelectDirBrowseLabel=За наставак кликните на „Даље“. За избор друге фасцикле кликните на „Изабери...“.
DiskSpaceGBLabel=Потребно је најмање [gb] GB слободног простора на диску.
DiskSpaceMBLabel=Потребно је најмање [mb] MB слободног простора на диску.
CannotInstallToNetworkDrive=Није могуће инсталирати програм на мрежни диск.
CannotInstallToUNCPath=Није могуће инсталирати програм помоћу UNC путање.
InvalidPath=Унесите пуну путању са словом диска, на пример:%n%nC:\APP%n%nили UNC путању у облику:%n%n\\server\share
InvalidDrive=Изабрани диск или дељени мрежни ресурс (UNC) не постоји или није доступан. Изаберите другу локацију.
DiskSpaceWarningTitle=Недовољно простора на диску
DiskSpaceWarning=За инсталацију је потребно најмање %1 KB слободног простора, а на изабраном диску има само %2 KB.%n%nЖелите ли ипак да наставите?
DirNameTooLong=Назив фасцикле или путања премашује дозвољену дужину.
InvalidDirName=Назив фасцикле није исправан.
BadDirName32=Назив фасцикле не сме садржати ниједан од следећих знакова:%n%n%1
DirExistsTitle=Фасцикла већ постоји
DirExists=Следећа фасцикла већ постоји:%n%n%1%n%nЖелите ли ипак да инсталирате програм у њу?
DirDoesntExistTitle=Фасцикла не постоји
DirDoesntExist=Следећа фасцикла не постоји:%n%n%1%n%nЖелите ли да је направите?

; *** "Select Components" wizard page
WizardSelectComponents=Избор компоненти
SelectComponentsDesc=Које компоненте желите да инсталирате?
SelectComponentsLabel2=Изаберите компоненте које желите да инсталирате, а поништите избор оних које не желите. Кликните на „Даље“ када будете спремни да наставите.
FullInstallation=Пуна инсталација
CompactInstallation=Компактна инсталација
CustomInstallation=Прилагођена инсталација
NoUninstallWarningTitle=Компоненте су већ инсталиране
NoUninstallWarning=На рачунару су већ инсталиране следеће компоненте:%n%n%1%n%nАко поништите избор ових компоненти, оне неће бити деинсталиране.%n%nЖелите ли ипак да наставите?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Изабране ставке захтевају најмање [gb] GB простора на диску.
ComponentsDiskSpaceMBLabel=Изабране ставке захтевају најмање [mb] MB простора на диску.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Избор додатних задатака
SelectTasksDesc=Које додатне задатке треба извршити?
SelectTasksLabel2=Изаберите додатне задатке које треба извршити током инсталације програма [name], а затим кликните на „Даље“.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Избор фасцикле у менију „Старт“
SelectStartMenuFolderDesc=Где треба поставити пречице програма?
SelectStartMenuFolderLabel3=Пречице до програма биће направљене у следећој фасцикли у менију „Старт“.
SelectStartMenuFolderBrowseLabel=За наставак кликните на „Даље“. За избор друге фасцикле кликните на „Изабери...“.
MustEnterGroupName=Морате навести назив фасцикле.
GroupNameTooLong=Назив фасцикле или путања премашује дозвољену дужину.
InvalidGroupName=Назив фасцикле није исправан.
BadGroupName=Назив фасцикле не сме садржати ниједан од следећих знакова:%n%n%1
NoProgramGroupCheck2=Н&е прави фасциклу у менију „Старт“

; *** "Ready to Install" wizard page
WizardReady=Све је спремно за инсталацију
ReadyLabel1=Сада можете да започнете инсталацију програма [name] на рачунар.
ReadyLabel2a=Кликните на „Инсталирај“ да започнете инсталацију или на „Назад“ ако желите да прегледате или промените поједине поставке.
ReadyLabel2b=Кликните на „Инсталирај“ да започнете инсталацију.
ReadyMemoUserInfo=Кориснички подаци:
ReadyMemoDir=Одредишна фасцикла:
ReadyMemoType=Врста инсталације:
ReadyMemoComponents=Изабране компоненте:
ReadyMemoGroup=Фасцикла у менију „Старт“:
ReadyMemoTasks=Додатни задаци:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Преузимање датотека...
ButtonStopDownload=&Заустави преузимање
StopDownload=Да ли сте сигурни да желите да зауставите преузимање?
ErrorDownloadAborted=Преузимање је прекинуто
ErrorDownloadFailed=Преузимање није успело: %1 %2
ErrorDownloadSizeFailed=Није могуће утврдити величину датотеке: %1 %2
ErrorProgress=Неисправна вредност напретка: %1 од %2
ErrorFileSize=Неисправна величина датотеке: очекивано %1, пронађено %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Распакивање датотека...
ButtonStopExtraction=&Заустави распакивање
StopExtraction=Да ли сте сигурни да желите да зауставите распакивање?
ErrorExtractionAborted=Распакивање је прекинуто
ErrorExtractionFailed=Распакивање није успело: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Лозинка је нетачна
ArchiveIsCorrupted=Архива је оштећена
ArchiveUnsupportedFormat=Формат архиве није подржан

; *** "Preparing to Install" wizard page
WizardPreparing=Припрема за инсталацију
PreparingDesc=Припрема се инсталација програма [name] на рачунар.
PreviousInstallNotCompleted=Инсталација или уклањање другог програма није довршено. Да бисте довршили тај поступак, морате поново да покренете рачунар.%n%nЗатим поново покрените инсталациони програм да бисте довршили инсталацију програма [name].
CannotContinue=Није могуће наставити инсталацију. Кликните на „Откажи“ да изађете.
ApplicationsFound=Следеће апликације користе датотеке које треба ажурирати. Препоручујемо да дозволите инсталационом програму да аутоматски затвори те апликације.
ApplicationsFound2=Следеће апликације користе датотеке које треба ажурирати. Препоручујемо да дозволите инсталационом програму да аутоматски затвори те апликације. Када се инсталација заврши, покушаће поново да их покрене.
CloseApplications=&Аутоматски затвори апликације
DontCloseApplications=Не &затварај апликације
ErrorCloseApplications=Инсталациони програм није успео аутоматски да затвори све апликације. Пре него што наставите, препоручујемо да затворите све апликације које користе датотеке које треба ажурирати.
PrepareToInstallNeedsRestart=Потребно је поново покренути рачунар. Затим поново покрените инсталациони програм да бисте довршили инсталацију програма [name].%n%nЖелите ли сада да поново покренете рачунар?

; *** "Installing" wizard page
WizardInstalling=Инсталирање
InstallingLabel=Сачекајте да се [name] инсталира на рачунар.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Завршетак инсталације програма [name]
FinishedLabelNoIcons=Програм [name] је инсталиран на рачунар.
FinishedLabel=Програм [name] је инсталиран на рачунар. Можете да га покренете помоћу направљених пречица.
ClickFinish=Кликните на „Заврши“ да бисте затворили инсталациони програм.
FinishedRestartLabel=Да бисте довршили инсталацију програма [name], морате поново да покренете рачунар. Желите ли то да урадите сада?
FinishedRestartMessage=Да бисте довршили инсталацију програма [name], морате поново да покренете рачунар.%n%nЖелите ли то да урадите сада?
ShowReadmeCheck=Да, желим да прочитам датотеку README
YesRadio=&Да, одмах поново покрени рачунар
NoRadio=Не, &касније ћу поново покренути рачунар
RunEntryExec=Покрени %1
RunEntryShellExec=Погледај %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Инсталационом програму је потребан следећи диск
SelectDiskLabel2=Убаците диск %1 и кликните на „У реду“.%n%nАко се датотеке са тог диска налазе у другој фасцикли од оне приказане испод, унесите исправну путању или кликните на „Изабери...“.
PathLabel=Пу&тања:
FileNotInDir2=Датотека „%1“ није пронађена у фасцикли „%2“. Убаците одговарајући диск или изаберите другу фасциклу.
SelectDirectoryLabel=Изаберите путању до следећег диска.

; *** Installation phase messages
SetupAborted=Инсталација није завршена.%n%nИсправите проблем и покрените је поново.
AbortRetryIgnoreSelectAction=Изаберите радњу
AbortRetryIgnoreRetry=&Покушај поново
AbortRetryIgnoreIgnore=&Занемари грешку и настави
AbortRetryIgnoreCancel=Откажи инсталацију
RetryCancelSelectAction=Изаберите радњу
RetryCancelRetry=&Покушај поново
RetryCancelCancel=Откажи

; *** Installation status messages
StatusClosingApplications=Затварање апликација...
StatusCreateDirs=Прављење фасцикли...
StatusExtractFiles=Распакивање датотека...
StatusDownloadFiles=Преузимање датотека...
StatusCreateIcons=Прављење пречица...
StatusCreateIniEntries=Додавање уноса у INI датотеке...
StatusCreateRegistryEntries=Додавање уноса у регистар...
StatusRegisterFiles=Регистрација датотека...
StatusSavingUninstall=Чување података за деинсталацију...
StatusRunProgram=Завршавање инсталације...
StatusRestartingApplications=Поновно покретање апликација...
StatusRollback=Поништавање измена...

; *** Misc. errors
ErrorInternal2=Унутрашња грешка: %1
ErrorFunctionFailedNoCode=Извршавање функције %1 није успело
ErrorFunctionFailed=Извршавање функције %1 није успело (код %2)
ErrorFunctionFailedWithMessage=Извршавање функције %1 није успело (код %2).%n%3
ErrorExecutingProgram=Није могуће покренути датотеку:%n%1

; *** Registry errors
ErrorRegOpenKey=Грешка при отварању кључа у регистру:%n%1\%2
ErrorRegCreateKey=Грешка при прављењу кључа у регистру:%n%1\%2
ErrorRegWriteKey=Грешка при уписивању у кључ регистра:%n%1\%2

; *** INI errors
ErrorIniEntry=Грешка при прављењу INI уноса у датотеци „%1“.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Пре&скочи ову датотеку (не препоручује се)
FileAbortRetryIgnoreIgnoreNotRecommended=&Занемари грешку и настави (не препоручује се)
SourceIsCorrupted=Изворна датотека је оштећена
SourceDoesntExist=Изворна датотека „%1“ не постоји
SourceVerificationFailed=Провера изворне датотеке није успела: %1
VerificationSignatureDoesntExist=Датотека потписа „%1“ не постоји
VerificationSignatureInvalid=Датотека потписа „%1“ је неважећа
VerificationKeyNotFound=Датотека потписа „%1“ користи непознат кључ
VerificationFileNameIncorrect=Назив датотеке није тачан
VerificationFileTagIncorrect=Ознака датотеке није тачна
VerificationFileSizeIncorrect=Величина датотеке није тачна
VerificationFileHashIncorrect=Хеш датотеке није тачан
ExistingFileReadOnly2=Постојећа датотека не може да се замени јер је означена као „само за читање“.
ExistingFileReadOnlyRetry=&Уклони атрибут „Само за читање“ и покушај поново
ExistingFileReadOnlyKeepExisting=&Задржи постојећу датотеку
ErrorReadingExistingDest=Дошло је до грешке при читању постојеће датотеке:
FileExistsSelectAction=Изаберите радњу
FileExists2=Датотека већ постоји.
FileExistsOverwriteExisting=&Замени постојећу датотеку
FileExistsKeepExisting=З&адржи постојећу датотеку
FileExistsOverwriteOrKeepAll=&Примени исти избор и на следеће сукобе
ExistingFileNewerSelectAction=Изаберите радњу
ExistingFileNewer2=Постојећа датотека је новија од оне коју инсталациони програм покушава да инсталира.
ExistingFileNewerOverwriteExisting=&Замени постојећу датотеку
ExistingFileNewerKeepExisting=З&адржи постојећу датотеку (препоручено)
ExistingFileNewerOverwriteOrKeepAll=&Примени исти избор и на следеће сукобе
ErrorChangingAttr=Дошло је до грешке при измени атрибута постојеће датотеке:
ErrorCreatingTemp=Дошло је до грешке при прављењу датотеке у одредишној фасцикли:
ErrorReadingSource=Дошло је до грешке при читању изворне датотеке:
ErrorCopying=Дошло је до грешке при копирању датотеке:
ErrorDownloading=Дошло је до грешке при преузимању датотеке:
ErrorExtracting=Дошло је до грешке при распакивању архиве:
ErrorReplacingExistingFile=Дошло је до грешке при замени постојеће датотеке:
ErrorRestartReplace=Замена датотеке при поновном покретању није успела:
ErrorRenamingTemp=Дошло је до грешке при преименовању датотеке у одредишној фасцикли:
ErrorRegisterServer=Није могуће регистровати DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 није успео. Излазни код: %1
ErrorRegisterTypeLib=Није могуће регистровати библиотеку типова: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-битни
UninstallDisplayNameMark64Bit=64-битни
UninstallDisplayNameMarkAllUsers=Сви корисници
UninstallDisplayNameMarkCurrentUser=Тренутни корисник

; *** Post-installation errors
ErrorOpeningReadme=Дошло је до грешке при отварању датотеке README.
ErrorRestartingComputer=Инсталациони програм није могао поново да покрене рачунар. Урадите то ручно.

; *** Uninstaller messages
UninstallNotFound=Датотека „%1“ не постоји. Деинсталација није могућа.
UninstallOpenError=Датотека „%1“ не може да се отвори. Деинсталација није могућа
UninstallUnsupportedVer=Ова верзија програма за деинсталацију не препознаје формат датотеке евиденције деинсталације „%1“. Деинсталација није могућа
UninstallUnknownEntry=У евиденцији деинсталације пронађен је непознат унос (%1)
ConfirmUninstall=Да ли сте сигурни да желите у потпуности да деинсталирате програм %1 и све његове компоненте?
UninstallOnlyOnWin64=Овај програм можете да деинсталирате само на 64-битној верзији система Windows.
OnlyAdminCanUninstall=За деинсталацију овог програма потребна су администраторска права.
UninstallStatusLabel=Сачекајте да се %1 деинсталира са рачунара.
UninstalledAll=Програм %1 је успешно деинсталиран са рачунара.
UninstalledMost=Програм %1 је деинсталиран.%n%nНеке ставке није било могуће уклонити. Можете да их уклоните ручно.
UninstalledAndNeedsRestart=Да бисте довршили деинсталацију програма %1, морате поново да покренете рачунар.%n%nЖелите ли то да урадите сада?
UninstallDataCorrupted=Датотека „%1“ је оштећена. Деинсталација није могућа

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Уклонити дељену датотеку?
ConfirmDeleteSharedFile2=Према подацима система, ниједан програм више не користи следећу дељену датотеку. Желите ли да је уклоните током деинсталације?%n%nАко неки програми и даље користе ову датотеку, након њеног уклањања можда неће радити исправно. Ако нисте сигурни, изаберите „Не“. Датотеку можете без ризика да оставите на рачунару.
SharedFileNameLabel=Назив датотеке:
SharedFileLocationLabel=Локација:
WizardUninstalling=Стање деинсталације
StatusUninstalling=Деинсталација програма %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Инсталира се програм %1.
ShutdownBlockReasonUninstallingApp=Деинсталира се програм %1.

[CustomMessages]
NameAndVersion=%1, верзија %2
AdditionalIcons=Додатне пречице:
CreateDesktopIcon=Направи пречицу на &радној површини
CreateQuickLaunchIcon=Направи пречицу на траци за &брзо покретање
ProgramOnTheWeb=Веб-сајт програма %1
UninstallProgram=Деинсталирај %1
LaunchProgram=Покрени %1
AssocFileExtension=&Повежи програм %1 са ознаком типа датотеке %2
AssocingFileExtension=Повезивање програма %1 са ознаком типа датотеке %2...
AutoStartProgramGroupDescription=Аутоматско покретање:
AutoStartProgram=Аутоматски покрени %1
AddonHostProgramNotFound=Програм %1 није пронађен у изабраној фасцикли.%n%nЖелите ли ипак да наставите?
ShortcutComment=FolderDock — фасцикле на траци задатака
UpgradeWithoutElevation=Да бисте надоградили програм инсталиран само за тренутног корисника, покрените инсталациони програм без администраторских права.
UninstallerMissing=Није пронађен регистровани програм за деинсталацију апликације FolderDock.
UninstallFailed=Уклањање претходне верзије није успело (излазни код %1).
UninstallTimeout=Деинсталација претходне верзије програма FolderDock није завршена на време.
