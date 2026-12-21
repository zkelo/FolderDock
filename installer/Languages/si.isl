; Rewritten for FolderDock using the Inno Setup catalog. See LICENSE.txt.
; Earlier translation by Asanka Sovis.

[LangOptions]
LanguageName=සිංහල
LanguageID=$045B
LanguageCodePage=0
DialogFontName=Nirmala UI
WelcomeFontName=Nirmala UI
DialogFontSize=10

[Messages]

; *** Application titles
SetupAppTitle=ස්ථාපනය
SetupWindowTitle=ස්ථාපනය - %1
UninstallAppTitle=අස්ථාපනය
UninstallAppFullTitle=%1 අස්ථාපනය

; *** Misc. common
InformationTitle=තොරතුරු
ConfirmTitle=තහවුරු කරන්න
ErrorTitle=දෝෂයකි

; *** SetupLdr messages
SetupLdrStartupMessage=මෙයින් %1 ස්ථාපනය කෙරේ. ඉදිරියට යන්නද?
LdrCannotCreateTemp=තාවකාලික ගොනුවක් සෑදිය නොහැකි විය. ස්ථාපනය නතර විය
LdrCannotExecTemp=තාවකාලික ෆෝල්ඩරයේ ඇති ගොනුවක් ධාවනය කළ නොහැකි විය. ස්ථාපනය නතර විය
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nදෝෂය %2: %3
SetupFileMissing=ස්ථාපන ෆෝල්ඩරයේ %1 ගොනුව නොමැත. ගැටලුව විසඳන්න හෝ වැඩසටහනේ අලුත් පිටපතක් ලබාගන්න.
SetupFileCorrupt=ස්ථාපන ගොනුවලට හානි වී ඇත. වැඩසටහනේ අලුත් පිටපතක් ලබාගන්න.
SetupFileCorruptOrWrongVer=ස්ථාපන ගොනුවලට හානි වී ඇත හෝ ඒවා ස්ථාපකයේ මෙම අනුවාදයට නොගැළපේ. ගැටලුව විසඳන්න හෝ වැඩසටහනේ අලුත් පිටපතක් ලබාගන්න.
InvalidParameter=විධාන රේඛාවෙන් වලංගු නොවන පරාමිතියක් ලබා දී ඇත:%n%n%1
SetupAlreadyRunning=ස්ථාපකය දැනටමත් ධාවනය වේ.
WindowsVersionNotSupported=මෙම වැඩසටහන ඔබේ පරිගණකයේ ධාවනය වන Windows අනුවාදයට සහාය නොදක්වයි.
WindowsServicePackRequired=මෙම වැඩසටහනට %1 Service Pack %2 හෝ ඊට පසු අනුවාදයක් අවශ්‍යයි.
NotOnThisPlatform=මෙම වැඩසටහන %1 මත ධාවනය කළ නොහැක.
OnlyOnThisPlatform=මෙම වැඩසටහන %1 මත ධාවනය කළ යුතුය.
OnlyOnTheseArchitectures=මෙම වැඩසටහන ස්ථාපනය කළ හැක්කේ පහත දැක්වෙන ප්‍රොසෙසර වර්ග සඳහා නිර්මාණය කළ Windows අනුවාදවල පමණි:%n%n%1
WinVersionTooLowError=මෙම වැඩසටහනට %1 හි %2 අනුවාදය හෝ ඊට පසු අනුවාදයක් අවශ්‍යයි.
WinVersionTooHighError=මෙම වැඩසටහන %1 හි %2 අනුවාදයේ හෝ ඊට පසු අනුවාදවල ස්ථාපනය කළ නොහැක.
AdminPrivilegesRequired=මෙම වැඩසටහන ස්ථාපනය කිරීමට ඔබ පරිපාලකයකු ලෙස පුරනය වී සිටිය යුතුය.
PowerUserPrivilegesRequired=මෙම වැඩසටහන ස්ථාපනය කිරීමට ඔබ පරිපාලකයකු හෝ Power Users කණ්ඩායමේ සාමාජිකයකු ලෙස පුරනය වී සිටිය යුතුය.
SetupAppRunningError=%1 දැනට ධාවනය වන බව ස්ථාපකය හඳුනාගෙන ඇත.%n%nඑහි ධාවනය වන සියලු පිටපත් වසන්න. ඉන්පසු ඉදිරියට යාමට “හරි” හෝ පිටවීමට “අවලංගු කරන්න” ක්ලික් කරන්න.
UninstallAppRunningError=%1 දැනට ධාවනය වන බව අස්ථාපකය හඳුනාගෙන ඇත.%n%nඑහි ධාවනය වන සියලු පිටපත් වසන්න. ඉන්පසු ඉදිරියට යාමට “හරි” හෝ පිටවීමට “අවලංගු කරන්න” ක්ලික් කරන්න.

; *** Startup questions
PrivilegesRequiredOverrideTitle=ස්ථාපනය කරන ආකාරය තෝරන්න
PrivilegesRequiredOverrideInstruction=ස්ථාපන ආකාරය තෝරන්න
PrivilegesRequiredOverrideText1=%1 සියලුම පරිශීලකයන් සඳහා (පරිපාලක වරප්‍රසාද අවශ්‍යයි) හෝ ඔබ සඳහා පමණක් ස්ථාපනය කළ හැකිය.
PrivilegesRequiredOverrideText2=%1 ඔබ සඳහා පමණක් හෝ සියලුම පරිශීලකයන් සඳහා (පරිපාලක වරප්‍රසාද අවශ්‍යයි) ස්ථාපනය කළ හැකිය.
PrivilegesRequiredOverrideAllUsers=සියලුම පරිශීලකයන් සඳහා ස්ථාපනය කරන්න (&A)
PrivilegesRequiredOverrideAllUsersRecommended=සියලුම පරිශීලකයන් සඳහා ස්ථාපනය කරන්න (&A) (නිර්දේශිතයි)
PrivilegesRequiredOverrideCurrentUser=මා සඳහා පමණක් ස්ථාපනය කරන්න (&M)
PrivilegesRequiredOverrideCurrentUserRecommended=මා සඳහා පමණක් ස්ථාපනය කරන්න (&M) (නිර්දේශිතයි)

; *** Misc. errors
ErrorCreatingDir=ස්ථාපකයට “%1” ෆෝල්ඩරය සෑදිය නොහැකි විය
ErrorTooManyFilesInDir=“%1” ෆෝල්ඩරයේ ගොනු ඕනෑවට වඩා ඇති බැවින් එහි අලුත් ගොනුවක් සෑදිය නොහැකි විය

; *** Setup common messages
ExitSetupTitle=ස්ථාපකයෙන් පිටවීම
ExitSetupMessage=ස්ථාපනය අවසන් වී නැත. ඔබ දැන් පිටවුවහොත් වැඩසටහන ස්ථාපනය නොවේ.%n%nස්ථාපනය අවසන් කිරීමට ඔබට පසුව ස්ථාපකය නැවත ධාවනය කළ හැකිය.%n%nස්ථාපකයෙන් පිටවන්නද?
AboutSetupMenuItem=ස්ථාපකය ගැන (&A)...
AboutSetupTitle=ස්ථාපකය ගැන
AboutSetupMessage=%1 අනුවාදය %2%n%3%n%n%1 මුල් පිටුව:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< ආපසු (&B)
ButtonNext=ඊළඟ (&N) >
ButtonInstall=ස්ථාපනය කරන්න (&I)
ButtonOK=හරි
ButtonCancel=අවලංගු කරන්න
ButtonYes=ඔව් (&Y)
ButtonYesToAll=සියල්ලටම ඔව් (&A)
ButtonNo=නැහැ (&N)
ButtonNoToAll=සියල්ලටම නැහැ (&O)
ButtonFinish=අවසන් කරන්න (&F)
ButtonBrowse=පිරික්සන්න (&B)...
ButtonWizardBrowse=පිරික්සන්න (&R)...
ButtonNewFolder=නව ෆෝල්ඩරයක් සාදන්න (&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=ස්ථාපකයේ භාෂාව තෝරන්න
SelectLanguageLabel=ස්ථාපනයේදී භාවිත කිරීමට අවශ්‍ය භාෂාව තෝරන්න.

; *** Common wizard text
ClickNext=ඉදිරියට යාමට “ඊළඟ” හෝ ස්ථාපකයෙන් පිටවීමට “අවලංගු කරන්න” ක්ලික් කරන්න.
BeveledLabel=
BrowseDialogTitle=ෆෝල්ඩරයක් සඳහා පිරික්සන්න
BrowseDialogLabel=පහත ලැයිස්තුවෙන් ෆෝල්ඩරයක් තෝරා “හරි” ක්ලික් කරන්න.
NewFolderName=නව ෆෝල්ඩරය

; *** "Welcome" wizard page
WelcomeLabel1=[name] ස්ථාපන සහායකය වෙත සාදරයෙන් පිළිගනිමු
WelcomeLabel2=මෙයින් ඔබේ පරිගණකයේ [name/ver] ස්ථාපනය කෙරේ.%n%nඉදිරියට යාමට පෙර අනෙකුත් සියලු යෙදුම් වසා දැමීම නිර්දේශ කෙරේ.

; *** "Password" wizard page
WizardPassword=මුරපදය
PasswordLabel1=මෙම ස්ථාපනය මුරපදයකින් ආරක්ෂා කර ඇත.
PasswordLabel3=මුරපදය ඇතුළත් කර ඉදිරියට යාමට “ඊළඟ” ක්ලික් කරන්න. මුරපදවල කැපිටල් සහ සිම්පල් අකුරු වෙන වෙනම සැලකේ.
PasswordEditLabel=මුරපදය (&P):
IncorrectPassword=ඔබ ඇතුළත් කළ මුරපදය වැරදියි. නැවත උත්සාහ කරන්න.

; *** "License Agreement" wizard page
WizardLicense=බලපත්‍ර ගිවිසුම
LicenseLabel=ඉදිරියට යාමට පෙර පහත වැදගත් තොරතුරු කියවන්න.
LicenseLabel3=පහත බලපත්‍ර ගිවිසුම කියවන්න. ස්ථාපනය ඉදිරියට ගෙන යාමට පෙර ඔබ මෙම ගිවිසුමේ කොන්දේසි පිළිගත යුතුය.
LicenseAccepted=මම ගිවිසුම පිළිගනිමි (&A)
LicenseNotAccepted=මම ගිවිසුම පිළිනොගනිමි (&D)

; *** "Information" wizard pages
WizardInfoBefore=තොරතුරු
InfoBeforeLabel=ඉදිරියට යාමට පෙර පහත වැදගත් තොරතුරු කියවන්න.
InfoBeforeClickLabel=ස්ථාපනය ඉදිරියට ගෙන යාමට සූදානම් වූ විට “ඊළඟ” ක්ලික් කරන්න.
WizardInfoAfter=තොරතුරු
InfoAfterLabel=ඉදිරියට යාමට පෙර පහත වැදගත් තොරතුරු කියවන්න.
InfoAfterClickLabel=ස්ථාපනය ඉදිරියට ගෙන යාමට සූදානම් වූ විට “ඊළඟ” ක්ලික් කරන්න.

; *** "User Information" wizard page
WizardUserInfo=පරිශීලක තොරතුරු
UserInfoDesc=ඔබේ තොරතුරු ඇතුළත් කරන්න.
UserInfoName=පරිශීලක නාමය (&U):
UserInfoOrg=ආයතනය (&O):
UserInfoSerial=අනුක්‍රමික අංකය (&S):
UserInfoNameRequired=ඔබ නමක් ඇතුළත් කළ යුතුය.

; *** "Select Destination Location" wizard page
WizardSelectDir=ස්ථාපනය කරන ස්ථානය තෝරන්න
SelectDirDesc=[name] ස්ථාපනය කළ යුත්තේ කොතැනද?
SelectDirLabel3=ස්ථාපකය [name] පහත ෆෝල්ඩරයේ ස්ථාපනය කරනු ඇත.
SelectDirBrowseLabel=ඉදිරියට යාමට “ඊළඟ” ක්ලික් කරන්න. වෙනත් ෆෝල්ඩරයක් තෝරා ගැනීමට “පිරික්සන්න” ක්ලික් කරන්න.
DiskSpaceGBLabel=තැටියේ අවම වශයෙන් [gb] GB හිස් ඉඩක් අවශ්‍යයි.
DiskSpaceMBLabel=තැටියේ අවම වශයෙන් [mb] MB හිස් ඉඩක් අවශ්‍යයි.
CannotInstallToNetworkDrive=ජාල ධාවකයක ස්ථාපනය කළ නොහැක.
CannotInstallToUNCPath=UNC මාර්ගයක ස්ථාපනය කළ නොහැක.
InvalidPath=ධාවකයේ අකුර සහිත සම්පූර්ණ මාර්ගයක් ඇතුළත් කරන්න. උදාහරණයක් ලෙස:%n%nC:\APP%n%nනැතහොත් පහත ආකාරයට UNC මාර්ගයක් ඇතුළත් කරන්න:%n%n\\server\share
InvalidDrive=ඔබ තෝරාගත් ධාවකය හෝ UNC හවුල් සම්පත නොපවතී හෝ එයට පිවිසිය නොහැක. වෙනත් එකක් තෝරන්න.
DiskSpaceWarningTitle=තැටියේ ඉඩ ප්‍රමාණවත් නැත
DiskSpaceWarning=ස්ථාපනයට අවම වශයෙන් %1 KB හිස් ඉඩක් අවශ්‍ය වුවත් තෝරාගත් ධාවකයේ ඇත්තේ %2 KB පමණි.%n%nඑසේ වුවත් ඉදිරියට යන්නද?
DirNameTooLong=ෆෝල්ඩරයේ නම හෝ මාර්ගය දිග වැඩියි.
InvalidDirName=ෆෝල්ඩරයේ නම වලංගු නැත.
BadDirName32=ෆෝල්ඩර නම්වලට පහත අක්ෂර කිසිවක් ඇතුළත් කළ නොහැක:%n%n%1
DirExistsTitle=ෆෝල්ඩරය දැනටමත් ඇත
DirExists=පහත ෆෝල්ඩරය දැනටමත් ඇත:%n%n%1%n%nඑසේ වුවත් එම ෆෝල්ඩරයේම ස්ථාපනය කරන්නද?
DirDoesntExistTitle=ෆෝල්ඩරය නොමැත
DirDoesntExist=පහත ෆෝල්ඩරය නොමැත:%n%n%1%n%nඑම ෆෝල්ඩරය සාදන්නද?

; *** "Select Components" wizard page
WizardSelectComponents=සංරචක තෝරන්න
SelectComponentsDesc=ස්ථාපනය කළ යුත්තේ කුමන සංරචකද?
SelectComponentsLabel2=ස්ථාපනය කිරීමට අවශ්‍ය සංරචක තෝරන්න. අවශ්‍ය නොවන සංරචකවල තේරීම ඉවත් කරන්න. ඉදිරියට යාමට සූදානම් වූ විට “ඊළඟ” ක්ලික් කරන්න.
FullInstallation=සම්පූර්ණ ස්ථාපනය
CompactInstallation=සංක්ෂිප්ත ස්ථාපනය
CustomInstallation=අභිරුචි ස්ථාපනය
NoUninstallWarningTitle=සංරචක දැනටමත් ඇත
NoUninstallWarning=පහත සංරචක ඔබේ පරිගණකයේ දැනටමත් ස්ථාපනය කර ඇති බව ස්ථාපකය හඳුනාගෙන ඇත:%n%n%1%n%nමෙම සංරචකවල තේරීම ඉවත් කළත් ඒවා අස්ථාපනය නොවේ.%n%nඑසේ වුවත් ඉදිරියට යන්නද?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=වත්මන් තේරීම සඳහා තැටියේ අවම වශයෙන් [gb] GB ඉඩක් අවශ්‍යයි.
ComponentsDiskSpaceMBLabel=වත්මන් තේරීම සඳහා තැටියේ අවම වශයෙන් [mb] MB ඉඩක් අවශ්‍යයි.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=අමතර කාර්යයන් තෝරන්න
SelectTasksDesc=ඉටු කළ යුතු අමතර කාර්යයන් මොනවාද?
SelectTasksLabel2=[name] ස්ථාපනය කරන අතරතුර ස්ථාපකය විසින් ඉටු කළ යුතු අමතර කාර්යයන් තෝරා “ඊළඟ” ක්ලික් කරන්න.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=ආරම්භක මෙනුවේ ෆෝල්ඩරයක් තෝරන්න
SelectStartMenuFolderDesc=වැඩසටහනේ කෙටිමං තැබිය යුත්තේ කොතැනද?
SelectStartMenuFolderLabel3=ස්ථාපකය ආරම්භක මෙනුවේ පහත ෆෝල්ඩරය තුළ වැඩසටහනේ කෙටිමං සාදනු ඇත.
SelectStartMenuFolderBrowseLabel=ඉදිරියට යාමට “ඊළඟ” ක්ලික් කරන්න. වෙනත් ෆෝල්ඩරයක් තෝරා ගැනීමට “පිරික්සන්න” ක්ලික් කරන්න.
MustEnterGroupName=ඔබ ෆෝල්ඩර නමක් ඇතුළත් කළ යුතුය.
GroupNameTooLong=ෆෝල්ඩරයේ නම හෝ මාර්ගය දිග වැඩියි.
InvalidGroupName=ෆෝල්ඩරයේ නම වලංගු නැත.
BadGroupName=ෆෝල්ඩරයේ නමට පහත අක්ෂර කිසිවක් ඇතුළත් කළ නොහැක:%n%n%1
NoProgramGroupCheck2=ආරම්භක මෙනුවේ ෆෝල්ඩරයක් සාදන්න එපා (&D)

; *** "Ready to Install" wizard page
WizardReady=ස්ථාපනය කිරීමට සූදානම්
ReadyLabel1=ඔබේ පරිගණකයේ [name] ස්ථාපනය ආරම්භ කිරීමට ස්ථාපකය දැන් සූදානම්ය.
ReadyLabel2a=ස්ථාපනය ඉදිරියට ගෙන යාමට “ස්ථාපනය කරන්න” ක්ලික් කරන්න. සැකසීම් පරීක්ෂා කිරීමට හෝ වෙනස් කිරීමට “ආපසු” ක්ලික් කරන්න.
ReadyLabel2b=ස්ථාපනය ඉදිරියට ගෙන යාමට “ස්ථාපනය කරන්න” ක්ලික් කරන්න.
ReadyMemoUserInfo=පරිශීලක තොරතුරු:
ReadyMemoDir=ස්ථාපන ස්ථානය:
ReadyMemoType=ස්ථාපන වර්ගය:
ReadyMemoComponents=තෝරාගත් සංරචක:
ReadyMemoGroup=ආරම්භක මෙනුවේ ෆෝල්ඩරය:
ReadyMemoTasks=අමතර කාර්යයන්:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=ගොනු බාගත කරමින්...
ButtonStopDownload=බාගත කිරීම නවත්වන්න (&S)
StopDownload=බාගත කිරීම නැවැත්වීමට අවශ්‍ය බව විශ්වාසද?
ErrorDownloadAborted=බාගත කිරීම නතර විය
ErrorDownloadFailed=බාගත කිරීම අසාර්ථක විය: %1 %2
ErrorDownloadSizeFailed=ප්‍රමාණය ලබාගත නොහැකි විය: %1 %2
ErrorProgress=ප්‍රගතිය වලංගු නැත: %1 / %2
ErrorFileSize=ගොනු ප්‍රමාණය වලංගු නැත. අපේක්ෂිත ප්‍රමාණය %1, ලැබුණු ප්‍රමාණය %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=ගොනු උපුටා ගනිමින්...
ButtonStopExtraction=උපුටා ගැනීම නවත්වන්න (&S)
StopExtraction=උපුටා ගැනීම නැවැත්වීමට අවශ්‍ය බව විශ්වාසද?
ErrorExtractionAborted=උපුටා ගැනීම නතර විය
ErrorExtractionFailed=උපුටා ගැනීම අසාර්ථක විය: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=මුරපදය වැරදියි
ArchiveIsCorrupted=සංරක්ෂිතයට හානි වී ඇත
ArchiveUnsupportedFormat=මෙම සංරක්ෂිත ආකෘතියට සහාය නොදක්වයි

; *** "Preparing to Install" wizard page
WizardPreparing=ස්ථාපනය කිරීමට සූදානම් වෙමින්
PreparingDesc=ස්ථාපකය ඔබේ පරිගණකයේ [name] ස්ථාපනය කිරීමට සූදානම් වෙමින් සිටී.
PreviousInstallNotCompleted=වෙනත් වැඩසටහනක් ස්ථාපනය කිරීම හෝ ඉවත් කිරීම අවසන් වී නැත. එම ක්‍රියාව අවසන් කිරීමට ඔබේ පරිගණකය නැවත ආරම්භ කළ යුතුය.%n%nපරිගණකය නැවත ආරම්භ කළ පසු [name] ස්ථාපනය අවසන් කිරීමට ස්ථාපකය නැවත ධාවනය කරන්න.
CannotContinue=ස්ථාපනය ඉදිරියට ගෙන යා නොහැක. පිටවීමට “අවලංගු කරන්න” ක්ලික් කරන්න.
ApplicationsFound=ස්ථාපකය යාවත්කාලීන කළ යුතු ගොනු පහත යෙදුම් භාවිත කරයි. මෙම යෙදුම් ස්වයංක්‍රීයව වැසීමට ස්ථාපකයට ඉඩ දීම නිර්දේශ කෙරේ.
ApplicationsFound2=ස්ථාපකය යාවත්කාලීන කළ යුතු ගොනු පහත යෙදුම් භාවිත කරයි. මෙම යෙදුම් ස්වයංක්‍රීයව වැසීමට ස්ථාපකයට ඉඩ දීම නිර්දේශ කෙරේ. ස්ථාපනය අවසන් වූ පසු ස්ථාපකය යෙදුම් නැවත ආරම්භ කිරීමට උත්සාහ කරනු ඇත.
CloseApplications=යෙදුම් ස්වයංක්‍රීයව වසන්න (&A)
DontCloseApplications=යෙදුම් වසන්න එපා (&D)
ErrorCloseApplications=ස්ථාපකයට සියලු යෙදුම් ස්වයංක්‍රීයව වැසිය නොහැකි විය. ඉදිරියට යාමට පෙර යාවත්කාලීන කළ යුතු ගොනු භාවිත කරන සියලු යෙදුම් වසා දැමීම නිර්දේශ කෙරේ.
PrepareToInstallNeedsRestart=ස්ථාපකය ඔබේ පරිගණකය නැවත ආරම්භ කළ යුතුය. පරිගණකය නැවත ආරම්භ කළ පසු [name] ස්ථාපනය අවසන් කිරීමට ස්ථාපකය නැවත ධාවනය කරන්න.%n%nදැන් නැවත ආරම්භ කරන්නද?

; *** "Installing" wizard page
WizardInstalling=ස්ථාපනය කරමින්
InstallingLabel=ඔබේ පරිගණකයේ [name] ස්ථාපනය කරන තෙක් රැඳී සිටින්න.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] ස්ථාපන සහායකයේ අවසන් පියවර
FinishedLabelNoIcons=ඔබේ පරිගණකයේ [name] ස්ථාපනය කර ඇත.
FinishedLabel=ඔබේ පරිගණකයේ [name] ස්ථාපනය කර ඇත. සාදා ඇති කෙටිමං තෝරා යෙදුම ආරම්භ කළ හැකිය.
ClickFinish=ස්ථාපකයෙන් පිටවීමට “අවසන් කරන්න” ක්ලික් කරන්න.
FinishedRestartLabel=[name] ස්ථාපනය අවසන් කිරීමට ස්ථාපකය ඔබේ පරිගණකය නැවත ආරම්භ කළ යුතුය. දැන් නැවත ආරම්භ කරන්නද?
FinishedRestartMessage=[name] ස්ථාපනය අවසන් කිරීමට ස්ථාපකය ඔබේ පරිගණකය නැවත ආරම්භ කළ යුතුය.%n%nදැන් නැවත ආරම්භ කරන්නද?
ShowReadmeCheck=ඔව්, මට README ගොනුව බැලීමට අවශ්‍යයි
YesRadio=ඔව්, දැන් පරිගණකය නැවත ආරම්භ කරන්න (&Y)
NoRadio=නැහැ, මම පසුව පරිගණකය නැවත ආරම්භ කරන්නම් (&N)
RunEntryExec=%1 ධාවනය කරන්න
RunEntryShellExec=%1 බලන්න

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=ස්ථාපකයට ඊළඟ තැටිය අවශ්‍යයි
SelectDiskLabel2=%1 තැටිය ඇතුළු කර “හරි” ක්ලික් කරන්න.%n%nමෙම තැටියේ ගොනු ඇත්තේ පහත දැක්වෙන ෆෝල්ඩරයට වඩා වෙනස් ෆෝල්ඩරයක නම් නිවැරදි මාර්ගය ඇතුළත් කරන්න හෝ “පිරික්සන්න” ක්ලික් කරන්න.
PathLabel=මාර්ගය (&P):
FileNotInDir2=“%1” ගොනුව “%2” තුළ සොයාගත නොහැකි විය. නිවැරදි තැටිය ඇතුළු කරන්න හෝ වෙනත් ෆෝල්ඩරයක් තෝරන්න.
SelectDirectoryLabel=ඊළඟ තැටියේ ස්ථානය සඳහන් කරන්න.

; *** Installation phase messages
SetupAborted=ස්ථාපනය සම්පූර්ණ නොවීය.%n%nගැටලුව විසඳා ස්ථාපකය නැවත ධාවනය කරන්න.
AbortRetryIgnoreSelectAction=ක්‍රියාවක් තෝරන්න
AbortRetryIgnoreRetry=නැවත උත්සාහ කරන්න (&T)
AbortRetryIgnoreIgnore=දෝෂය නොසලකා ඉදිරියට යන්න (&I)
AbortRetryIgnoreCancel=ස්ථාපනය අවලංගු කරන්න
RetryCancelSelectAction=ක්‍රියාවක් තෝරන්න
RetryCancelRetry=නැවත උත්සාහ කරන්න (&T)
RetryCancelCancel=අවලංගු කරන්න

; *** Installation status messages
StatusClosingApplications=යෙදුම් වසමින්...
StatusCreateDirs=ෆෝල්ඩර සාදමින්...
StatusExtractFiles=ගොනු උපුටා ගනිමින්...
StatusDownloadFiles=ගොනු බාගත කරමින්...
StatusCreateIcons=කෙටිමං සාදමින්...
StatusCreateIniEntries=INI සටහන් සාදමින්...
StatusCreateRegistryEntries=රෙජිස්ට්‍රි සටහන් සාදමින්...
StatusRegisterFiles=ගොනු ලියාපදිංචි කරමින්...
StatusSavingUninstall=අස්ථාපනය සඳහා තොරතුරු සුරකිමින්...
StatusRunProgram=ස්ථාපනය අවසන් කරමින්...
StatusRestartingApplications=යෙදුම් නැවත ආරම්භ කරමින්...
StatusRollback=වෙනස්කම් ආපසු හරවමින්...

; *** Misc. errors
ErrorInternal2=අභ්‍යන්තර දෝෂයකි: %1
ErrorFunctionFailedNoCode=%1 අසාර්ථක විය
ErrorFunctionFailed=%1 අසාර්ථක විය. කේතය %2
ErrorFunctionFailedWithMessage=%1 අසාර්ථක විය. කේතය %2.%n%3
ErrorExecutingProgram=ගොනුව ධාවනය කළ නොහැකි විය:%n%1

; *** Registry errors
ErrorRegOpenKey=රෙජිස්ට්‍රි යතුර විවෘත කිරීමේදී දෝෂයක් ඇති විය:%n%1\%2
ErrorRegCreateKey=රෙජිස්ට්‍රි යතුර සෑදීමේදී දෝෂයක් ඇති විය:%n%1\%2
ErrorRegWriteKey=රෙජිස්ට්‍රි යතුරට ලිවීමේදී දෝෂයක් ඇති විය:%n%1\%2

; *** INI errors
ErrorIniEntry=“%1” ගොනුවේ INI සටහනක් සෑදීමේදී දෝෂයක් ඇති විය.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=මෙම ගොනුව මඟ හරින්න (&S) (නිර්දේශ නොකෙරේ)
FileAbortRetryIgnoreIgnoreNotRecommended=දෝෂය නොසලකා ඉදිරියට යන්න (&I) (නිර්දේශ නොකෙරේ)
SourceIsCorrupted=මූලාශ්‍ර ගොනුවට හානි වී ඇත
SourceDoesntExist=“%1” මූලාශ්‍ර ගොනුව නොමැත
SourceVerificationFailed=මූලාශ්‍ර ගොනුව සත්‍යාපනය කිරීම අසාර්ථක විය: %1
VerificationSignatureDoesntExist=“%1” අත්සන් ගොනුව නොමැත
VerificationSignatureInvalid=“%1” අත්සන් ගොනුව වලංගු නැත
VerificationKeyNotFound=“%1” අත්සන් ගොනුව හඳුනා නොගත් යතුරක් භාවිත කරයි
VerificationFileNameIncorrect=ගොනුවේ නම වැරදියි
VerificationFileTagIncorrect=ගොනුවේ ටැගය වැරදියි
VerificationFileSizeIncorrect=ගොනුවේ ප්‍රමාණය වැරදියි
VerificationFileHashIncorrect=ගොනුවේ හැෂ් අගය වැරදියි
ExistingFileReadOnly2=පවතින ගොනුව “කියවීමට පමණයි” ලෙස සලකුණු කර ඇති බැවින් එය ප්‍රතිස්ථාපනය කළ නොහැකි විය.
ExistingFileReadOnlyRetry=“කියවීමට පමණයි” ගුණාංගය ඉවත් කර නැවත උත්සාහ කරන්න (&R)
ExistingFileReadOnlyKeepExisting=පවතින ගොනුව තබා ගන්න (&K)
ErrorReadingExistingDest=පවතින ගොනුව කියවීමේදී දෝෂයක් ඇති විය:
FileExistsSelectAction=ක්‍රියාවක් තෝරන්න
FileExists2=ගොනුව දැනටමත් පවතී.
FileExistsOverwriteExisting=පවතින ගොනුව මත ලියන්න (&O)
FileExistsKeepExisting=පවතින ගොනුව තබා ගන්න (&K)
FileExistsOverwriteOrKeepAll=ඉදිරි ගැටුම්වලදී ද මෙයම කරන්න (&D)
ExistingFileNewerSelectAction=ක්‍රියාවක් තෝරන්න
ExistingFileNewer2=දැනට පවතින ගොනුව, ස්ථාපකය ස්ථාපනය කිරීමට උත්සාහ කරන ගොනුවට වඩා අලුත්ය.
ExistingFileNewerOverwriteExisting=පවතින ගොනුව මත ලියන්න (&O)
ExistingFileNewerKeepExisting=පවතින ගොනුව තබා ගන්න (&K) (නිර්දේශිතයි)
ExistingFileNewerOverwriteOrKeepAll=ඉදිරි ගැටුම්වලදී ද මෙයම කරන්න (&D)
ErrorChangingAttr=පවතින ගොනුවේ ගුණාංග වෙනස් කිරීමේදී දෝෂයක් ඇති විය:
ErrorCreatingTemp=ගමනාන්ත ෆෝල්ඩරයේ ගොනුවක් සෑදීමේදී දෝෂයක් ඇති විය:
ErrorReadingSource=මූලාශ්‍ර ගොනුව කියවීමේදී දෝෂයක් ඇති විය:
ErrorCopying=ගොනුවක් පිටපත් කිරීමේදී දෝෂයක් ඇති විය:
ErrorDownloading=ගොනුවක් බාගත කිරීමේදී දෝෂයක් ඇති විය:
ErrorExtracting=සංරක්ෂිතයකින් ගොනු උපුටා ගැනීමේදී දෝෂයක් ඇති විය:
ErrorReplacingExistingFile=පවතින ගොනුව ප්‍රතිස්ථාපනය කිරීමේදී දෝෂයක් ඇති විය:
ErrorRestartReplace=RestartReplace අසාර්ථක විය:
ErrorRenamingTemp=ගමනාන්ත ෆෝල්ඩරයේ ගොනුවක නම වෙනස් කිරීමේදී දෝෂයක් ඇති විය:
ErrorRegisterServer=DLL/OCX ලියාපදිංචි කළ නොහැකි විය: %1
ErrorRegSvr32Failed=RegSvr32 අසාර්ථක විය. පිටවීමේ කේතය %1
ErrorRegisterTypeLib=වර්ග පුස්තකාලය ලියාපදිංචි කළ නොහැකි විය: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=බිට් 32
UninstallDisplayNameMark64Bit=බිට් 64
UninstallDisplayNameMarkAllUsers=සියලුම පරිශීලකයන්
UninstallDisplayNameMarkCurrentUser=වත්මන් පරිශීලකයා

; *** Post-installation errors
ErrorOpeningReadme=README ගොනුව විවෘත කිරීමේදී දෝෂයක් ඇති විය.
ErrorRestartingComputer=ස්ථාපකයට පරිගණකය නැවත ආරම්භ කළ නොහැකි විය. ඔබම එය නැවත ආරම්භ කරන්න.

; *** Uninstaller messages
UninstallNotFound=“%1” ගොනුව නොමැත. අස්ථාපනය කළ නොහැක.
UninstallOpenError=“%1” ගොනුව විවෘත කළ නොහැකි විය. අස්ථාපනය කළ නොහැක
UninstallUnsupportedVer=අස්ථාපකයේ මෙම අනුවාදයට “%1” අස්ථාපන ලොග් ගොනුවේ ආකෘතිය හඳුනාගත නොහැක. අස්ථාපනය කළ නොහැක
UninstallUnknownEntry=අස්ථාපන ලොගයේ හඳුනා නොගත් සටහනක් (%1) හමු විය
ConfirmUninstall=%1 සහ එහි සියලු සංරචක සම්පූර්ණයෙන්ම ඉවත් කිරීමට අවශ්‍ය බව විශ්වාසද?
UninstallOnlyOnWin64=මෙම වැඩසටහන අස්ථාපනය කළ හැක්කේ බිට් 64 Windows මත පමණි.
OnlyAdminCanUninstall=මෙම වැඩසටහන අස්ථාපනය කළ හැක්කේ පරිපාලක වරප්‍රසාද ඇති පරිශීලකයකුට පමණි.
UninstallStatusLabel=ඔබේ පරිගණකයෙන් %1 ඉවත් කරන තෙක් රැඳී සිටින්න.
UninstalledAll=ඔබේ පරිගණකයෙන් %1 සාර්ථකව ඉවත් කරන ලදී.
UninstalledMost=%1 අස්ථාපනය අවසන් විය.%n%nසමහර අයිතම ඉවත් කළ නොහැකි විය. ඔබට ඒවා අතින් ඉවත් කළ හැකිය.
UninstalledAndNeedsRestart=%1 අස්ථාපනය අවසන් කිරීමට ඔබේ පරිගණකය නැවත ආරම්භ කළ යුතුය.%n%nදැන් නැවත ආරම්භ කරන්නද?
UninstallDataCorrupted=“%1” ගොනුවට හානි වී ඇත. අස්ථාපනය කළ නොහැක

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=හවුල් ගොනුව ඉවත් කරන්නද?
ConfirmDeleteSharedFile2=පද්ධතියට අනුව පහත හවුල් ගොනුව දැන් කිසිදු වැඩසටහනක් භාවිත නොකරයි. අස්ථාපකය මඟින් මෙම හවුල් ගොනුව ඉවත් කරන්නද?%n%nයම් වැඩසටහනක් තවමත් මෙම ගොනුව භාවිත කරන්නේ නම් එය ඉවත් කළ විට එම වැඩසටහන නිසි ලෙස ක්‍රියා නොකිරීමට ඉඩ ඇත. ඔබට විශ්වාස නැත්නම් “නැහැ” තෝරන්න. ගොනුව පද්ධතියේ තබා ගැනීමෙන් කිසිදු හානියක් සිදු නොවේ.
SharedFileNameLabel=ගොනුවේ නම:
SharedFileLocationLabel=ස්ථානය:
WizardUninstalling=අස්ථාපනයේ තත්ත්වය
StatusUninstalling=%1 අස්ථාපනය කරමින්...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 ස්ථාපනය කරමින්.
ShutdownBlockReasonUninstallingApp=%1 අස්ථාපනය කරමින්.

[CustomMessages]
NameAndVersion=%1 අනුවාදය %2
AdditionalIcons=අමතර කෙටිමං:
CreateDesktopIcon=ඩෙස්ක්ටොප් එකේ කෙටිමඟක් සාදන්න (&D)
CreateQuickLaunchIcon=ඉක්මන් දියත් කිරීමේ තීරුවේ කෙටිමඟක් සාදන්න (&Q)
ProgramOnTheWeb=වෙබ් අඩවියේ %1
AssocFileExtension=%2 දිගුව සහිත ගොනු %1 සමඟ සම්බන්ධ කරන්න (&A)
AssocingFileExtension=%2 දිගුව සහිත ගොනු %1 සමඟ සම්බන්ධ කරමින්...
AutoStartProgramGroupDescription=ආරම්භයේදී:
AutoStartProgram=%1 ස්වයංක්‍රීයව ආරම්භ කරන්න
AddonHostProgramNotFound=ඔබ තෝරාගත් ෆෝල්ඩරයේ %1 සොයාගත නොහැකි විය.%n%nඑසේ වුවත් ඉදිරියට යාමට අවශ්‍යද?
UninstallProgram=%1 අස්ථාපනය කරන්න
LaunchProgram=%1 ආරම්භ කරන්න
ShortcutComment=FolderDock — කාර්ය තීරුවේ ෆෝල්ඩර
UpgradeWithoutElevation=වත්මන් පරිශීලකයා සඳහා ස්ථාපනය කළ අනුවාදය උත්ශ්‍රේණි කිරීමට පරිපාලක වරප්‍රසාද නොමැතිව ස්ථාපකය ධාවනය කරන්න.
UninstallerMissing=ලියාපදිංචි කළ FolderDock අස්ථාපකය සොයාගත නොහැකි විය.
UninstallFailed=පෙර අනුවාදය ඉවත් කළ නොහැකි විය (පිටවීමේ කේතය %1).
UninstallTimeout=පෙර FolderDock අනුවාදය අස්ථාපනය කිරීම නියමිත වේලාවට අවසන් නොවීය.
