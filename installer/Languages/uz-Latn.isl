; Adapted for FolderDock from the Inno Setup translation by Husanboy Qodirov and Shamsiddinov Zafar.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=O‘zbekcha
LanguageID=$0443
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=O‘rnatish
SetupWindowTitle=O‘rnatish - %1
UninstallAppTitle=O‘chirish
UninstallAppFullTitle=%1 - O‘chirish

; *** Misc. common
InformationTitle=Ma’lumot
ConfirmTitle=Tasdiqlash
ErrorTitle=Xato

; *** SetupLdr messages
SetupLdrStartupMessage=%1 o‘rnatiladi. Davom ettirmoqchimisiz?
LdrCannotCreateTemp=Vaqtinchalik fayl yaratib bo‘lmadi. O‘rnatish to‘xtatildi
LdrCannotExecTemp=Vaqtinchalik jilddagi faylni ishga tushirib bo‘lmadi. O‘rnatish to‘xtatildi
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nXato %2: %3
SetupFileMissing=O‘rnatish jildida “%1” fayli yo‘q. Muammoni bartaraf eting yoki dasturning yangi nusxasini oling.
SetupFileCorrupt=O‘rnatish fayllari shikastlangan. Dasturning yangi nusxasini oling.
SetupFileCorruptOrWrongVer=O‘rnatish fayllari shikastlangan yoki o‘rnatish dasturining ushbu versiyasiga mos emas. Muammoni bartaraf eting yoki dasturning yangi nusxasini oling.
InvalidParameter=Buyruq satrida noto‘g‘ri parametr berildi:%n%n%1
SetupAlreadyRunning=O‘rnatish dasturi allaqachon ishlamoqda.
WindowsVersionNotSupported=Bu dastur kompyuteringizdagi Windows versiyasini qo‘llab-quvvatlamaydi.
WindowsServicePackRequired=Bu dastur uchun %1 Service Pack %2 yoki undan keyingisi talab qilinadi.
NotOnThisPlatform=Bu dastur %1 tizimida ishlamaydi.
OnlyOnThisPlatform=Bu dasturni faqat %1 tizimida ishga tushirish mumkin.
OnlyOnTheseArchitectures=Bu dasturni faqat quyidagi protsessor arxitekturalari uchun mo‘ljallangan Windows versiyalariga o‘rnatish mumkin:%n%n%1
WinVersionTooLowError=Bu dastur uchun %1 %2 versiyasi yoki undan keyingisi talab qilinadi.
WinVersionTooHighError=Bu dasturni %1 %2 versiyasi yoki undan keyingisiga o‘rnatib bo‘lmaydi.
AdminPrivilegesRequired=Bu dasturni o‘rnatish uchun tizimga administrator sifatida kirishingiz kerak.
PowerUserPrivilegesRequired=Bu dasturni o‘rnatish uchun tizimga administrator yoki “Power Users” guruhi a’zosi sifatida kirishingiz kerak.
SetupAppRunningError=Hozir %1 ishlayapti.%n%nDasturning barcha ochiq nusxalarini yoping. Davom etish uchun “OK”, chiqish uchun esa “Bekor qilish” tugmasini bosing.
UninstallAppRunningError=Hozir %1 ishlayapti.%n%nDasturning barcha ochiq nusxalarini yoping. Davom etish uchun “OK”, chiqish uchun esa “Bekor qilish” tugmasini bosing.

; *** Startup questions
PrivilegesRequiredOverrideTitle=O‘rnatish rejimini tanlash
PrivilegesRequiredOverrideInstruction=O‘rnatish rejimini tanlang
PrivilegesRequiredOverrideText1=%1 barcha foydalanuvchilar uchun (administrator huquqlari talab qilinadi) yoki faqat siz uchun o‘rnatilishi mumkin.
PrivilegesRequiredOverrideText2=%1 faqat siz uchun yoki barcha foydalanuvchilar uchun (administrator huquqlari talab qilinadi) o‘rnatilishi mumkin.
PrivilegesRequiredOverrideAllUsers=&Barcha foydalanuvchilar uchun o‘rnatish
PrivilegesRequiredOverrideAllUsersRecommended=&Barcha foydalanuvchilar uchun o‘rnatish (tavsiya etiladi)
PrivilegesRequiredOverrideCurrentUser=Faqat &men uchun o‘rnatish
PrivilegesRequiredOverrideCurrentUserRecommended=Faqat &men uchun o‘rnatish (tavsiya etiladi)

; *** Misc. errors
ErrorCreatingDir=“%1” jildini yaratib bo‘lmadi
ErrorTooManyFilesInDir=“%1” jildida fayllar soni juda ko‘p bo‘lgani uchun yangi fayl yaratib bo‘lmadi

; *** Setup common messages
ExitSetupTitle=O‘rnatishdan chiqish
ExitSetupMessage=O‘rnatish tugallanmadi. Hozir chiqsangiz, dastur o‘rnatilmaydi.%n%nO‘rnatishni tugallash uchun o‘rnatish dasturini keyinroq qayta ishga tushirishingiz mumkin.%n%nO‘rnatishdan chiqilsinmi?
AboutSetupMenuItem=O‘rnatish &haqida...
AboutSetupTitle=O‘rnatish haqida
AboutSetupMessage=%1, %2-versiya%n%3%n%n%1 bosh sahifasi:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Orqaga
ButtonNext=&Keyingi >
ButtonInstall=O‘&rnatish
ButtonOK=OK
ButtonCancel=Bekor qilish
ButtonYes=&Ha
ButtonYesToAll=&Barchasiga ha
ButtonNo=&Yo‘q
ButtonNoToAll=Barchasiga y&o‘q
ButtonFinish=&Tugatish
ButtonBrowse=&Ko‘rib chiqish...
ButtonWizardBrowse=Ko‘rib &chiqish...
ButtonNewFolder=&Yangi jild yaratish

; *** "Select Language" dialog messages
SelectLanguageTitle=O‘rnatish tilini tanlash
SelectLanguageLabel=O‘rnatish vaqtida foydalaniladigan tilni tanlang.

; *** Common wizard text
ClickNext=Davom etish uchun “Keyingi”, chiqish uchun esa “Bekor qilish” tugmasini bosing.
BeveledLabel=
BrowseDialogTitle=Jildni tanlash
BrowseDialogLabel=Quyidagi ro‘yxatdan jildni tanlab, “OK” tugmasini bosing.
NewFolderName=Yangi jild

; *** "Welcome" wizard page
WelcomeLabel1=[name] o‘rnatish ustasiga xush kelibsiz
WelcomeLabel2=Kompyuteringizga [name/ver] o‘rnatiladi.%n%nDavom etishdan oldin boshqa barcha ilovalarni yopish tavsiya etiladi.

; *** "Password" wizard page
WizardPassword=Parol
PasswordLabel1=Bu o‘rnatish parol bilan himoyalangan.
PasswordLabel3=Parolni kiriting va davom etish uchun “Keyingi” tugmasini bosing. Parolda katta va kichik harflar farqlanadi.
PasswordEditLabel=&Parol:
IncorrectPassword=Parol noto‘g‘ri. Qaytadan urinib ko‘ring.

; *** "License Agreement" wizard page
WizardLicense=Litsenziya shartnomasi
LicenseLabel=Iltimos, davom etishdan oldin quyidagi muhim ma’lumotni o‘qib chiqing.
LicenseLabel3=Quyidagi litsenziya shartnomasini o‘qib chiqing. O‘rnatishni davom ettirish uchun shartnoma shartlarini qabul qilishingiz kerak.
LicenseAccepted=Shartnomani &qabul qilaman
LicenseNotAccepted=Shartnomani qabul q&ilmayman

; *** "Information" wizard pages
WizardInfoBefore=Ma’lumot
InfoBeforeLabel=Iltimos, davom etishdan oldin quyidagi muhim ma’lumotni o‘qib chiqing.
InfoBeforeClickLabel=O‘rnatishni davom ettirish uchun “Keyingi” tugmasini bosing.
WizardInfoAfter=Ma’lumot
InfoAfterLabel=Iltimos, davom etishdan oldin quyidagi muhim ma’lumotni o‘qib chiqing.
InfoAfterClickLabel=O‘rnatishni davom ettirish uchun “Keyingi” tugmasini bosing.

; *** "User Information" wizard page
WizardUserInfo=Foydalanuvchi ma’lumotlari
UserInfoDesc=Iltimos, ma’lumotlaringizni kiriting.
UserInfoName=&Foydalanuvchi nomi:
UserInfoOrg=&Tashkilot:
UserInfoSerial=&Seriya raqami:
UserInfoNameRequired=Ism kiritishingiz kerak.

; *** "Select Destination Location" wizard page
WizardSelectDir=O‘rnatish joyini tanlash
SelectDirDesc=[name] qayerga o‘rnatilsin?
SelectDirLabel3=[name] quyidagi jildga o‘rnatiladi.
SelectDirBrowseLabel=Davom etish uchun “Keyingi” tugmasini bosing. Boshqa jildni tanlash uchun “Ko‘rib chiqish” tugmasini bosing.
DiskSpaceGBLabel=Diskda kamida [gb] GB bo‘sh joy kerak.
DiskSpaceMBLabel=Diskda kamida [mb] MB bo‘sh joy kerak.
CannotInstallToNetworkDrive=Dasturni tarmoq diskiga o‘rnatib bo‘lmaydi.
CannotInstallToUNCPath=Dasturni UNC yo‘li bilan ko‘rsatilgan jildga o‘rnatib bo‘lmaydi.
InvalidPath=Disk harfi bilan boshlanadigan to‘liq yo‘lni kiriting, masalan:%n%nC:\APP%n%nyoki UNC yo‘lini quyidagi shaklda ko‘rsating:%n%n\\server\share
InvalidDrive=Siz tanlagan disk yoki UNC umumiy resursi mavjud emas yoki unga kirib bo‘lmaydi. Iltimos, boshqasini tanlang.
DiskSpaceWarningTitle=Diskda joy yetarli emas
DiskSpaceWarning=O‘rnatish uchun kamida %1 KB bo‘sh joy talab qilinadi, lekin tanlangan diskda faqat %2 KB bo‘sh joy bor.%n%nBaribir davom ettirmoqchimisiz?
DirNameTooLong=Jild nomi yoki yo‘li juda uzun.
InvalidDirName=Jild nomi yaroqsiz.
BadDirName32=Jild nomlarida quyidagi belgilarning birortasi bo‘lishi mumkin emas:%n%n%1
DirExistsTitle=Jild mavjud
DirExists=Quyidagi jild allaqachon mavjud:%n%n%1%n%nBaribir shu jildga o‘rnatmoqchimisiz?
DirDoesntExistTitle=Jild mavjud emas
DirDoesntExist=Quyidagi jild mavjud emas:%n%n%1%n%nJild yaratilsinmi?

; *** "Select Components" wizard page
WizardSelectComponents=Komponentlarni tanlash
SelectComponentsDesc=Qaysi komponentlar o‘rnatilsin?
SelectComponentsLabel2=O‘rnatmoqchi bo‘lgan komponentlarni belgilang, qolganlaridan belgini olib tashlang. Davom etish uchun “Keyingi” tugmasini bosing.
FullInstallation=To‘liq o‘rnatish
CompactInstallation=Ixcham o‘rnatish
CustomInstallation=Maxsus o‘rnatish
NoUninstallWarningTitle=Komponentlar mavjud
NoUninstallWarning=Kompyuteringizga quyidagi komponentlar allaqachon o‘rnatilgan:%n%n%1%n%nUlardan belgini olib tashlasangiz ham, bu komponentlar o‘chirilmaydi.%n%nBaribir davom ettirmoqchimisiz?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Tanlangan komponentlar uchun diskda kamida [gb] GB bo‘sh joy kerak.
ComponentsDiskSpaceMBLabel=Tanlangan komponentlar uchun diskda kamida [mb] MB bo‘sh joy kerak.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Qo‘shimcha vazifalarni tanlash
SelectTasksDesc=Qaysi qo‘shimcha vazifalar bajarilsin?
SelectTasksLabel2=[name] o‘rnatilayotganda bajariladigan qo‘shimcha vazifalarni tanlab, “Keyingi” tugmasini bosing.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=“Boshlash” menyusidagi jildni tanlash
SelectStartMenuFolderDesc=Dastur yorliqlari qayerda yaratilsin?
SelectStartMenuFolderLabel3=Dastur yorliqlari “Boshlash” menyusidagi quyidagi jildda yaratiladi.
SelectStartMenuFolderBrowseLabel=Davom etish uchun “Keyingi” tugmasini bosing. Boshqa jildni tanlash uchun “Ko‘rib chiqish” tugmasini bosing.
MustEnterGroupName=Jild nomini kiritishingiz kerak.
GroupNameTooLong=Jild nomi yoki yo‘li juda uzun.
InvalidGroupName=Jild nomi yaroqsiz.
BadGroupName=Jild nomida quyidagi belgilarning birortasi bo‘lishi mumkin emas:%n%n%1
NoProgramGroupCheck2=“Boshlash” menyusida jild &yaratilmasin

; *** "Ready to Install" wizard page
WizardReady=O‘rnatishga tayyor
ReadyLabel1=Kompyuteringizga [name] dasturini o‘rnatish uchun hamma narsa tayyor.
ReadyLabel2a=Davom etish uchun “O‘rnatish” tugmasini bosing. Sozlamalarni ko‘rib chiqish yoki o‘zgartirish uchun “Orqaga” tugmasini bosing.
ReadyLabel2b=Davom etish uchun “O‘rnatish” tugmasini bosing.
ReadyMemoUserInfo=Foydalanuvchi ma’lumotlari:
ReadyMemoDir=O‘rnatish joyi:
ReadyMemoType=O‘rnatish turi:
ReadyMemoComponents=Tanlangan komponentlar:
ReadyMemoGroup=“Boshlash” menyusidagi jild:
ReadyMemoTasks=Qo‘shimcha vazifalar:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Fayllar yuklab olinmoqda...
ButtonStopDownload=Yuklab olishni &to‘xtatish
StopDownload=Yuklab olishni haqiqatan ham to‘xtatmoqchimisiz?
ErrorDownloadAborted=Yuklab olish to‘xtatildi
ErrorDownloadFailed=Yuklab olib bo‘lmadi: %1 %2
ErrorDownloadSizeFailed=Hajmni aniqlab bo‘lmadi: %1 %2
ErrorProgress=Bajarilish ko‘rsatkichi noto‘g‘ri: %1 / %2
ErrorFileSize=Fayl hajmi noto‘g‘ri: kutilgan hajm %1, haqiqiy hajm %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Fayllar arxivdan chiqarilmoqda...
ButtonStopExtraction=Arxivdan chiqarishni &to‘xtatish
StopExtraction=Fayllarni arxivdan chiqarishni to‘xtatmoqchimisiz?
ErrorExtractionAborted=Arxivdan chiqarish to‘xtatildi
ErrorExtractionFailed=Arxivdan chiqarib bo‘lmadi: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Parol noto‘g‘ri
ArchiveIsCorrupted=Arxiv shikastlangan
ArchiveUnsupportedFormat=Arxiv formati qo‘llab-quvvatlanmaydi

; *** "Preparing to Install" wizard page
WizardPreparing=O‘rnatishga tayyorlanish
PreparingDesc=Kompyuteringizga [name] dasturini o‘rnatishga tayyorgarlik ko‘rilmoqda.
PreviousInstallNotCompleted=Avvalgi o‘rnatish yoki o‘chirish jarayoni tugallanmagan. Uni tugallash uchun kompyuterni qayta ishga tushiring.%n%nKompyuter qayta ishga tushgach, [name] dasturini o‘rnatishni tugallash uchun o‘rnatish dasturini yana ishga tushiring.
CannotContinue=O‘rnatishni davom ettirib bo‘lmaydi. Chiqish uchun “Bekor qilish” tugmasini bosing.
ApplicationsFound=Quyidagi ilovalar o‘rnatish vaqtida yangilanishi kerak bo‘lgan fayllardan foydalanmoqda. O‘rnatish dasturiga bu ilovalarni avtomatik yopishga ruxsat berish tavsiya etiladi.
ApplicationsFound2=Quyidagi ilovalar o‘rnatish vaqtida yangilanishi kerak bo‘lgan fayllardan foydalanmoqda. O‘rnatish dasturiga bu ilovalarni avtomatik yopishga ruxsat berish tavsiya etiladi. O‘rnatish tugallangach, u ilovalarni qayta ishga tushirishga harakat qiladi.
CloseApplications=Ilovalarni &avtomatik yopish
DontCloseApplications=Ilovalarni &yopmaslik
ErrorCloseApplications=O‘rnatish dasturi barcha ilovalarni avtomatik yopa olmadi. Davom etishdan oldin yangilanishi kerak bo‘lgan fayllardan foydalanayotgan barcha ilovalarni yoping.
PrepareToInstallNeedsRestart=Kompyuterni qayta ishga tushirish kerak. Kompyuter qayta ishga tushgach, [name] dasturini o‘rnatishni tugallash uchun o‘rnatish dasturini yana ishga tushiring.%n%nKompyuter hozir qayta ishga tushirilsinmi?

; *** "Installing" wizard page
WizardInstalling=O‘rnatilmoqda
InstallingLabel=Kompyuteringizga [name] o‘rnatilguncha kuting.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] dasturini o‘rnatishni yakunlash
FinishedLabelNoIcons=Kompyuteringizga [name] o‘rnatildi.
FinishedLabel=Kompyuteringizga [name] o‘rnatildi. Dasturni yaratilgan yorliqlar orqali ishga tushirishingiz mumkin.
ClickFinish=O‘rnatish dasturidan chiqish uchun “Tugatish” tugmasini bosing.
FinishedRestartLabel=[name] dasturini o‘rnatishni tugallash uchun kompyuterni qayta ishga tushirish kerak. Hozir qayta ishga tushirilsinmi?
FinishedRestartMessage=[name] dasturini o‘rnatishni tugallash uchun kompyuterni qayta ishga tushirish kerak.%n%nHozir qayta ishga tushirilsinmi?
ShowReadmeCheck=Ha, README faylini ko‘rmoqchiman
YesRadio=&Ha, kompyuter hozir qayta ishga tushirilsin
NoRadio=&Yo‘q, kompyuterni keyinroq qayta ishga tushiraman
RunEntryExec=Ishga tushirish: %1
RunEntryShellExec=Ko‘rish: %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=O‘rnatish dasturiga keyingi disk kerak
SelectDiskLabel2=%1-diskni joylang va “OK” tugmasini bosing.%n%nAgar diskdagi fayllar quyida ko‘rsatilgan jilddan boshqa jildda bo‘lsa, to‘g‘ri yo‘lni kiriting yoki “Ko‘rib chiqish” tugmasini bosing.
PathLabel=&Yo‘l:
FileNotInDir2="%1" fayli "%2" ichidan topilmadi. Iltimos, to‘g‘ri diskni joylang yoki boshqa jildni tanlang.
SelectDirectoryLabel=Iltimos, keyingi disk joylashuvini ko‘rsating.

; *** Installation phase messages
SetupAborted=O‘rnatish tugallanmadi.%n%nMuammoni bartaraf eting va o‘rnatish dasturini qayta ishga tushiring.
AbortRetryIgnoreSelectAction=Amalni tanlang
AbortRetryIgnoreRetry=&Qayta urinish
AbortRetryIgnoreIgnore=&Xatoga e’tibor bermasdan davom etish
AbortRetryIgnoreCancel=O‘rnatishni bekor qilish
RetryCancelSelectAction=Amalni tanlang
RetryCancelRetry=&Qayta urinish
RetryCancelCancel=Bekor qilish

; *** Installation status messages
StatusClosingApplications=Ilovalar yopilmoqda...
StatusCreateDirs=Jildlar yaratilmoqda...
StatusExtractFiles=Fayllar chiqarib olinmoqda...
StatusDownloadFiles=Fayllar yuklab olinmoqda...
StatusCreateIcons=Yorliqlar yaratilmoqda...
StatusCreateIniEntries=INI yozuvlari yaratilmoqda...
StatusCreateRegistryEntries=Reyestr yozuvlari yaratilmoqda...
StatusRegisterFiles=Fayllar ro‘yxatdan o‘tkazilmoqda...
StatusSavingUninstall=O‘chirish ma’lumotlari saqlanmoqda...
StatusRunProgram=O‘rnatish yakunlanmoqda...
StatusRestartingApplications=Ilovalar qayta ishga tushirilmoqda...
StatusRollback=O‘zgarishlar bekor qilinmoqda...

; *** Misc. errors
ErrorInternal2=Ichki xato: %1
ErrorFunctionFailedNoCode=%1 bajarilmadi
ErrorFunctionFailed=%1 bajarilmadi; kod %2
ErrorFunctionFailedWithMessage=%1 bajarilmadi; kod %2.%n%3
ErrorExecutingProgram=Faylni ishga tushirib bo‘lmadi:%n%1

; *** Registry errors
ErrorRegOpenKey=Reyestr kalitini ochishda xato:%n%1\%2
ErrorRegCreateKey=Reyestr kalitini yaratishda xato:%n%1\%2
ErrorRegWriteKey=Reyestr kalitiga yozishda xato:%n%1\%2

; *** INI errors
ErrorIniEntry="%1" faylida INI yozuvini yaratishda xato.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Bu faylni &o‘tkazib yuborish (tavsiya etilmaydi)
FileAbortRetryIgnoreIgnoreNotRecommended=&Xatoga e’tibor bermasdan davom etish (tavsiya etilmaydi)
SourceIsCorrupted=Manba fayl shikastlangan
SourceDoesntExist="%1" manba fayli mavjud emas
SourceVerificationFailed=Manba faylni tekshirib bo‘lmadi: %1
VerificationSignatureDoesntExist="%1" imzo fayli mavjud emas
VerificationSignatureInvalid="%1" imzo fayli yaroqsiz
VerificationKeyNotFound="%1" imzo fayli noma’lum kalitdan foydalanadi
VerificationFileNameIncorrect=Fayl nomi noto‘g‘ri
VerificationFileTagIncorrect=Fayl tegi noto‘g‘ri
VerificationFileSizeIncorrect=Fayl hajmi noto‘g‘ri
VerificationFileHashIncorrect=Fayl xeshi noto‘g‘ri
ExistingFileReadOnly2=Mavjud faylni almashtirib bo‘lmadi, chunki u faqat o‘qish uchun deb belgilangan.
ExistingFileReadOnlyRetry=&Faqat o‘qish uchun atributini olib tashlab, qayta urinish
ExistingFileReadOnlyKeepExisting=&Mavjud faylni saqlab qolish
ErrorReadingExistingDest=Mavjud faylni o‘qishda xato yuz berdi:
FileExistsSelectAction=Amalni tanlang
FileExists2=Fayl allaqachon mavjud.
FileExistsOverwriteExisting=Mavjud fayl &ustidan yozish
FileExistsKeepExisting=&Mavjud faylni saqlab qolish
FileExistsOverwriteOrKeepAll=&Keyingi ziddiyatlarda ham shunday qilish
ExistingFileNewerSelectAction=Amalni tanlang
ExistingFileNewer2=Mavjud fayl o‘rnatiladigan fayldan yangiroq.
ExistingFileNewerOverwriteExisting=Mavjud fayl &ustidan yozish
ExistingFileNewerKeepExisting=&Mavjud faylni saqlab qolish (tavsiya etiladi)
ExistingFileNewerOverwriteOrKeepAll=&Keyingi ziddiyatlarda ham shunday qilish
ErrorChangingAttr=Mavjud faylning atributlarini o‘zgartirishda xato yuz berdi:
ErrorCreatingTemp=Belgilangan jildda fayl yaratishda xato yuz berdi:
ErrorReadingSource=Manba faylni o‘qishda xato yuz berdi:
ErrorCopying=Faylni nusxalashda xato yuz berdi:
ErrorDownloading=Faylni yuklab olishda xato yuz berdi:
ErrorExtracting=Fayllarni arxivdan chiqarishda xato yuz berdi:
ErrorReplacingExistingFile=Mavjud faylni almashtirishda xato yuz berdi:
ErrorRestartReplace=RestartReplace bajarilmadi:
ErrorRenamingTemp=Belgilangan jilddagi fayl nomini o‘zgartirishda xato yuz berdi:
ErrorRegisterServer=DLL/OCX ro‘yxatdan o‘tkazilmadi: %1
ErrorRegSvr32Failed=RegSvr32 %1 chiqish kodi bilan bajarilmadi
ErrorRegisterTypeLib=Turlar kutubxonasini ro‘yxatdan o‘tkazib bo‘lmadi: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 bitli
UninstallDisplayNameMark64Bit=64 bitli
UninstallDisplayNameMarkAllUsers=Barcha foydalanuvchilar
UninstallDisplayNameMarkCurrentUser=Joriy foydalanuvchi

; *** Post-installation errors
ErrorOpeningReadme=README faylini ochishda xato yuz berdi.
ErrorRestartingComputer=O‘rnatish dasturi kompyuterni qayta ishga tushira olmadi. Iltimos, buni qo‘lda bajaring.

; *** Uninstaller messages
UninstallNotFound=“%1” fayli topilmadi. Dasturni o‘chirib bo‘lmaydi.
UninstallOpenError=“%1” faylini ochib bo‘lmadi. Dasturni o‘chirib bo‘lmaydi.
UninstallUnsupportedVer=O‘chirish dasturining bu versiyasi “%1” jurnal fayli formatini tanimaydi. Dasturni o‘chirib bo‘lmaydi.
UninstallUnknownEntry=O‘chirish jurnalida noma’lum yozuv (%1) topildi.
ConfirmUninstall=%1 va uning barcha komponentlarini haqiqatan ham butunlay o‘chirib tashlamoqchimisiz?
UninstallOnlyOnWin64=Bu dasturni faqat 64 bitli Windows tizimida o‘chirish mumkin.
OnlyAdminCanUninstall=Bu dasturni faqat administrator huquqlariga ega foydalanuvchi o‘chira oladi.
UninstallStatusLabel=Iltimos, %1 kompyuteringizdan o‘chirilguncha kuting.
UninstalledAll=%1 kompyuteringizdan muvaffaqiyatli o‘chirildi.
UninstalledMost=%1 dasturini o‘chirish yakunlandi.%n%nAyrim elementlarni o‘chirib bo‘lmadi. Ularni qo‘lda o‘chirish mumkin.
UninstalledAndNeedsRestart=%1 dasturini o‘chirishni tugallash uchun kompyuteringiz qayta ishga tushirilishi kerak.%n%nHozir qayta ishga tushirilsinmi?
UninstallDataCorrupted=“%1” fayli shikastlangan. Dasturni o‘chirib bo‘lmaydi.

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Umumiy fayl o‘chirilsinmi?
ConfirmDeleteSharedFile2=Tizim ma’lumotiga ko‘ra, quyidagi umumiy fayldan endi hech qaysi dastur foydalanmayapti. Bu fayl o‘chirilsinmi?%n%nAgar fayldan hali ham biror dastur foydalanayotgan bo‘lsa, fayl o‘chirilgach, dastur to‘g‘ri ishlamasligi mumkin. Ishonchingiz komil bo‘lmasa, “Yo‘q” tugmasini bosing. Faylni tizimda qoldirishning zarari yo‘q.
SharedFileNameLabel=Fayl nomi:
SharedFileLocationLabel=Joylashuvi:
WizardUninstalling=O‘chirish holati
StatusUninstalling=%1 o‘chirilmoqda...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 o‘rnatilmoqda.
ShutdownBlockReasonUninstallingApp=%1 o‘chirilmoqda.

[CustomMessages]
NameAndVersion=%1, %2-versiya
AdditionalIcons=Qo‘shimcha yorliqlar:
CreateDesktopIcon=&Ish stolida yorliq yaratish
CreateQuickLaunchIcon=&Tez ishga tushirish panelida yorliq yaratish
ProgramOnTheWeb=%1 veb-sayti
UninstallProgram=%1 dasturini o‘chirish
LaunchProgram=%1 dasturini ishga tushirish
AssocFileExtension=%2 kengaytmali fayllarni %1 dasturi bilan &bog‘lash
AssocingFileExtension=%2 kengaytmali fayllar %1 dasturi bilan bog‘lanmoqda...
AutoStartProgramGroupDescription=Avtomatik ishga tushirish:
AutoStartProgram=%1 dasturini avtomatik ishga tushirish
AddonHostProgramNotFound=Tanlangan jilddan %1 topilmadi.%n%nBaribir davom ettirmoqchimisiz?
ShortcutComment=FolderDock — vazifalar panelidagi jildlar
UpgradeWithoutElevation=Joriy foydalanuvchi uchun o‘rnatilgan versiyani yangilash uchun o‘rnatish dasturini administrator huquqlarisiz ishga tushiring.
UninstallerMissing=Tizimda ro‘yxatdan o‘tgan FolderDock dasturini o‘chirish vositasi topilmadi.
UninstallFailed=Avvalgi versiyani o‘chirib bo‘lmadi (chiqish kodi %1).
UninstallTimeout=FolderDock dasturining avvalgi versiyasini o‘chirish belgilangan vaqtda tugamadi.
