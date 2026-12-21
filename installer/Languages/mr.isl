; Rewritten for FolderDock using the Inno Setup catalog. See LICENSE.txt.
; Earlier translation by Ajay Nandeshwar and Prashant Shinde.

[LangOptions]
LanguageName=मराठी
LanguageID=$044E
LanguageCodePage=0
DialogFontName=Nirmala UI
WelcomeFontName=Nirmala UI
DialogFontSize=10

[Messages]

; *** Application titles
SetupAppTitle=सेटअप
SetupWindowTitle=सेटअप - %1
UninstallAppTitle=अनइन्स्टॉल
UninstallAppFullTitle=%1 अनइन्स्टॉल

; *** Misc. common
InformationTitle=माहिती
ConfirmTitle=पुष्टी करा
ErrorTitle=त्रुटी

; *** SetupLdr messages
SetupLdrStartupMessage=यामुळे %1 इन्स्टॉल होईल. पुढे जायचे का?
LdrCannotCreateTemp=तात्पुरती फाइल तयार करता आली नाही. सेटअप थांबवला
LdrCannotExecTemp=तात्पुरत्या फोल्डरमधील फाइल चालवता आली नाही. सेटअप थांबवला
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nत्रुटी %2: %3
SetupFileMissing=इन्स्टॉलेशनच्या फोल्डरमध्ये %1 ही फाइल नाही. समस्या सोडवा किंवा प्रोग्रामची नवीन प्रत मिळवा.
SetupFileCorrupt=सेटअपच्या फाइली खराब झाल्या आहेत. प्रोग्रामची नवीन प्रत मिळवा.
SetupFileCorruptOrWrongVer=सेटअपच्या फाइली खराब झाल्या आहेत किंवा सेटअपच्या या आवृत्तीशी सुसंगत नाहीत. समस्या सोडवा किंवा प्रोग्रामची नवीन प्रत मिळवा.
InvalidParameter=कमांड लाइनवर अवैध पॅरामीटर दिला आहे:%n%n%1
SetupAlreadyRunning=सेटअप आधीच चालू आहे.
WindowsVersionNotSupported=तुमच्या संगणकावरील Windows च्या आवृत्तीला हा प्रोग्राम समर्थन देत नाही.
WindowsServicePackRequired=या प्रोग्रामसाठी %1 सर्व्हिस पॅक %2 किंवा त्यानंतरची आवृत्ती आवश्यक आहे.
NotOnThisPlatform=हा प्रोग्राम %1 वर चालणार नाही.
OnlyOnThisPlatform=हा प्रोग्राम %1 वरच चालवावा लागेल.
OnlyOnTheseArchitectures=हा प्रोग्राम फक्त खालील प्रोसेसर आर्किटेक्चरसाठी तयार केलेल्या Windows च्या आवृत्त्यांवर इन्स्टॉल करता येतो:%n%n%1
WinVersionTooLowError=या प्रोग्रामसाठी %1 ची आवृत्ती %2 किंवा त्यानंतरची आवृत्ती आवश्यक आहे.
WinVersionTooHighError=हा प्रोग्राम %1 च्या आवृत्ती %2 वर किंवा त्यानंतरच्या कोणत्याही आवृत्तीवर इन्स्टॉल करता येत नाही.
AdminPrivilegesRequired=हा प्रोग्राम इन्स्टॉल करताना तुम्ही प्रशासक म्हणून साइन इन केलेले असणे आवश्यक आहे.
PowerUserPrivilegesRequired=हा प्रोग्राम इन्स्टॉल करताना तुम्ही प्रशासक किंवा Power Users गटाचे सदस्य म्हणून साइन इन केलेले असणे आवश्यक आहे.
SetupAppRunningError=सेटअपला आढळले की सध्या %1 चालू आहे.%n%nतो जिथे जिथे चालू आहे तिथे बंद करा. मग पुढे जाण्यासाठी “ठीक आहे” किंवा बाहेर पडण्यासाठी “रद्द करा” वर क्लिक करा.
UninstallAppRunningError=अनइन्स्टॉलरला आढळले की सध्या %1 चालू आहे.%n%nतो जिथे जिथे चालू आहे तिथे बंद करा. मग पुढे जाण्यासाठी “ठीक आहे” किंवा बाहेर पडण्यासाठी “रद्द करा” वर क्लिक करा.

; *** Startup questions
PrivilegesRequiredOverrideTitle=सेटअपसाठी इन्स्टॉलेशनची पद्धत निवडा
PrivilegesRequiredOverrideInstruction=इन्स्टॉलेशनची पद्धत निवडा
PrivilegesRequiredOverrideText1=तुम्ही %1 सर्व वापरकर्त्यांसाठी (प्रशासकीय अधिकार आवश्यक) किंवा फक्त स्वतःसाठी इन्स्टॉल करू शकता.
PrivilegesRequiredOverrideText2=तुम्ही %1 फक्त स्वतःसाठी किंवा सर्व वापरकर्त्यांसाठी (प्रशासकीय अधिकार आवश्यक) इन्स्टॉल करू शकता.
PrivilegesRequiredOverrideAllUsers=सर्व वापरकर्त्यांसाठी इन्स्टॉल करा (&A)
PrivilegesRequiredOverrideAllUsersRecommended=सर्व वापरकर्त्यांसाठी इन्स्टॉल करा (&A) (शिफारस केलेले)
PrivilegesRequiredOverrideCurrentUser=फक्त माझ्यासाठी इन्स्टॉल करा (&M)
PrivilegesRequiredOverrideCurrentUserRecommended=फक्त माझ्यासाठी इन्स्टॉल करा (&M) (शिफारस केलेले)

; *** Misc. errors
ErrorCreatingDir=सेटअपला "%1" हे फोल्डर तयार करता आले नाही
ErrorTooManyFilesInDir="%1" या फोल्डरमध्ये खूप जास्त फाइली असल्याने नवीन फाइल तयार करता आली नाही

; *** Setup common messages
ExitSetupTitle=सेटअपमधून बाहेर पडा
ExitSetupMessage=सेटअप पूर्ण झालेला नाही. आता बाहेर पडल्यास प्रोग्राम इन्स्टॉल होणार नाही.%n%nइन्स्टॉलेशन पूर्ण करण्यासाठी तुम्ही नंतर सेटअप पुन्हा चालवू शकता.%n%nसेटअपमधून बाहेर पडायचे का?
AboutSetupMenuItem=सेटअपबद्दल (&A)...
AboutSetupTitle=सेटअपबद्दल
AboutSetupMessage=%1 आवृत्ती %2%n%3%n%n%1 चे मुख्यपृष्ठ:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< मागे (&B)
ButtonNext=पुढे (&N) >
ButtonInstall=इन्स्टॉल करा (&I)
ButtonOK=ठीक आहे
ButtonCancel=रद्द करा
ButtonYes=होय (&Y)
ButtonYesToAll=सर्वांसाठी होय (&A)
ButtonNo=नाही (&N)
ButtonNoToAll=सर्वांसाठी नाही (&O)
ButtonFinish=पूर्ण करा (&F)
ButtonBrowse=ब्राउझ करा (&B)...
ButtonWizardBrowse=ब्राउझ करा (&R)...
ButtonNewFolder=नवीन फोल्डर तयार करा (&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=सेटअपची भाषा निवडा
SelectLanguageLabel=इन्स्टॉलेशनदरम्यान वापरायची भाषा निवडा.

; *** Common wizard text
ClickNext=पुढे जाण्यासाठी “पुढे” किंवा सेटअपमधून बाहेर पडण्यासाठी “रद्द करा” वर क्लिक करा.
BeveledLabel=
BrowseDialogTitle=फोल्डर शोधा
BrowseDialogLabel=खालील यादीतून फोल्डर निवडा आणि “ठीक आहे” वर क्लिक करा.
NewFolderName=नवीन फोल्डर

; *** "Welcome" wizard page
WelcomeLabel1=[name] सेटअप विझार्डमध्ये तुमचे स्वागत आहे
WelcomeLabel2=यामुळे तुमच्या संगणकावर [name/ver] इन्स्टॉल होईल.%n%nपुढे जाण्यापूर्वी इतर सर्व ॲप्स बंद करण्याची शिफारस केली जाते.

; *** "Password" wizard page
WizardPassword=पासवर्ड
PasswordLabel1=हे इन्स्टॉलेशन पासवर्डने संरक्षित केले आहे.
PasswordLabel3=पासवर्ड टाका आणि पुढे जाण्यासाठी “पुढे” वर क्लिक करा. पासवर्डमध्ये मोठी आणि छोटी अक्षरे वेगवेगळी मानली जातात.
PasswordEditLabel=पासवर्ड (&P):
IncorrectPassword=तुम्ही टाकलेला पासवर्ड चुकीचा आहे. पुन्हा प्रयत्न करा.

; *** "License Agreement" wizard page
WizardLicense=परवाना करार
LicenseLabel=पुढे जाण्यापूर्वी खालील महत्त्वाची माहिती वाचा.
LicenseLabel3=खालील परवाना करार वाचा. इन्स्टॉलेशन सुरू ठेवण्यासाठी या करारातील अटी तुम्हाला मान्य असणे आवश्यक आहे.
LicenseAccepted=मला हा करार मान्य आहे (&A)
LicenseNotAccepted=मला हा करार मान्य नाही (&D)

; *** "Information" wizard pages
WizardInfoBefore=माहिती
InfoBeforeLabel=पुढे जाण्यापूर्वी खालील महत्त्वाची माहिती वाचा.
InfoBeforeClickLabel=सेटअप सुरू ठेवण्यासाठी तयार झाल्यावर “पुढे” वर क्लिक करा.
WizardInfoAfter=माहिती
InfoAfterLabel=पुढे जाण्यापूर्वी खालील महत्त्वाची माहिती वाचा.
InfoAfterClickLabel=सेटअप सुरू ठेवण्यासाठी तयार झाल्यावर “पुढे” वर क्लिक करा.

; *** "User Information" wizard page
WizardUserInfo=वापरकर्त्याची माहिती
UserInfoDesc=तुमची माहिती भरा.
UserInfoName=वापरकर्तानाव (&U):
UserInfoOrg=संस्था (&O):
UserInfoSerial=अनुक्रमांक (&S):
UserInfoNameRequired=नाव भरणे आवश्यक आहे.

; *** "Select Destination Location" wizard page
WizardSelectDir=इन्स्टॉलेशनचे ठिकाण निवडा
SelectDirDesc=[name] कुठे इन्स्टॉल करायचे?
SelectDirLabel3=सेटअप खालील फोल्डरमध्ये [name] इन्स्टॉल करेल.
SelectDirBrowseLabel=पुढे जाण्यासाठी “पुढे” वर क्लिक करा. दुसरे फोल्डर निवडण्यासाठी “ब्राउझ करा” वर क्लिक करा.
DiskSpaceGBLabel=डिस्कवर किमान [gb] GB मोकळी जागा आवश्यक आहे.
DiskSpaceMBLabel=डिस्कवर किमान [mb] MB मोकळी जागा आवश्यक आहे.
CannotInstallToNetworkDrive=नेटवर्क ड्राइव्हवर इन्स्टॉल करता येत नाही.
CannotInstallToUNCPath=UNC मार्गावर इन्स्टॉल करता येत नाही.
InvalidPath=ड्राइव्हच्या अक्षरासह पूर्ण मार्ग टाका. उदाहरणार्थ:%n%nC:\APP%n%nकिंवा या स्वरूपात UNC मार्ग टाका:%n%n\\server\share
InvalidDrive=निवडलेला ड्राइव्ह किंवा UNC शेअर अस्तित्वात नाही किंवा त्यात प्रवेश करता येत नाही. दुसरा निवडा.
DiskSpaceWarningTitle=डिस्कवर पुरेशी जागा नाही
DiskSpaceWarning=इन्स्टॉलेशनसाठी किमान %1 KB मोकळी जागा आवश्यक आहे. निवडलेल्या ड्राइव्हवर फक्त %2 KB उपलब्ध आहे.%n%nतरीही पुढे जायचे का?
DirNameTooLong=फोल्डरचे नाव किंवा मार्ग खूप लांब आहे.
InvalidDirName=फोल्डरचे नाव वैध नाही.
BadDirName32=फोल्डरच्या नावात खालीलपैकी कोणतेही चिन्ह वापरता येत नाही:%n%n%1
DirExistsTitle=फोल्डर आधीच आहे
DirExists=हे फोल्डर आधीच आहे:%n%n%1%n%nतरीही याच फोल्डरमध्ये इन्स्टॉल करायचे का?
DirDoesntExistTitle=फोल्डर अस्तित्वात नाही
DirDoesntExist=हे फोल्डर अस्तित्वात नाही:%n%n%1%n%nहे फोल्डर तयार करायचे का?

; *** "Select Components" wizard page
WizardSelectComponents=घटक निवडा
SelectComponentsDesc=कोणते घटक इन्स्टॉल करायचे?
SelectComponentsLabel2=इन्स्टॉल करायचे घटक निवडा. नको असलेल्या घटकांची निवड रद्द करा. पुढे जाण्यासाठी तयार झाल्यावर “पुढे” वर क्लिक करा.
FullInstallation=संपूर्ण इन्स्टॉलेशन
CompactInstallation=किमान इन्स्टॉलेशन
CustomInstallation=सानुकूल इन्स्टॉलेशन
NoUninstallWarningTitle=घटक आधीच आहेत
NoUninstallWarning=तुमच्या संगणकावर खालील घटक आधीच इन्स्टॉल असल्याचे सेटअपला आढळले:%n%n%1%n%nया घटकांची निवड रद्द केल्याने ते अनइन्स्टॉल होणार नाहीत.%n%nतरीही पुढे जायचे का?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=सध्याच्या निवडीसाठी डिस्कवर किमान [gb] GB जागा आवश्यक आहे.
ComponentsDiskSpaceMBLabel=सध्याच्या निवडीसाठी डिस्कवर किमान [mb] MB जागा आवश्यक आहे.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=अतिरिक्त कामे निवडा
SelectTasksDesc=कोणती अतिरिक्त कामे करायची?
SelectTasksLabel2=[name] इन्स्टॉल करताना सेटअपने करावयाची अतिरिक्त कामे निवडा आणि “पुढे” वर क्लिक करा.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=स्टार्ट मेनूमधील फोल्डर निवडा
SelectStartMenuFolderDesc=सेटअपने प्रोग्रामचे शॉर्टकट कुठे ठेवावेत?
SelectStartMenuFolderLabel3=सेटअप स्टार्ट मेनूमधील खालील फोल्डरमध्ये प्रोग्रामचे शॉर्टकट तयार करेल.
SelectStartMenuFolderBrowseLabel=पुढे जाण्यासाठी “पुढे” वर क्लिक करा. दुसरे फोल्डर निवडण्यासाठी “ब्राउझ करा” वर क्लिक करा.
MustEnterGroupName=फोल्डरचे नाव भरणे आवश्यक आहे.
GroupNameTooLong=फोल्डरचे नाव किंवा मार्ग खूप लांब आहे.
InvalidGroupName=फोल्डरचे नाव वैध नाही.
BadGroupName=फोल्डरच्या नावात खालीलपैकी कोणतेही चिन्ह वापरता येत नाही:%n%n%1
NoProgramGroupCheck2=स्टार्ट मेनूमध्ये फोल्डर तयार करू नका (&D)

; *** "Ready to Install" wizard page
WizardReady=इन्स्टॉल करण्यासाठी तयार
ReadyLabel1=तुमच्या संगणकावर [name] चे इन्स्टॉलेशन सुरू करण्यासाठी सेटअप तयार आहे.
ReadyLabel2a=इन्स्टॉलेशन सुरू ठेवण्यासाठी “इन्स्टॉल करा” वर क्लिक करा. सेटिंग्ज तपासण्यासाठी किंवा बदलण्यासाठी “मागे” वर क्लिक करा.
ReadyLabel2b=इन्स्टॉलेशन सुरू ठेवण्यासाठी “इन्स्टॉल करा” वर क्लिक करा.
ReadyMemoUserInfo=वापरकर्त्याची माहिती:
ReadyMemoDir=इन्स्टॉलेशनचे ठिकाण:
ReadyMemoType=सेटअपचा प्रकार:
ReadyMemoComponents=निवडलेले घटक:
ReadyMemoGroup=स्टार्ट मेनूमधील फोल्डर:
ReadyMemoTasks=अतिरिक्त कामे:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=फाइली डाउनलोड होत आहेत...
ButtonStopDownload=डाउनलोड थांबवा (&S)
StopDownload=तुम्हाला नक्की डाउनलोड थांबवायचे आहे का?
ErrorDownloadAborted=डाउनलोड थांबवले
ErrorDownloadFailed=डाउनलोड अयशस्वी झाले: %1 %2
ErrorDownloadSizeFailed=आकार समजू शकला नाही: %1 %2
ErrorProgress=अवैध प्रगती: %2 पैकी %1
ErrorFileSize=फाइलचा आकार वैध नाही: अपेक्षित %1, प्रत्यक्षात %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=संग्रहातून फाइली बाहेर काढत आहोत...
ButtonStopExtraction=फाइली बाहेर काढणे थांबवा (&S)
StopExtraction=तुम्हाला नक्की फाइली बाहेर काढणे थांबवायचे आहे का?
ErrorExtractionAborted=फाइली बाहेर काढणे थांबवले
ErrorExtractionFailed=फाइली बाहेर काढता आल्या नाहीत: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=पासवर्ड चुकीचा आहे
ArchiveIsCorrupted=संग्रह खराब झाला आहे
ArchiveUnsupportedFormat=संग्रहाचे हे स्वरूप समर्थित नाही

; *** "Preparing to Install" wizard page
WizardPreparing=इन्स्टॉलेशनची तयारी
PreparingDesc=सेटअप तुमच्या संगणकावर [name] इन्स्टॉल करण्याची तयारी करत आहे.
PreviousInstallNotCompleted=आधीच्या एका प्रोग्रामचे इन्स्टॉलेशन किंवा तो काढण्याची प्रक्रिया पूर्ण झालेली नाही. ती पूर्ण करण्यासाठी संगणक पुन्हा सुरू करावा लागेल.%n%nसंगणक पुन्हा सुरू झाल्यावर [name] चे इन्स्टॉलेशन पूर्ण करण्यासाठी सेटअप पुन्हा चालवा.
CannotContinue=सेटअप सुरू ठेवता येत नाही. बाहेर पडण्यासाठी “रद्द करा” वर क्लिक करा.
ApplicationsFound=सेटअपला ज्या फाइली अपडेट करायच्या आहेत त्या खालील ॲप्स वापरत आहेत. ही ॲप्स आपोआप बंद करण्याची परवानगी सेटअपला देण्याची शिफारस केली जाते.
ApplicationsFound2=सेटअपला ज्या फाइली अपडेट करायच्या आहेत त्या खालील ॲप्स वापरत आहेत. ही ॲप्स आपोआप बंद करण्याची परवानगी सेटअपला देण्याची शिफारस केली जाते. इन्स्टॉलेशन पूर्ण झाल्यावर सेटअप ही ॲप्स पुन्हा सुरू करण्याचा प्रयत्न करेल.
CloseApplications=ॲप्स आपोआप बंद करा (&A)
DontCloseApplications=ॲप्स बंद करू नका (&D)
ErrorCloseApplications=सेटअपला सर्व ॲप्स आपोआप बंद करता आली नाहीत. पुढे जाण्यापूर्वी अपडेट करायच्या फाइली वापरणारी सर्व ॲप्स बंद करण्याची शिफारस केली जाते.
PrepareToInstallNeedsRestart=सेटअपला तुमचा संगणक पुन्हा सुरू करावा लागेल. संगणक पुन्हा सुरू झाल्यावर [name] चे इन्स्टॉलेशन पूर्ण करण्यासाठी सेटअप पुन्हा चालवा.%n%nआता संगणक पुन्हा सुरू करायचा का?

; *** "Installing" wizard page
WizardInstalling=इन्स्टॉल होत आहे
InstallingLabel=तुमच्या संगणकावर [name] इन्स्टॉल होईपर्यंत थांबा.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] सेटअप विझार्डचा अंतिम टप्पा
FinishedLabelNoIcons=तुमच्या संगणकावर [name] इन्स्टॉल झाले आहे.
FinishedLabel=तुमच्या संगणकावर [name] इन्स्टॉल झाले आहे. तयार झालेले शॉर्टकट वापरून ॲप सुरू करता येते.
ClickFinish=सेटअपमधून बाहेर पडण्यासाठी “पूर्ण करा” वर क्लिक करा.
FinishedRestartLabel=[name] चे इन्स्टॉलेशन पूर्ण करण्यासाठी संगणक पुन्हा सुरू करावा लागेल. आता पुन्हा सुरू करायचा का?
FinishedRestartMessage=[name] चे इन्स्टॉलेशन पूर्ण करण्यासाठी संगणक पुन्हा सुरू करावा लागेल.%n%nआता पुन्हा सुरू करायचा का?
ShowReadmeCheck=होय, मला README फाइल पाहायची आहे
YesRadio=होय, आता संगणक पुन्हा सुरू करा (&Y)
NoRadio=नाही, मी नंतर संगणक पुन्हा सुरू करेन (&N)
RunEntryExec=%1 चालवा
RunEntryShellExec=%1 पहा

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=सेटअपला पुढील डिस्क आवश्यक आहे
SelectDiskLabel2=डिस्क %1 घाला आणि “ठीक आहे” वर क्लिक करा.%n%nया डिस्कवरील फाइली खाली दाखवलेल्या फोल्डरऐवजी दुसऱ्या फोल्डरमध्ये असतील, तर योग्य मार्ग टाका किंवा “ब्राउझ करा” वर क्लिक करा.
PathLabel=मार्ग (&P):
FileNotInDir2="%2" मध्ये "%1" ही फाइल सापडली नाही. योग्य डिस्क घाला किंवा दुसरे फोल्डर निवडा.
SelectDirectoryLabel=पुढील डिस्कचे ठिकाण सांगा.

; *** Installation phase messages
SetupAborted=सेटअप पूर्ण झाला नाही.%n%nसमस्या सोडवा आणि सेटअप पुन्हा चालवा.
AbortRetryIgnoreSelectAction=कृती निवडा
AbortRetryIgnoreRetry=पुन्हा प्रयत्न करा (&T)
AbortRetryIgnoreIgnore=त्रुटीकडे दुर्लक्ष करून पुढे जा (&I)
AbortRetryIgnoreCancel=इन्स्टॉलेशन रद्द करा
RetryCancelSelectAction=कृती निवडा
RetryCancelRetry=पुन्हा प्रयत्न करा (&T)
RetryCancelCancel=रद्द करा

; *** Installation status messages
StatusClosingApplications=ॲप्स बंद करत आहोत...
StatusCreateDirs=फोल्डर तयार करत आहोत...
StatusExtractFiles=संग्रहातून फाइली बाहेर काढत आहोत...
StatusDownloadFiles=फाइली डाउनलोड होत आहेत...
StatusCreateIcons=शॉर्टकट तयार करत आहोत...
StatusCreateIniEntries=INI नोंदी तयार करत आहोत...
StatusCreateRegistryEntries=रेजिस्ट्री नोंदी तयार करत आहोत...
StatusRegisterFiles=फाइलींची नोंदणी करत आहोत...
StatusSavingUninstall=अनइन्स्टॉल करण्याची माहिती जतन करत आहोत...
StatusRunProgram=इन्स्टॉलेशन पूर्ण करत आहोत...
StatusRestartingApplications=ॲप्स पुन्हा सुरू करत आहोत...
StatusRollback=बदल पूर्ववत करत आहोत...

; *** Misc. errors
ErrorInternal2=अंतर्गत त्रुटी: %1
ErrorFunctionFailedNoCode=%1 अयशस्वी झाले
ErrorFunctionFailed=%1 अयशस्वी झाले. कोड %2
ErrorFunctionFailedWithMessage=%1 अयशस्वी झाले. कोड %2.%n%3
ErrorExecutingProgram=फाइल चालवता आली नाही:%n%1

; *** Registry errors
ErrorRegOpenKey=रेजिस्ट्री की उघडताना त्रुटी:%n%1\%2
ErrorRegCreateKey=रेजिस्ट्री की तयार करताना त्रुटी:%n%1\%2
ErrorRegWriteKey=रेजिस्ट्री कीमध्ये लिहिताना त्रुटी:%n%1\%2

; *** INI errors
ErrorIniEntry="%1" फाइलमध्ये INI नोंद तयार करताना त्रुटी आली.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=ही फाइल वगळा (&S) (शिफारस केलेली नाही)
FileAbortRetryIgnoreIgnoreNotRecommended=त्रुटीकडे दुर्लक्ष करून पुढे जा (&I) (शिफारस केलेली नाही)
SourceIsCorrupted=मूळ फाइल खराब झाली आहे
SourceDoesntExist=मूळ फाइल "%1" अस्तित्वात नाही
SourceVerificationFailed=मूळ फाइलची पडताळणी अयशस्वी झाली: %1
VerificationSignatureDoesntExist=स्वाक्षरीची "%1" फाइल अस्तित्वात नाही
VerificationSignatureInvalid=स्वाक्षरीची "%1" फाइल अवैध आहे
VerificationKeyNotFound=स्वाक्षरीच्या "%1" फाइलमध्ये अज्ञात की वापरली आहे
VerificationFileNameIncorrect=फाइलचे नाव चुकीचे आहे
VerificationFileTagIncorrect=फाइलचा टॅग चुकीचा आहे
VerificationFileSizeIncorrect=फाइलचा आकार चुकीचा आहे
VerificationFileHashIncorrect=फाइलचा हॅश चुकीचा आहे
ExistingFileReadOnly2=सध्याच्या फाइलवर “फक्त वाचण्यासाठी” हे बंधन असल्याने ती बदलता आली नाही.
ExistingFileReadOnlyRetry=“फक्त वाचण्यासाठी” हे बंधन काढून पुन्हा प्रयत्न करा (&R)
ExistingFileReadOnlyKeepExisting=सध्याची फाइल ठेवा (&K)
ErrorReadingExistingDest=सध्याची फाइल वाचताना त्रुटी आली:
FileExistsSelectAction=कृती निवडा
FileExists2=फाइल आधीच अस्तित्वात आहे.
FileExistsOverwriteExisting=सध्याच्या फाइलवर लिहा (&O)
FileExistsKeepExisting=सध्याची फाइल ठेवा (&K)
FileExistsOverwriteOrKeepAll=यापुढे असा प्रश्न आल्यास प्रत्येक वेळी हीच कृती करा (&D)
ExistingFileNewerSelectAction=कृती निवडा
ExistingFileNewer2=सेटअप जी फाइल इन्स्टॉल करण्याचा प्रयत्न करत आहे तिच्यापेक्षा सध्याची फाइल नवीन आहे.
ExistingFileNewerOverwriteExisting=सध्याच्या फाइलवर लिहा (&O)
ExistingFileNewerKeepExisting=सध्याची फाइल ठेवा (&K) (शिफारस केलेले)
ExistingFileNewerOverwriteOrKeepAll=यापुढे असा प्रश्न आल्यास प्रत्येक वेळी हीच कृती करा (&D)
ErrorChangingAttr=सध्याच्या फाइलचे गुणधर्म बदलताना त्रुटी आली:
ErrorCreatingTemp=गंतव्य फोल्डरमध्ये फाइल तयार करताना त्रुटी आली:
ErrorReadingSource=मूळ फाइल वाचताना त्रुटी आली:
ErrorCopying=फाइल कॉपी करताना त्रुटी आली:
ErrorDownloading=फाइल डाउनलोड करताना त्रुटी आली:
ErrorExtracting=संग्रहातून फाइली बाहेर काढताना त्रुटी आली:
ErrorReplacingExistingFile=सध्याची फाइल बदलताना त्रुटी आली:
ErrorRestartReplace=RestartReplace अयशस्वी झाले:
ErrorRenamingTemp=गंतव्य फोल्डरमध्ये फाइलचे नाव बदलताना त्रुटी आली:
ErrorRegisterServer=DLL/OCX ची नोंदणी करता आली नाही: %1
ErrorRegSvr32Failed=RegSvr32 अयशस्वी झाले. एक्झिट कोड %1
ErrorRegisterTypeLib=टाइप लायब्ररीची नोंदणी करता आली नाही: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-बिट
UninstallDisplayNameMark64Bit=64-बिट
UninstallDisplayNameMarkAllUsers=सर्व वापरकर्ते
UninstallDisplayNameMarkCurrentUser=सध्याचा वापरकर्ता

; *** Post-installation errors
ErrorOpeningReadme=README फाइल उघडताना त्रुटी आली.
ErrorRestartingComputer=सेटअपला संगणक पुन्हा सुरू करता आला नाही. कृपया तुम्ही तो पुन्हा सुरू करा.

; *** Uninstaller messages
UninstallNotFound="%1" फाइल अस्तित्वात नाही. अनइन्स्टॉल करता येत नाही.
UninstallOpenError="%1" फाइल उघडता आली नाही. अनइन्स्टॉल करता येत नाही
UninstallUnsupportedVer=अनइन्स्टॉलरची ही आवृत्ती "%1" या अनइन्स्टॉल लॉग फाइलचे स्वरूप ओळखत नाही. अनइन्स्टॉल करता येत नाही
UninstallUnknownEntry=अनइन्स्टॉल लॉगमध्ये अज्ञात नोंद (%1) आढळली
ConfirmUninstall=तुम्हाला नक्की %1 आणि त्याचे सर्व घटक पूर्णपणे काढायचे आहेत का?
UninstallOnlyOnWin64=हे फक्त 64-बिट Windows वर अनइन्स्टॉल करता येते.
OnlyAdminCanUninstall=फक्त प्रशासकीय अधिकार असलेल्या वापरकर्त्याला हे अनइन्स्टॉल करता येते.
UninstallStatusLabel=तुमच्या संगणकावरून %1 काढले जाईपर्यंत थांबा.
UninstalledAll=तुमच्या संगणकावरून %1 यशस्वीरीत्या काढले.
UninstalledMost=%1 अनइन्स्टॉल झाले.%n%nकाही घटक काढता आले नाहीत. तुम्ही ते स्वतः काढू शकता.
UninstalledAndNeedsRestart=%1 पूर्णपणे अनइन्स्टॉल करण्यासाठी संगणक पुन्हा सुरू करावा लागेल.%n%nआता पुन्हा सुरू करायचा का?
UninstallDataCorrupted="%1" फाइल खराब झाली आहे. अनइन्स्टॉल करता येत नाही

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=सामायिक फाइल काढायची का?
ConfirmDeleteSharedFile2=सिस्टमनुसार खालील सामायिक फाइल आता कोणताही प्रोग्राम वापरत नाही. अनइन्स्टॉलरने ही फाइल काढावी का?%n%nकाही प्रोग्राम अजूनही ही फाइल वापरत असतील, तर ती काढल्यामुळे त्यांच्या कामात अडथळा येऊ शकतो. खात्री नसल्यास “नाही” निवडा. फाइल संगणकावर तशीच ठेवल्याने काहीही नुकसान होणार नाही.
SharedFileNameLabel=फाइलचे नाव:
SharedFileLocationLabel=ठिकाण:
WizardUninstalling=अनइन्स्टॉलेशनची स्थिती
StatusUninstalling=%1 अनइन्स्टॉल होत आहे...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 इन्स्टॉल होत आहे.
ShutdownBlockReasonUninstallingApp=%1 अनइन्स्टॉल होत आहे.

[CustomMessages]
NameAndVersion=%1 आवृत्ती %2
AdditionalIcons=अतिरिक्त शॉर्टकट:
CreateDesktopIcon=डेस्कटॉपवर शॉर्टकट तयार करा (&D)
CreateQuickLaunchIcon=क्विक लाँचमध्ये शॉर्टकट तयार करा (&Q)
ProgramOnTheWeb=वेबवर %1
UninstallProgram=%1 अनइन्स्टॉल करा
LaunchProgram=%1 सुरू करा
AssocFileExtension=%1 या प्रोग्रामला %2 फाइल विस्ताराशी जोडा (&A)
AssocingFileExtension=%1 या प्रोग्रामला %2 फाइल विस्ताराशी जोडत आहोत...
AutoStartProgramGroupDescription=स्टार्टअप:
AutoStartProgram=%1 आपोआप सुरू करा
AddonHostProgramNotFound=तुम्ही निवडलेल्या फोल्डरमध्ये %1 सापडले नाही.%n%nतरीही पुढे जायचे का?
ShortcutComment=FolderDock — टास्कबारवर फोल्डर
UpgradeWithoutElevation=सध्याच्या वापरकर्त्यासाठी इन्स्टॉल केलेली आवृत्ती अपग्रेड करण्यासाठी प्रशासकीय अधिकारांशिवाय सेटअप चालवा.
UninstallerMissing=नोंदणीकृत FolderDock अनइन्स्टॉलर सापडला नाही.
UninstallFailed=आधीची आवृत्ती काढता आली नाही (एक्झिट कोड %1).
UninstallTimeout=FolderDock ची आधीची आवृत्ती ठरलेल्या वेळेत अनइन्स्टॉल झाली नाही.
