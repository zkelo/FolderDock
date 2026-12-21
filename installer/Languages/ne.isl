; Adapted for FolderDock from the Inno Setup translation by Him Prasad Gautam.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=नेपाली
LanguageID=$0461
LanguageCodePage=0
DialogFontName=Nirmala UI
WelcomeFontName=Nirmala UI
DialogFontSize=10

[Messages]

; *** Application titles
SetupAppTitle=सेटअप
SetupWindowTitle=सेटअप - %1
UninstallAppTitle=कार्यक्रम हटाउने
UninstallAppFullTitle=%1 हटाउने

; *** Misc. common
InformationTitle=जानकारी
ConfirmTitle=पुष्टि गर्नुहोस्
ErrorTitle=त्रुटि

; *** SetupLdr messages
SetupLdrStartupMessage=%1 स्थापना गरिनेछ। के तपाईं अगाडि बढ्न चाहनुहुन्छ?
LdrCannotCreateTemp=अस्थायी फाइल बनाउन सकिएन। स्थापना रोकियो
LdrCannotExecTemp=अस्थायी फोल्डरमा भएको फाइल चलाउन सकिएन। स्थापना रोकियो
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1।%n%nत्रुटि %2: %3
SetupFileMissing=स्थापना फोल्डरमा %1 फाइल छैन। समस्या समाधान गर्नुहोस् वा कार्यक्रमको नयाँ प्रतिलिपि लिनुहोस्।
SetupFileCorrupt=सेटअपका फाइलहरू बिग्रिएका छन्। कार्यक्रमको नयाँ प्रतिलिपि लिनुहोस्।
SetupFileCorruptOrWrongVer=सेटअपका फाइलहरू बिग्रिएका छन् वा सेटअपको यस संस्करणसँग मिल्दैनन्। समस्या समाधान गर्नुहोस् वा कार्यक्रमको नयाँ प्रतिलिपि लिनुहोस्।
InvalidParameter=कमाण्ड लाइनमा अमान्य प्यारामिटर दिइएको छ:%n%n%1
SetupAlreadyRunning=सेटअप पहिल्यै चलिरहेको छ।
WindowsVersionNotSupported=यो कार्यक्रमले तपाईंको कम्प्युटरमा चलिरहेको Windows को संस्करणलाई समर्थन गर्दैन।
WindowsServicePackRequired=यो कार्यक्रमलाई %1 Service Pack %2 वा अझ नयाँ संस्करण चाहिन्छ।
NotOnThisPlatform=यो कार्यक्रम %1 मा चल्दैन।
OnlyOnThisPlatform=यो कार्यक्रम %1 मा मात्र चलाउन सकिन्छ।
OnlyOnTheseArchitectures=यो कार्यक्रम निम्न प्रोसेसर संरचनाका लागि बनाइएका Windows का संस्करणहरूमा मात्र स्थापना गर्न सकिन्छ:%n%n%1
WinVersionTooLowError=यो कार्यक्रमलाई %1 संस्करण %2 वा अझ नयाँ संस्करण चाहिन्छ।
WinVersionTooHighError=यो कार्यक्रम %1 संस्करण %2 वा त्यसपछिका संस्करणहरूमा स्थापना गर्न सकिँदैन।
AdminPrivilegesRequired=यो कार्यक्रम स्थापना गर्न तपाईंले प्रशासकका रूपमा साइन इन गरेको हुनुपर्छ।
PowerUserPrivilegesRequired=यो कार्यक्रम स्थापना गर्न तपाईंले प्रशासक वा Power Users समूहको सदस्यका रूपमा साइन इन गरेको हुनुपर्छ।
SetupAppRunningError=सेटअपले %1 चलिरहेको पत्ता लगायो।%n%nयस कार्यक्रमका चलिरहेका सबै प्रतिलिपिहरू बन्द गर्नुहोस्। त्यसपछि अगाडि बढ्न “ठीक छ” वा बाहिर निस्कन “रद्द गर्नुहोस्” मा क्लिक गर्नुहोस्।
UninstallAppRunningError=कार्यक्रम हटाउने उपकरणले %1 चलिरहेको पत्ता लगायो।%n%nयस कार्यक्रमका चलिरहेका सबै प्रतिलिपिहरू बन्द गर्नुहोस्। त्यसपछि अगाडि बढ्न “ठीक छ” वा बाहिर निस्कन “रद्द गर्नुहोस्” मा क्लिक गर्नुहोस्।

; *** Startup questions
PrivilegesRequiredOverrideTitle=स्थापना गर्ने तरिका छान्नुहोस्
PrivilegesRequiredOverrideInstruction=स्थापना गर्ने तरिका छान्नुहोस्
PrivilegesRequiredOverrideText1=तपाईंले %1 सबै प्रयोगकर्ताका लागि (प्रशासकको अधिकार आवश्यक पर्छ) वा आफ्ना लागि मात्र स्थापना गर्न सक्नुहुन्छ।
PrivilegesRequiredOverrideText2=तपाईंले %1 आफ्ना लागि मात्र वा सबै प्रयोगकर्ताका लागि (प्रशासकको अधिकार आवश्यक पर्छ) स्थापना गर्न सक्नुहुन्छ।
PrivilegesRequiredOverrideAllUsers=सबै प्रयोगकर्ताका लागि स्थापना गर्नुहोस् (&A)
PrivilegesRequiredOverrideAllUsersRecommended=सबै प्रयोगकर्ताका लागि स्थापना गर्नुहोस् (&A) (सिफारिस गरिएको)
PrivilegesRequiredOverrideCurrentUser=मेरा लागि मात्र स्थापना गर्नुहोस् (&M)
PrivilegesRequiredOverrideCurrentUserRecommended=मेरा लागि मात्र स्थापना गर्नुहोस् (&M) (सिफारिस गरिएको)

; *** Misc. errors
ErrorCreatingDir=सेटअपले “%1” फोल्डर बनाउन सकेन
ErrorTooManyFilesInDir=“%1” फोल्डरमा धेरै फाइल भएकाले नयाँ फाइल बनाउन सकिएन

; *** Setup common messages
ExitSetupTitle=सेटअपबाट बाहिर निस्कनुहोस्
ExitSetupMessage=स्थापना सकिएको छैन। अहिले बाहिर निस्कनुभयो भने कार्यक्रम स्थापना हुने छैन।%n%nस्थापना पूरा गर्न पछि फेरि सेटअप चलाउन सक्नुहुन्छ।%n%nसेटअपबाट बाहिर निस्कने हो?
AboutSetupMenuItem=सेटअपबारे (&A)...
AboutSetupTitle=सेटअपबारे
AboutSetupMessage=%1 संस्करण %2%n%3%n%n%1 को गृहपृष्ठ:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< पछाडि (&B)
ButtonNext=अर्को (&N) >
ButtonInstall=स्थापना गर्नुहोस् (&I)
ButtonOK=ठीक छ
ButtonCancel=रद्द गर्नुहोस्
ButtonYes=हो (&Y)
ButtonYesToAll=सबैका लागि हो (&A)
ButtonNo=होइन (&N)
ButtonNoToAll=सबैका लागि होइन (&O)
ButtonFinish=समाप्त गर्नुहोस् (&F)
ButtonBrowse=ब्राउज गर्नुहोस् (&B)...
ButtonWizardBrowse=ब्राउज गर्नुहोस् (&R)...
ButtonNewFolder=नयाँ फोल्डर बनाउनुहोस् (&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=सेटअपको भाषा छान्नुहोस्
SelectLanguageLabel=स्थापना गर्दा प्रयोग गर्ने भाषा छान्नुहोस्।

; *** Common wizard text
ClickNext=अगाडि बढ्न “अर्को” वा सेटअपबाट बाहिर निस्कन “रद्द गर्नुहोस्” मा क्लिक गर्नुहोस्।
BeveledLabel=
BrowseDialogTitle=फोल्डर खोज्नुहोस्
BrowseDialogLabel=तलको सूचीबाट फोल्डर छानेर “ठीक छ” मा क्लिक गर्नुहोस्।
NewFolderName=नयाँ फोल्डर

; *** "Welcome" wizard page
WelcomeLabel1=[name] स्थापना विजार्डमा स्वागत छ
WelcomeLabel2=तपाईंको कम्प्युटरमा [name/ver] स्थापना गरिनेछ।%n%nअगाडि बढ्नुअघि अरू सबै एपहरू बन्द गर्न सिफारिस गरिन्छ।

; *** "Password" wizard page
WizardPassword=पासवर्ड
PasswordLabel1=यो कार्यक्रम स्थापना गर्न पासवर्ड चाहिन्छ।
PasswordLabel3=पासवर्ड राखेर अगाडि बढ्न “अर्को” मा क्लिक गर्नुहोस्। पासवर्डमा ठूला र साना अक्षर फरक मानिन्छन्।
PasswordEditLabel=पासवर्ड (&P):
IncorrectPassword=तपाईंले राखेको पासवर्ड मिलेन। फेरि प्रयास गर्नुहोस्।

; *** "License Agreement" wizard page
WizardLicense=इजाजतपत्र सम्झौता
LicenseLabel=अगाडि बढ्नुअघि तलको महत्त्वपूर्ण जानकारी पढ्नुहोस्।
LicenseLabel3=तलको इजाजतपत्र सम्झौता पढ्नुहोस्। स्थापना जारी राख्न तपाईंले यो सम्झौताका सर्तहरू स्वीकार गर्नुपर्छ।
LicenseAccepted=म सम्झौताका सर्तहरू स्वीकार गर्छु (&A)
LicenseNotAccepted=म सम्झौताका सर्तहरू स्वीकार गर्दिनँ (&D)

; *** "Information" wizard pages
WizardInfoBefore=जानकारी
InfoBeforeLabel=अगाडि बढ्नुअघि तलको महत्त्वपूर्ण जानकारी पढ्नुहोस्।
InfoBeforeClickLabel=स्थापना जारी राख्न तयार भएपछि “अर्को” मा क्लिक गर्नुहोस्।
WizardInfoAfter=जानकारी
InfoAfterLabel=अगाडि बढ्नुअघि तलको महत्त्वपूर्ण जानकारी पढ्नुहोस्।
InfoAfterClickLabel=स्थापना जारी राख्न तयार भएपछि “अर्को” मा क्लिक गर्नुहोस्।

; *** "User Information" wizard page
WizardUserInfo=प्रयोगकर्ताको जानकारी
UserInfoDesc=आफ्नो विवरण राख्नुहोस्।
UserInfoName=प्रयोगकर्ताको नाम (&U):
UserInfoOrg=संस्था (&O):
UserInfoSerial=सिरियल नम्बर (&S):
UserInfoNameRequired=तपाईंले नाम राख्नुपर्छ।

; *** "Select Destination Location" wizard page
WizardSelectDir=स्थापना गर्ने स्थान छान्नुहोस्
SelectDirDesc=तपाईं [name] कहाँ स्थापना गर्न चाहनुहुन्छ?
SelectDirLabel3=सेटअपले [name] यो फोल्डरमा स्थापना गर्नेछ।
SelectDirBrowseLabel=अगाडि बढ्न “अर्को” मा क्लिक गर्नुहोस्। अर्को फोल्डर छान्न “ब्राउज गर्नुहोस्” मा क्लिक गर्नुहोस्।
DiskSpaceGBLabel=डिस्कमा कम्तीमा [gb] GB खाली ठाउँ चाहिन्छ।
DiskSpaceMBLabel=डिस्कमा कम्तीमा [mb] MB खाली ठाउँ चाहिन्छ।
CannotInstallToNetworkDrive=नेटवर्क ड्राइभमा स्थापना गर्न सकिँदैन।
CannotInstallToUNCPath=UNC पथमा स्थापना गर्न सकिँदैन।
InvalidPath=ड्राइभको अक्षरसहित पूरा पथ राख्नुहोस्, जस्तै:%n%nC:\APP%n%nवा यो ढाँचामा UNC पथ राख्नुहोस्:%n%n\\server\share
InvalidDrive=छानिएको ड्राइभ वा साझा UNC फोल्डर छैन वा त्यसमा पहुँच छैन। अर्को छान्नुहोस्।
DiskSpaceWarningTitle=डिस्कमा पर्याप्त खाली ठाउँ छैन
DiskSpaceWarning=स्थापना गर्न कम्तीमा %1 KB खाली ठाउँ चाहिन्छ, तर छानिएको ड्राइभमा %2 KB मात्र खाली छ।%n%nतैपनि अगाडि बढ्ने हो?
DirNameTooLong=फोल्डरको नाम वा पथ धेरै लामो छ।
InvalidDirName=फोल्डरको नाम मान्य छैन।
BadDirName32=फोल्डरको नाममा यीमध्ये कुनै पनि वर्ण राख्न सकिँदैन:%n%n%1
DirExistsTitle=फोल्डर पहिल्यै छ
DirExists=यो फोल्डर पहिल्यै छ:%n%n%1%n%nतैपनि त्यही फोल्डरमा स्थापना गर्ने हो?
DirDoesntExistTitle=फोल्डर छैन
DirDoesntExist=यो फोल्डर छैन:%n%n%1%n%nयो फोल्डर बनाउने हो?

; *** "Select Components" wizard page
WizardSelectComponents=अंशहरू छान्नुहोस्
SelectComponentsDesc=कुन कुन अंशहरू स्थापना गर्ने हो?
SelectComponentsLabel2=स्थापना गर्न चाहेका अंशहरूमा चिनो लगाउनुहोस् र नचाहेका अंशहरूबाट चिनो हटाउनुहोस्। अगाडि बढ्न तयार भएपछि “अर्को” मा क्लिक गर्नुहोस्।
FullInstallation=पूर्ण स्थापना
CompactInstallation=संक्षिप्त स्थापना
CustomInstallation=आफ्नो रोजाइअनुसार स्थापना
NoUninstallWarningTitle=अंशहरू पहिल्यै स्थापना गरिएका छन्
NoUninstallWarning=तपाईंको कम्प्युटरमा यी अंशहरू पहिल्यै स्थापना गरिएका छन्:%n%n%1%n%nचिनो हटाउँदैमा यी अंशहरू कम्प्युटरबाट हट्दैनन्।%n%nतैपनि अगाडि बढ्ने हो?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=छानिएका अंशहरूका लागि डिस्कमा कम्तीमा [gb] GB ठाउँ चाहिन्छ।
ComponentsDiskSpaceMBLabel=छानिएका अंशहरूका लागि डिस्कमा कम्तीमा [mb] MB ठाउँ चाहिन्छ।

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=थप कार्यहरू छान्नुहोस्
SelectTasksDesc=अरू कुन कुन कार्य गर्ने हो?
SelectTasksLabel2=[name] स्थापना गर्दा सेटअपले गर्नुपर्ने थप कार्यहरू छानेर “अर्को” मा क्लिक गर्नुहोस्।

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=स्टार्ट मेनुको फोल्डर छान्नुहोस्
SelectStartMenuFolderDesc=कार्यक्रमका सर्टकटहरू कहाँ राख्ने हो?
SelectStartMenuFolderLabel3=सेटअपले स्टार्ट मेनुको यो फोल्डरमा कार्यक्रमका सर्टकटहरू बनाउनेछ।
SelectStartMenuFolderBrowseLabel=अगाडि बढ्न “अर्को” मा क्लिक गर्नुहोस्। अर्को फोल्डर छान्न “ब्राउज गर्नुहोस्” मा क्लिक गर्नुहोस्।
MustEnterGroupName=फोल्डरको नाम राख्नुपर्छ।
GroupNameTooLong=फोल्डरको नाम वा पथ धेरै लामो छ।
InvalidGroupName=फोल्डरको नाम मान्य छैन।
BadGroupName=फोल्डरको नाममा यीमध्ये कुनै पनि वर्ण राख्न सकिँदैन:%n%n%1
NoProgramGroupCheck2=स्टार्ट मेनुमा फोल्डर नबनाउनुहोस् (&D)

; *** "Ready to Install" wizard page
WizardReady=स्थापना गर्न तयार
ReadyLabel1=तपाईंको कम्प्युटरमा [name] स्थापना गर्न सेटअप तयार छ।
ReadyLabel2a=स्थापना जारी राख्न “स्थापना गर्नुहोस्” मा क्लिक गर्नुहोस्। सेटिङहरू जाँच्न वा बदल्न “पछाडि” मा क्लिक गर्नुहोस्।
ReadyLabel2b=स्थापना जारी राख्न “स्थापना गर्नुहोस्” मा क्लिक गर्नुहोस्।
ReadyMemoUserInfo=प्रयोगकर्ताको जानकारी:
ReadyMemoDir=स्थापना गर्ने स्थान:
ReadyMemoType=स्थापनाको प्रकार:
ReadyMemoComponents=छानिएका अंशहरू:
ReadyMemoGroup=स्टार्ट मेनुको फोल्डर:
ReadyMemoTasks=थप कार्यहरू:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=फाइलहरू डाउनलोड हुँदै छन्...
ButtonStopDownload=डाउनलोड रोक्नुहोस् (&S)
StopDownload=के तपाईं साँच्चै डाउनलोड रोक्न चाहनुहुन्छ?
ErrorDownloadAborted=डाउनलोड रोकियो
ErrorDownloadFailed=डाउनलोड गर्न सकिएन: %1 %2
ErrorDownloadSizeFailed=आकार पत्ता लगाउन सकिएन: %1 %2
ErrorProgress=प्रगतिको विवरण मिलेन: %1 / %2
ErrorFileSize=फाइलको आकार मिलेन: अपेक्षित %1, भेटिएको %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=फाइलहरू झिकिँदै छन्...
ButtonStopExtraction=फाइल झिक्ने काम रोक्नुहोस् (&S)
StopExtraction=के तपाईं साँच्चै फाइल झिक्ने काम रोक्न चाहनुहुन्छ?
ErrorExtractionAborted=फाइल झिक्ने काम रोकियो
ErrorExtractionFailed=फाइल झिक्न सकिएन: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=पासवर्ड मिलेन
ArchiveIsCorrupted=अभिलेख बिग्रिएको छ
ArchiveUnsupportedFormat=अभिलेखको यो ढाँचा समर्थित छैन

; *** "Preparing to Install" wizard page
WizardPreparing=स्थापनाको तयारी हुँदै छ
PreparingDesc=सेटअपले तपाईंको कम्प्युटरमा [name] स्थापना गर्ने तयारी गरिरहेको छ।
PreviousInstallNotCompleted=अघिल्लो कार्यक्रम स्थापना गर्ने वा हटाउने काम पूरा भएको छैन। त्यो काम पूरा गर्न कम्प्युटर फेरि सुरु गर्नुपर्छ।%n%nकम्प्युटर फेरि सुरु भएपछि [name] को स्थापना पूरा गर्न पुनः सेटअप चलाउनुहोस्।
CannotContinue=सेटअप अगाडि बढ्न सक्दैन। बाहिर निस्कन “रद्द गर्नुहोस्” मा क्लिक गर्नुहोस्।
ApplicationsFound=सेटअपले अद्यावधिक गर्नुपर्ने फाइलहरू तलका एपहरूले प्रयोग गरिरहेका छन्। सेटअपलाई यी एपहरू स्वतः बन्द गर्न अनुमति दिन सिफारिस गरिन्छ।
ApplicationsFound2=सेटअपले अद्यावधिक गर्नुपर्ने फाइलहरू तलका एपहरूले प्रयोग गरिरहेका छन्। सेटअपलाई यी एपहरू स्वतः बन्द गर्न अनुमति दिन सिफारिस गरिन्छ। स्थापना पूरा भएपछि सेटअपले ती एपहरू फेरि खोल्ने प्रयास गर्नेछ।
CloseApplications=एपहरू स्वतः बन्द गर्नुहोस् (&A)
DontCloseApplications=एपहरू बन्द नगर्नुहोस् (&D)
ErrorCloseApplications=सेटअपले सबै एपहरू स्वतः बन्द गर्न सकेन। अगाडि बढ्नुअघि अद्यावधिक गर्नुपर्ने फाइलहरू प्रयोग गरिरहेका सबै एपहरू बन्द गर्न सिफारिस गरिन्छ।
PrepareToInstallNeedsRestart=स्थापना गर्न कम्प्युटर फेरि सुरु गर्नुपर्छ। कम्प्युटर फेरि सुरु भएपछि [name] को स्थापना पूरा गर्न पुनः सेटअप चलाउनुहोस्।%n%nके तपाईं अहिले नै कम्प्युटर फेरि सुरु गर्न चाहनुहुन्छ?

; *** "Installing" wizard page
WizardInstalling=स्थापना हुँदै छ
InstallingLabel=तपाईंको कम्प्युटरमा [name] स्थापना हुँदासम्म पर्खनुहोस्।

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] को स्थापना पूरा गर्ने अन्तिम चरण
FinishedLabelNoIcons=तपाईंको कम्प्युटरमा [name] स्थापना भयो।
FinishedLabel=तपाईंको कम्प्युटरमा [name] स्थापना भयो। अब सर्टकटहरू प्रयोग गरेर एप खोल्न सक्नुहुन्छ।
ClickFinish=सेटअपबाट बाहिर निस्कन “समाप्त गर्नुहोस्” मा क्लिक गर्नुहोस्।
FinishedRestartLabel=[name] को स्थापना पूरा गर्न कम्प्युटर फेरि सुरु गर्नुपर्छ। अहिले नै फेरि सुरु गर्ने हो?
FinishedRestartMessage=[name] को स्थापना पूरा गर्न कम्प्युटर फेरि सुरु गर्नुपर्छ।%n%nअहिले नै फेरि सुरु गर्ने हो?
ShowReadmeCheck=हो, म README फाइल हेर्न चाहन्छु
YesRadio=हो, अहिले नै कम्प्युटर फेरि सुरु गर्नुहोस् (&Y)
NoRadio=होइन, म पछि कम्प्युटर फेरि सुरु गर्नेछु (&N)
RunEntryExec=%1 चलाउनुहोस्
RunEntryShellExec=%1 हेर्नुहोस्

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=सेटअपलाई अर्को डिस्क चाहिन्छ
SelectDiskLabel2=डिस्क %1 राखेर “ठीक छ” मा क्लिक गर्नुहोस्।%n%nडिस्कका फाइलहरू तल देखाइएको फोल्डरभन्दा फरक फोल्डरमा छन् भने सही पथ राख्नुहोस् वा “ब्राउज गर्नुहोस्” मा क्लिक गर्नुहोस्।
PathLabel=पथ (&P):
FileNotInDir2=“%1” फाइल “%2” मा फेला परेन। सही डिस्क राख्नुहोस् वा अर्को फोल्डर छान्नुहोस्।
SelectDirectoryLabel=अर्को डिस्कको स्थान तोक्नुहोस्।

; *** Installation phase messages
SetupAborted=स्थापना पूरा भएन।%n%nसमस्या समाधान गरेर सेटअप फेरि चलाउनुहोस्।
AbortRetryIgnoreSelectAction=के गर्ने छान्नुहोस्
AbortRetryIgnoreRetry=फेरि प्रयास गर्नुहोस् (&T)
AbortRetryIgnoreIgnore=त्रुटि बेवास्ता गरेर अगाडि बढ्नुहोस् (&I)
AbortRetryIgnoreCancel=स्थापना रद्द गर्नुहोस्
RetryCancelSelectAction=के गर्ने छान्नुहोस्
RetryCancelRetry=फेरि प्रयास गर्नुहोस् (&T)
RetryCancelCancel=रद्द गर्नुहोस्

; *** Installation status messages
StatusClosingApplications=एपहरू बन्द हुँदै छन्...
StatusCreateDirs=फोल्डरहरू बनाइँदै छन्...
StatusExtractFiles=फाइलहरू झिकिँदै छन्...
StatusDownloadFiles=फाइलहरू डाउनलोड हुँदै छन्...
StatusCreateIcons=सर्टकटहरू बनाइँदै छन्...
StatusCreateIniEntries=INI प्रविष्टिहरू बनाइँदै छन्...
StatusCreateRegistryEntries=रजिस्ट्री प्रविष्टिहरू बनाइँदै छन्...
StatusRegisterFiles=फाइलहरू दर्ता हुँदै छन्...
StatusSavingUninstall=कार्यक्रम हटाउन आवश्यक जानकारी बचत हुँदै छ...
StatusRunProgram=स्थापना पूरा गरिँदै छ...
StatusRestartingApplications=एपहरू फेरि सुरु हुँदै छन्...
StatusRollback=परिवर्तनहरू उल्टाइँदै छन्...

; *** Misc. errors
ErrorInternal2=आन्तरिक त्रुटि: %1
ErrorFunctionFailedNoCode=%1 असफल भयो
ErrorFunctionFailed=%1 असफल भयो (कोड %2)
ErrorFunctionFailedWithMessage=%1 असफल भयो (कोड %2)।%n%3
ErrorExecutingProgram=फाइल चलाउन सकिएन:%n%1

; *** Registry errors
ErrorRegOpenKey=रजिस्ट्री कुञ्जी खोल्दा त्रुटि भयो:%n%1\%2
ErrorRegCreateKey=रजिस्ट्री कुञ्जी बनाउँदा त्रुटि भयो:%n%1\%2
ErrorRegWriteKey=रजिस्ट्री कुञ्जीमा लेख्दा त्रुटि भयो:%n%1\%2

; *** INI errors
ErrorIniEntry=“%1” फाइलमा INI प्रविष्टि बनाउँदा त्रुटि भयो।

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=यो फाइल छोड्नुहोस् (&S) (सिफारिस गरिँदैन)
FileAbortRetryIgnoreIgnoreNotRecommended=त्रुटि बेवास्ता गरेर अगाडि बढ्नुहोस् (&I) (सिफारिस गरिँदैन)
SourceIsCorrupted=स्रोत फाइल बिग्रिएको छ
SourceDoesntExist=स्रोत फाइल “%1” छैन
SourceVerificationFailed=स्रोत फाइल प्रमाणित गर्न सकिएन: %1
VerificationSignatureDoesntExist=हस्ताक्षर फाइल “%1” छैन
VerificationSignatureInvalid=हस्ताक्षर फाइल “%1” मान्य छैन
VerificationKeyNotFound=हस्ताक्षर फाइल “%1” ले अज्ञात कुञ्जी प्रयोग गर्छ
VerificationFileNameIncorrect=फाइलको नाम मिलेन
VerificationFileTagIncorrect=फाइलको ट्याग मिलेन
VerificationFileSizeIncorrect=फाइलको आकार मिलेन
VerificationFileHashIncorrect=फाइलको ह्यास मिलेन
ExistingFileReadOnly2=हालको फाइल पढ्न मात्र मिल्ने गरी राखिएकाले त्यसलाई बदल्न सकिएन।
ExistingFileReadOnlyRetry=“पढ्न मात्र मिल्ने” विकल्प हटाएर फेरि प्रयास गर्नुहोस् (&R)
ExistingFileReadOnlyKeepExisting=भइरहेको फाइल राख्नुहोस् (&K)
ErrorReadingExistingDest=भइरहेको फाइल पढ्दा त्रुटि भयो:
FileExistsSelectAction=के गर्ने छान्नुहोस्
FileExists2=फाइल पहिल्यै छ।
FileExistsOverwriteExisting=भइरहेको फाइल बदल्नुहोस् (&O)
FileExistsKeepExisting=भइरहेको फाइल राख्नुहोस् (&K)
FileExistsOverwriteOrKeepAll=अब बाँकी सबै फाइलमा यस्तै समस्या आएमा यही कार्य गर्नुहोस् (&D)
ExistingFileNewerSelectAction=के गर्ने छान्नुहोस्
ExistingFileNewer2=भइरहेको फाइल सेटअपले स्थापना गर्न खोजेको फाइलभन्दा नयाँ छ।
ExistingFileNewerOverwriteExisting=भइरहेको फाइल बदल्नुहोस् (&O)
ExistingFileNewerKeepExisting=भइरहेको फाइल राख्नुहोस् (&K) (सिफारिस गरिएको)
ExistingFileNewerOverwriteOrKeepAll=अब बाँकी सबै फाइलमा यस्तै समस्या आएमा यही कार्य गर्नुहोस् (&D)
ErrorChangingAttr=भइरहेको फाइलका विशेषताहरू बदल्दा त्रुटि भयो:
ErrorCreatingTemp=गन्तव्य फोल्डरमा फाइल बनाउँदा त्रुटि भयो:
ErrorReadingSource=स्रोत फाइल पढ्दा त्रुटि भयो:
ErrorCopying=फाइलको प्रतिलिपि बनाउँदा त्रुटि भयो:
ErrorDownloading=फाइल डाउनलोड गर्दा त्रुटि भयो:
ErrorExtracting=अभिलेखबाट फाइल झिक्दा त्रुटि भयो:
ErrorReplacingExistingFile=भइरहेको फाइल बदल्दा त्रुटि भयो:
ErrorRestartReplace=RestartReplace असफल भयो:
ErrorRenamingTemp=गन्तव्य फोल्डरमा फाइलको नाम बदल्दा त्रुटि भयो:
ErrorRegisterServer=DLL/OCX दर्ता गर्न सकिएन: %1
ErrorRegSvr32Failed=RegSvr32 असफल भयो (बहिर्गमन कोड %1)
ErrorRegisterTypeLib=टाइप लाइब्रेरी दर्ता गर्न सकिएन: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-बिट
UninstallDisplayNameMark64Bit=64-बिट
UninstallDisplayNameMarkAllUsers=सबै प्रयोगकर्ता
UninstallDisplayNameMarkCurrentUser=हालको प्रयोगकर्ता

; *** Post-installation errors
ErrorOpeningReadme=README फाइल खोल्दा त्रुटि भयो।
ErrorRestartingComputer=सेटअपले कम्प्युटर फेरि सुरु गर्न सकेन। कृपया आफैँ कम्प्युटर फेरि सुरु गर्नुहोस्।

; *** Uninstaller messages
UninstallNotFound=“%1” फाइल छैन। कार्यक्रम हटाउन सकिएन।
UninstallOpenError=“%1” फाइल खोल्न सकिएन। कार्यक्रम हटाउन सकिएन
UninstallUnsupportedVer=कार्यक्रम हटाउने उपकरणको यस संस्करणले “%1” लग फाइलको ढाँचा पहिचान गर्न सकेन। कार्यक्रम हटाउन सकिएन
UninstallUnknownEntry=कार्यक्रम हटाउने लगमा अज्ञात प्रविष्टि (%1) भेटियो
ConfirmUninstall=के तपाईं साँच्चै %1 र यसका सबै अंशहरू पूर्ण रूपमा हटाउन चाहनुहुन्छ?
UninstallOnlyOnWin64=यो कार्यक्रम 64-बिट Windows मा मात्र हटाउन सकिन्छ।
OnlyAdminCanUninstall=प्रशासकको अधिकार भएको प्रयोगकर्ताले मात्र यो कार्यक्रम हटाउन सक्छ।
UninstallStatusLabel=तपाईंको कम्प्युटरबाट %1 हटाउँदासम्म पर्खनुहोस्।
UninstalledAll=तपाईंको कम्प्युटरबाट %1 सफलतापूर्वक हटाइयो।
UninstalledMost=%1 हटाउने काम सकियो।%n%nकेही अंशहरू हटाउन सकिएन। ती तपाईं आफैँले हटाउन सक्नुहुन्छ।
UninstalledAndNeedsRestart=%1 हटाउने काम पूरा गर्न कम्प्युटर फेरि सुरु गर्नुपर्छ।%n%nअहिले नै फेरि सुरु गर्ने हो?
UninstallDataCorrupted=“%1” फाइल बिग्रिएको छ। कार्यक्रम हटाउन सकिएन

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=साझा फाइल हटाउने हो?
ConfirmDeleteSharedFile2=प्रणालीका अनुसार यो साझा फाइल अब कुनै पनि कार्यक्रमले प्रयोग गरिरहेको छैन। यो फाइल हटाउने हो?%n%nकुनै कार्यक्रमले अझै पनि यो फाइल प्रयोग गरिरहेको छ भने फाइल हटाएपछि त्यसले राम्ररी काम नगर्न सक्छ। निश्चित हुनुहुन्न भने “होइन” छान्नुहोस्। यो फाइल कम्प्युटरमा राखिरहँदा कुनै हानि हुँदैन।
SharedFileNameLabel=फाइलको नाम:
SharedFileLocationLabel=स्थान:
WizardUninstalling=कार्यक्रम हटाउने कामको स्थिति
StatusUninstalling=%1 हटाइँदै छ...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 स्थापना हुँदै छ।
ShutdownBlockReasonUninstallingApp=%1 हटाइँदै छ।

[CustomMessages]
NameAndVersion=%1 संस्करण %2
AdditionalIcons=थप सर्टकटहरू:
CreateDesktopIcon=डेस्कटपमा सर्टकट बनाउनुहोस् (&D)
CreateQuickLaunchIcon=क्विक लन्चमा सर्टकट बनाउनुहोस् (&Q)
ProgramOnTheWeb=वेबमा %1
UninstallProgram=%1 हटाउनुहोस्
LaunchProgram=%1 खोल्नुहोस्
AssocFileExtension=%1 लाई %2 फाइल एक्सटेन्सनसँग जोड्नुहोस् (&A)
AssocingFileExtension=%1 लाई %2 फाइल एक्सटेन्सनसँग जोडिँदै छ...
AutoStartProgramGroupDescription=स्टार्टअप:
AutoStartProgram=%1 स्वतः सुरु गर्नुहोस्
AddonHostProgramNotFound=तपाईंले छान्नुभएको फोल्डरमा %1 फेला परेन।%n%nतैपनि अगाडि बढ्ने हो?
ShortcutComment=FolderDock — टास्कबारमा फोल्डरहरू
UpgradeWithoutElevation=हालको प्रयोगकर्ताका लागि स्थापित संस्करण अपग्रेड गर्न प्रशासकको अधिकारबिना सेटअप चलाउनुहोस्।
UninstallerMissing=FolderDock हटाउन दर्ता गरिएको कार्यक्रम फेला परेन।
UninstallFailed=अघिल्लो संस्करण हटाउन सकिएन (बहिर्गमन कोड %1)।
UninstallTimeout=तोकिएको समयभित्र FolderDock को अघिल्लो संस्करण हटाउने काम पूरा भएन।
