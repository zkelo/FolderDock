; Rewritten for FolderDock using the Inno Setup catalog. See LICENSE.txt.
; Earlier translation by Mehedi Shanto.

[LangOptions]
LanguageName=বাংলা
LanguageID=$0445
LanguageCodePage=0
DialogFontName=Nirmala UI
WelcomeFontName=Nirmala UI
DialogFontSize=10

[Messages]

; *** Application titles
SetupAppTitle=সেটআপ
SetupWindowTitle=সেটআপ - %1
UninstallAppTitle=আনইনস্টল
UninstallAppFullTitle=%1 আনইনস্টল

; *** Misc. common
InformationTitle=তথ্য
ConfirmTitle=নিশ্চিত করুন
ErrorTitle=ত্রুটি

; *** SetupLdr messages
SetupLdrStartupMessage=এখন %1 ইনস্টল করা হবে। আপনি কি এগিয়ে যেতে চান?
LdrCannotCreateTemp=অস্থায়ী ফাইল তৈরি করা যায়নি। সেটআপ বন্ধ করা হয়েছে
LdrCannotExecTemp=অস্থায়ী ফোল্ডারে থাকা ফাইলটি চালানো যায়নি। সেটআপ বন্ধ করা হয়েছে
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1।%n%nত্রুটি %2: %3
SetupFileMissing=ইনস্টলেশন ফোল্ডারে %1 ফাইলটি নেই। সমস্যাটি ঠিক করুন অথবা প্রোগ্রামটির একটি নতুন কপি সংগ্রহ করুন।
SetupFileCorrupt=সেটআপের ফাইলগুলো ক্ষতিগ্রস্ত হয়েছে। প্রোগ্রামটির একটি নতুন কপি সংগ্রহ করুন।
SetupFileCorruptOrWrongVer=সেটআপের ফাইলগুলো ক্ষতিগ্রস্ত হয়েছে অথবা সেটআপের এই সংস্করণের সঙ্গে সামঞ্জস্যপূর্ণ নয়। সমস্যাটি ঠিক করুন অথবা প্রোগ্রামটির একটি নতুন কপি সংগ্রহ করুন।
InvalidParameter=কমান্ড লাইনে একটি অবৈধ প্যারামিটার দেওয়া হয়েছে:%n%n%1
SetupAlreadyRunning=সেটআপ ইতিমধ্যেই চলছে।
WindowsVersionNotSupported=আপনার কম্পিউটারে Windows-এর যে সংস্করণটি চলছে তা এই প্রোগ্রাম সমর্থন করে না।
WindowsServicePackRequired=এই প্রোগ্রামের জন্য %1 Service Pack %2 বা তার পরের কোনো সংস্করণ প্রয়োজন।
NotOnThisPlatform=এই প্রোগ্রামটি %1-এ চলবে না।
OnlyOnThisPlatform=এই প্রোগ্রামটি %1-এ চালাতে হবে।
OnlyOnTheseArchitectures=এই প্রোগ্রামটি শুধু নিচের প্রসেসর আর্কিটেকচারগুলোর জন্য তৈরি Windows সংস্করণে ইনস্টল করা যায়:%n%n%1
WinVersionTooLowError=এই প্রোগ্রামের জন্য %1 সংস্করণ %2 বা তার পরের কোনো সংস্করণ প্রয়োজন।
WinVersionTooHighError=এই প্রোগ্রামটি %1 সংস্করণ %2 বা তার পরের কোনো সংস্করণে ইনস্টল করা যায় না।
AdminPrivilegesRequired=এই প্রোগ্রামটি ইনস্টল করতে আপনাকে প্রশাসক হিসেবে সাইন ইন করতে হবে।
PowerUserPrivilegesRequired=এই প্রোগ্রামটি ইনস্টল করতে আপনাকে প্রশাসক অথবা Power Users গ্রুপের সদস্য হিসেবে সাইন ইন করতে হবে।
SetupAppRunningError=সেটআপ শনাক্ত করেছে যে %1 এখন চলছে।%n%nপ্রোগ্রামটির সব চলমান কপি বন্ধ করুন। তারপর এগিয়ে যেতে “ঠিক আছে” বা বেরিয়ে যেতে “বাতিল করুন” ক্লিক করুন।
UninstallAppRunningError=আনইনস্টলার শনাক্ত করেছে যে %1 এখন চলছে।%n%nপ্রোগ্রামটির সব চলমান কপি বন্ধ করুন। তারপর এগিয়ে যেতে “ঠিক আছে” বা বেরিয়ে যেতে “বাতিল করুন” ক্লিক করুন।

; *** Startup questions
PrivilegesRequiredOverrideTitle=ইনস্টল করার পদ্ধতি বেছে নিন
PrivilegesRequiredOverrideInstruction=ইনস্টল করার পদ্ধতি বেছে নিন
PrivilegesRequiredOverrideText1=আপনি %1 সব ব্যবহারকারীর জন্য (প্রশাসকের অধিকার প্রয়োজন) অথবা শুধু নিজের জন্য ইনস্টল করতে পারেন।
PrivilegesRequiredOverrideText2=আপনি %1 শুধু নিজের জন্য অথবা সব ব্যবহারকারীর জন্য (প্রশাসকের অধিকার প্রয়োজন) ইনস্টল করতে পারেন।
PrivilegesRequiredOverrideAllUsers=সব ব্যবহারকারীর জন্য ইনস্টল করুন (&A)
PrivilegesRequiredOverrideAllUsersRecommended=সব ব্যবহারকারীর জন্য ইনস্টল করুন (&A) (প্রস্তাবিত)
PrivilegesRequiredOverrideCurrentUser=শুধু আমার জন্য ইনস্টল করুন (&M)
PrivilegesRequiredOverrideCurrentUserRecommended=শুধু আমার জন্য ইনস্টল করুন (&M) (প্রস্তাবিত)

; *** Misc. errors
ErrorCreatingDir=সেটআপ “%1” ফোল্ডারটি তৈরি করতে পারেনি
ErrorTooManyFilesInDir=“%1” ফোল্ডারে অনেক বেশি ফাইল থাকায় সেখানে আর কোনো ফাইল তৈরি করা যায়নি

; *** Setup common messages
ExitSetupTitle=সেটআপ থেকে বেরিয়ে যান
ExitSetupMessage=সেটআপ এখনও শেষ হয়নি। এখন বেরিয়ে গেলে প্রোগ্রামটি ইনস্টল হবে না।%n%nইনস্টলেশন শেষ করতে আপনি পরে আবার সেটআপ চালাতে পারেন।%n%nসেটআপ থেকে বেরিয়ে যাবেন?
AboutSetupMenuItem=সেটআপ পরিচিতি (&A)...
AboutSetupTitle=সেটআপ পরিচিতি
AboutSetupMessage=%1 সংস্করণ %2%n%3%n%n%1-এর হোম পেজ:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< পেছনে (&B)
ButtonNext=পরবর্তী (&N) >
ButtonInstall=ইনস্টল করুন (&I)
ButtonOK=ঠিক আছে
ButtonCancel=বাতিল করুন
ButtonYes=হ্যাঁ (&Y)
ButtonYesToAll=সবগুলোর জন্য হ্যাঁ (&A)
ButtonNo=না (&N)
ButtonNoToAll=সবগুলোর জন্য না (&O)
ButtonFinish=শেষ করুন (&F)
ButtonBrowse=ব্রাউজ করুন (&B)...
ButtonWizardBrowse=ব্রাউজ করুন (&R)...
ButtonNewFolder=নতুন ফোল্ডার তৈরি করুন (&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=সেটআপের ভাষা বেছে নিন
SelectLanguageLabel=ইনস্টল করার সময় যে ভাষা ব্যবহার করতে চান তা বেছে নিন।

; *** Common wizard text
ClickNext=এগিয়ে যেতে “পরবর্তী” বা সেটআপ থেকে বেরিয়ে যেতে “বাতিল করুন” ক্লিক করুন।
BeveledLabel=
BrowseDialogTitle=ফোল্ডার খুঁজুন
BrowseDialogLabel=নিচের তালিকা থেকে একটি ফোল্ডার বেছে নিয়ে “ঠিক আছে” ক্লিক করুন।
NewFolderName=নতুন ফোল্ডার

; *** "Welcome" wizard page
WelcomeLabel1=[name] সেটআপ উইজার্ডে স্বাগতম
WelcomeLabel2=আপনার কম্পিউটারে [name/ver] ইনস্টল করা হবে।%n%nএগিয়ে যাওয়ার আগে অন্য সব অ্যাপ বন্ধ করার পরামর্শ দেওয়া হচ্ছে।

; *** "Password" wizard page
WizardPassword=পাসওয়ার্ড
PasswordLabel1=ইনস্টল করার জন্য পাসওয়ার্ড প্রয়োজন।
PasswordLabel3=পাসওয়ার্ড লিখে “পরবর্তী” ক্লিক করুন। পাসওয়ার্ডে বড় হাতের ও ছোট হাতের অক্ষর আলাদা হিসেবে গণ্য হয়।
PasswordEditLabel=পাসওয়ার্ড (&P):
IncorrectPassword=আপনার দেওয়া পাসওয়ার্ডটি সঠিক নয়। আবার চেষ্টা করুন।

; *** "License Agreement" wizard page
WizardLicense=লাইসেন্স চুক্তি
LicenseLabel=এগিয়ে যাওয়ার আগে নিচের গুরুত্বপূর্ণ তথ্য পড়ুন।
LicenseLabel3=নিচের লাইসেন্স চুক্তিটি পড়ুন। ইনস্টলেশন চালিয়ে যাওয়ার আগে আপনাকে এই চুক্তির শর্তগুলো মেনে নিতে হবে।
LicenseAccepted=আমি চুক্তির শর্তগুলো মেনে নিচ্ছি (&A)
LicenseNotAccepted=আমি চুক্তির শর্তগুলো মেনে নিচ্ছি না (&D)

; *** "Information" wizard pages
WizardInfoBefore=তথ্য
InfoBeforeLabel=এগিয়ে যাওয়ার আগে নিচের গুরুত্বপূর্ণ তথ্য পড়ুন।
InfoBeforeClickLabel=সেটআপ চালিয়ে যেতে প্রস্তুত হলে “পরবর্তী” ক্লিক করুন।
WizardInfoAfter=তথ্য
InfoAfterLabel=এগিয়ে যাওয়ার আগে নিচের গুরুত্বপূর্ণ তথ্য পড়ুন।
InfoAfterClickLabel=সেটআপ চালিয়ে যেতে প্রস্তুত হলে “পরবর্তী” ক্লিক করুন।

; *** "User Information" wizard page
WizardUserInfo=ব্যবহারকারীর তথ্য
UserInfoDesc=আপনার তথ্য লিখুন।
UserInfoName=ব্যবহারকারীর নাম (&U):
UserInfoOrg=প্রতিষ্ঠান (&O):
UserInfoSerial=সিরিয়াল নম্বর (&S):
UserInfoNameRequired=আপনাকে একটি নাম লিখতে হবে।

; *** "Select Destination Location" wizard page
WizardSelectDir=ইনস্টল করার স্থান বেছে নিন
SelectDirDesc=[name] কোথায় ইনস্টল করতে চান?
SelectDirLabel3=সেটআপ নিচের ফোল্ডারে [name] ইনস্টল করবে।
SelectDirBrowseLabel=এগিয়ে যেতে “পরবর্তী” ক্লিক করুন। অন্য ফোল্ডার বেছে নিতে চাইলে “ব্রাউজ করুন” ক্লিক করুন।
DiskSpaceGBLabel=ডিস্কে অন্তত [gb] GB খালি জায়গা প্রয়োজন।
DiskSpaceMBLabel=ডিস্কে অন্তত [mb] MB খালি জায়গা প্রয়োজন।
CannotInstallToNetworkDrive=নেটওয়ার্ক ড্রাইভে ইনস্টল করা যায় না।
CannotInstallToUNCPath=UNC পাথে ইনস্টল করা যায় না।
InvalidPath=ড্রাইভের অক্ষরসহ সম্পূর্ণ পাথ লিখুন, যেমন:%n%nC:\APP%n%nঅথবা এই ফরম্যাটে একটি UNC পাথ লিখুন:%n%n\\server\share
InvalidDrive=আপনার বেছে নেওয়া ড্রাইভ বা UNC শেয়ারটি নেই অথবা সেটি অ্যাক্সেস করা যাচ্ছে না। অন্য একটি বেছে নিন।
DiskSpaceWarningTitle=ডিস্কে পর্যাপ্ত জায়গা নেই
DiskSpaceWarning=ইনস্টল করতে অন্তত %1 KB খালি জায়গা প্রয়োজন, কিন্তু নির্বাচিত ড্রাইভে মাত্র %2 KB খালি আছে।%n%nতারপরও কি এগিয়ে যেতে চান?
DirNameTooLong=ফোল্ডারের নাম বা পাথ অনেক বেশি লম্বা।
InvalidDirName=ফোল্ডারের নামটি বৈধ নয়।
BadDirName32=ফোল্ডারের নামে নিচের কোনো অক্ষর বা চিহ্ন ব্যবহার করা যাবে না:%n%n%1
DirExistsTitle=ফোল্ডারটি আগে থেকেই আছে
DirExists=নিচের ফোল্ডারটি আগে থেকেই আছে:%n%n%1%n%nতারপরও কি এই ফোল্ডারেই ইনস্টল করতে চান?
DirDoesntExistTitle=ফোল্ডারটি নেই
DirDoesntExist=নিচের ফোল্ডারটি নেই:%n%n%1%n%nআপনি কি ফোল্ডারটি তৈরি করতে চান?

; *** "Select Components" wizard page
WizardSelectComponents=উপাদান বেছে নিন
SelectComponentsDesc=কোন কোন উপাদান ইনস্টল করতে চান?
SelectComponentsLabel2=যেসব উপাদান ইনস্টল করতে চান সেগুলো নির্বাচন করুন। বাকিগুলোর পাশ থেকে টিক চিহ্ন সরিয়ে দিন। এগিয়ে যেতে প্রস্তুত হলে “পরবর্তী” ক্লিক করুন।
FullInstallation=সম্পূর্ণ ইনস্টলেশন
CompactInstallation=সীমিত ইনস্টলেশন
CustomInstallation=নিজের পছন্দমতো ইনস্টলেশন
NoUninstallWarningTitle=উপাদানগুলো আগে থেকেই আছে
NoUninstallWarning=সেটআপ শনাক্ত করেছে যে আপনার কম্পিউটারে নিচের উপাদানগুলো আগেই ইনস্টল করা হয়েছে:%n%n%1%n%nএগুলোর পাশ থেকে টিক চিহ্ন সরিয়ে দিলে এগুলো আনইনস্টল হবে না।%n%nতারপরও কি এগিয়ে যেতে চান?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=নির্বাচিত উপাদানগুলোর জন্য ডিস্কে অন্তত [gb] GB জায়গা প্রয়োজন।
ComponentsDiskSpaceMBLabel=নির্বাচিত উপাদানগুলোর জন্য ডিস্কে অন্তত [mb] MB জায়গা প্রয়োজন।

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=অতিরিক্ত কাজ বেছে নিন
SelectTasksDesc=আর কোন কোন কাজ করতে চান?
SelectTasksLabel2=[name] ইনস্টল করার সময় সেটআপ আর কোন কাজগুলো করবে তা বেছে নিন। তারপর “পরবর্তী” ক্লিক করুন।

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=স্টার্ট মেনুর ফোল্ডার বেছে নিন
SelectStartMenuFolderDesc=প্রোগ্রামের শর্টকাটগুলো কোথায় রাখতে চান?
SelectStartMenuFolderLabel3=সেটআপ স্টার্ট মেনুর নিচের ফোল্ডারে প্রোগ্রামের শর্টকাটগুলো তৈরি করবে।
SelectStartMenuFolderBrowseLabel=এগিয়ে যেতে “পরবর্তী” ক্লিক করুন। অন্য ফোল্ডার বেছে নিতে চাইলে “ব্রাউজ করুন” ক্লিক করুন।
MustEnterGroupName=আপনাকে একটি ফোল্ডারের নাম লিখতে হবে।
GroupNameTooLong=ফোল্ডারের নাম বা পাথ অনেক বেশি লম্বা।
InvalidGroupName=ফোল্ডারের নামটি বৈধ নয়।
BadGroupName=ফোল্ডারের নামে নিচের কোনো অক্ষর বা চিহ্ন ব্যবহার করা যাবে না:%n%n%1
NoProgramGroupCheck2=স্টার্ট মেনুতে ফোল্ডার তৈরি করবেন না (&D)

; *** "Ready to Install" wizard page
WizardReady=ইনস্টল করার জন্য প্রস্তুত
ReadyLabel1=সেটআপ এখন আপনার কম্পিউটারে [name] ইনস্টল করতে প্রস্তুত।
ReadyLabel2a=ইনস্টলেশন চালিয়ে যেতে “ইনস্টল করুন” ক্লিক করুন। কোনো সেটিং আবার দেখতে বা পরিবর্তন করতে চাইলে “পেছনে” ক্লিক করুন।
ReadyLabel2b=ইনস্টলেশন চালিয়ে যেতে “ইনস্টল করুন” ক্লিক করুন।
ReadyMemoUserInfo=ব্যবহারকারীর তথ্য:
ReadyMemoDir=ইনস্টল করার স্থান:
ReadyMemoType=ইনস্টলেশনের ধরন:
ReadyMemoComponents=নির্বাচিত উপাদান:
ReadyMemoGroup=স্টার্ট মেনুর ফোল্ডার:
ReadyMemoTasks=অতিরিক্ত কাজ:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=ফাইল ডাউনলোড হচ্ছে...
ButtonStopDownload=ডাউনলোড বন্ধ করুন (&S)
StopDownload=আপনি কি সত্যিই ডাউনলোড বন্ধ করতে চান?
ErrorDownloadAborted=ডাউনলোড বন্ধ করা হয়েছে
ErrorDownloadFailed=ডাউনলোড করা যায়নি: %1 %2
ErrorDownloadSizeFailed=ফাইলের আকার জানা যায়নি: %1 %2
ErrorProgress=অগ্রগতির তথ্য সঠিক নয়: %1 / %2
ErrorFileSize=ফাইলের আকার সঠিক নয়: প্রত্যাশিত %1, পাওয়া গেছে %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=ফাইল এক্সট্র্যাক্ট করা হচ্ছে...
ButtonStopExtraction=এক্সট্র্যাক্ট করা বন্ধ করুন (&S)
StopExtraction=আপনি কি সত্যিই ফাইল এক্সট্র্যাক্ট করা বন্ধ করতে চান?
ErrorExtractionAborted=এক্সট্র্যাক্ট করা বন্ধ হয়েছে
ErrorExtractionFailed=এক্সট্র্যাক্ট করা যায়নি: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=পাসওয়ার্ড ভুল
ArchiveIsCorrupted=আর্কাইভটি ক্ষতিগ্রস্ত হয়েছে
ArchiveUnsupportedFormat=আর্কাইভের এই ফরম্যাট সমর্থিত নয়

; *** "Preparing to Install" wizard page
WizardPreparing=ইনস্টল করার প্রস্তুতি চলছে
PreparingDesc=সেটআপ আপনার কম্পিউটারে [name] ইনস্টল করার প্রস্তুতি নিচ্ছে।
PreviousInstallNotCompleted=আগের একটি প্রোগ্রাম ইনস্টল বা আনইনস্টল করা শেষ হয়নি। সেই কাজ শেষ করতে আপনাকে কম্পিউটার আবার চালু করতে হবে।%n%nকম্পিউটার আবার চালু হলে [name] ইনস্টল করা শেষ করতে আবার সেটআপ চালান।
CannotContinue=সেটআপ চালিয়ে যাওয়া যাচ্ছে না। বেরিয়ে যেতে “বাতিল করুন” ক্লিক করুন।
ApplicationsFound=সেটআপকে যেসব ফাইল আপডেট করতে হবে সেগুলো নিচের অ্যাপগুলো ব্যবহার করছে। অ্যাপগুলো স্বয়ংক্রিয়ভাবে বন্ধ করার অনুমতি সেটআপকে দেওয়ার পরামর্শ দেওয়া হচ্ছে।
ApplicationsFound2=সেটআপকে যেসব ফাইল আপডেট করতে হবে সেগুলো নিচের অ্যাপগুলো ব্যবহার করছে। অ্যাপগুলো স্বয়ংক্রিয়ভাবে বন্ধ করার অনুমতি সেটআপকে দেওয়ার পরামর্শ দেওয়া হচ্ছে। ইনস্টল করা শেষ হলে সেটআপ অ্যাপগুলো আবার চালু করার চেষ্টা করবে।
CloseApplications=অ্যাপগুলো স্বয়ংক্রিয়ভাবে বন্ধ করুন (&A)
DontCloseApplications=অ্যাপগুলো বন্ধ করবেন না (&D)
ErrorCloseApplications=সেটআপ সব অ্যাপ স্বয়ংক্রিয়ভাবে বন্ধ করতে পারেনি। সেটআপকে যেসব ফাইল আপডেট করতে হবে, সেগুলো ব্যবহার করছে এমন সব অ্যাপ বন্ধ করে তারপর এগিয়ে যাওয়ার পরামর্শ দেওয়া হচ্ছে।
PrepareToInstallNeedsRestart=সেটআপের জন্য কম্পিউটার আবার চালু করতে হবে। কম্পিউটার আবার চালু হলে [name] ইনস্টল করা শেষ করতে আবার সেটআপ চালান।%n%nআপনি কি এখনই কম্পিউটার আবার চালু করতে চান?

; *** "Installing" wizard page
WizardInstalling=ইনস্টল হচ্ছে
InstallingLabel=আপনার কম্পিউটারে [name] ইনস্টল করা হচ্ছে। অনুগ্রহ করে অপেক্ষা করুন।

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] সেটআপ উইজার্ডের শেষ ধাপ
FinishedLabelNoIcons=আপনার কম্পিউটারে [name] ইনস্টল করা হয়েছে।
FinishedLabel=আপনার কম্পিউটারে [name] ইনস্টল করা হয়েছে। তৈরি করা শর্টকাটগুলো থেকে অ্যাপটি চালু করতে পারেন।
ClickFinish=সেটআপ থেকে বেরিয়ে যেতে “শেষ করুন” ক্লিক করুন।
FinishedRestartLabel=[name] ইনস্টল করা শেষ করতে কম্পিউটার আবার চালু করতে হবে। আপনি কি এখনই তা করতে চান?
FinishedRestartMessage=[name] ইনস্টল করা শেষ করতে কম্পিউটার আবার চালু করতে হবে।%n%nআপনি কি এখনই তা করতে চান?
ShowReadmeCheck=হ্যাঁ, আমি README ফাইলটি দেখতে চাই
YesRadio=হ্যাঁ, এখনই কম্পিউটার আবার চালু করুন (&Y)
NoRadio=না, আমি পরে কম্পিউটার আবার চালু করব (&N)
RunEntryExec=%1 চালান
RunEntryShellExec=%1 দেখুন

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=সেটআপের জন্য পরবর্তী ডিস্কটি প্রয়োজন
SelectDiskLabel2=ডিস্ক %1 ঢুকিয়ে “ঠিক আছে” ক্লিক করুন।%n%nএই ডিস্কের ফাইলগুলো নিচে দেখানো ফোল্ডারের বদলে অন্য কোনো ফোল্ডারে থাকলে সঠিক পাথ লিখুন অথবা “ব্রাউজ করুন” ক্লিক করুন।
PathLabel=পাথ (&P):
FileNotInDir2=“%1” ফাইলটি “%2”-এ পাওয়া যায়নি। সঠিক ডিস্ক ঢোকান বা অন্য ফোল্ডার বেছে নিন।
SelectDirectoryLabel=পরবর্তী ডিস্কের অবস্থান উল্লেখ করুন।

; *** Installation phase messages
SetupAborted=সেটআপ শেষ হয়নি।%n%nসমস্যাটি ঠিক করে আবার সেটআপ চালান।
AbortRetryIgnoreSelectAction=কী করবেন বেছে নিন
AbortRetryIgnoreRetry=আবার চেষ্টা করুন (&T)
AbortRetryIgnoreIgnore=ত্রুটি উপেক্ষা করে এগিয়ে যান (&I)
AbortRetryIgnoreCancel=ইনস্টলেশন বাতিল করুন
RetryCancelSelectAction=কী করবেন বেছে নিন
RetryCancelRetry=আবার চেষ্টা করুন (&T)
RetryCancelCancel=বাতিল করুন

; *** Installation status messages
StatusClosingApplications=অ্যাপ বন্ধ করা হচ্ছে...
StatusCreateDirs=ফোল্ডার তৈরি হচ্ছে...
StatusExtractFiles=ফাইল এক্সট্র্যাক্ট করা হচ্ছে...
StatusDownloadFiles=ফাইল ডাউনলোড হচ্ছে...
StatusCreateIcons=শর্টকাট তৈরি হচ্ছে...
StatusCreateIniEntries=INI এন্ট্রি তৈরি হচ্ছে...
StatusCreateRegistryEntries=রেজিস্ট্রি এন্ট্রি তৈরি হচ্ছে...
StatusRegisterFiles=ফাইল নিবন্ধন করা হচ্ছে...
StatusSavingUninstall=আনইনস্টল করার তথ্য সংরক্ষণ করা হচ্ছে...
StatusRunProgram=ইনস্টলেশন শেষ হচ্ছে...
StatusRestartingApplications=অ্যাপগুলো আবার চালু করা হচ্ছে...
StatusRollback=পরিবর্তনগুলো পূর্বাবস্থায় ফেরানো হচ্ছে...

; *** Misc. errors
ErrorInternal2=অভ্যন্তরীণ ত্রুটি: %1
ErrorFunctionFailedNoCode=%1 ব্যর্থ হয়েছে
ErrorFunctionFailed=%1 ব্যর্থ হয়েছে, কোড %2
ErrorFunctionFailedWithMessage=%1 ব্যর্থ হয়েছে, কোড %2।%n%3
ErrorExecutingProgram=ফাইলটি চালানো যায়নি:%n%1

; *** Registry errors
ErrorRegOpenKey=রেজিস্ট্রি কী খোলার সময় ত্রুটি হয়েছে:%n%1\%2
ErrorRegCreateKey=রেজিস্ট্রি কী তৈরি করার সময় ত্রুটি হয়েছে:%n%1\%2
ErrorRegWriteKey=রেজিস্ট্রি কীতে লেখার সময় ত্রুটি হয়েছে:%n%1\%2

; *** INI errors
ErrorIniEntry=“%1” ফাইলে INI এন্ট্রি তৈরি করার সময় ত্রুটি হয়েছে।

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=এই ফাইলটি এড়িয়ে যান (&S) (প্রস্তাবিত নয়)
FileAbortRetryIgnoreIgnoreNotRecommended=ত্রুটি উপেক্ষা করে এগিয়ে যান (&I) (প্রস্তাবিত নয়)
SourceIsCorrupted=উৎস ফাইলটি ক্ষতিগ্রস্ত হয়েছে
SourceDoesntExist=“%1” নামের উৎস ফাইলটি নেই
SourceVerificationFailed=উৎস ফাইলটি যাচাই করা যায়নি: %1
VerificationSignatureDoesntExist=“%1” নামের স্বাক্ষর ফাইলটি নেই
VerificationSignatureInvalid=“%1” নামের স্বাক্ষর ফাইলটি বৈধ নয়
VerificationKeyNotFound=“%1” নামের স্বাক্ষর ফাইলটি একটি অজানা কী ব্যবহার করে
VerificationFileNameIncorrect=ফাইলের নাম সঠিক নয়
VerificationFileTagIncorrect=ফাইলের ট্যাগ সঠিক নয়
VerificationFileSizeIncorrect=ফাইলের আকার সঠিক নয়
VerificationFileHashIncorrect=ফাইলের হ্যাশ সঠিক নয়
ExistingFileReadOnly2=আগের ফাইলটি শুধু পড়ার জন্য চিহ্নিত থাকায় সেটি প্রতিস্থাপন করা যায়নি।
ExistingFileReadOnlyRetry=শুধু পড়ার বিধিনিষেধ সরিয়ে আবার চেষ্টা করুন (&R)
ExistingFileReadOnlyKeepExisting=আগের ফাইলটি রেখে দিন (&K)
ErrorReadingExistingDest=আগের ফাইলটি পড়ার সময় ত্রুটি হয়েছে:
FileExistsSelectAction=কী করবেন বেছে নিন
FileExists2=ফাইলটি আগে থেকেই আছে।
FileExistsOverwriteExisting=আগের ফাইলটি প্রতিস্থাপন করুন (&O)
FileExistsKeepExisting=আগের ফাইলটি রেখে দিন (&K)
FileExistsOverwriteOrKeepAll=এরপর একই সমস্যা হলে এই সিদ্ধান্ত প্রয়োগ করুন (&D)
ExistingFileNewerSelectAction=কী করবেন বেছে নিন
ExistingFileNewer2=সেটআপ যে ফাইলটি ইনস্টল করার চেষ্টা করছে তার চেয়ে কম্পিউটারে থাকা ফাইলটি নতুন।
ExistingFileNewerOverwriteExisting=কম্পিউটারে থাকা ফাইলটি প্রতিস্থাপন করুন (&O)
ExistingFileNewerKeepExisting=কম্পিউটারে থাকা ফাইলটি রেখে দিন (&K) (প্রস্তাবিত)
ExistingFileNewerOverwriteOrKeepAll=এরপর একই সমস্যা হলে এই সিদ্ধান্ত প্রয়োগ করুন (&D)
ErrorChangingAttr=আগের ফাইলের বৈশিষ্ট্য পরিবর্তন করার সময় ত্রুটি হয়েছে:
ErrorCreatingTemp=গন্তব্য ফোল্ডারে ফাইল তৈরি করার সময় ত্রুটি হয়েছে:
ErrorReadingSource=উৎস ফাইলটি পড়ার সময় ত্রুটি হয়েছে:
ErrorCopying=ফাইল কপি করার সময় ত্রুটি হয়েছে:
ErrorDownloading=ফাইল ডাউনলোড করার সময় ত্রুটি হয়েছে:
ErrorExtracting=আর্কাইভ এক্সট্র্যাক্ট করার সময় ত্রুটি হয়েছে:
ErrorReplacingExistingFile=আগের ফাইলটি প্রতিস্থাপন করার সময় ত্রুটি হয়েছে:
ErrorRestartReplace=RestartReplace ব্যর্থ হয়েছে:
ErrorRenamingTemp=গন্তব্য ফোল্ডারে ফাইলের নাম পরিবর্তন করার সময় ত্রুটি হয়েছে:
ErrorRegisterServer=DLL/OCX নিবন্ধন করা যায়নি: %1
ErrorRegSvr32Failed=RegSvr32 ব্যর্থ হয়েছে, প্রস্থান কোড %1
ErrorRegisterTypeLib=টাইপ লাইব্রেরি নিবন্ধন করা যায়নি: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-বিট
UninstallDisplayNameMark64Bit=64-বিট
UninstallDisplayNameMarkAllUsers=সব ব্যবহারকারী
UninstallDisplayNameMarkCurrentUser=বর্তমান ব্যবহারকারী

; *** Post-installation errors
ErrorOpeningReadme=README ফাইলটি খোলার সময় ত্রুটি হয়েছে।
ErrorRestartingComputer=সেটআপ কম্পিউটারটি আবার চালু করতে পারেনি। অনুগ্রহ করে নিজে কম্পিউটারটি আবার চালু করুন।

; *** Uninstaller messages
UninstallNotFound=“%1” ফাইলটি নেই। আনইনস্টল করা যাচ্ছে না।
UninstallOpenError=“%1” ফাইলটি খোলা যায়নি। আনইনস্টল করা যাচ্ছে না
UninstallUnsupportedVer=আনইনস্টলারের এই সংস্করণটি “%1” আনইনস্টল লগ ফাইলের ফরম্যাট চিনতে পারেনি। আনইনস্টল করা যাচ্ছে না
UninstallUnknownEntry=আনইনস্টল লগে একটি অজানা এন্ট্রি (%1) পাওয়া গেছে
ConfirmUninstall=আপনি কি সত্যিই %1 এবং এর সব উপাদান সম্পূর্ণভাবে সরিয়ে ফেলতে চান?
UninstallOnlyOnWin64=শুধু 64-বিট Windows-এ এই প্রোগ্রামটি আনইনস্টল করা যায়।
OnlyAdminCanUninstall=শুধু প্রশাসকের অধিকার আছে এমন ব্যবহারকারীরাই এই প্রোগ্রামটি আনইনস্টল করতে পারেন।
UninstallStatusLabel=আপনার কম্পিউটার থেকে %1 সরানো হচ্ছে। অনুগ্রহ করে অপেক্ষা করুন।
UninstalledAll=আপনার কম্পিউটার থেকে %1 সফলভাবে সরানো হয়েছে।
UninstalledMost=%1 আনইনস্টল করা শেষ হয়েছে।%n%nকিছু উপাদান সরানো যায়নি। আপনি নিজে সেগুলো সরিয়ে ফেলতে পারেন।
UninstalledAndNeedsRestart=%1 আনইনস্টল করা শেষ করতে কম্পিউটার আবার চালু করতে হবে।%n%nআপনি কি এখনই তা করতে চান?
UninstallDataCorrupted=“%1” ফাইলটি ক্ষতিগ্রস্ত হয়েছে। আনইনস্টল করা যাচ্ছে না

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=শেয়ার করা ফাইলটি সরাবেন?
ConfirmDeleteSharedFile2=সিস্টেমের তথ্য অনুযায়ী, নিচের শেয়ার করা ফাইলটি এখন আর কোনো প্রোগ্রাম ব্যবহার করছে না। আপনি কি চান আনইনস্টলার এই ফাইলটি সরিয়ে ফেলুক?%n%nকোনো প্রোগ্রাম এখনও ফাইলটি ব্যবহার করলে সেটি সরিয়ে ফেলার পর ওই প্রোগ্রাম ঠিকমতো কাজ না-ও করতে পারে। নিশ্চিত না হলে “না” বেছে নিন। ফাইলটি কম্পিউটারে রেখে দিলে ক্ষতি হবে না।
SharedFileNameLabel=ফাইলের নাম:
SharedFileLocationLabel=অবস্থান:
WizardUninstalling=আনইনস্টলের অগ্রগতি
StatusUninstalling=%1 আনইনস্টল হচ্ছে...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 ইনস্টল হচ্ছে।
ShutdownBlockReasonUninstallingApp=%1 আনইনস্টল হচ্ছে।

[CustomMessages]
NameAndVersion=%1 সংস্করণ %2
AdditionalIcons=অতিরিক্ত শর্টকাট:
CreateDesktopIcon=ডেস্কটপে একটি শর্টকাট তৈরি করুন (&D)
CreateQuickLaunchIcon=কুইক লঞ্চে একটি শর্টকাট তৈরি করুন (&Q)
ProgramOnTheWeb=ওয়েবে %1
UninstallProgram=%1 আনইনস্টল করুন
LaunchProgram=%1 চালু করুন
AssocFileExtension=%1-কে %2 ফাইল এক্সটেনশনের সঙ্গে যুক্ত করুন (&A)
AssocingFileExtension=%1-কে %2 ফাইল এক্সটেনশনের সঙ্গে যুক্ত করা হচ্ছে...
AutoStartProgramGroupDescription=স্টার্টআপ:
AutoStartProgram=স্বয়ংক্রিয়ভাবে %1 চালু করুন
AddonHostProgramNotFound=আপনার বেছে নেওয়া ফোল্ডারে %1 পাওয়া যায়নি।%n%nতারপরও কি এগিয়ে যেতে চান?
ShortcutComment=FolderDock — টাস্কবারে ফোল্ডার
UpgradeWithoutElevation=বর্তমান ব্যবহারকারীর জন্য ইনস্টল করা সংস্করণ আপগ্রেড করতে প্রশাসকের অধিকার ছাড়া সেটআপ চালান।
UninstallerMissing=FolderDock-এর নিবন্ধিত আনইনস্টলারটি খুঁজে পাওয়া যায়নি।
UninstallFailed=আগের সংস্করণটি সরানো যায়নি (প্রস্থান কোড %1)।
UninstallTimeout=নির্ধারিত সময়ের মধ্যে FolderDock-এর আগের সংস্করণটি আনইনস্টল করা যায়নি।
