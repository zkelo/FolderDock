; Adapted for FolderDock from the Inno Setup translation by GoneTone, Anbang LI, Enfong Tsao, Samuel Lee.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=繁體中文
LanguageID=$0404
LanguageCodePage=0
DialogFontName=Microsoft JhengHei UI
WelcomeFontName=Microsoft JhengHei UI

[Messages]

; *** Application titles
SetupAppTitle=安裝程式
SetupWindowTitle=%1 安裝程式
UninstallAppTitle=解除安裝
UninstallAppFullTitle=解除安裝 %1

; *** Misc. common
InformationTitle=資訊
ConfirmTitle=確認
ErrorTitle=錯誤

; *** SetupLdr messages
SetupLdrStartupMessage=即將安裝 %1。要繼續嗎？
LdrCannotCreateTemp=無法建立暫存檔案。安裝程式已中止
LdrCannotExecTemp=無法執行暫存資料夾中的檔案。安裝程式已中止
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1。%n%n錯誤 %2：%3
SetupFileMissing=安裝資料夾中缺少檔案 %1。請修正此問題或重新取得安裝檔案。
SetupFileCorrupt=安裝檔案已經損毀。請重新取得此軟體。
SetupFileCorruptOrWrongVer=安裝檔案已經損毀，或與安裝程式的版本不符。請修正此問題或重新取得此軟體。
InvalidParameter=命令列參數無效：%n%n%1
SetupAlreadyRunning=安裝程式已經在執行。
WindowsVersionNotSupported=此程式不支援您電腦上目前的 Windows 版本。
WindowsServicePackRequired=此程式需要 %1 Service Pack %2 或更新版本。
NotOnThisPlatform=這個程式無法在 %1 執行。
OnlyOnThisPlatform=這個程式必須在 %1 執行。
OnlyOnTheseArchitectures=此程式只能安裝在適用於下列處理器架構的 Windows 版本上：%n%n%1
WinVersionTooLowError=這個程式必須在 %1 版本 %2 或以上的系統執行。
WinVersionTooHighError=這個程式無法安裝在 %1 版本 %2 或以上的系統。
AdminPrivilegesRequired=安裝這個程式時，您必須以系統管理員身分登入。
PowerUserPrivilegesRequired=安裝這個程式時，您必須以系統管理員或 Power Users 群組成員的身分登入。
SetupAppRunningError=安裝程式偵測到 %1 正在執行。%n%n請關閉此程式的所有執行個體，然後按一下「確定」繼續，或按一下「取消」結束安裝。
UninstallAppRunningError=解除安裝程式偵測到 %1 正在執行。%n%n請關閉此程式的所有執行個體，然後按一下「確定」繼續，或按一下「取消」結束解除安裝程序。

; *** Startup questions
PrivilegesRequiredOverrideTitle=選取安裝模式
PrivilegesRequiredOverrideInstruction=您要為哪些使用者安裝此程式？
PrivilegesRequiredOverrideText1=您可以為所有使用者安裝 %1（需要系統管理員權限），也可以只為自己安裝。
PrivilegesRequiredOverrideText2=您可以只為自己安裝 %1，也可以為所有使用者安裝（需要系統管理員權限）。
PrivilegesRequiredOverrideAllUsers=為所有使用者安裝(&A)
PrivilegesRequiredOverrideAllUsersRecommended=為所有使用者安裝（建議）(&A)
PrivilegesRequiredOverrideCurrentUser=僅為我安裝(&M)
PrivilegesRequiredOverrideCurrentUserRecommended=僅為我安裝（建議）(&M)

; *** Misc. errors
ErrorCreatingDir=安裝程式無法建立資料夾「%1」
ErrorTooManyFilesInDir=資料夾「%1」中的檔案太多，無法再建立檔案

; *** Setup common messages
ExitSetupTitle=結束安裝程式
ExitSetupMessage=安裝尚未完成。如果您現在結束安裝程式，將不會安裝這個程式。%n%n您可以稍後再執行安裝程式以完成安裝。%n%n您現在要結束安裝程式嗎？
AboutSetupMenuItem=關於安裝程式(&A)...
AboutSetupTitle=關於安裝程式
AboutSetupMessage=%1 版本 %2%n%3%n%n%1 首頁：%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< 上一步(&B)
ButtonNext=下一步(&N) >
ButtonInstall=安裝(&I)
ButtonOK=確定
ButtonCancel=取消
ButtonYes=是(&Y)
ButtonYesToAll=全部皆是(&A)
ButtonNo=否(&N)
ButtonNoToAll=全部皆否(&O)
ButtonFinish=完成(&F)
ButtonBrowse=瀏覽(&B)...
ButtonWizardBrowse=瀏覽(&R)...
ButtonNewFolder=建立新資料夾(&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=選取安裝語言
SelectLanguageLabel=選取在安裝過程中使用的語言。

; *** Common wizard text
ClickNext=按一下「下一步」繼續，或按一下「取消」結束安裝程式。
BeveledLabel=
BrowseDialogTitle=瀏覽資料夾
BrowseDialogLabel=請從下方清單中選取資料夾，然後按一下「確定」。
NewFolderName=新資料夾

; *** "Welcome" wizard page
WelcomeLabel1=歡迎使用 [name] 安裝程式
WelcomeLabel2=即將在您的電腦上安裝 [name/ver]。%n%n建議您在繼續之前關閉所有其他應用程式。

; *** "Password" wizard page
WizardPassword=密碼
PasswordLabel1=這個安裝程式具有密碼保護。
PasswordLabel3=請輸入密碼，然後按一下「下一步」繼續。密碼區分大小寫。
PasswordEditLabel=密碼(&P)：
IncorrectPassword=您輸入的密碼不正確，請重新輸入。

; *** "License Agreement" wizard page
WizardLicense=授權合約
LicenseLabel=在繼續安裝之前請閱讀以下重要資訊。
LicenseLabel3=請閱讀以下授權合約，您必須接受合約的各項條款才能繼續安裝。
LicenseAccepted=我同意(&A)
LicenseNotAccepted=我不同意(&D)

; *** "Information" wizard pages
WizardInfoBefore=資訊
InfoBeforeLabel=在繼續安裝之前請閱讀以下重要資訊。
InfoBeforeClickLabel=準備好繼續安裝時，請按一下「下一步」。
WizardInfoAfter=資訊
InfoAfterLabel=在繼續安裝之前請閱讀以下重要資訊。
InfoAfterClickLabel=準備好繼續安裝時，請按一下「下一步」。

; *** "User Information" wizard page
WizardUserInfo=使用者資訊
UserInfoDesc=請輸入您的資料。
UserInfoName=使用者名稱(&U)：
UserInfoOrg=組織(&O)：
UserInfoSerial=序號(&S)：
UserInfoNameRequired=您必須輸入您的名稱。

; *** "Select Destination Location" wizard page
WizardSelectDir=選取目的資料夾
SelectDirDesc=您要將 [name] 安裝在哪裡？
SelectDirLabel3=[name] 將安裝在下列資料夾中。
SelectDirBrowseLabel=按一下「下一步」繼續。若要選取其他資料夾，請按一下「瀏覽」。
DiskSpaceGBLabel=最少需要 [gb] GB 可用磁碟空間。
DiskSpaceMBLabel=最少需要 [mb] MB 可用磁碟空間。
CannotInstallToNetworkDrive=安裝程式無法安裝於網路磁碟機。
CannotInstallToUNCPath=安裝程式無法安裝於 UNC 路徑。
InvalidPath=請輸入含磁碟機代號的完整路徑，例如：%n%nC:\App%n%n或是下列格式的 UNC 路徑：%n%n\\伺服器\共用資料夾
InvalidDrive=您選取的磁碟機或 UNC 共用不存在或無法存取，請另外選取。
DiskSpaceWarningTitle=磁碟空間不足
DiskSpaceWarning=安裝程式需要至少 %1 KB 的可用空間，您所選取的磁碟只有 %2 KB 可用空間。%n%n您仍要繼續安裝嗎？
DirNameTooLong=資料夾名稱或路徑太長。
InvalidDirName=資料夾名稱不正確。
BadDirName32=資料夾名稱不得包含下列字元：%n%n%1
DirExistsTitle=資料夾已經存在
DirExists=下列資料夾已存在：%n%n%1%n%n您仍要安裝到此資料夾嗎？
DirDoesntExistTitle=資料夾不存在
DirDoesntExist=下列資料夾不存在：%n%n%1%n%n您要建立此資料夾嗎？

; *** "Select Components" wizard page
WizardSelectComponents=選取元件
SelectComponentsDesc=選擇要安裝的元件。
SelectComponentsLabel2=請勾選要安裝的元件，並取消勾選不需要的元件。準備好後，請按一下「下一步」。
FullInstallation=完整安裝
CompactInstallation=精簡安裝
CustomInstallation=自訂安裝
NoUninstallWarningTitle=元件已存在
NoUninstallWarning=安裝程式偵測到以下元件已經安裝在您的電腦上：%n%n%1%n%n取消選取這些元件將不會移除它們。%n%n您仍然要繼續嗎？
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=目前選取的項目需要至少 [gb] GB 磁碟空間。
ComponentsDiskSpaceMBLabel=目前選取的項目需要至少 [mb] MB 磁碟空間。

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=選取附加工作
SelectTasksDesc=選擇要執行的附加工作。
SelectTasksLabel2=請選取安裝 [name] 時要執行的附加工作，然後按一下「下一步」。

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=選取「開始」功能表的資料夾
SelectStartMenuFolderDesc=您要在哪裡建立程式捷徑？
SelectStartMenuFolderLabel3=安裝程式將在「開始」功能表的下列資料夾中建立程式捷徑。
SelectStartMenuFolderBrowseLabel=按一下「下一步」繼續。若要選取其他資料夾，請按一下「瀏覽」。
MustEnterGroupName=您必須輸入一個資料夾的名稱。
GroupNameTooLong=資料夾名稱或路徑太長。
InvalidGroupName=資料夾名稱不正確。
BadGroupName=資料夾名稱不得包含下列字元：%n%n%1
NoProgramGroupCheck2=不要在「開始」功能表中建立資料夾(&D)

; *** "Ready to Install" wizard page
WizardReady=準備安裝
ReadyLabel1=已準備好在您的電腦上安裝 [name]。
ReadyLabel2a=按一下「安裝」繼續，或按一下「上一步」檢視或變更設定。
ReadyLabel2b=按一下「安裝」繼續。
ReadyMemoUserInfo=使用者資訊：
ReadyMemoDir=目的資料夾：
ReadyMemoType=安裝類型：
ReadyMemoComponents=選取的元件：
ReadyMemoGroup=「開始」功能表資料夾：
ReadyMemoTasks=附加工作：

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=正在下載檔案...
ButtonStopDownload=停止下載(&S)
StopDownload=您確定要停止下載嗎？
ErrorDownloadAborted=下載已中止。
ErrorDownloadFailed=下載失敗：%1 %2。
ErrorDownloadSizeFailed=取得檔案大小失敗：%1 %2。
ErrorProgress=進度無效：%1 / %2。
ErrorFileSize=檔案大小無效：必須為 %1，收到 %2。

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=正在解壓縮檔案...
ButtonStopExtraction=停止解壓縮(&S)
StopExtraction=您確定要停止解壓縮嗎？
ErrorExtractionAborted=解壓縮已中止。
ErrorExtractionFailed=解壓縮失敗：%1

; *** Archive extraction failure details
ArchiveIncorrectPassword=壓縮檔密碼不正確。
ArchiveIsCorrupted=壓縮檔已損毀。
ArchiveUnsupportedFormat=不支援的壓縮檔格式。

; *** "Preparing to Install" wizard page
WizardPreparing=正在準備安裝
PreparingDesc=安裝程式準備將 [name] 安裝到您的電腦上。
PreviousInstallNotCompleted=先前的安裝或解除安裝作業尚未完成，必須重新啟動電腦才能完成該作業。%n%n重新啟動後，請再次執行安裝程式以完成 [name] 的安裝。
CannotContinue=無法繼續安裝。請按一下「取消」結束安裝程式。
ApplicationsFound=下面的應用程式正在使用安裝程式所需要更新的檔案。建議您允許安裝程式自動關閉這些應用程式。
ApplicationsFound2=下面的應用程式正在使用安裝程式所需要更新的檔案。建議您允許安裝程式自動關閉這些應用程式。當安裝過程結束後，安裝程式將會嘗試重新啟動這些應用程式。
CloseApplications=自動關閉應用程式(&A)
DontCloseApplications=不要關閉應用程式(&D)
ErrorCloseApplications=安裝程式無法自動關閉所有應用程式。建議您在繼續前先關閉所有正在使用安裝程式所需更新檔案的應用程式。
PrepareToInstallNeedsRestart=安裝程式必須重新啟動您的電腦。重新啟動後，請再次執行安裝程式以完成 [name] 的安裝。%n%n要立即重新啟動電腦嗎？

; *** "Installing" wizard page
WizardInstalling=正在安裝
InstallingLabel=請稍候，安裝程式正在將 [name] 安裝到您的電腦上。

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] 安裝完成
FinishedLabelNoIcons=已在您的電腦上安裝 [name]。
FinishedLabel=已在您的電腦上安裝 [name]。您可以使用剛建立的捷徑啟動此應用程式。
ClickFinish=按一下「完成」結束安裝程式。
FinishedRestartLabel=要完成 [name] 的安裝，安裝程式必須重新啟動您的電腦。要立即重新啟動電腦嗎？
FinishedRestartMessage=要完成 [name] 的安裝，安裝程式必須重新啟動您的電腦。%n%n要立即重新啟動電腦嗎？
ShowReadmeCheck=是，我要檢視讀我檔案
YesRadio=是，立即重新啟動電腦(&Y)
NoRadio=否，我稍後重新啟動電腦(&N)
RunEntryExec=執行 %1
RunEntryShellExec=檢視 %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=安裝程式需要下一張磁片
SelectDiskLabel2=請插入磁片 %1，然後按一下「確定」。%n%n如果磁片上的檔案不在下方顯示的資料夾中，請輸入正確的路徑或按一下「瀏覽」。
PathLabel=路徑(&P)：
FileNotInDir2=在「%2」中找不到檔案「%1」。請插入正確的磁片或選取其他的資料夾。
SelectDirectoryLabel=請指定下一張磁片的位置。

; *** Installation phase messages
SetupAborted=安裝沒有完成。%n%n請更正問題後再次執行安裝程式。
AbortRetryIgnoreSelectAction=選取操作
AbortRetryIgnoreRetry=重試(&T)
AbortRetryIgnoreIgnore=略過錯誤並繼續(&I)
AbortRetryIgnoreCancel=取消安裝
RetryCancelSelectAction=選取操作
RetryCancelRetry=重試(&T)
RetryCancelCancel=取消

; *** Installation status messages
StatusClosingApplications=正在關閉應用程式...
StatusCreateDirs=正在建立資料夾...
StatusExtractFiles=正在解壓縮檔案...
StatusDownloadFiles=正在下載檔案...
StatusCreateIcons=正在建立捷徑...
StatusCreateIniEntries=正在建立 INI 項目...
StatusCreateRegistryEntries=正在建立登錄項目...
StatusRegisterFiles=正在註冊檔案...
StatusSavingUninstall=正在儲存解除安裝資訊...
StatusRunProgram=正在完成安裝...
StatusRestartingApplications=正在重新啟動應用程式...
StatusRollback=正在復原變更...

; *** Misc. errors
ErrorInternal2=內部錯誤：%1。
ErrorFunctionFailedNoCode=%1 失敗。
ErrorFunctionFailed=%1 失敗，代碼 %2。
ErrorFunctionFailedWithMessage=%1 失敗，代碼 %2。%n%3
ErrorExecutingProgram=無法執行檔案：%n%1

; *** Registry errors
ErrorRegOpenKey=無法開啟登錄機碼：%n%1\%2
ErrorRegCreateKey=無法建立登錄機碼：%n%1\%2
ErrorRegWriteKey=無法變更登錄機碼：%n%1\%2

; *** INI errors
ErrorIniEntry=在檔案「%1」中建立 INI 項目時發生錯誤。

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=略過這個檔案 (不建議)(&S)
FileAbortRetryIgnoreIgnoreNotRecommended=略過錯誤並繼續 (不建議)(&I)
SourceIsCorrupted=來源檔案已經損毀。
SourceDoesntExist=來源檔案「%1」不存在。
SourceVerificationFailed=來源檔案驗證失敗：%1
VerificationSignatureDoesntExist=簽名檔「%1」不存在。
VerificationSignatureInvalid=簽名檔「%1」無效。
VerificationKeyNotFound=簽名檔「%1」使用了未知金鑰。
VerificationFileNameIncorrect=檔案名稱不正確。
VerificationFileTagIncorrect=檔案標籤不正確。
VerificationFileSizeIncorrect=檔案大小不正確。
VerificationFileHashIncorrect=檔案雜湊值不正確。
ExistingFileReadOnly2=無法取代現有檔案，因為檔案已標示為唯讀。
ExistingFileReadOnlyRetry=移除唯讀屬性並重試(&R)
ExistingFileReadOnlyKeepExisting=保留現有檔案(&K)
ErrorReadingExistingDest=讀取現有檔案時發生錯誤：
FileExistsSelectAction=選取操作
FileExists2=檔案已存在。
FileExistsOverwriteExisting=覆寫現有檔案(&O)
FileExistsKeepExisting=保留現有檔案(&K)
FileExistsOverwriteOrKeepAll=後續發生衝突時一律採取相同的處理方式(&D)
ExistingFileNewerSelectAction=選取操作
ExistingFileNewer2=現有檔案比即將安裝的檔案更新。
ExistingFileNewerOverwriteExisting=覆寫現有檔案(&O)
ExistingFileNewerKeepExisting=保留現有檔案 (建議選項)(&K)
ExistingFileNewerOverwriteOrKeepAll=後續發生衝突時一律採取相同的處理方式(&D)
ErrorChangingAttr=在變更現有檔案的屬性時發生錯誤：
ErrorCreatingTemp=在目的資料夾中建立檔案時發生錯誤：
ErrorReadingSource=讀取來源檔案時發生錯誤：
ErrorCopying=複製檔案時發生錯誤：
ErrorDownloading=下載檔案時發生錯誤：
ErrorExtracting=解壓縮檔案時發生錯誤：
ErrorReplacingExistingFile=取代現有檔案時發生錯誤：
ErrorRestartReplace=重新啟動電腦後取代檔案失敗：
ErrorRenamingTemp=在目的資料夾變更檔案名稱時發生錯誤：
ErrorRegisterServer=無法註冊 DLL/OCX 檔案：%1
ErrorRegSvr32Failed=RegSvr32 失敗，結束代碼 %1。
ErrorRegisterTypeLib=無法註冊類型庫：%1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 位元
UninstallDisplayNameMark64Bit=64 位元
UninstallDisplayNameMarkAllUsers=所有使用者
UninstallDisplayNameMarkCurrentUser=目前使用者

; *** Post-installation errors
ErrorOpeningReadme=開啟讀我檔案時發生錯誤。
ErrorRestartingComputer=安裝程式無法重新啟動電腦，請自行重新啟動。

; *** Uninstaller messages
UninstallNotFound=檔案「%1」不存在，無法解除安裝。
UninstallOpenError=無法開啟檔案「%1」，無法解除安裝
UninstallUnsupportedVer=這個版本的解除安裝程式無法辨識解除安裝記錄檔「%1」之格式，無法解除安裝。
UninstallUnknownEntry=解除安裝記錄檔中發現未知的記錄 (%1)。
ConfirmUninstall=您確定要完全移除 %1 及其所有元件嗎？
UninstallOnlyOnWin64=這個程式只能在 64 位元的 Windows 上解除安裝。
OnlyAdminCanUninstall=只有具備系統管理員權限的使用者才能解除安裝此程式。
UninstallStatusLabel=正在從您的電腦移除 %1，請稍候。
UninstalledAll=%1 已經成功從您的電腦中移除。
UninstalledMost=%1 解除安裝完成。%n%n某些項目無法移除，您可以自行移除這些項目。
UninstalledAndNeedsRestart=要完成 %1 的解除安裝，您必須重新啟動電腦。%n%n要立即重新啟動電腦嗎？
UninstallDataCorrupted=檔案「%1」已經損毀，無法解除安裝。

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=移除共用檔案
ConfirmDeleteSharedFile2=系統顯示已無任何程式使用下列共用檔案。您要移除此檔案嗎？%n%n如果仍有程式使用此檔案，移除後可能會導致這些程式無法正常運作。如果不確定，請選擇「否」。保留此檔案不會對系統造成損害。
SharedFileNameLabel=檔案名稱：
SharedFileLocationLabel=位置：
WizardUninstalling=解除安裝狀態
StatusUninstalling=正在解除安裝 %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=正在安裝 %1。
ShutdownBlockReasonUninstallingApp=正在解除安裝 %1。

[CustomMessages]
NameAndVersion=%1 版本 %2
AdditionalIcons=其他捷徑：
CreateDesktopIcon=在桌面建立捷徑(&D)
CreateQuickLaunchIcon=在「快速啟動」工具列上建立捷徑(&Q)
ProgramOnTheWeb=%1 網站
UninstallProgram=解除安裝 %1
LaunchProgram=啟動 %1
AssocFileExtension=將 %1 與副檔名 %2 建立關聯(&A)
AssocingFileExtension=正在將 %1 與副檔名 %2 建立關聯...
AutoStartProgramGroupDescription=啟動：
AutoStartProgram=自動啟動 %1
AddonHostProgramNotFound=在所選的資料夾中找不到 %1。%n%n您仍要繼續嗎？
ShortcutComment=FolderDock — 工作列上的資料夾
UpgradeWithoutElevation=若要升級僅為目前使用者安裝的版本，請以一般使用者身分執行安裝程式。
UninstallerMissing=找不到已登錄的 FolderDock 解除安裝程式。
UninstallFailed=無法移除舊版（結束代碼 %1）。
UninstallTimeout=解除安裝舊版 FolderDock 時逾時。
