; Adapted for FolderDock from the Inno Setup translation by Hamza Hayat.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=اردو
LanguageID=$0420
LanguageCodePage=0
RightToLeft=yes

[Messages]

; *** Application titles
SetupAppTitle=سیٹ اپ
SetupWindowTitle=سیٹ اپ - %1
UninstallAppTitle=ناتنصیب
UninstallAppFullTitle=%1 ناتنصیب

; *** Misc. common
InformationTitle=معلومات
ConfirmTitle=تصدیق
ErrorTitle=نقص

; *** SetupLdr messages
SetupLdrStartupMessage=%1 نصب کیا جائے گا۔ کیا آپ جاری رکھنا چاہتے ہیں؟
LdrCannotCreateTemp=ایک عارضی مسل نہیں بنا سکے. سیٹ اپ ساقط
LdrCannotExecTemp=عارضی ڈائریکٹری میں مسل کا نفاذ نہیں کر سکتا. سیٹ اپ ساقط
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1۔%n%nنقص %2: %3
SetupFileMissing=مسل %1 تنصیب ڈائریکٹری سے غائب ہے. مسئلہ کی تصحیح کریں یا پروگرام کی نئی نقل حاصل کریں.
SetupFileCorrupt=سیٹ اپ مسلیں خراب ہیں. برائے مہربانی پروگرام کی ایک نئی نقل حاصل کریں.
SetupFileCorruptOrWrongVer=سیٹ اپ مسلیں خراب ہیں، یا سیٹ اپ کے اس ورژن کے ساتھ مطابقت نہیں ہے. برائے مہربانی مسئلہ کی تصحیح کریں یا پروگرام کی نئی نقل حاصل کریں.
InvalidParameter=حکم لائن پر ایک ناجائز پیرامیٹر منظور کیا گیا:%n%n%1
SetupAlreadyRunning=سیٹ اپ پہلے ہی چل رہا ہے.
WindowsVersionNotSupported=یہ پروگرام Windows کے اس ورژن کی معاونت نہیں کرتا جس پرآپ کا کمپیوٹر چل رہا ہے.
WindowsServicePackRequired=اس پروگرام کو  %1 خدمت پیک %2 یا اس کے بعد کی درکار ہے.
NotOnThisPlatform=یہ پروگرام %1 پر نہیں چلایا جائے گا.
OnlyOnThisPlatform=اس پروگرام کی چلت %1 پر ہونی چاہیئے.
OnlyOnTheseArchitectures=یہ پروگرام صرف مندرجہ ذیل پروسیسر کے لئے ڈیزائن کیا گیا ونڈوز کے ورژن پر نصب کیا جا سکتا ہے:%n%n%1
WinVersionTooLowError=اس پروگرام کو %1 ورژن %2 یا اس کے بعد کی ضرورت ہے.
WinVersionTooHighError=یہ پروگرام تنصیب نہیں کیا جا سکتا بر %1 ورژن %2 یا بعد.
AdminPrivilegesRequired=یہ پروگرام نصب کرتے وقت آپ کو بطور منتظم لاگ ان ہونا چاہیے.
PowerUserPrivilegesRequired=یہ پروگرام نصب کرتے وقت آپ کو بطور منتظم یا بجلی صارفین گروپ کے رکن کے طور پر لاگ ان ہونا چاہیے.
SetupAppRunningError=سیٹ اپ کو معلوم ہوا ہے کہ %1 چل رہا ہے۔%n%nاس پروگرام کی تمام چلتی ہوئی نقول بند کریں۔ پھر جاری رکھنے کے لیے «ٹھیک ہے» یا باہر نکلنے کے لیے «منسوخ» پر کلک کریں۔
UninstallAppRunningError=تنصیب ہٹانے والے پروگرام کو معلوم ہوا ہے کہ %1 چل رہا ہے۔%n%nاس پروگرام کی تمام چلتی ہوئی نقول بند کریں۔ پھر جاری رکھنے کے لیے «ٹھیک ہے» یا باہر نکلنے کے لیے «منسوخ» پر کلک کریں۔

; *** Startup questions
PrivilegesRequiredOverrideTitle=سیٹ اپ تنصیب موڈ منتخب کریں
PrivilegesRequiredOverrideInstruction=تنصیب موڈ منتخب کریں
PrivilegesRequiredOverrideText1=آپ %1 کو تمام صارفین کے لیے (منتظم کے اختیارات درکار ہیں) یا صرف اپنے لیے نصب کر سکتے ہیں۔
PrivilegesRequiredOverrideText2=آپ %1 کو صرف اپنے لیے یا تمام صارفین کے لیے (منتظم کے اختیارات درکار ہیں) نصب کر سکتے ہیں۔
PrivilegesRequiredOverrideAllUsers=&تمام صارفین کے لیے نصب کریں
PrivilegesRequiredOverrideAllUsersRecommended=&تمام صارفین کے لیے نصب کریں (تجویز کردہ)
PrivilegesRequiredOverrideCurrentUser=صرف &میرے لیے نصب کریں
PrivilegesRequiredOverrideCurrentUserRecommended=صرف &میرے لیے نصب کریں (تجویز کردہ)

; *** Misc. errors
ErrorCreatingDir=سیٹ اپ ڈائریکٹری "%1" بنانے میں نااہل ہے
ErrorTooManyFilesInDir=ڈائریکٹری "%1" میں مسل نہیں بنا سکے کیونکہ یہ بہت زیادہ مسلوں کا حامل ہے۔

; *** Setup common messages
ExitSetupTitle=سیٹ اپ خروج کریں
ExitSetupMessage=سیٹ اپ مکمل نہیں ہوا ہے. اگر آپ اب خروج کریں گے تو, پروگرام تنصیب نہیں کیا جائے گا.%n%nتنصیب مکمل کرنے کے لیے آپ ایک اور بار سیٹ اپ چلا سکتے ہیں.%n%nسیٹ اپ خروج کریں؟
AboutSetupMenuItem=&سیٹ اپ کے بارے میں...
AboutSetupTitle=سیٹ اپ کے بارے میں
AboutSetupMessage=%1 ورژن %2%n%3%n%n%1 ابتدائی صفحہ:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &پچھلا
ButtonNext=&اگلا >
ButtonInstall=&تنصیب کریں
ButtonOK=ٹھیک ہے
ButtonCancel=منسوخ
ButtonYes=&ہاں
ButtonYesToAll=&سب کے لیے ہاں
ButtonNo=&نہیں
ButtonNoToAll=سب کے &لیے نہیں
ButtonFinish=&تکمیل
ButtonBrowse=&براؤز...
ButtonWizardBrowse=ب&راؤز...
ButtonNewFolder=&نیا پوشہ بنائیں

; *** "Select Language" dialog messages
SelectLanguageTitle=سیٹ اپ زبان منتخب کریں
SelectLanguageLabel=تنصیب کے دوران استعمال کرنے کے لیے زبان منتخب کریں.

; *** Common wizard text
ClickNext=جاری رکھنے کے لیے اگلا پر کلک کریں، یا سیٹ اپ سے باہر نکلنے کے لیے منسوخ کریں.
BeveledLabel=
BrowseDialogTitle=پوشہ کے لیے براؤز کریں
BrowseDialogLabel=نیچے فہرست میں ایک پوشہ منتخب کریں، پھر کلک کریں ٹھيک ہے.
NewFolderName=نیا پوشہ

; *** "Welcome" wizard page
WelcomeLabel1=[name] سیٹ اپ مددگار میں خوش آمدید
WelcomeLabel2=یہ آپ کے کمپیوٹر پر [name/ver] نصب کرے گا.%n%nیہ سفارش کی جاتی ہے کہ آپ جاری رکھنے سے قبل دیگر تمام ایپلی کیشن بند کریں.

; *** "Password" wizard page
WizardPassword=پاس ورڈ
PasswordLabel1=اس تنصیب ویں پاس ورڈ کی حفاظت ہے.
PasswordLabel3=براہ مہربانی پاس ورڈ فراہم کریں، پھر جاری رکھنے کے لیے اگلا پر کلک کریں. پاس ورڈ کیس-حساس ہے.
PasswordEditLabel=&پاس ورڈ:
IncorrectPassword=داخل کردہ پاس ورڈ صحیح نہیں ہے. دوبارہ کوشش کریں.

; *** "License Agreement" wizard page
WizardLicense=لائسنس معاہدہ
LicenseLabel=جاری رکھنے سے قبل درج ذیل اہم معلومات پڑھیں.
LicenseLabel3=درج ذیل لائسنس کا معاہدہ پڑھیں۔ تنصیب جاری رکھنے کے لیے اس معاہدے کی شرائط قبول کرنا ضروری ہے۔
LicenseAccepted=میں &معاہدہ قبول کرتا ہوں
LicenseNotAccepted=میں معاہدہ قبول &نہیں کرتا ہوں

; *** "Information" wizard pages
WizardInfoBefore=معلومات
InfoBeforeLabel=جاری رکھنے سے قبل درج ذیل اہم معلومات پڑھیں.
InfoBeforeClickLabel=جب آپ سیٹ اپ کے ساتھ جاری رکھنے کے لیے تیار ہوں تو، کلک کریں اگلا.
WizardInfoAfter=معلومات
InfoAfterLabel=جاری رکھنے سے قبل درج ذیل اہم معلومات پڑھیں.
InfoAfterClickLabel=جب آپ سیٹ اپ کے ساتھ جاری رکھنے کے لیے تیار ہوں تو، کلک کریں اگلا.

; *** "User Information" wizard page
WizardUserInfo=معلومات صارف
UserInfoDesc=براہ مہربانی اپنی معلومات درج کریں.
UserInfoName=&صارف نام:
UserInfoOrg=&تنظیم:
UserInfoSerial=&سیریل نمبر:
UserInfoNameRequired=آپ کو ایک نام داخل کرنا چاہیئے.

; *** "Select Destination Location" wizard page
WizardSelectDir=مقصود محل وقوع منتخب کریں
SelectDirDesc=آپ [name] کہاں نصب کرنا چاہتے ہیں؟
SelectDirLabel3=سیٹ اپ [name] کو درج ذیل فولڈر میں نصب کرے گا۔
SelectDirBrowseLabel=جاری رکھنے کے لیے «اگلا» پر کلک کریں۔ دوسرا فولڈر منتخب کرنے کے لیے «براؤز» پر کلک کریں۔
DiskSpaceGBLabel=کم ازکم [gb] GB مفت ڈسک گنجایش مطلوب ہے.
DiskSpaceMBLabel=کم ازکم [mb] MB مفت ڈسک گنجایش مطلوب ہے.
CannotInstallToNetworkDrive=سیٹ اپ نیٹ ورک ڈرائیو پر تنصیب نہیں کر سکتا.
CannotInstallToUNCPath=سیٹ اپ UNC راہ پر تنصیب نہیں کر سکتا.
InvalidPath=ڈرائیو حرف کے ساتھ ایک مکمل راہ داخل کریں; مثال ک لیے:%n%nC:\APP%n%UNC راستہ نہیں ہے کے فارم میں:%n%n\\server\share
InvalidDrive=آپ کی منتخب ڈرائیو یا UNC حصہ داری موجود نہیں یا قابل رسائی نہیں ہے. کوئی اور منتخب کریں.
DiskSpaceWarningTitle=کافی ڈسک گنجایش نہیں
DiskSpaceWarning=سیٹ اپ تنصیب کرنے کے لیے کم ازکم  %1 KB خالی جگہ کی ضرورت ہے، لیکن منتخب ڈرائیو فقط %2 KB دستیاب ہے.%n%nکیا آپ بہرصورت جاری رکھنا چاہتے ہیں؟
DirNameTooLong=نام پوشہ یا راہ بہت طویل ہے.
InvalidDirName=نام پوشہ جائز نہیں.
BadDirName32=نام پوشہ درج ذیل کریکٹروں میں سے کوئی شامل نہیں ہو سکتا:%n%n%1
DirExistsTitle=پوشہ موجود ہے
DirExists=وہ پوشہ:%n%n%1%n%nپہلے ہی موجود ہے. کیا آپ بہرصورت پوشہ کو تنصیب کرنا چاہتے ہیں؟
DirDoesntExistTitle=پوشہ موجود نہیں
DirDoesntExist=وہ پوشہ:%n%n%1%n%nموجود نہیں ہے. کیا آپ پوشہ بنانا چاہتے ہیں؟

; *** "Select Components" wizard page
WizardSelectComponents=اجزاء منتخب کریں
SelectComponentsDesc=کون سا اجزاء نصب کیا جانا چاہئے؟
SelectComponentsLabel2=وہ اجزاء منتخب کریں جو آپ تنصیب کرنا چاہتے ہیں; وہ اجزاء صاف کریں جو آپ تنصیب نہیں کرنا چاہتے. جب آپ جاری رکھنے کے لیے تیار ہوں تو اگلا پر کلک کریں.
FullInstallation=مکمل تنصیب
CompactInstallation=کومپیکٹ تنصیب
CustomInstallation=مخصوص تنصیب
NoUninstallWarningTitle=اجزاء موجود ہیں
NoUninstallWarning=سیٹ اپ نے کھوج لگایا ہے کہ درج ذیل اجزاء آپ کے کمپیوٹر پر پہلے ہی نصب ہیں:%n%n%1%n%nان اجزاء کو غیر منتخب کرنے سے ان کو ناتنصیب نہیں کرے گا.%n%nکیا آپ بہرصورت جاری رکھنا چاہیں گے؟
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=حالیہ انتخاب کو کم ازکم [gb] GB ڈسک گنجایش کی درکار ہے.
ComponentsDiskSpaceMBLabel=حالیہ انتخاب کو کم ازکم [mb] MB ڈسک گنجایش کی درکار ہے.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=اضافی مجموعہ کار منتخب کریں
SelectTasksDesc=کونسی اضافی کاموں کو انجام دیا جانا چاہئے؟
SelectTasksLabel2=اس اضافی مجموعہ کار کو منتخب کریں جو آپ [name] نصب کرتے وقت انجام دینے کے لیے سیٹ اپ چاہتے ہیں، پھر کلک کریں اگلا.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=شروع مینیو پوشہ منتخب کریں
SelectStartMenuFolderDesc=پروگرام کی تیز راہیں کہاں سیٹ کریں؟
SelectStartMenuFolderLabel3=سیٹ اپ درج ذیل شروع مینیو پوشہ میں پروگرام کا تیز راہیں بنا دے گا.
SelectStartMenuFolderBrowseLabel=جاری رکھنے کے لیے «اگلا» پر کلک کریں۔ دوسرا فولڈر منتخب کرنے کے لیے «براؤز» پر کلک کریں۔
MustEnterGroupName=آپ کو پوشہ نام داخل کرنا چاہیئے.
GroupNameTooLong=نام پوشہ یا راہ بہت طویل ہے.
InvalidGroupName=نام پوشہ جائز نہیں.
BadGroupName=نام پوشہ میں درج ذیل کریکٹروں میں سے کوئی بھی شامل نہیں ہو سکتا:%n%n%1
NoProgramGroupCheck2=&شروع مینیو پوشہ مت بنائیں

; *** "Ready to Install" wizard page
WizardReady=تنصیب کے لیے تیار
ReadyLabel1=سیٹ اپ اب آپ کے کمپیوٹر پر [name] نصب کرنے کے لیے تیار ہے.
ReadyLabel2a=تنصیب جاری رکھنے کے لیے «تنصیب کریں» پر کلک کریں، یا ترتیبات دیکھنے یا بدلنے کے لیے «پچھلا» پر کلک کریں۔
ReadyLabel2b=تنصیب جاری رکھنے کے لیے «تنصیب کریں» پر کلک کریں۔
ReadyMemoUserInfo=معلومات صارف:
ReadyMemoDir=مقصود محل وقوع:
ReadyMemoType=سیٹ اپ قسم:
ReadyMemoComponents=منتخب اجزاء:
ReadyMemoGroup=شروع مینیو پوشہ:
ReadyMemoTasks=اضافی کام:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=مسلیں ڈاؤن لوڈ ہو رہی ہیں...
ButtonStopDownload=&ڈاؤن لوڈ روکیں
StopDownload=آپ کو یقین ہے کہ آپ ڈاؤن لوڈ روکنا چاہتے ہیں؟
ErrorDownloadAborted=ڈاؤن لوڈ ساقط۔
ErrorDownloadFailed=ڈاؤن لوڈ ناکام: %1 %2۔
ErrorDownloadSizeFailed=سائز کے حصول میں ناکامی: %1 %2۔
ErrorProgress=ناجائز پیش رفت: %1 of %2۔
ErrorFileSize=ناجائز مسل سائز: expected %1, found %2۔

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=مسلیں نکالی جا رہی ہیں...
ButtonStopExtraction=مسلیں &نکالنا روکیں
StopExtraction=کیا آپ واقعی مسلیں نکالنا روکنا چاہتے ہیں؟
ErrorExtractionAborted=مسلیں نکالنے کا عمل روک دیا گیا
ErrorExtractionFailed=مسلیں نکالنے میں ناکامی: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=پاس ورڈ غلط ہے
ArchiveIsCorrupted=آرکائیو خراب ہے
ArchiveUnsupportedFormat=آرکائیو کے اس فارمیٹ کی معاونت نہیں ہے

; *** "Preparing to Install" wizard page
WizardPreparing=تنصیب کی تیاری کررہا ہے
PreparingDesc=سیٹ اپ آپ کے کمپیوٹر پر [name] نصب کرنے کی تیاری کر رہا ہے.
PreviousInstallNotCompleted=پچھلے پروگرام کی تنصیب/ہٹانا مکمل نہیں ہوئی. تنصیب مکمل کرنے کے لیے آپ کو کمپیوٹر پھر شروع کرنے کی ضرورت ہو گی.%n%nاپنے کمپیوٹر کو دوبارہ شروع کرنے کے بعد،  [name] کی تنصیب مکمل کرنے کے لیے سیٹ اپ پھر چلائیں.
CannotContinue=سیٹ اپ جاری نہیں رہ سکتا. خروج کے لیے منسوخ پر کلک کریں.
ApplicationsFound=درج ذیل ایپلی کیشن ایسی مسلوں کا استعمال کر رہے ہیں جس کی سیٹ اپ کی طرف سے تازہ کاری کی ضرورت ہے. سفارش کی جاتی ہے کہ آپ ان ایپلی کیشنز کو خود بخود بند کرنے کے لیے سیٹ اپ کو اجازت دیں.
ApplicationsFound2=درج ذیل ایپلی کیشن ایسی مسلوں کا استعمال کر رہے ہیں جس کی سیٹ اپ کی طرف سے تازہ کاری کی ضرورت ہے. سفارش کی جاتی ہے کہ آپ ان ایپلی کیشنز کو خود بخود بند کرنے کے لیے سیٹ اپ کو اجازت دیں. تنصیب مکمل ہونے کے بعد، سیٹ اپ ایپلی کیشن پھر شروع کرنے کی کوشش کرے گا.
CloseApplications=&خود بخود ایپلی کیشنوں کو بند کریں
DontCloseApplications=&ایپلی کیشنوں کو بند نہ کریں
ErrorCloseApplications=سیٹ اپ خود بخود تمام ایپلی کیشنوں کو بند نہیں کر سکا. سفارش کی جاتی ہے کہ آپ مسلوں کا استعمال کر رہے تمام ایپلی کیشنز کو بند کریں جس کو جاری رکھنے سے قبل سیٹ اپ کی طرف سے تازہ کاری کی ضرورت ہے.
PrepareToInstallNeedsRestart=سیٹ اپ آپ کے کمپیوٹر کو پھر شروع کرنا چاہے گا. اپنے کمپیوٹر کو دوبارہ شروع کرنے کے بعد، [name] کی تنصیب مکمل کرنے کے لیے سیٹ اپ پھر چلائیں.%n%nکیا آپ ابھی پھر شروع کرنا چاہتے ہیں؟

; *** "Installing" wizard page
WizardInstalling=تنصیب کر رہا ہے
InstallingLabel=انتظار کریں جب تک سیٹ اپ آپ کے کمپیوٹر پر [name] تنصیب کتا ہے.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] سیٹ اپ مددگار مکمل کیا جارہا ہے
FinishedLabelNoIcons=آپ کے کمپیوٹر پر [name] نصب ہو گیا ہے۔
FinishedLabel=آپ کے کمپیوٹر پر [name] نصب ہو گیا ہے۔ آپ بنائے گئے شارٹ کٹس کے ذریعے ایپ چلا سکتے ہیں۔
ClickFinish=سیٹ اپ سے باہر نکلنے کے لیے تکمیل پر کلک کریں.
FinishedRestartLabel=[name] کی تنصیب مکمل کرنے کے لیے، سیٹ اپ آپ کے کمپیوٹر کو پھر شروع کرنا چاہے گا. کیا آپ ابھی پھر شروع کرنا چاہتے ہیں؟
FinishedRestartMessage=[name] کی تنصیب مکمل کرنے کے لیے، سیٹ اپ آپ کے کمپیوٹر کو پھر شروع کرنا چاہے گا.%n%nکیا آپ ابھی پھر شروع کرنا چاہتے ہیں؟
ShowReadmeCheck=جی ہاں، میں README فائل دیکھنا چاہتا ہوں
YesRadio=&ہاں، ابھی کمپیوٹر پھر شروع کریں
NoRadio=&نہیں، میں بعد میں کمپیوٹر پھر شروع کروں گا
RunEntryExec=چلایئں %1
RunEntryShellExec=دیکھیں %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=سیٹ اپ کو اگلے ڈسک کی ضرورت ہے
SelectDiskLabel2=ڈسک %1 داخل کریں اور ٹھیک ہے پر کلک کریں.%n%nاگر اس ڈسک پر مسلیں نیچے دکھائے گئے ایک کے علاوہ پوشہ میں موجود ہیں، صحیح راہ داخل کریں یا براؤز پر کلک کریں.
PathLabel=&راہ:
FileNotInDir2=مسل "%1" "%2" میں نہیں مل سکی. صحیح ڈسک داخل کریں یا کسی اور پوشہ کا انتخاب کریں.
SelectDirectoryLabel=اگلی ڈسک محل وقوع کی اختصاص کریں.

; *** Installation phase messages
SetupAborted=سیٹ اپ مکمل نہیں ہوا.%n%nمسئلہ درست کریں اور سیٹ اپ پھر چلائیں.
AbortRetryIgnoreSelectAction=عمل منتخب کریں
AbortRetryIgnoreRetry=&دوبارہ کوشش کریں
AbortRetryIgnoreIgnore=&نقص نظرانداز کریں اور جاری رکھیں
AbortRetryIgnoreCancel=تنصیب منسوخ کریں
RetryCancelSelectAction=عمل منتخب کریں
RetryCancelRetry=&دوبارہ کوشش کریں
RetryCancelCancel=منسوخ

; *** Installation status messages
StatusClosingApplications=اختتامی ایپلی کیشنوں...
StatusCreateDirs=ڈائریکٹریز بنانا...
StatusExtractFiles=مسلیں نکالنا...
StatusDownloadFiles=مسلیں ڈاؤن لوڈ ہو رہی ہیں...
StatusCreateIcons=شارٹ کٹ بنانا...
StatusCreateIniEntries=INI اندراجات بناناs...
StatusCreateRegistryEntries=رجسٹری اندراجات بنانا...
StatusRegisterFiles=مسل رجسٹر کر رہا ہے...
StatusSavingUninstall=ناتنصیب معلومات محفوظ کر رہا ہےناتنصیب معلومات محفوظ کر رہا ہے...
StatusRunProgram=تنصیب مکمل...
StatusRestartingApplications=ایپلی کیشن پھر شروع...
StatusRollback=تبدیلیوں کو رولنگ بیک...

; *** Misc. errors
ErrorInternal2=اندرونی نقص: %1۔
ErrorFunctionFailedNoCode=%1 ناکام۔
ErrorFunctionFailed=%1 ناکام; کوڈ %2۔
ErrorFunctionFailedWithMessage=%1 ناکام; کوڈ %2۔%n%3
ErrorExecutingProgram=مسل کے نفاذ میں ناکام:%n%1

; *** Registry errors
ErrorRegOpenKey=رجسٹری کلید کھولنے میں نقص:%n%1\%2
ErrorRegCreateKey=رجسٹری کلید بنانے میں نقص:%n%1\%2
ErrorRegWriteKey=رجسٹری کلید میں تحریر میں نقص:%n%1\%2

; *** INI errors
ErrorIniEntry=مسل "%1" INI اندراج بنانے میں نقص.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&یہ مسل چھوڑیں (سفارش کی نہیں)
FileAbortRetryIgnoreIgnoreNotRecommended=&نقص نظرانداز کریں اور جاری رکھیں (سفارش کی نہیں)
SourceIsCorrupted=ماخذ مسل خراب ہے۔
SourceDoesntExist=ماخذ مسل "%1" موجود نہیں۔
SourceVerificationFailed=ماخذ مسل کی تصدیق نہیں ہو سکی: %1
VerificationSignatureDoesntExist=دستخط کی مسل «%1» موجود نہیں ہے
VerificationSignatureInvalid=دستخط کی مسل «%1» درست نہیں ہے
VerificationKeyNotFound=دستخط کی مسل «%1» میں ایک نامعلوم کلید استعمال ہوئی ہے
VerificationFileNameIncorrect=مسل کا نام غلط ہے
VerificationFileTagIncorrect=مسل کا ٹیگ غلط ہے
VerificationFileSizeIncorrect=مسل کا سائز غلط ہے
VerificationFileHashIncorrect=مسل کا ہیش غلط ہے
ExistingFileReadOnly2=موجود مسل تبدیل نہیں کی جا سکی کیونکہ اسے read-only نشان زد کیا گیا ہے.
ExistingFileReadOnlyRetry=&read-only خاصیت ہٹائیں اور پھر کوشش کریں
ExistingFileReadOnlyKeepExisting=&موجودہ مسل رکھیں
ErrorReadingExistingDest=موجود مسل کو پڑھنے کی کوشش کے دوران ایک نقص واقع ہوا:
FileExistsSelectAction=عمل منتخب کریں
FileExists2=مسل پہلے ہی موجود ہے.
FileExistsOverwriteExisting=&موجود مسل پر برتحریر کریں
FileExistsKeepExisting=&موجودہ مسل رکھیں
FileExistsOverwriteOrKeepAll=&اگلے تنازعات کے لئے یہ کریں
ExistingFileNewerSelectAction=عمل منتخب کریں
ExistingFileNewer2=موجودہ مسل ایک سیٹ اپ کے لیے نیا ہے جو تنصیب کی کوشش کر رہا ہے.
ExistingFileNewerOverwriteExisting=&موجود مسل پر برتحریر کریں
ExistingFileNewerKeepExisting=&موجودہ مسل رکھیں (تجویز)
ExistingFileNewerOverwriteOrKeepAll=&اگلے تنازعات کے لئے یہ کریں
ErrorChangingAttr=موجود مسل کے اوصاف تبدیل کرنے کی کوشش کے دوران نقص واقع ہوا:
ErrorCreatingTemp=مقصود ڈائریکٹری میں مسل بنانے کی کوشش کے دوران نقص واقع ہوا:
ErrorReadingSource=ماخذ مسل پڑھنے کی کوشش کے دوران نقص واقع ہوا:
ErrorCopying=مسل نقل کرنے کی کوشش کے دوران نقص واقع ہوا:
ErrorDownloading=مسل ڈاؤن لوڈ کرنے کے دوران نقص واقع ہوا:
ErrorExtracting=آرکائیو سے مسلیں نکالنے کے دوران نقص واقع ہوا:
ErrorReplacingExistingFile=موجود مسل کی جگہ بنانے کی کوشش میں ایک نقص واقع ہوا:
ErrorRestartReplace=RestartReplace ناکام:
ErrorRenamingTemp=مقصود ڈائریکٹری میں مسل کا نام تبدیل کرنے کی کوشش کے دوران نقص واقع ہوا:
ErrorRegisterServer=DLL/OCX رجسٹر نہیں کر سکا: %1
ErrorRegSvr32Failed=RegSvr32 خروج ضابطہ کے ساتھ ناکام %1۔
ErrorRegisterTypeLib=قسم لائبریری رجسٹر نہیں کر سکا: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bit
UninstallDisplayNameMark64Bit=64-bit
UninstallDisplayNameMarkAllUsers=تمام صارفین
UninstallDisplayNameMarkCurrentUser=موجودہ صارف

; *** Post-installation errors
ErrorOpeningReadme=README مسل کھولنے کی کوشش کے دوران نقص واقع ہوا.
ErrorRestartingComputer=سیٹ اپ کمپیوٹر پھر شروع نہیں کر سکا. براہ کرم اسے دستی طور پر کریں.

; *** Uninstaller messages
UninstallNotFound=مسل "%1" موجود نہیں. ناتنصیب نہیں کر سکتے.
UninstallOpenError=مسل "%1" نہیں کھولی جا سکی. ناتنصیب نہیں کر سکتے
UninstallUnsupportedVer=ناتنصیب لاگ مسل "%1" ناتنصیبکار کے اس ورژن کی طرف سے تسلیم شدہ وضع میں ہے. ناتنصیب نہیں کر سکتے۔
UninstallUnknownEntry=ایک نامعلوم اندراج (%1) ناتنصیب لاگ میں سامنا کیا گیا۔
ConfirmUninstall=کیا آپ واقعی %1 اور اس کے تمام اجزا کو مکمل طور پر ہٹانا چاہتے ہیں؟
UninstallOnlyOnWin64=یہ تنصیب صرف 64-bit Windows پر ناتنصیب کی جا سکتی ہے.
OnlyAdminCanUninstall=یہ تنصیب صرف ایک صارف کی طرف سے انتظامی استحقاق کے ساتھ نا تنصیب کی جا سکتی ہے.
UninstallStatusLabel=انتظار کریں جبکہ %1 آپ کے کمپیوٹر سے ہٹا دیا جاۓ.
UninstalledAll=%1 آپ کے کمپیوٹر سے کامیابی سے ہٹا دیا گیا.
UninstalledMost=%1 ہٹانے کا عمل مکمل ہو گیا ہے۔%n%nکچھ اجزا نہیں ہٹائے جا سکے۔ آپ انہیں خود ہٹا سکتے ہیں۔
UninstalledAndNeedsRestart=%1 کو مکمل طور پر ہٹانے کے لیے کمپیوٹر دوبارہ شروع کرنا ضروری ہے۔%n%nکیا آپ ابھی کمپیوٹر دوبارہ شروع کرنا چاہتے ہیں؟
UninstallDataCorrupted="%1" مسل خراب ہے. ناتنصیب نہیں کر سکتے۔

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=حصہ دارانہ مسل ہٹائیں?
ConfirmDeleteSharedFile2=نظام نشاندہی کرتا ہے کہ درج ذیل مشترکہ مسل کسی بھی پروگرام کے استعمال میں نہیں ہے. کیا آپ اس حصہ دارانہ مسل کو ہٹانے کے لیے ناتنصیب کرنا چاہیں گے?%n%nاگر کوئی پروگرام اب بھی اس مسل کا استعمال کر رہے ہیں اور اسے ہٹا دیا جاتا ہے، وہ پروگرام ٹھیک سے کام نہیں کر سکتے. اگر آپ کو یقین نہیں ہے، منتخب کریں نہیں. آپ کے سسٹم پر مسل چھوڑنا کسی بھی نقصان کا سبب نہیں ہوگا.
SharedFileNameLabel=مسل کا نام:
SharedFileLocationLabel=محل وقوع:
WizardUninstalling=غیر تنصیب حالت
StatusUninstalling=ناتنصیب %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=تنصیب %1.
ShutdownBlockReasonUninstallingApp=ناتنصیب %1.

[CustomMessages]
UninstallProgram=%1 کو ہٹائیں
LaunchProgram=%1 شروع کریں
ShortcutComment=FolderDock — ٹاسک بار پر فولڈرز
UpgradeWithoutElevation=موجودہ صارف کے لیے نصب ورژن کو اپ گریڈ کرنے کے لیے سیٹ اپ منتظم کے اختیارات کے بغیر چلائیں۔
UninstallerMissing=سسٹم میں رجسٹر شدہ FolderDock کی تنصیب ہٹانے کا پروگرام نہیں ملا۔
UninstallFailed=پچھلا ورژن ہٹایا نہیں جا سکا (ایگزٹ کوڈ %1)۔
UninstallTimeout=FolderDock کا پچھلا ورژن ہٹانے کا عمل مقررہ وقت میں مکمل نہیں ہوا۔
