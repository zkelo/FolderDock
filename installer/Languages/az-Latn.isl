; Adapted for FolderDock from the Inno Setup translation by Azari Programs Corporation, Miryusif Rəhimov.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Azərbaycanca
LanguageID=$042C
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Quraşdırma
SetupWindowTitle=Quraşdırma - %1
UninstallAppTitle=Silmə köməkçisi
UninstallAppFullTitle=%1 silmə köməkçisi

; *** Misc. common
InformationTitle=Məlumat
ConfirmTitle=Təsdiq et
ErrorTitle=Xəta

; *** SetupLdr messages
SetupLdrStartupMessage=%1 quraşdırılacaq. Davam etmək istəyirsiniz?
LdrCannotCreateTemp=Müvəqqəti fayllar yaradıla bilmədiyi üçün yükləmə ləğv edildi
LdrCannotExecTemp=Müvəqqəti qovluqdakı fayl başlıdılmadığı üçün, yükləmə ləğv edildi
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nXəta %2: %3
SetupFileMissing=Tərtibat qovluğunda %1 faylı əksikdi. Zəhmət olmasa problemi düzəldin və ya proqramın təzə bir kopiyası ilə yükləməyi yoxlayın.
SetupFileCorrupt=Tərtibat faylları xarabdır. Zəhmət olmasa proqramın təzə bir kopiyası ilə yükləməyi yoxlayın.
SetupFileCorruptOrWrongVer=Tərtibat faylları xarab olub və ya tərtibatın bu versiyası ilə uyğunlaşmır. Zəhmət olmasa problemi düzəldin və ya Proqramın təzə bir kopiyasıyla yükləməyi yoxlayın.
InvalidParameter=Əmr sətrində etibarsız bir parametr yazılıb:%n%n%1
SetupAlreadyRunning=Tərtibat köməkçisi onsuz da işləyir.
WindowsVersionNotSupported=Bu proqram kompüterinizdəki Windows versiyası ilə uyğun deyil.
WindowsServicePackRequired=Bu proqram, %1 xidmət paketi %2 və üstündəki versiyaları ilə işləyir.
NotOnThisPlatform=Bu proqram, %1 üstündə işləyə bilməz.
OnlyOnThisPlatform=Bu proqram, %1 üstündə işlədilməməlidir.
OnlyOnTheseArchitectures=Bu proqram, sadəcə bu prosessor arxitekturası üçün hazırlanmış Windows proqramları ilə işləyə bilər:%n%n%1
WinVersionTooLowError=Bu proqram üçün %1 versiyası %2 və ya daha yüksək versiyası olmalıdır.
WinVersionTooHighError=Bu proqram, '%1' versiyası '%2' və ya daha yüksək versiyasına yüklənə bilməz.
AdminPrivilegesRequired=Bu proqramı quraşdırmaq üçün İnzibatçı olaraq sistemə daxil olmalısınız.
PowerUserPrivilegesRequired=Bu proqramı quraşdırmaq üçün İnzibatçı və ya Güclü İdarəçi Qrupu üzvü olaraq daxil olmaq lazımdır.
SetupAppRunningError=Quraşdırma proqramı %1 tətbiqinin işlədiyini aşkar etdi.%n%nTətbiqin bütün işləyən nüsxələrini bağlayın. Sonra davam etmək üçün “Təsdiq et”, çıxmaq üçün “Çıxış” düyməsinə basın.
UninstallAppRunningError=Silmə proqramı %1 tətbiqinin işlədiyini aşkar etdi.%n%nTətbiqin bütün işləyən nüsxələrini bağlayın. Sonra davam etmək üçün “Təsdiq et”, çıxmaq üçün “Çıxış” düyməsinə basın.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Yükləmə Rejimi Seçin
PrivilegesRequiredOverrideInstruction=Yükləmə rejimi seçin
PrivilegesRequiredOverrideText1=%1 bütün istifadəçilər üçün (inzibatçı hüquqları tələb olunur) və ya yalnız sizin üçün quraşdırıla bilər.
PrivilegesRequiredOverrideText2=%1 yalnız sizin üçün və ya bütün istifadəçilər üçün (inzibatçı hüquqları tələb olunur) quraşdırıla bilər.
PrivilegesRequiredOverrideAllUsers=&Bütün istifadəçilər üçün quraşdır
PrivilegesRequiredOverrideAllUsersRecommended=&Bütün istifadəçilər üçün quraşdır (tövsiyə olunur)
PrivilegesRequiredOverrideCurrentUser=Yalnız &mənim üçün quraşdır
PrivilegesRequiredOverrideCurrentUserRecommended=Yalnız &mənim üçün quraşdır (tövsiyə olunur)

; *** Misc. errors
ErrorCreatingDir=Tərtibat köməkçisi "%1" qovluğunu yarada bilmədi.
ErrorTooManyFilesInDir="%1" qovluğunda bir fayl yaradıla bilmədi. Çünki qovluqda həddən çox fayl mövcuddur.

; *** Setup common messages
ExitSetupTitle=Quraşdırmadan çıxış
ExitSetupMessage=Quraşdırma tamamlanmayıb. İndi çıxsanız, proqram quraşdırılmayacaq.%n%nQuraşdırmanı tamamlamaq üçün quraşdırma proqramını daha sonra yenidən işə sala bilərsiniz.%n%nQuraşdırmadan çıxmaq istəyirsiniz?
AboutSetupMenuItem=Tərtibat h&aqqında...
AboutSetupTitle=Tərtibat haqqında
AboutSetupMessage=%1 %2 versiyası%n%3%n%n%1 veb səhifə:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Geri
ButtonNext=&İrəli >
ButtonInstall=&Quraşdır
ButtonOK=Təsdiq et
ButtonCancel=Çıxış
ButtonYes=&Bəli
ButtonYesToAll=&Hamısına Bəli
ButtonNo=&Xeyir
ButtonNoToAll=H&amısına xeyir
ButtonFinish=&Bağla
ButtonBrowse=&Bax...
ButtonWizardBrowse=&Bax...
ButtonNewFolder=&Təzə Qovluq Yarat

; *** "Select Language" dialog messages
SelectLanguageTitle=Tərtibat Köməkçisi dilini seçin
SelectLanguageLabel=Quraşdırılma əsnasında istifadə ediləcək dili seçin.

; *** Common wizard text
ClickNext=Davam etmək üçün İrəli düyməsinə, çıxmaq üçün isə Çıxış düyməsinə  basın.
BeveledLabel=
BrowseDialogTitle=Qovluğa bax
BrowseDialogLabel=Siyahıdakı qovluqlardan birini seçin və Təsdiq et düyməsinə basın.
NewFolderName=Təzə Qovluq

; *** "Welcome" wizard page
WelcomeLabel1=[name] Tərtibat Köməkçisinə Xoş Gəldiniz.
WelcomeLabel2=Tərtibat köməkçisi [name/ver] proqramını kompüterinizə yükləyəcək.%n%nDavam etməzdən əvvəl, açıq digər bütün proqramlardan çıxmanızı tövsiyə edirik.

; *** "Password" wizard page
WizardPassword=Şifrə
PasswordLabel1=Bu Tərtibat şifrə tələb edir.
PasswordLabel3=Zəhmət olmasa şifrəni daxil edin və davam etmək üçün İrəli düyməsinə basın. Şifrələr böyük-kiçik hərfə həssasdır.
PasswordEditLabel=&Şifrə:
IncorrectPassword=Daxil etdiyiniz şifrə düz deyil. Zəhmət olmasa təkrar yoxlayın.

; *** "License Agreement" wizard page
WizardLicense=Lisenziya müqaviləsi
LicenseLabel=Zəhmət olmasa bu müqaviləni oxuyub qəbul etdikdən sonra davam edin.
LicenseLabel3=Lisenziya müqaviləsini oxuyun. Quraşdırmanı davam etdirmək üçün müqavilənin şərtlərini qəbul etməlisiniz.
LicenseAccepted=Oxuduğum lisenziya müqaviləsini &qəbul edirəm.
LicenseNotAccepted=Oxuduğum lisenziya müqaviləsini qəbul &etmirəm.

; *** "Information" wizard pages
WizardInfoBefore=Məlumatlar
InfoBeforeLabel=Zəhmət olmasa proqram ilə əlaqədar əhəmiyyətli məlumatları oxuduqdan sonra davam edin.
InfoBeforeClickLabel=Yükləməyə davam etmək üçün hazır olduğunuz zaman İrəli düyməsinə basın.
WizardInfoAfter=Məlumatlar
InfoAfterLabel=Zəhmət olmasa proqram ilə əlaqədar əhəmiyyətli məlumatları oxuduqdan sonra davam edin.
InfoAfterClickLabel=Yükləməyə davam etmək üçün hazır olduğunuz zaman İrəli düyməsinə basın.

; *** "User Information" wizard page
WizardUserInfo=İstifadəçi Məlumatları
UserInfoDesc=Zəhmət olmasa məlumatlarınızı daxil edin.
UserInfoName=&İstifadəçi adı:
UserInfoOrg=&Təşkilat Adı:
UserInfoSerial=&Seriya nömrəsi:
UserInfoNameRequired=Bir ad yazmalısınız.

; *** "Select Destination Location" wizard page
WizardSelectDir=Quraşdırma qovluğunu seçin
SelectDirDesc=[name] harada quraşdırılsın?
SelectDirLabel3=[name] aşağıdakı qovluqda quraşdırılacaq.
SelectDirBrowseLabel=Davam etmək üçün İrəli düyməsinə basın. Təyin edilən qovluğun xaricində qovluq təyin etmək üçün Bax düyməsinə basın.
DiskSpaceGBLabel=Ən az [gb] GB boş sahə lazımdır.
DiskSpaceMBLabel=Ən az [mb] MB boş sahə lazımdır.
CannotInstallToNetworkDrive=Tətbiq bir şəbəkə diskinə quraşdırıla bilməz.
CannotInstallToUNCPath=Tərtibat UNC mövqe mövqeyinə (\\mövqey kimi) quraşdırıla bilməz. Əgər bu quraşdırmanı şəbəkə üzərindən edirsinizsə zəhmət olmasa şəbəkə hesabınızı daxil edin.
InvalidPath=Disk adıyla qovluğun tam mövqeyini yazmalısınız. Misal: %n%nC:\APP%n%n və ya bu şəkildə bir UNC mövqeyini:%n%n\\server\paylaşma
InvalidDrive=Disk və ya UNC paylaşımı mövcud deyil və ya əlçatmazdır. Zəhmət olmasa başqa birini seçin.
DiskSpaceWarningTitle=Kifayət qədər disk sahəsi mövcud deyil
DiskSpaceWarning=Yükləmək üçün %1 KB boş yer tələb olunur, ancaq seçilmiş diskdə sadəcə %2 KB boş yer var.%n%nYenə də davam etmək istəyirsinizmi?
DirNameTooLong=Qovluq adı və ya mövqeyi çox uzundur.
InvalidDirName=Qovluq adı etibarsızdır.
BadDirName32=Qovluq adlarında bu simvollardan hər hansı biri istifadə edə bilməz:%n%n%1
DirExistsTitle=Qovluq mövcuddur
DirExists=Qovluq:%n%n%1%n%nmövcuddur. Quraşdırmaq üçün bu qovluğu istifadə etmək istəyirsiniz mi?
DirDoesntExistTitle=Qovluq tapılmadı
DirDoesntExist=Qovluq:%n%n%1%n%tapılmadı. Qovluğu yaratmaq istəyirsinizmi?

; *** "Select Components" wizard page
WizardSelectComponents=Komponentləri seçin
SelectComponentsDesc=Hansı komponentləri yükləməyə daxil etmək istəyirsiniz?
SelectComponentsLabel2=Yükləmək istədiyiniz komponentləri seçin; yükləmək istəmədiyiniz komponentlərin işarəsini passiv edin. Seçiminizi edib İrəli düyməsinə basın.
FullInstallation=Tam yükləmə
CompactInstallation=Normal yükləmə
CustomInstallation=Xüsusi yükləmə
NoUninstallWarningTitle=Komponentlər mövcuddur
NoUninstallWarning=Tərtibat bu komponentlərin kompüterinizdə yüklənmiş olduğunu müəyyən etdi:%n%n%1%n%n Bu komponentlərin işarələrinin passiv edilməsi mövcud olan komponentləri silməz.%n%nYenə də de davam etmək istəyirsiniz mi?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Seçdiyiniz komponentlər üçün diskdə ən az [gb] GB boş sahə lazımdır.
ComponentsDiskSpaceMBLabel=Seçdiyiniz komponentlər üçün diskdə ən az [mb] MB boş sahə lazımdır.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Əlavə tapşırıqları seçin
SelectTasksDesc=Başqa hansı tapşırıqlar görülməlidir?
SelectTasksLabel2=[name] yükləmə zamanı yerinə yetirmək istədiyiniz əlavə tapşırıqları seçin və İrəli düyməsini basın.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Başlat menyusu qovluğunu seçin
SelectStartMenuFolderDesc=Tətbiq qısayollarını hara əlvə edilsin?
SelectStartMenuFolderLabel3=Tərtibat tətbiq qısayollarını, şirkətinin veb saytını, silmə proqramını və digər qısayolları aşağıdakı Başlat Menyusu qovluğuna əlvə edəcək.
SelectStartMenuFolderBrowseLabel=Davam etmək üçün İrəli düyməsinə, fərqli qovluq seçmək üçün isə Bax düyməsinə basın.
MustEnterGroupName=Bir qovluq adı yazmalısınız.
GroupNameTooLong=Qovluq adı və ya mövqeyi çox uzundur.
InvalidGroupName=Qovluq adı etibarsızdı.
BadGroupName=Qovluq adında bu simvollar istifadə edəilə bilməz:%n%n%1
NoProgramGroupCheck2=&Başlat menyusu qovluğu yaradılmasın

; *** "Ready to Install" wizard page
WizardReady=Quraşdırmağa hazırdır
ReadyLabel1=Artıq [name] proqramını kompüterinizdə quraşdırmaq olar.
ReadyLabel2a=Quraşdırmağa davam etmək üçün “Quraşdır” düyməsinə, parametrləri nəzərdən keçirmək və ya dəyişmək üçün “Geri” düyməsinə basın.
ReadyLabel2b=Quraşdırmağa davam etmək üçün “Quraşdır” düyməsinə basın.
ReadyMemoUserInfo=İstifadəçi məlumatları:
ReadyMemoDir=Yükləmə mövqeyi:
ReadyMemoType=Yükləmə növü:
ReadyMemoComponents=Seçilmiş komponentlər:
ReadyMemoGroup=Başlat menyusu qovluğu:
ReadyMemoTasks=Əlavə tapşırıqlar:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Fayllar endirilir...
ButtonStopDownload=Yükləməni &dayandır
StopDownload=Yükləməni dayandırmaq istədiyinizə əminsiniz?
ErrorDownloadAborted=Yükləmə dayandırıldı
ErrorDownloadFailed=Yüklənmədi: %1 %2
ErrorDownloadSizeFailed=Ölçü ala bilmədi: %1 %2
ErrorProgress=Etibarsızdır: %1 / %2
ErrorFileSize=Fayl ölçüsü etibarsızdır: %1 olmalıdı %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Fayllar arxivdən çıxarılır...
ButtonStopExtraction=Çıxarmağı &dayandır
StopExtraction=Çıxarmağı dayandır istədiyinizə əminsiniz?
ErrorExtractionAborted=Çıxarma dayandırıldı
ErrorExtractionFailed=Çıxarılmadı: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Şifrə yanlışdır
ArchiveIsCorrupted=Arxiv zədələnib
ArchiveUnsupportedFormat=Arxivin formatı dəstəklənmir

; *** "Preparing to Install" wizard page
WizardPreparing=Quraşdırılma hazırlanır
PreparingDesc=[name] kompüterinizə yüklənməyə hazırlanır.
PreviousInstallNotCompleted=Əvvəlki Yükləmə və ya Silmə əməliyyatı başa çatmayıb. Bu Yükləmə və ya Silmə əməliyyatının başa çatması üçün kompüterinizi təzədən başlatmalısınız.%n%nProsesi başa çatdırmaq üçün kompüterinizi təzədən başlatdıqdan sonra [name] tərtibat köməkçisini təzədən açın.
CannotContinue=Yükləmə uğursuz oldu. Çıxmaq üçün Ləğv et düyməsinə basıb çıxın.
ApplicationsFound=Yükləmə köməkçisi tərəfindən yenilənməsi lazım olan fayllar, bu proqramlar tərəfindən istifadə olunur. Yükləmə köməkçisinə bu proqramları avtomatik bağlamağa icazə verməyiniz tövsiyə olunur.
ApplicationsFound2=Yükləmə köməkçisi tərəfindən yenilənməsi lazım olan fayllar, bu proqramlar tərəfindən istifadə olunur. Yükləmə köməkçisinə bu proqramları avtomatik bağlamağa icazə verməyiniz tövsiyə olunur. Yükləmə başa çatdıqdan sonra proqramları təzədən başlatmağa çalışacaq.
CloseApplications=&Tətbiqlər bağlansın
DontCloseApplications=Tətbiqlər &bağlanmasın
ErrorCloseApplications=Tərtibat köməkçisi tətbiqləri bağlaya bilmədi. Tərtibat köməkçisi tərəfindən yenilənməli olan fayılları istifadə edən tətbiləri əl ilə bağlamağınız məsləhətdir.
PrepareToInstallNeedsRestart=Yükləmə üçün kompüter təzədən başladılmalıdır. Kompüteri təzədən başlatdıqdan sonra [name] Yükləməni başa çatdırmaq üçün yükləmə köməkçisini təzədən başladın..%n%nİndi kompüteri təzədən başlatmaq istəyirsiniz mi?

; *** "Installing" wizard page
WizardInstalling=Quraşdırılır
InstallingLabel=[name] kompüterinizdə quraşdırılana qədər gözləyin.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] quraşdırmasının tamamlanması
FinishedLabelNoIcons=[name] kompüterinizdə quraşdırıldı.
FinishedLabel=[name] kompüterinizdə quraşdırıldı. Tətbiqi yaradılmış qısayollar vasitəsilə işə sala bilərsiniz.
ClickFinish=Quraşdırma proqramından çıxmaq üçün “Bağla” düyməsinə basın.
FinishedRestartLabel=[name] tətbiqinin tam yüklənməsi üçün, Tərtibat kompüterinizi təzədən başlatmalıdır. Kompüteriniz təzədən başladılsın mı?
FinishedRestartMessage=[name] tətbiqinin tam yüklənməsi üçün, kompüterinizi təzədən başlatmaq lazımdır.%n%nİndi kompüteriniz təzədən başladılsın mı?
ShowReadmeCheck=Bəli, Məni Oxu faylını göstərin
YesRadio=&Bəli, kompüter indi təzədən başladılsın
NoRadio=&Xeyir, kompüteri daha sonra təzədən başladaram
RunEntryExec=%1 tətbiqini başlat
RunEntryShellExec=%1 faylını göstər

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Yükləmə köməkçisinə növbəti disk lazımdır
SelectDiskLabel2=Zəhmət olmasa %1 diski taxın və Təsdiq et düyməsinə basın.%n%nDiskdəki fayllar aşağıdakılardan başqa bir qovluqda yerləşirsə, düzgün mövqeyi yazın və ya düzgün qovluğu seçmək üçün "Bax" düyməsinə basın.
PathLabel=&Mövqey:
FileNotInDir2="%1" faylı "%2" mövqesində tapılmadı. Zəhmət olmasa düzgün diski taxın və ya fərqli qovluğu seçin.
SelectDirectoryLabel=Zəhmət olmasa sonrakı diskin mövqeyini təyin edin.

; *** Installation phase messages
SetupAborted=Yükləmə başa çatdırılmadı.%n%nZəhmət olmasa problemi həll edərək yükləmə köməkçisini təkrar yoxlayın.
AbortRetryIgnoreSelectAction=Edəcəyiniz əməliyyatı seçin
AbortRetryIgnoreRetry=&Təkrar yoxla
AbortRetryIgnoreIgnore=&Problemə məhəl qoymayın və davam edin.
AbortRetryIgnoreCancel=Yükləməni ləğv edin
RetryCancelSelectAction=Edəcəyiniz əməliyyatı seçin
RetryCancelRetry=&Təkrar yoxla
RetryCancelCancel=Ləğv et

; *** Installation status messages
StatusClosingApplications=Tətbiqlər bağlanır...
StatusCreateDirs=Qovluqlar yaradılır...
StatusExtractFiles=Fayllar ayırd edilir...
StatusDownloadFiles=Fayllar endirilir...
StatusCreateIcons=Simvollar yaradılır...
StatusCreateIniEntries=INI fayl məlumatları yaradılır...
StatusCreateRegistryEntries=Qeyd dəftəri qeydləri yaradılır...
StatusRegisterFiles=Fayllar yaradılır...
StatusSavingUninstall=Silmə məlumatları yaradılır...
StatusRunProgram=Yükləmə başa çatdırılır...
StatusRestartingApplications=Tətbiqlər təzədən başladılır...
StatusRollback=Dəyişikliklər geri yüklənilir...

; *** Misc. errors
ErrorInternal2=Daxili xəta: %1
ErrorFunctionFailedNoCode=%1 başa çatdırılmadı.
ErrorFunctionFailed=%1 başa çatdırılmadı; kod %2
ErrorFunctionFailedWithMessage=%1 başa çatdırılmadı; kod %2.%n%3
ErrorExecutingProgram=Bu fayl işləmədi:%n%1

; *** Registry errors
ErrorRegOpenKey=eydiyyat dəftəri açarları açılanda bu xəta yarandı:%n%1%2
ErrorRegCreateKey=Qeydiyyat dəftəri açarları yüklənəndə bu xəta yarandı:%n%1%2
ErrorRegWriteKey=Qeydiyyat dəftəri açarları yazılanda bu xəta yarandı:%n%1%2

; *** INI errors
ErrorIniEntry="%1" fayılına INI məlumatları yüklənəndə xəta yarandı.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Bu dosya atlansın (tövsiyə edilmir)
FileAbortRetryIgnoreIgnoreNotRecommended=&Problem olmadığını bildirib davam et (tövsiyə edilmir)
SourceIsCorrupted=Mənbəə faylı xarabdır
SourceDoesntExist="%1" Mənbəə faylı tapılmadı
SourceVerificationFailed=Mənbə faylını yoxlamaq mümkün olmadı: %1
VerificationSignatureDoesntExist=“%1” imza faylı mövcud deyil
VerificationSignatureInvalid=“%1” imza faylı etibarsızdır
VerificationKeyNotFound=“%1” imza faylında naməlum açardan istifadə olunur
VerificationFileNameIncorrect=Faylın adı yanlışdır
VerificationFileTagIncorrect=Faylın etiketi yanlışdır
VerificationFileSizeIncorrect=Faylın ölçüsü yanlışdır
VerificationFileHashIncorrect=Faylın heş dəyəri yanlışdır
ExistingFileReadOnly2=Mövcud faylın üstünə yazıla bilmədi, çünki sadəcə oxunan kimi qeyd olunub.
ExistingFileReadOnlyRetry=&Sadəcə oxunan xüsusiyyətini ləğv edib təzədən yoxlansın
ExistingFileReadOnlyKeepExisting=&Mövcud fayl qorunsun
ErrorReadingExistingDest=Mövcud faylı oxuyanda bir problem yarandı.
FileExistsSelectAction=Görüləcək prosesi seçin
FileExists2=Fayl onsuz da mövcuddur.
FileExistsOverwriteExisting=&Mövcud faylın üstünə yazın
FileExistsKeepExisting=Mövcud &faylın qorunsun
FileExistsOverwriteOrKeepAll=&Sonrakı münaqişələrdə bu proses aparılsın.
ExistingFileNewerSelectAction=Görüləcək prosesi seçin
ExistingFileNewer2=Mövcud fayl yükləmə köməkçisinin yazmağa çalışdığı fayldan daha təzədir.
ExistingFileNewerOverwriteExisting=&Var olan faylın üstünə yazılsın
ExistingFileNewerKeepExisting=Mövcud &fayl qorunsun (tövsiyə edilir)
ExistingFileNewerOverwriteOrKeepAll=&Sonrakı münaqişələrdə bu proses aparılsın.
ErrorChangingAttr=Mövcud faylın atributlarını dəyişdirərkən problem baş verdi:
ErrorCreatingTemp=Hədəf mövqeydə fayl yaradılanda bir xəta yarandı:
ErrorReadingSource=Mənbəə fayl oxunanda bir xəta yarandı:
ErrorCopying=Faylın kopyalananda problem yarandı:
ErrorDownloading=Faylı endirərkən xəta baş verdi:
ErrorExtracting=Faylları arxivdən çıxararkən xəta baş verdi:
ErrorReplacingExistingFile=Var olan dosya değiştirilirken sorun çıktı:
ErrorRestartReplace=Təzədən başladıqda üstünə yazmaq alınmadı:
ErrorRenamingTemp=Hədəf mövqesində olan faylın adı dəyişdiriləndə bir xəta yarandı:
ErrorRegisterServer=DLL/OCX yazıla bilmədi: %1
ErrorRegSvr32Failed=RegSvr32 əməliyyatı bu kod ilə başa çatdırılmadı: %1
ErrorRegisterTypeLib=Reyestrə tip kitabxanası əlavə etmək mümkün deyil: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 bit
UninstallDisplayNameMark64Bit=64 bit
UninstallDisplayNameMarkAllUsers=Bütün istifadəçilər
UninstallDisplayNameMarkCurrentUser=Cari istifadəçi

; *** Post-installation errors
ErrorOpeningReadme="Oxu məni" faylını açanda problem yarandı.
ErrorRestartingComputer=Yükləmə köməkçisi kompüterinizi təzədən başlada bilmir. Zəhmət olmasa kompüterinizi təzədən başladın.

; *** Uninstaller messages
UninstallNotFound="%1" faylı tapılmadı. Tətbiq silinmir.
UninstallOpenError="%1" faylı açılmadı. Tətbiq silinmir.
UninstallUnsupportedVer="%1" tətbiqinin silinməsi jurnalının formatı silmə köməkçisinin bu versiyası tərəfindən başa düşülmür. Tətbiq silinmir.
UninstallUnknownEntry=Silmə məlumat faylında bilinməyən (%1) adlı sətir var.
ConfirmUninstall=%1 tətbiqini bütün komponentləri ilə silmək istədiyinizdən əminsinizmi?
UninstallOnlyOnWin64=Bu tətbiq sadəcə 64-bit Windows'lardan silinə bilər.
OnlyAdminCanUninstall=Bu tətbiq sadəcə inzibatçı səlahiyyətinə sahib istifadəçilər tərəfindən silinə bilər.
UninstallStatusLabel=Zəhmət olmasa %1 tətbiqi kompüterinizdən silərkən gözləyin...
UninstalledAll=%1 tətbiqi kompüterinizdən tamamilə silindi.
UninstalledMost=%1 tətbiqinin silinmə əməliyyatı başa çatdırıldı.%n%nBəzi komponentlər silinmədi. Bu faylları özünüz silə bilərsiniz.
UninstalledAndNeedsRestart=%1 tətbiqinin silinməsinin başa çatdırılması üçün, Kompüterinizi təzədən başlatmalısınız.%n%nİndi təzədən başladılsın mı?
UninstallDataCorrupted="%1" faylı xarabdır. Silinmir..

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Paylaşılan fayl silinsin mi?
ConfirmDeleteSharedFile2=Sistemin məlumatına əsasən, aşağıdakı ortaq fayldan artıq heç bir proqram istifadə etmir. Bu faylı silmək istəyirsiniz?%n%nƏgər hansısa proqram hələ də bu fayldan istifadə edirsə, fayl silindikdən sonra düzgün işləməyə bilər. Əmin deyilsinizsə, “Xeyir” düyməsinə basın. Faylı sistemdə saxlamaq zərərsizdir.
SharedFileNameLabel=Fayl adı:
SharedFileLocationLabel=Mövqey:
WizardUninstalling=Silinmə vəziyyəti
StatusUninstalling=%1 silinir...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 quraşdırılır.
ShutdownBlockReasonUninstallingApp=%1 silinir.

[CustomMessages]
UninstallProgram=%1 tətbiqini sil
LaunchProgram=%1 tətbiqini işlət
ShortcutComment=FolderDock — tapşırıq panelində qovluqlar
UpgradeWithoutElevation=Cari istifadəçi üçün quraşdırılmış versiyanı yeniləmək üçün quraşdırma proqramını inzibatçı hüquqları olmadan işə salın.
UninstallerMissing=Sistemdə qeydiyyatdan keçmiş FolderDock silmə proqramı tapılmadı.
UninstallFailed=Əvvəlki versiyanı silmək mümkün olmadı (çıxış kodu %1).
UninstallTimeout=FolderDock-un əvvəlki versiyasının silinməsi ayrılmış vaxtda tamamlanmadı.
