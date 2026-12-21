; Adapted for FolderDock from the Inno Setup translation by Peyman Mohammadi.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=فارسی
LanguageID=$0429
LanguageCodePage=0
RightToLeft=yes

[Messages]

; *** Application titles
SetupAppTitle=نصب‌کننده
SetupWindowTitle=نصب %1
UninstallAppTitle=حذف برنامه
UninstallAppFullTitle=حذف %1

; *** Misc. common
InformationTitle=اطلاعات
ConfirmTitle=تأیید
ErrorTitle=خطا

; *** SetupLdr messages
SetupLdrStartupMessage=قرار است %1 نصب شود. آیا می‌خواهید ادامه دهید؟
LdrCannotCreateTemp=ایجاد فایل موقت ممکن نشد. نصب متوقف شد
LdrCannotExecTemp=اجرای فایل در پوشه موقت ممکن نشد. نصب متوقف شد
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nخطای %2: %3
SetupFileMissing=فایل %1 در پوشه نصب پیدا نشد. مشکل را برطرف کنید یا نسخه دیگری از برنامه تهیه کنید.
SetupFileCorrupt=فایل‌های نصب آسیب دیده‌اند. نسخه دیگری از برنامه تهیه کنید.
SetupFileCorruptOrWrongVer=فایل‌های نصب آسیب دیده‌اند یا با این نسخه از نصب‌کننده سازگار نیستند. مشکل را برطرف کنید یا نسخه دیگری از برنامه تهیه کنید.
InvalidParameter=پارامتر خط فرمان نامعتبر است:%n%n%1
SetupAlreadyRunning=نصب‌کننده از قبل در حال اجراست.
WindowsVersionNotSupported=این برنامه از نسخه فعلی ویندوز دستگاه شما پشتیبانی نمی‌کند.
WindowsServicePackRequired=این برنامه به %1 با Service Pack %2 یا نسخه جدیدتر نیاز دارد.
NotOnThisPlatform=این برنامه روی %1 اجرا نمی‌شود.
OnlyOnThisPlatform=این برنامه باید روی %1 اجرا شود.
OnlyOnTheseArchitectures=این برنامه فقط روی نسخه‌هایی از ویندوز نصب می‌شود که برای معماری‌های پردازنده زیر طراحی شده‌اند:%n%n%1
WinVersionTooLowError=این برنامه به %1 نسخه %2 یا جدیدتر نیاز دارد.
WinVersionTooHighError=نصب این برنامه روی %1 نسخه %2 یا جدیدتر ممکن نیست.
AdminPrivilegesRequired=برای نصب این برنامه باید با حساب سرپرست وارد سیستم شوید.
PowerUserPrivilegesRequired=برای نصب این برنامه باید با حساب سرپرست یا یکی از اعضای گروه Power Users وارد سیستم شوید.
SetupAppRunningError=نصب‌کننده تشخیص داد که %1 در حال اجراست.%n%nهمه نمونه‌های در حال اجرای این برنامه را ببندید. سپس برای ادامه روی «تأیید» یا برای خروج روی «انصراف» کلیک کنید.
UninstallAppRunningError=حذف‌کننده تشخیص داد که %1 در حال اجراست.%n%nهمه نمونه‌های در حال اجرای این برنامه را ببندید. سپس برای ادامه روی «تأیید» یا برای خروج روی «انصراف» کلیک کنید.

; *** Startup questions
PrivilegesRequiredOverrideTitle=انتخاب نحوه نصب
PrivilegesRequiredOverrideInstruction=برنامه برای چه کسانی نصب شود؟
PrivilegesRequiredOverrideText1=می‌توانید %1 را برای همه کاربران (با دسترسی سرپرست) یا فقط برای خودتان نصب کنید.
PrivilegesRequiredOverrideText2=می‌توانید %1 را فقط برای خودتان یا برای همه کاربران (با دسترسی سرپرست) نصب کنید.
PrivilegesRequiredOverrideAllUsers=نصب برای &همه کاربران
PrivilegesRequiredOverrideAllUsersRecommended=نصب برای &همه کاربران (پیشنهادی)
PrivilegesRequiredOverrideCurrentUser=نصب فقط برای &من
PrivilegesRequiredOverrideCurrentUserRecommended=نصب فقط برای &من (پیشنهادی)

; *** Misc. errors
ErrorCreatingDir=نصب‌کننده نتوانست پوشه «%1» را ایجاد کند
ErrorTooManyFilesInDir=تعداد فایل‌های پوشه «%1» بیش از حد مجاز است و نمی‌توان فایل دیگری در آن ایجاد کرد

; *** Setup common messages
ExitSetupTitle=خروج از نصب‌کننده
ExitSetupMessage=نصب هنوز تمام نشده است. اگر اکنون خارج شوید، برنامه نصب نخواهد شد.%n%nبرای تکمیل نصب می‌توانید بعداً نصب‌کننده را دوباره اجرا کنید.%n%nآیا می‌خواهید از نصب‌کننده خارج شوید؟
AboutSetupMenuItem=&درباره نصب‌کننده...
AboutSetupTitle=درباره نصب‌کننده
AboutSetupMessage=%1 نسخه %2%n%3%n%nصفحه اصلی %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &قبلی
ButtonNext=&بعدی >
ButtonInstall=&نصب
ButtonOK=تأیید
ButtonCancel=انصراف
ButtonYes=&بله
ButtonYesToAll=بله برای &همه
ButtonNo=&خیر
ButtonNoToAll=خی&ر برای همه
ButtonFinish=&پایان
ButtonBrowse=&مرور...
ButtonWizardBrowse=م&رور...
ButtonNewFolder=&ایجاد پوشه جدید

; *** "Select Language" dialog messages
SelectLanguageTitle=انتخاب زبان نصب‌کننده
SelectLanguageLabel=زبان مورد نظر را برای نصب انتخاب کنید.

; *** Common wizard text
ClickNext=برای ادامه روی «بعدی» یا برای خروج از نصب‌کننده روی «انصراف» کلیک کنید.
BeveledLabel=
BrowseDialogTitle=انتخاب پوشه
BrowseDialogLabel=پوشه‌ای را از فهرست زیر انتخاب کنید و روی «تأیید» کلیک کنید.
NewFolderName=پوشه جدید

; *** "Welcome" wizard page
WelcomeLabel1=به راهنمای نصب [name] خوش آمدید
WelcomeLabel2=قرار است [name/ver] روی رایانه شما نصب شود.%n%nتوصیه می‌شود پیش از ادامه، همه برنامه‌های دیگر را ببندید.

; *** "Password" wizard page
WizardPassword=گذرواژه
PasswordLabel1=این عملیات نصب با گذرواژه محافظت شده است.
PasswordLabel3=گذرواژه را وارد کنید و برای ادامه روی «بعدی» کلیک کنید. در گذرواژه، حروف بزرگ و کوچک متفاوت‌اند.
PasswordEditLabel=&گذرواژه:
IncorrectPassword=گذرواژه اشتباه است. لطفاً دوباره تلاش کنید.

; *** "License Agreement" wizard page
WizardLicense=توافق‌نامه مجوز
LicenseLabel=لطفاً اطلاعات مهم زیر را قبل از ادامه مطالعه کنید.
LicenseLabel3=توافق‌نامه مجوز زیر را بخوانید. برای ادامه نصب باید شرایط این توافق‌نامه را بپذیرید.
LicenseAccepted=شرایط توافق‌نامه را &می‌پذیرم
LicenseNotAccepted=شرایط توافق‌نامه را &نمی‌پذیرم

; *** "Information" wizard pages
WizardInfoBefore=اطلاعات
InfoBeforeLabel=لطفاً اطلاعات مهم زیر را قبل از ادامه مطالعه کنید.
InfoBeforeClickLabel=هر زمان برای ادامه نصب آماده بودید، روی «بعدی» کلیک کنید.
WizardInfoAfter=اطلاعات
InfoAfterLabel=لطفاً اطلاعات مهم زیر را قبل از ادامه مطالعه کنید.
InfoAfterClickLabel=هر زمان برای ادامه نصب آماده بودید، روی «بعدی» کلیک کنید.

; *** "User Information" wizard page
WizardUserInfo=اطلاعات کاربر
UserInfoDesc=لطفاً اطلاعات خود را وارد کنید.
UserInfoName=&نام کاربری:
UserInfoOrg=&سازمان:
UserInfoSerial=&شماره سریال:
UserInfoNameRequired=نام خود را وارد کنید.

; *** "Select Destination Location" wizard page
WizardSelectDir=انتخاب محل نصب
SelectDirDesc=می‌خواهید [name] را کجا نصب کنید؟
SelectDirLabel3=[name] در پوشه زیر نصب خواهد شد.
SelectDirBrowseLabel=برای ادامه روی «بعدی» کلیک کنید. برای انتخاب پوشه‌ای دیگر، روی «مرور» کلیک کنید.
DiskSpaceGBLabel=حداقل [gb] گیگابایت فضای خالی روی دیسک لازم است.
DiskSpaceMBLabel=حداقل [mb] مگابایت فضای خالی روی دیسک لازم است.
CannotInstallToNetworkDrive=نصب برنامه روی درایو شبکه ممکن نیست.
CannotInstallToUNCPath=نصب برنامه در مسیر UNC ممکن نیست.
InvalidPath=مسیر کامل را همراه با حرف درایو وارد کنید، برای مثال:%n%nC:\App%n%nیا مسیر UNC را به شکل زیر وارد کنید:%n%n\\server\share
InvalidDrive=درایو یا پوشه اشتراکی UNC انتخاب‌شده وجود ندارد یا در دسترس نیست. مورد دیگری را انتخاب کنید.
DiskSpaceWarningTitle=فضای خالی دیسک کافی نیست
DiskSpaceWarning=برای نصب حداقل %1 کیلوبایت فضای خالی لازم است، اما درایو انتخاب‌شده فقط %2 کیلوبایت فضای خالی دارد.%n%nبا این حال می‌خواهید ادامه دهید؟
DirNameTooLong=نام پوشه یا مسیر بسیار طولانی است.
InvalidDirName=نام پوشه صحیح نیست.
BadDirName32=نام پوشه نباید شامل هیچ‌یک از نویسه‌های زیر باشد:%n%n%1
DirExistsTitle=پوشه از قبل وجود دارد
DirExists=پوشه زیر از قبل وجود دارد:%n%n%1%n%nآیا همچنان می‌خواهید برنامه را در این پوشه نصب کنید؟
DirDoesntExistTitle=پوشه وجود ندارد
DirDoesntExist=پوشه زیر وجود ندارد:%n%n%1%n%nآیا می‌خواهید این پوشه را ایجاد کنید؟

; *** "Select Components" wizard page
WizardSelectComponents=انتخاب اجزا
SelectComponentsDesc=کدام اجزا نصب شوند؟
SelectComponentsLabel2=اجزای مورد نظر را علامت بزنید و علامت اجزایی را که نمی‌خواهید نصب کنید بردارید. سپس روی «بعدی» کلیک کنید.
FullInstallation=نصب کامل
CompactInstallation=نصب فشرده
CustomInstallation=نصب سفارشی
NoUninstallWarningTitle=اجزای از قبل نصب‌شده
NoUninstallWarning=اجزای زیر از قبل روی رایانه شما نصب شده‌اند:%n%n%1%n%nبا برداشتن علامت این اجزا، آن‌ها حذف نمی‌شوند.%n%nآیا همچنان می‌خواهید ادامه دهید؟
ComponentSize1=%1 کیلوبایت
ComponentSize2=%1 مگابایت
ComponentsDiskSpaceGBLabel=انتخاب فعلی به حداقل [gb] گیگابایت فضای دیسک نیاز دارد.
ComponentsDiskSpaceMBLabel=انتخاب فعلی به حداقل [mb] مگابایت فضای دیسک نیاز دارد.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=انتخاب کارهای دیگر
SelectTasksDesc=چه کارهای دیگری انجام شود؟
SelectTasksLabel2=کارهای دیگری را که می‌خواهید هنگام نصب [name] انجام شوند انتخاب کنید، سپس روی «بعدی» کلیک کنید.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=انتخاب پوشه منوی شروع
SelectStartMenuFolderDesc=میان‌برهای برنامه کجا ایجاد شوند؟
SelectStartMenuFolderLabel3=میان‌برهای برنامه در پوشه زیر در منوی شروع ایجاد می‌شوند.
SelectStartMenuFolderBrowseLabel=برای ادامه روی «بعدی» کلیک کنید. برای انتخاب پوشه‌ای دیگر، روی «مرور» کلیک کنید.
MustEnterGroupName=نام پوشه را وارد کنید.
GroupNameTooLong=نام پوشه یا مسیر بسیار طولانی است.
InvalidGroupName=نام پوشه صحیح نیست.
BadGroupName=نام پوشه نباید شامل هیچ‌یک از نویسه‌های زیر باشد:%n%n%1
NoProgramGroupCheck2=در منوی شروع پوشه‌ای ایجاد &نشود

; *** "Ready to Install" wizard page
WizardReady=آماده نصب
ReadyLabel1=همه چیز برای نصب [name] روی رایانه شما آماده است.
ReadyLabel2a=برای شروع نصب روی «نصب» کلیک کنید. برای بازبینی یا تغییر تنظیمات، روی «قبلی» کلیک کنید.
ReadyLabel2b=برای شروع نصب روی «نصب» کلیک کنید.
ReadyMemoUserInfo=اطلاعات کاربر:
ReadyMemoDir=محل نصب:
ReadyMemoType=نوع نصب:
ReadyMemoComponents=اجزای انتخاب‌شده:
ReadyMemoGroup=پوشه منوی شروع:
ReadyMemoTasks=کارهای دیگر:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=در حال دانلود فایل‌ها...
ButtonStopDownload=&توقف دانلود
StopDownload=آیا مطمئن هستید که می‌خواهید دانلود را متوقف کنید؟
ErrorDownloadAborted=دانلود متوقف شد
ErrorDownloadFailed=دانلود ناموفق: %1 %2
ErrorDownloadSizeFailed=دریافت اندازه فایل ممکن نشد: %1 %2
ErrorProgress=پیشرفت نامعتبر: %1 از %2
ErrorFileSize=اندازه فایل نامعتبر است. اندازه مورد انتظار %1 و اندازه واقعی %2 است

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=در حال استخراج فایل‌ها...
ButtonStopExtraction=&توقف استخراج
StopExtraction=آیا مطمئن هستید که می‌خواهید استخراج را متوقف کنید؟
ErrorExtractionAborted=استخراج متوقف شد
ErrorExtractionFailed=استخراج ناموفق: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=گذرواژه اشتباه است
ArchiveIsCorrupted=فایل فشرده آسیب دیده است
ArchiveUnsupportedFormat=فرمت فایل فشرده پشتیبانی نمی‌شود

; *** "Preparing to Install" wizard page
WizardPreparing=در حال آماده‌سازی برای نصب
PreparingDesc=نصب‌کننده در حال آماده‌سازی رایانه شما برای نصب [name] است.
PreviousInstallNotCompleted=نصب یا حذف برنامه قبلی به پایان نرسیده است. برای تکمیل آن باید رایانه را دوباره راه‌اندازی کنید.%n%nپس از آن، برای تکمیل نصب [name]، نصب‌کننده را دوباره اجرا کنید.
CannotContinue=ادامه نصب ممکن نیست. برای خروج روی «انصراف» کلیک کنید.
ApplicationsFound=برنامه‌های زیر از فایل‌هایی استفاده می‌کنند که باید به‌روزرسانی شوند. توصیه می‌شود اجازه دهید نصب‌کننده این برنامه‌ها را خودکار ببندد.
ApplicationsFound2=برنامه‌های زیر از فایل‌هایی استفاده می‌کنند که باید به‌روزرسانی شوند. توصیه می‌شود اجازه دهید نصب‌کننده این برنامه‌ها را خودکار ببندد. پس از پایان نصب، نصب‌کننده سعی می‌کند آن‌ها را دوباره اجرا کند.
CloseApplications=برنامه‌ها &خودکار بسته شوند
DontCloseApplications=برنامه‌ها بسته &نشوند
ErrorCloseApplications=نصب‌کننده نتوانست همه برنامه‌ها را خودکار ببندد. پیش از ادامه، برنامه‌هایی را که از فایل‌های نیازمند به‌روزرسانی استفاده می‌کنند ببندید.
PrepareToInstallNeedsRestart=لازم است رایانه را دوباره راه‌اندازی کنید. پس از آن، برای تکمیل نصب [name]، نصب‌کننده را دوباره اجرا کنید.%n%nآیا رایانه اکنون دوباره راه‌اندازی شود؟

; *** "Installing" wizard page
WizardInstalling=در حال نصب
InstallingLabel=لطفاً صبر کنید تا [name] روی رایانه شما نصب شود.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=پایان نصب [name]
FinishedLabelNoIcons=[name] روی رایانه شما نصب شد.
FinishedLabel=[name] روی رایانه شما نصب شد. می‌توانید برنامه را با میان‌برهای ایجادشده اجرا کنید.
ClickFinish=برای خروج از نصب‌کننده روی «پایان» کلیک کنید.
FinishedRestartLabel=برای تکمیل نصب [name] باید رایانه را دوباره راه‌اندازی کنید. آیا رایانه اکنون دوباره راه‌اندازی شود؟
FinishedRestartMessage=برای تکمیل نصب [name] باید رایانه را دوباره راه‌اندازی کنید.%n%nآیا رایانه اکنون دوباره راه‌اندازی شود؟
ShowReadmeCheck=بله، مایل به مشاهده فایل README هستم
YesRadio=&بله، رایانه اکنون دوباره راه‌اندازی شود
NoRadio=&خیر، بعداً خودم رایانه را دوباره راه‌اندازی می‌کنم
RunEntryExec=اجرای %1
RunEntryShellExec=مشاهده‌ی %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=نصب‌کننده به دیسک بعدی نیاز دارد
SelectDiskLabel2=دیسک %1 را وارد کنید و روی «تأیید» کلیک کنید.%n%nاگر فایل‌های دیسک در پوشه‌ای غیر از پوشه زیر قرار دارند، مسیر درست را وارد کنید یا روی «مرور» کلیک کنید.
PathLabel=&مسیر:
FileNotInDir2=فایل "%1" در مسیر "%2" پیدا نشد. لطفاً دیسک صحیح را وارد کرده و یا یک پوشه دیگر را انتخاب کنید.
SelectDirectoryLabel=لطفاً محل دیسک بعدی را تعیین کنید.

; *** Installation phase messages
SetupAborted=نصب کامل نشد.%n%nلطفاً مشکل را برطرف کنید و نصب‌کننده را دوباره اجرا کنید.
AbortRetryIgnoreSelectAction=انتخاب عمل
AbortRetryIgnoreRetry=&تلاش مجدد
AbortRetryIgnoreIgnore=&نادیده گرفتن خطا و ادامه
AbortRetryIgnoreCancel=انصراف از عملیات نصب
RetryCancelSelectAction=انتخاب عمل
RetryCancelRetry=&تلاش مجدد
RetryCancelCancel=انصراف

; *** Installation status messages
StatusClosingApplications=در حال بستن برنامه‌ها...
StatusCreateDirs=در حال ایجاد پوشه‌ها...
StatusExtractFiles=در حال استخراج فایل‌ها...
StatusDownloadFiles=در حال دانلود فایل‌ها...
StatusCreateIcons=در حال ایجاد میان‌برها...
StatusCreateIniEntries=در حال ایجاد ورودی‌های INI...
StatusCreateRegistryEntries=در حال ایجاد ورودی‌های رجیستری...
StatusRegisterFiles=در حال ثبت فایل‌ها...
StatusSavingUninstall=در حال ذخیره اطلاعات لازم برای حذف برنامه...
StatusRunProgram=در حال تکمیل نصب...
StatusRestartingApplications=در حال راه‌اندازی مجدد برنامه‌ها...
StatusRollback=در حال لغو تغییرات...

; *** Misc. errors
ErrorInternal2=خطای داخلی: %1
ErrorFunctionFailedNoCode=%1 ناموفق
ErrorFunctionFailed=%1 ناموفق؛ کد %2
ErrorFunctionFailedWithMessage=%1 ناموفق؛ کد %2.%n%3
ErrorExecutingProgram=خطا در اجرای فایل:%n%1

; *** Registry errors
ErrorRegOpenKey=خطا در باز کردن کلید رجیستری:%n%1\%2
ErrorRegCreateKey=خطا در ایجاد کلید رجیستری:%n%1\%2
ErrorRegWriteKey=خطا در نوشتن در کلید رجیستری:%n%1\%2

; *** INI errors
ErrorIniEntry=خطا در ایجاد ورودی INI در فایل "%1".

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&رد کردن این فایل (توصیه نمی‌شود)
FileAbortRetryIgnoreIgnoreNotRecommended=&نادیده گرفتن خطا و ادامه (پیشنهاد نمی‌شود)
SourceIsCorrupted=فایل منبع آسیب دیده است
SourceDoesntExist=فایل منبع "%1" وجود ندارد
SourceVerificationFailed=اعتبارسنجی فایل منبع ناموفق بود: %1
VerificationSignatureDoesntExist=فایل امضا "%1" وجود ندارد
VerificationSignatureInvalid=فایل امضا "%1" نامعتبر است
VerificationKeyNotFound=فایل امضا "%1" از کلیدی ناشناخته استفاده می‌کند
VerificationFileNameIncorrect=نام فایل اشتباه است
VerificationFileTagIncorrect=تگ فایل اشتباه است
VerificationFileSizeIncorrect=اندازه فایل اشتباه است
VerificationFileHashIncorrect=هش فایل اشتباه است
ExistingFileReadOnly2=فایل موجود فقط‌خواندنی است و نمی‌توان آن را جایگزین کرد.
ExistingFileReadOnlyRetry=&حذف ویژگی فقط‌خواندنی و تلاش مجدد
ExistingFileReadOnlyKeepExisting=&نگه‌داشتن فایل موجود
ErrorReadingExistingDest=هنگام خواندن فایل موجود خطایی رخ داد:
FileExistsSelectAction=انتخاب عمل
FileExists2=فایل از قبل وجود دارد.
FileExistsOverwriteExisting=&بازنویسی فایل موجود
FileExistsKeepExisting=&نگه‌داشتن فایل موجود
FileExistsOverwriteOrKeepAll=&این کار برای تداخل‌های بعدی نیز انجام شود
ExistingFileNewerSelectAction=انتخاب عمل
ExistingFileNewer2=فایل موجود جدیدتر از فایلی است که قرار است نصب شود.
ExistingFileNewerOverwriteExisting=&بازنویسی فایل موجود
ExistingFileNewerKeepExisting=&نگه‌داشتن فایل موجود (پیشنهاد می‌شود)
ExistingFileNewerOverwriteOrKeepAll=&این کار برای تداخل‌های بعدی نیز انجام شود
ErrorChangingAttr=هنگام تغییر خصوصیت فایل موجود خطایی رخ داد:
ErrorCreatingTemp=هنگام ایجاد یک فایل در پوشه مقصد خطایی رخ داد:
ErrorReadingSource=هنگام خواندن فایل منبع خطایی رخ داد:
ErrorCopying=هنگام کپی فایل خطایی رخ داد:
ErrorDownloading=هنگام دانلود فایل خطایی رخ داد:
ErrorExtracting=هنگام استخراج فایل فشرده خطایی رخ داد:
ErrorReplacingExistingFile=هنگام جایگزینی فایل موجود خطایی رخ داد:
ErrorRestartReplace=RestartReplace ناموفق بود:
ErrorRenamingTemp=هنگام تغییر نام یک فایل در پوشه مقصد خطایی رخ داد:
ErrorRegisterServer=قادر به ثبت DLL/OCX نبود: %1
ErrorRegSvr32Failed=RegSvr32 با کد خروج %1 ناموفق بود
ErrorRegisterTypeLib=قادر به ثبت کتابخانه نوع نبود: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2، %3)
UninstallDisplayNameMark32Bit=۳۲ بیتی
UninstallDisplayNameMark64Bit=۶۴ بیتی
UninstallDisplayNameMarkAllUsers=همه کاربران
UninstallDisplayNameMarkCurrentUser=کاربر فعلی

; *** Post-installation errors
ErrorOpeningReadme=هنگام باز کردن فایل README خطایی رخ داد.
ErrorRestartingComputer=نصب‌کننده نتوانست رایانه را دوباره راه‌اندازی کند. لطفاً خودتان این کار را انجام دهید.

; *** Uninstaller messages
UninstallNotFound=فایل "%1" وجود ندارد. حذف امکان‌پذیر نیست.
UninstallOpenError=امکان باز کردن فایل "%1" وجود ندارد. حذف امکان‌پذیر نیست
UninstallUnsupportedVer=این نسخه از حذف‌کننده قالب فایل گزارش حذف «%1» را نمی‌شناسد. حذف برنامه ممکن نیست
UninstallUnknownEntry=موردی ناشناخته (%1) در گزارش حذف برنامه پیدا شد
ConfirmUninstall=آیا از حذف کامل %1 و تمام اجزای آن اطمینان دارید؟
UninstallOnlyOnWin64=این برنامه را فقط در ویندوز ۶۴ بیتی می‌توان حذف کرد.
OnlyAdminCanUninstall=فقط کاربران دارای دسترسی سرپرست می‌توانند این برنامه را حذف کنند.
UninstallStatusLabel=لطفاً تا زمان حذف %1 از رایانه شما صبر کنید.
UninstalledAll=%1 با موفقیت از روی رایانه شما حذف شد.
UninstalledMost=حذف %1 به پایان رسید.%n%nبرخی از موارد حذف نشدند. می‌توانید آن‌ها را دستی حذف کنید.
UninstalledAndNeedsRestart=برای تکمیل حذف %1 باید رایانه را دوباره راه‌اندازی کنید.%n%nآیا رایانه اکنون دوباره راه‌اندازی شود؟
UninstallDataCorrupted=فایل "%1" آسیب دیده است. حذف امکان‌پذیر نیست

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=حذف فایل مشترک؟
ConfirmDeleteSharedFile2=طبق اطلاعات سیستم، دیگر هیچ برنامه‌ای از فایل مشترک زیر استفاده نمی‌کند. آیا می‌خواهید این فایل حذف شود؟%n%nاگر برنامه‌ای همچنان از این فایل استفاده کند، ممکن است پس از حذف فایل درست کار نکند. اگر مطمئن نیستید، «خیر» را انتخاب کنید. نگه داشتن این فایل به سیستم آسیبی نمی‌رساند.
SharedFileNameLabel=نام فایل:
SharedFileLocationLabel=محل:
WizardUninstalling=وضعیت حذف
StatusUninstalling=در حال حذف %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=در حال نصب %1.
ShutdownBlockReasonUninstallingApp=در حال حذف %1.

[CustomMessages]
NameAndVersion=%1 نسخهٔ %2
AdditionalIcons=میان‌برهای اضافی:
CreateDesktopIcon=ایجاد میان‌بر روی &میز کار
CreateQuickLaunchIcon=ایجاد میان‌بر در نوار اجرای &سریع
ProgramOnTheWeb=وب‌سایت %1
UninstallProgram=حذف %1
LaunchProgram=اجرای %1
AssocFileExtension=&باز کردن فایل‌های با پسوند %2 با برنامهٔ %1
AssocingFileExtension=در حال مرتبط کردن فایل‌های با پسوند %2 با برنامهٔ %1...
AutoStartProgramGroupDescription=راه‌اندازی:
AutoStartProgram=اجرای خودکار %1
AddonHostProgramNotFound=%1 در پوشه‌ای که انتخاب کردید پیدا نشد.%n%nآیا همچنان می‌خواهید ادامه دهید؟
ShortcutComment=FolderDock — پوشه‌ها در نوار وظیفه
UpgradeWithoutElevation=برای ارتقای نسخه‌ای که فقط برای کاربر فعلی نصب شده است، نصب‌کننده را بدون دسترسی سرپرست اجرا کنید.
UninstallerMissing=حذف‌کننده FolderDock که در سیستم ثبت شده است پیدا نشد.
UninstallFailed=حذف نسخه قبلی ناموفق بود (کد خروج %1).
UninstallTimeout=حذف نسخه قبلی FolderDock در زمان تعیین‌شده به پایان نرسید.
