; Rewritten for FolderDock using the Inno Setup catalog. See LICENSE.txt.
; Earlier translation by Him Prasad Gautam.

[LangOptions]
LanguageName=हिंदी
LanguageID=$0439
LanguageCodePage=0
DialogFontName=Nirmala UI
WelcomeFontName=Nirmala UI
DialogFontSize=10

[Messages]

; *** Application titles
SetupAppTitle=सेटअप
SetupWindowTitle=सेटअप - %1
UninstallAppTitle=अनइंस्टॉल
UninstallAppFullTitle=%1 अनइंस्टॉल

; *** Misc. common
InformationTitle=जानकारी
ConfirmTitle=पुष्टि करें
ErrorTitle=त्रुटि

; *** SetupLdr messages
SetupLdrStartupMessage=इससे %1 इंस्टॉल होगा। क्या आप जारी रखना चाहते हैं?
LdrCannotCreateTemp=अस्थायी फ़ाइल नहीं बन सकी। सेटअप रोक दिया गया
LdrCannotExecTemp=अस्थायी फ़ोल्डर में फ़ाइल नहीं चलाई जा सकी। सेटअप रोक दिया गया
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nत्रुटि %2: %3
SetupFileMissing=इंस्टॉलेशन फ़ोल्डर में %1 फ़ाइल नहीं है। समस्या ठीक करें या प्रोग्राम की नई कॉपी लें।
SetupFileCorrupt=सेटअप फ़ाइलें खराब हैं। प्रोग्राम की नई कॉपी लें।
SetupFileCorruptOrWrongVer=सेटअप फ़ाइलें खराब हैं या सेटअप के इस संस्करण के साथ काम नहीं करतीं। समस्या ठीक करें या प्रोग्राम की नई कॉपी लें।
InvalidParameter=कमांड लाइन में एक अमान्य पैरामीटर दिया गया:%n%n%1
SetupAlreadyRunning=सेटअप पहले से चल रहा है।
WindowsVersionNotSupported=यह प्रोग्राम आपके कंप्यूटर पर चल रहे Windows के संस्करण का समर्थन नहीं करता।
WindowsServicePackRequired=इस प्रोग्राम के लिए %1 सर्विस पैक %2 या इसके बाद का संस्करण ज़रूरी है।
NotOnThisPlatform=यह प्रोग्राम %1 पर नहीं चलेगा।
OnlyOnThisPlatform=इस प्रोग्राम को %1 पर ही चलाना होगा।
OnlyOnTheseArchitectures=यह प्रोग्राम सिर्फ़ Windows के उन संस्करणों पर इंस्टॉल हो सकता है जो इन प्रोसेसर आर्किटेक्चर के लिए बने हैं:%n%n%1
WinVersionTooLowError=इस प्रोग्राम के लिए %1 का संस्करण %2 या इसके बाद का संस्करण ज़रूरी है।
WinVersionTooHighError=यह प्रोग्राम %1 के संस्करण %2 या इसके बाद के किसी भी संस्करण पर इंस्टॉल नहीं हो सकता।
AdminPrivilegesRequired=इस प्रोग्राम को इंस्टॉल करने के लिए आपको व्यवस्थापक के तौर पर साइन इन करना होगा।
PowerUserPrivilegesRequired=इस प्रोग्राम को इंस्टॉल करने के लिए आपको व्यवस्थापक या Power Users समूह के सदस्य के तौर पर साइन इन करना होगा।
SetupAppRunningError=सेटअप ने पाया है कि %1 अभी चल रहा है।%n%nयह प्रोग्राम जहाँ भी चल रहा है, वहाँ इसे बंद करें। फिर जारी रखने के लिए “ठीक है” या बाहर निकलने के लिए “रद्द करें” पर क्लिक करें।
UninstallAppRunningError=अनइंस्टॉलर ने पाया है कि %1 अभी चल रहा है।%n%nयह प्रोग्राम जहाँ भी चल रहा है, वहाँ इसे बंद करें। फिर जारी रखने के लिए “ठीक है” या बाहर निकलने के लिए “रद्द करें” पर क्लिक करें।

; *** Startup questions
PrivilegesRequiredOverrideTitle=सेटअप के लिए इंस्टॉलेशन का तरीका चुनें
PrivilegesRequiredOverrideInstruction=इंस्टॉल करने का तरीका चुनें
PrivilegesRequiredOverrideText1=आप %1 को सभी उपयोगकर्ताओं के लिए (व्यवस्थापक के अधिकार ज़रूरी हैं) या सिर्फ़ अपने लिए इंस्टॉल कर सकते हैं।
PrivilegesRequiredOverrideText2=आप %1 को सिर्फ़ अपने लिए या सभी उपयोगकर्ताओं के लिए (व्यवस्थापक के अधिकार ज़रूरी हैं) इंस्टॉल कर सकते हैं।
PrivilegesRequiredOverrideAllUsers=सभी उपयोगकर्ताओं के लिए इंस्टॉल करें (&A)
PrivilegesRequiredOverrideAllUsersRecommended=सभी उपयोगकर्ताओं के लिए इंस्टॉल करें (&A) (अनुशंसित)
PrivilegesRequiredOverrideCurrentUser=सिर्फ़ मेरे लिए इंस्टॉल करें (&M)
PrivilegesRequiredOverrideCurrentUserRecommended=सिर्फ़ मेरे लिए इंस्टॉल करें (&M) (अनुशंसित)

; *** Misc. errors
ErrorCreatingDir=सेटअप "%1" फ़ोल्डर नहीं बना सका
ErrorTooManyFilesInDir="%1" फ़ोल्डर में बहुत ज़्यादा फ़ाइलें होने के कारण नई फ़ाइल नहीं बन सकी

; *** Setup common messages
ExitSetupTitle=सेटअप से बाहर निकलें
ExitSetupMessage=सेटअप पूरा नहीं हुआ है। अभी बाहर निकलने पर प्रोग्राम इंस्टॉल नहीं होगा।%n%nइंस्टॉलेशन पूरा करने के लिए आप बाद में सेटअप फिर से चला सकते हैं।%n%nक्या सेटअप से बाहर निकलें?
AboutSetupMenuItem=सेटअप के बारे में (&A)...
AboutSetupTitle=सेटअप के बारे में
AboutSetupMessage=%1 संस्करण %2%n%3%n%n%1 का होम पेज:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< वापस (&B)
ButtonNext=आगे (&N) >
ButtonInstall=इंस्टॉल करें (&I)
ButtonOK=ठीक है
ButtonCancel=रद्द करें
ButtonYes=हाँ (&Y)
ButtonYesToAll=सभी के लिए हाँ (&A)
ButtonNo=नहीं (&N)
ButtonNoToAll=सभी के लिए नहीं (&O)
ButtonFinish=समाप्त करें (&F)
ButtonBrowse=ब्राउज़ करें (&B)...
ButtonWizardBrowse=ब्राउज़ करें (&R)...
ButtonNewFolder=नया फ़ोल्डर बनाएँ (&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=सेटअप की भाषा चुनें
SelectLanguageLabel=इंस्टॉलेशन के दौरान इस्तेमाल की जाने वाली भाषा चुनें।

; *** Common wizard text
ClickNext=जारी रखने के लिए “आगे” या सेटअप से बाहर निकलने के लिए “रद्द करें” पर क्लिक करें।
BeveledLabel=
BrowseDialogTitle=फ़ोल्डर ढूँढें
BrowseDialogLabel=नीचे दी गई सूची में कोई फ़ोल्डर चुनें, फिर “ठीक है” पर क्लिक करें।
NewFolderName=नया फ़ोल्डर

; *** "Welcome" wizard page
WelcomeLabel1=[name] सेटअप विज़ार्ड में आपका स्वागत है
WelcomeLabel2=इससे आपके कंप्यूटर पर [name/ver] इंस्टॉल होगा।%n%nआगे बढ़ने से पहले सभी दूसरे ऐप बंद कर लेने की सलाह दी जाती है।

; *** "Password" wizard page
WizardPassword=पासवर्ड
PasswordLabel1=यह इंस्टॉलेशन पासवर्ड से सुरक्षित है।
PasswordLabel3=पासवर्ड डालें, फिर जारी रखने के लिए “आगे” पर क्लिक करें। पासवर्ड में बड़े और छोटे अक्षर अलग-अलग माने जाते हैं।
PasswordEditLabel=पासवर्ड (&P):
IncorrectPassword=आपका पासवर्ड सही नहीं है। फिर से कोशिश करें।

; *** "License Agreement" wizard page
WizardLicense=लाइसेंस अनुबंध
LicenseLabel=आगे बढ़ने से पहले नीचे दी गई ज़रूरी जानकारी पढ़ें।
LicenseLabel3=नीचे दिया गया लाइसेंस अनुबंध पढ़ें। इंस्टॉलेशन जारी रखने के लिए आपको इस अनुबंध की शर्तें स्वीकार करनी होंगी।
LicenseAccepted=मुझे अनुबंध स्वीकार है (&A)
LicenseNotAccepted=मुझे अनुबंध स्वीकार नहीं है (&D)

; *** "Information" wizard pages
WizardInfoBefore=जानकारी
InfoBeforeLabel=आगे बढ़ने से पहले नीचे दी गई ज़रूरी जानकारी पढ़ें।
InfoBeforeClickLabel=सेटअप जारी रखने के लिए तैयार होने पर “आगे” पर क्लिक करें।
WizardInfoAfter=जानकारी
InfoAfterLabel=आगे बढ़ने से पहले नीचे दी गई ज़रूरी जानकारी पढ़ें।
InfoAfterClickLabel=सेटअप जारी रखने के लिए तैयार होने पर “आगे” पर क्लिक करें।

; *** "User Information" wizard page
WizardUserInfo=उपयोगकर्ता की जानकारी
UserInfoDesc=अपनी जानकारी दर्ज करें।
UserInfoName=उपयोगकर्ता नाम (&U):
UserInfoOrg=संगठन (&O):
UserInfoSerial=सीरियल नंबर (&S):
UserInfoNameRequired=नाम दर्ज करना ज़रूरी है।

; *** "Select Destination Location" wizard page
WizardSelectDir=इंस्टॉल करने की जगह चुनें
SelectDirDesc=[name] कहाँ इंस्टॉल करें?
SelectDirLabel3=सेटअप [name] को नीचे दिए गए फ़ोल्डर में इंस्टॉल करेगा।
SelectDirBrowseLabel=जारी रखने के लिए “आगे” पर क्लिक करें। कोई दूसरा फ़ोल्डर चुनने के लिए “ब्राउज़ करें” पर क्लिक करें।
DiskSpaceGBLabel=डिस्क में कम से कम [gb] GB खाली जगह चाहिए।
DiskSpaceMBLabel=डिस्क में कम से कम [mb] MB खाली जगह चाहिए।
CannotInstallToNetworkDrive=नेटवर्क ड्राइव पर इंस्टॉल नहीं किया जा सकता।
CannotInstallToUNCPath=UNC पथ पर इंस्टॉल नहीं किया जा सकता।
InvalidPath=ड्राइव के अक्षर सहित पूरा पथ डालें। उदाहरण के लिए:%n%nC:\APP%n%nया इस प्रारूप में UNC पथ डालें:%n%n\\server\share
InvalidDrive=आपकी चुनी हुई ड्राइव या UNC शेयर मौजूद नहीं है या उस तक पहुँच नहीं है। कोई दूसरा विकल्प चुनें।
DiskSpaceWarningTitle=डिस्क में पर्याप्त जगह नहीं है
DiskSpaceWarning=इंस्टॉलेशन के लिए कम से कम %1 KB खाली जगह चाहिए। चुनी हुई ड्राइव में सिर्फ़ %2 KB खाली है।%n%nफिर भी जारी रखें?
DirNameTooLong=फ़ोल्डर का नाम या पथ बहुत लंबा है।
InvalidDirName=फ़ोल्डर का नाम मान्य नहीं है।
BadDirName32=फ़ोल्डर के नाम में इनमें से कोई भी वर्ण नहीं हो सकता:%n%n%1
DirExistsTitle=फ़ोल्डर पहले से मौजूद है
DirExists=यह फ़ोल्डर पहले से मौजूद है:%n%n%1%n%nफिर भी इसी फ़ोल्डर में इंस्टॉल करें?
DirDoesntExistTitle=फ़ोल्डर मौजूद नहीं है
DirDoesntExist=यह फ़ोल्डर मौजूद नहीं है:%n%n%1%n%nक्या यह फ़ोल्डर बनाएँ?

; *** "Select Components" wizard page
WizardSelectComponents=घटक चुनें
SelectComponentsDesc=कौन-कौन से घटक इंस्टॉल करें?
SelectComponentsLabel2=जिन घटकों को इंस्टॉल करना है उन्हें चुनें और जिनकी ज़रूरत नहीं है उनका चयन हटाएँ। जारी रखने के लिए तैयार होने पर “आगे” पर क्लिक करें।
FullInstallation=पूरा इंस्टॉलेशन
CompactInstallation=न्यूनतम इंस्टॉलेशन
CustomInstallation=कस्टम इंस्टॉलेशन
NoUninstallWarningTitle=घटक पहले से मौजूद हैं
NoUninstallWarning=सेटअप ने पाया है कि ये घटक आपके कंप्यूटर पर पहले से इंस्टॉल हैं:%n%n%1%n%nइनका चयन हटाने से ये अनइंस्टॉल नहीं होंगे।%n%nफिर भी जारी रखें?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=मौजूदा चयन के लिए डिस्क में कम से कम [gb] GB जगह चाहिए।
ComponentsDiskSpaceMBLabel=मौजूदा चयन के लिए डिस्क में कम से कम [mb] MB जगह चाहिए।

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=अतिरिक्त कार्य चुनें
SelectTasksDesc=कौन-कौन से अतिरिक्त कार्य करें?
SelectTasksLabel2=वे अतिरिक्त कार्य चुनें जो आप [name] के इंस्टॉलेशन के दौरान सेटअप से करवाना चाहते हैं। फिर “आगे” पर क्लिक करें।

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=स्टार्ट मेन्यू का फ़ोल्डर चुनें
SelectStartMenuFolderDesc=सेटअप प्रोग्राम के शॉर्टकट कहाँ रखे?
SelectStartMenuFolderLabel3=सेटअप नीचे दिखाए गए स्टार्ट मेन्यू फ़ोल्डर में प्रोग्राम के शॉर्टकट बनाएगा।
SelectStartMenuFolderBrowseLabel=जारी रखने के लिए “आगे” पर क्लिक करें। कोई दूसरा फ़ोल्डर चुनने के लिए “ब्राउज़ करें” पर क्लिक करें।
MustEnterGroupName=फ़ोल्डर का नाम दर्ज करना ज़रूरी है।
GroupNameTooLong=फ़ोल्डर का नाम या पथ बहुत लंबा है।
InvalidGroupName=फ़ोल्डर का नाम मान्य नहीं है।
BadGroupName=फ़ोल्डर के नाम में इनमें से कोई भी वर्ण नहीं हो सकता:%n%n%1
NoProgramGroupCheck2=स्टार्ट मेन्यू में फ़ोल्डर न बनाएँ (&D)

; *** "Ready to Install" wizard page
WizardReady=इंस्टॉल करने के लिए तैयार
ReadyLabel1=सेटअप आपके कंप्यूटर पर [name] का इंस्टॉलेशन शुरू करने के लिए तैयार है।
ReadyLabel2a=इंस्टॉलेशन जारी रखने के लिए “इंस्टॉल करें” पर क्लिक करें। सेटिंग्स देखने या बदलने के लिए “वापस” पर क्लिक करें।
ReadyLabel2b=इंस्टॉलेशन जारी रखने के लिए “इंस्टॉल करें” पर क्लिक करें।
ReadyMemoUserInfo=उपयोगकर्ता की जानकारी:
ReadyMemoDir=इंस्टॉल करने की जगह:
ReadyMemoType=सेटअप का प्रकार:
ReadyMemoComponents=चुने गए घटक:
ReadyMemoGroup=स्टार्ट मेन्यू का फ़ोल्डर:
ReadyMemoTasks=अतिरिक्त कार्य:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=फ़ाइलें डाउनलोड हो रही हैं...
ButtonStopDownload=डाउनलोड रोकें (&S)
StopDownload=क्या आप वाकई डाउनलोड रोकना चाहते हैं?
ErrorDownloadAborted=डाउनलोड रोक दिया गया
ErrorDownloadFailed=डाउनलोड नहीं हो सका: %1 %2
ErrorDownloadSizeFailed=आकार पता नहीं चल सका: %1 %2
ErrorProgress=प्रगति मान्य नहीं है: %2 में से %1
ErrorFileSize=फ़ाइल का आकार मान्य नहीं है: अपेक्षित %1, मिला %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=फ़ाइलें निकाली जा रही हैं...
ButtonStopExtraction=फ़ाइलें निकालना रोकें (&S)
StopExtraction=क्या आप वाकई फ़ाइलें निकालना रोकना चाहते हैं?
ErrorExtractionAborted=फ़ाइलें निकालना रोक दिया गया
ErrorExtractionFailed=फ़ाइलें निकाली नहीं जा सकीं: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=पासवर्ड सही नहीं है
ArchiveIsCorrupted=आर्काइव खराब है
ArchiveUnsupportedFormat=आर्काइव के इस प्रारूप का समर्थन नहीं है

; *** "Preparing to Install" wizard page
WizardPreparing=इंस्टॉलेशन की तैयारी
PreparingDesc=सेटअप आपके कंप्यूटर पर [name] इंस्टॉल करने की तैयारी कर रहा है।
PreviousInstallNotCompleted=पहले किसी प्रोग्राम को इंस्टॉल करने या हटाने का काम पूरा नहीं हुआ था। उसे पूरा करने के लिए कंप्यूटर फिर से शुरू करना होगा।%n%nकंप्यूटर फिर से शुरू होने पर [name] का इंस्टॉलेशन पूरा करने के लिए सेटअप दोबारा चलाएँ।
CannotContinue=सेटअप जारी नहीं रह सकता। बाहर निकलने के लिए “रद्द करें” पर क्लिक करें।
ApplicationsFound=नीचे दिए गए ऐप उन फ़ाइलों का इस्तेमाल कर रहे हैं जिन्हें सेटअप को अपडेट करना है। सलाह है कि आप सेटअप को ये ऐप अपने आप बंद करने दें।
ApplicationsFound2=नीचे दिए गए ऐप उन फ़ाइलों का इस्तेमाल कर रहे हैं जिन्हें सेटअप को अपडेट करना है। सलाह है कि आप सेटअप को ये ऐप अपने आप बंद करने दें। इंस्टॉलेशन पूरा होने पर सेटअप इन ऐप को फिर से शुरू करने की कोशिश करेगा।
CloseApplications=ऐप अपने आप बंद करें (&A)
DontCloseApplications=ऐप बंद न करें (&D)
ErrorCloseApplications=सेटअप सभी ऐप अपने आप बंद नहीं कर सका। आगे बढ़ने से पहले उन सभी ऐप को बंद करने की सलाह दी जाती है जो अपडेट की जाने वाली फ़ाइलों का इस्तेमाल कर रहे हैं।
PrepareToInstallNeedsRestart=सेटअप को आपका कंप्यूटर फिर से शुरू करना होगा। कंप्यूटर फिर से शुरू होने पर [name] का इंस्टॉलेशन पूरा करने के लिए सेटअप दोबारा चलाएँ।%n%nक्या अभी कंप्यूटर फिर से शुरू करें?

; *** "Installing" wizard page
WizardInstalling=इंस्टॉल हो रहा है
InstallingLabel=आपके कंप्यूटर पर [name] इंस्टॉल होने तक इंतज़ार करें।

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] सेटअप विज़ार्ड का अंतिम चरण
FinishedLabelNoIcons=आपके कंप्यूटर पर [name] इंस्टॉल हो गया है।
FinishedLabel=आपके कंप्यूटर पर [name] इंस्टॉल हो गया है। बनाए गए शॉर्टकट से आप ऐप शुरू कर सकते हैं।
ClickFinish=सेटअप से बाहर निकलने के लिए “समाप्त करें” पर क्लिक करें।
FinishedRestartLabel=[name] का इंस्टॉलेशन पूरा करने के लिए कंप्यूटर फिर से शुरू करना होगा। क्या अभी फिर से शुरू करें?
FinishedRestartMessage=[name] का इंस्टॉलेशन पूरा करने के लिए कंप्यूटर फिर से शुरू करना होगा।%n%nक्या अभी फिर से शुरू करें?
ShowReadmeCheck=हाँ, मुझे README फ़ाइल देखनी है
YesRadio=हाँ, अभी कंप्यूटर फिर से शुरू करें (&Y)
NoRadio=नहीं, मुझे कंप्यूटर बाद में फिर से शुरू करना है (&N)
RunEntryExec=%1 चलाएँ
RunEntryShellExec=%1 देखें

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=सेटअप को अगली डिस्क चाहिए
SelectDiskLabel2=डिस्क %1 डालें और “ठीक है” पर क्लिक करें।%n%nअगर इस डिस्क की फ़ाइलें नीचे दिखाए गए फ़ोल्डर के बजाय किसी दूसरे फ़ोल्डर में हैं, तो सही पथ डालें या “ब्राउज़ करें” पर क्लिक करें।
PathLabel=पथ (&P):
FileNotInDir2="%2" में "%1" फ़ाइल नहीं मिली। सही डिस्क डालें या कोई दूसरा फ़ोल्डर चुनें।
SelectDirectoryLabel=अगली डिस्क का स्थान बताएँ।

; *** Installation phase messages
SetupAborted=सेटअप पूरा नहीं हुआ।%n%nसमस्या ठीक करें और सेटअप फिर से चलाएँ।
AbortRetryIgnoreSelectAction=कार्रवाई चुनें
AbortRetryIgnoreRetry=फिर से कोशिश करें (&T)
AbortRetryIgnoreIgnore=त्रुटि को अनदेखा करके जारी रखें (&I)
AbortRetryIgnoreCancel=इंस्टॉलेशन रद्द करें
RetryCancelSelectAction=कार्रवाई चुनें
RetryCancelRetry=फिर से कोशिश करें (&T)
RetryCancelCancel=रद्द करें

; *** Installation status messages
StatusClosingApplications=ऐप बंद किए जा रहे हैं...
StatusCreateDirs=फ़ोल्डर बनाए जा रहे हैं...
StatusExtractFiles=फ़ाइलें निकाली जा रही हैं...
StatusDownloadFiles=फ़ाइलें डाउनलोड हो रही हैं...
StatusCreateIcons=शॉर्टकट बनाए जा रहे हैं...
StatusCreateIniEntries=INI प्रविष्टियाँ बनाई जा रही हैं...
StatusCreateRegistryEntries=रजिस्ट्री प्रविष्टियाँ बनाई जा रही हैं...
StatusRegisterFiles=फ़ाइलें पंजीकृत की जा रही हैं...
StatusSavingUninstall=अनइंस्टॉल करने की जानकारी सहेजी जा रही है...
StatusRunProgram=इंस्टॉलेशन पूरा किया जा रहा है...
StatusRestartingApplications=ऐप फिर से शुरू किए जा रहे हैं...
StatusRollback=बदलाव वापस लिए जा रहे हैं...

; *** Misc. errors
ErrorInternal2=आंतरिक त्रुटि: %1
ErrorFunctionFailedNoCode=%1 विफल रहा
ErrorFunctionFailed=%1 विफल रहा। कोड %2
ErrorFunctionFailedWithMessage=%1 विफल रहा। कोड %2।%n%3
ErrorExecutingProgram=फ़ाइल चलाई नहीं जा सकी:%n%1

; *** Registry errors
ErrorRegOpenKey=रजिस्ट्री कुंजी खोलने में त्रुटि:%n%1\%2
ErrorRegCreateKey=रजिस्ट्री कुंजी बनाने में त्रुटि:%n%1\%2
ErrorRegWriteKey=रजिस्ट्री कुंजी में लिखने में त्रुटि:%n%1\%2

; *** INI errors
ErrorIniEntry="%1" फ़ाइल में INI प्रविष्टि बनाते समय त्रुटि हुई।

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=यह फ़ाइल छोड़ें (&S) (अनुशंसित नहीं)
FileAbortRetryIgnoreIgnoreNotRecommended=त्रुटि को अनदेखा करके जारी रखें (&I) (अनुशंसित नहीं)
SourceIsCorrupted=स्रोत फ़ाइल खराब है
SourceDoesntExist=स्रोत फ़ाइल "%1" मौजूद नहीं है
SourceVerificationFailed=स्रोत फ़ाइल का सत्यापन नहीं हो सका: %1
VerificationSignatureDoesntExist=हस्ताक्षर फ़ाइल "%1" मौजूद नहीं है
VerificationSignatureInvalid=हस्ताक्षर फ़ाइल "%1" मान्य नहीं है
VerificationKeyNotFound=हस्ताक्षर फ़ाइल "%1" में अज्ञात कुंजी का इस्तेमाल हुआ है
VerificationFileNameIncorrect=फ़ाइल का नाम सही नहीं है
VerificationFileTagIncorrect=फ़ाइल का टैग सही नहीं है
VerificationFileSizeIncorrect=फ़ाइल का आकार सही नहीं है
VerificationFileHashIncorrect=फ़ाइल का हैश सही नहीं है
ExistingFileReadOnly2=मौजूदा फ़ाइल सिर्फ़ पढ़ने के लिए है, इसलिए इसे बदला नहीं जा सका।
ExistingFileReadOnlyRetry=सिर्फ़ पढ़ने का प्रतिबंध हटाकर फिर से कोशिश करें (&R)
ExistingFileReadOnlyKeepExisting=मौजूदा फ़ाइल रखें (&K)
ErrorReadingExistingDest=मौजूदा फ़ाइल पढ़ते समय त्रुटि हुई:
FileExistsSelectAction=कार्रवाई चुनें
FileExists2=फ़ाइल पहले से मौजूद है।
FileExistsOverwriteExisting=मौजूदा फ़ाइल की जगह नई फ़ाइल रखें (&O)
FileExistsKeepExisting=मौजूदा फ़ाइल रखें (&K)
FileExistsOverwriteOrKeepAll=आगे ऐसे सभी मामलों में यही कार्रवाई करें (&D)
ExistingFileNewerSelectAction=कार्रवाई चुनें
ExistingFileNewer2=मौजूदा फ़ाइल उस फ़ाइल से नई है जिसे सेटअप इंस्टॉल करने की कोशिश कर रहा है।
ExistingFileNewerOverwriteExisting=मौजूदा फ़ाइल की जगह सेटअप वाली फ़ाइल रखें (&O)
ExistingFileNewerKeepExisting=मौजूदा फ़ाइल रखें (&K) (अनुशंसित)
ExistingFileNewerOverwriteOrKeepAll=आगे ऐसे सभी मामलों में यही कार्रवाई करें (&D)
ErrorChangingAttr=मौजूदा फ़ाइल के गुण बदलते समय त्रुटि हुई:
ErrorCreatingTemp=गंतव्य फ़ोल्डर में फ़ाइल बनाते समय त्रुटि हुई:
ErrorReadingSource=स्रोत फ़ाइल पढ़ते समय त्रुटि हुई:
ErrorCopying=फ़ाइल कॉपी करते समय त्रुटि हुई:
ErrorDownloading=फ़ाइल डाउनलोड करते समय त्रुटि हुई:
ErrorExtracting=आर्काइव से फ़ाइलें निकालते समय त्रुटि हुई:
ErrorReplacingExistingFile=मौजूदा फ़ाइल बदलते समय त्रुटि हुई:
ErrorRestartReplace=RestartReplace विफल रहा:
ErrorRenamingTemp=गंतव्य फ़ोल्डर में फ़ाइल का नाम बदलते समय त्रुटि हुई:
ErrorRegisterServer=DLL/OCX पंजीकृत नहीं हो सका: %1
ErrorRegSvr32Failed=RegSvr32 विफल रहा। निकास कोड %1
ErrorRegisterTypeLib=टाइप लाइब्रेरी पंजीकृत नहीं हो सकी: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-बिट
UninstallDisplayNameMark64Bit=64-बिट
UninstallDisplayNameMarkAllUsers=सभी उपयोगकर्ता
UninstallDisplayNameMarkCurrentUser=मौजूदा उपयोगकर्ता

; *** Post-installation errors
ErrorOpeningReadme=README फ़ाइल खोलते समय त्रुटि हुई।
ErrorRestartingComputer=सेटअप कंप्यूटर फिर से शुरू नहीं कर सका। कृपया इसे खुद फिर से शुरू करें।

; *** Uninstaller messages
UninstallNotFound="%1" फ़ाइल मौजूद नहीं है। अनइंस्टॉल नहीं किया जा सकता।
UninstallOpenError="%1" फ़ाइल नहीं खुल सकी। अनइंस्टॉल नहीं किया जा सकता
UninstallUnsupportedVer=अनइंस्टॉलर का यह संस्करण अनइंस्टॉल लॉग फ़ाइल "%1" का प्रारूप नहीं पहचानता। अनइंस्टॉल नहीं किया जा सकता
UninstallUnknownEntry=अनइंस्टॉल लॉग में अज्ञात प्रविष्टि (%1) मिली
ConfirmUninstall=क्या आप वाकई %1 और उसके सभी घटकों को पूरी तरह हटाना चाहते हैं?
UninstallOnlyOnWin64=इसे सिर्फ़ 64-बिट Windows पर अनइंस्टॉल किया जा सकता है।
OnlyAdminCanUninstall=सिर्फ़ व्यवस्थापक के अधिकारों वाला उपयोगकर्ता ही इसे अनइंस्टॉल कर सकता है।
UninstallStatusLabel=आपके कंप्यूटर से %1 हटाए जाने तक इंतज़ार करें।
UninstalledAll=आपके कंप्यूटर से %1 सफलतापूर्वक हटा दिया गया।
UninstalledMost=%1 अनइंस्टॉल हो गया।%n%nकुछ आइटम नहीं हटाए जा सके। आप इन्हें खुद हटा सकते हैं।
UninstalledAndNeedsRestart=%1 को पूरी तरह अनइंस्टॉल करने के लिए कंप्यूटर फिर से शुरू करना होगा।%n%nक्या अभी फिर से शुरू करें?
UninstallDataCorrupted="%1" फ़ाइल खराब है। अनइंस्टॉल नहीं किया जा सकता

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=साझा फ़ाइल हटाएँ?
ConfirmDeleteSharedFile2=सिस्टम के मुताबिक नीचे दी गई साझा फ़ाइल का इस्तेमाल अब कोई प्रोग्राम नहीं करता। क्या अनइंस्टॉलर इस फ़ाइल को हटा दे?%n%nअगर कोई प्रोग्राम अब भी इस फ़ाइल का इस्तेमाल करता है, तो इसे हटाने से वह ठीक से काम करना बंद कर सकता है। अगर पक्का पता नहीं है तो “नहीं” चुनें। फ़ाइल को सिस्टम में रहने देने से कोई नुकसान नहीं होगा।
SharedFileNameLabel=फ़ाइल का नाम:
SharedFileLocationLabel=स्थान:
WizardUninstalling=अनइंस्टॉल की स्थिति
StatusUninstalling=%1 अनइंस्टॉल हो रहा है...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 इंस्टॉल हो रहा है।
ShutdownBlockReasonUninstallingApp=%1 अनइंस्टॉल हो रहा है।

[CustomMessages]
NameAndVersion=%1 संस्करण %2
AdditionalIcons=अतिरिक्त शॉर्टकट:
CreateDesktopIcon=डेस्कटॉप पर शॉर्टकट बनाएँ (&D)
CreateQuickLaunchIcon=क्विक लॉन्च में शॉर्टकट बनाएँ (&Q)
ProgramOnTheWeb=वेब पर %1
UninstallProgram=%1 अनइंस्टॉल करें
LaunchProgram=%1 शुरू करें
AssocFileExtension=%1 को %2 फ़ाइल एक्सटेंशन से जोड़ें (&A)
AssocingFileExtension=%1 को %2 फ़ाइल एक्सटेंशन से जोड़ा जा रहा है...
AutoStartProgramGroupDescription=स्टार्टअप:
AutoStartProgram=%1 अपने आप शुरू करें
AddonHostProgramNotFound=आपके चुने हुए फ़ोल्डर में %1 नहीं मिला।%n%nक्या आप फिर भी जारी रखना चाहते हैं?
ShortcutComment=FolderDock — टास्कबार पर फ़ोल्डर
UpgradeWithoutElevation=मौजूदा उपयोगकर्ता के लिए इंस्टॉल किए गए संस्करण को अपग्रेड करने के लिए सेटअप को व्यवस्थापक अधिकारों के बिना चलाएँ।
UninstallerMissing=FolderDock का पंजीकृत अनइंस्टॉलर नहीं मिला।
UninstallFailed=पिछला संस्करण नहीं हटाया जा सका (निकास कोड %1)।
UninstallTimeout=FolderDock का पिछला संस्करण तय समय में अनइंस्टॉल नहीं हुआ।
