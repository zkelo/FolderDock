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
UninstallAppTitle=Silmə
UninstallAppFullTitle=Silmə - %1

; *** Misc. common
InformationTitle=Məlumat
ConfirmTitle=Təsdiq
ErrorTitle=Xəta

; *** SetupLdr messages
SetupLdrStartupMessage=%1 quraşdırılacaq. Davam etmək istəyirsiniz?
LdrCannotCreateTemp=Müvəqqəti fayl yaratmaq mümkün olmadı. Quraşdırma dayandırıldı
LdrCannotExecTemp=Müvəqqəti qovluqdakı faylı işə salmaq mümkün olmadı. Quraşdırma dayandırıldı
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nXəta %2: %3
SetupFileMissing=Quraşdırma qovluğunda “%1” faylı yoxdur. Problemi aradan qaldırın və ya proqramın yeni nüsxəsini əldə edin.
SetupFileCorrupt=Quraşdırma faylları zədələnib. Proqramın yeni nüsxəsini əldə edin.
SetupFileCorruptOrWrongVer=Quraşdırma faylları zədələnib və ya quraşdırıcının bu versiyası ilə uyğun deyil. Problemi aradan qaldırın və ya proqramın yeni nüsxəsini əldə edin.
InvalidParameter=Əmr sətrində etibarsız parametr göstərilib:%n%n%1
SetupAlreadyRunning=Quraşdırıcı artıq işləyir.
WindowsVersionNotSupported=Bu proqram kompüterinizdəki Windows versiyası ilə uyğun deyil.
WindowsServicePackRequired=Bu proqram üçün %1 Service Pack %2 və ya daha yeni versiya tələb olunur.
NotOnThisPlatform=Bu proqram %1 platformasında işləmir.
OnlyOnThisPlatform=Bu proqram yalnız %1 platformasında işləyir.
OnlyOnTheseArchitectures=Bu proqramı yalnız aşağıdakı prosessor arxitekturaları üçün nəzərdə tutulmuş Windows versiyalarında quraşdırmaq olar:%n%n%1
WinVersionTooLowError=Bu proqram üçün %1 sisteminin %2 və ya daha yeni versiyası tələb olunur.
WinVersionTooHighError=Bu proqramı %1 sisteminin %2 və ya daha yeni versiyasında quraşdırmaq olmaz.
AdminPrivilegesRequired=Bu proqramı quraşdırmaq üçün sistemə inzibatçı kimi daxil olmalısınız.
PowerUserPrivilegesRequired=Bu proqramı quraşdırmaq üçün sistemə inzibatçı və ya “Power Users” qrupunun üzvü kimi daxil olmalısınız.
SetupAppRunningError=%1 hazırda işləyir.%n%nTətbiqin bütün açıq nüsxələrini bağlayın. Davam etmək üçün “Tamam”, çıxmaq üçün “Ləğv et” düyməsinə basın.
UninstallAppRunningError=%1 hazırda işləyir.%n%nTətbiqin bütün açıq nüsxələrini bağlayın. Davam etmək üçün “Tamam”, çıxmaq üçün “Ləğv et” düyməsinə basın.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Quraşdırma rejiminin seçimi
PrivilegesRequiredOverrideInstruction=Quraşdırma rejimini seçin
PrivilegesRequiredOverrideText1=%1 bütün istifadəçilər üçün (inzibatçı hüquqları tələb olunur) və ya yalnız sizin üçün quraşdırıla bilər.
PrivilegesRequiredOverrideText2=%1 yalnız sizin üçün və ya bütün istifadəçilər üçün (inzibatçı hüquqları tələb olunur) quraşdırıla bilər.
PrivilegesRequiredOverrideAllUsers=&Bütün istifadəçilər üçün quraşdır
PrivilegesRequiredOverrideAllUsersRecommended=&Bütün istifadəçilər üçün quraşdır (tövsiyə olunur)
PrivilegesRequiredOverrideCurrentUser=Yalnız &mənim üçün quraşdır
PrivilegesRequiredOverrideCurrentUserRecommended=Yalnız &mənim üçün quraşdır (tövsiyə olunur)

; *** Misc. errors
ErrorCreatingDir=Quraşdırıcı “%1” qovluğunu yarada bilmədi
ErrorTooManyFilesInDir=“%1” qovluğunda həddindən çox fayl olduğuna görə yeni fayl yaratmaq mümkün olmadı

; *** Setup common messages
ExitSetupTitle=Quraşdırmadan çıxış
ExitSetupMessage=Quraşdırma tamamlanmayıb. İndi çıxsanız, proqram quraşdırılmayacaq.%n%nQuraşdırmanı tamamlamaq üçün quraşdırıcını daha sonra yenidən işə sala bilərsiniz.%n%nQuraşdırmadan çıxmaq istəyirsiniz?
AboutSetupMenuItem=Qur&aşdırıcı haqqında...
AboutSetupTitle=Quraşdırıcı haqqında
AboutSetupMessage=%1, versiya %2%n%3%n%n%1 veb-saytı:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Geri
ButtonNext=&İrəli >
ButtonInstall=&Quraşdır
ButtonOK=Tamam
ButtonCancel=Ləğv et
ButtonYes=&Bəli
ButtonYesToAll=&Hamısına bəli
ButtonNo=&Xeyr
ButtonNoToAll=H&amısına xeyr
ButtonFinish=&Bitir
ButtonBrowse=&Bax...
ButtonWizardBrowse=&Bax...
ButtonNewFolder=&Yeni qovluq yarat

; *** "Select Language" dialog messages
SelectLanguageTitle=Quraşdırma dilini seçin
SelectLanguageLabel=Quraşdırma zamanı istifadə olunacaq dili seçin.

; *** Common wizard text
ClickNext=Davam etmək üçün “İrəli”, çıxmaq üçün “Ləğv et” düyməsinə basın.
BeveledLabel=
BrowseDialogTitle=Qovluq seçin
BrowseDialogLabel=Siyahıdan qovluq seçib “Tamam” düyməsinə basın.
NewFolderName=Yeni qovluq

; *** "Welcome" wizard page
WelcomeLabel1=[name] quraşdırma ustasına xoş gəlmisiniz
WelcomeLabel2=Kompüterinizdə [name/ver] quraşdırılacaq.%n%nDavam etməzdən əvvəl bütün digər tətbiqləri bağlamağınız tövsiyə olunur.

; *** "Password" wizard page
WizardPassword=Parol
PasswordLabel1=Bu quraşdırma parolla qorunur.
PasswordLabel3=Parolu daxil edin və davam etmək üçün “İrəli” düyməsinə basın. Parolda böyük və kiçik hərflər fərqləndirilir.
PasswordEditLabel=&Parol:
IncorrectPassword=Daxil etdiyiniz parol yanlışdır. Yenidən cəhd edin.

; *** "License Agreement" wizard page
WizardLicense=Lisenziya müqaviləsi
LicenseLabel=Davam etməzdən əvvəl aşağıdakı vacib məlumatı oxuyun.
LicenseLabel3=Lisenziya müqaviləsini oxuyun. Quraşdırmanı davam etdirmək üçün müqavilənin şərtlərini qəbul etməlisiniz.
LicenseAccepted=Müqavilənin şərtlərini &qəbul edirəm
LicenseNotAccepted=Müqavilənin şərtlərini qəbul &etmirəm

; *** "Information" wizard pages
WizardInfoBefore=Məlumat
InfoBeforeLabel=Davam etməzdən əvvəl aşağıdakı vacib məlumatı oxuyun.
InfoBeforeClickLabel=Quraşdırmaya davam etmək üçün “İrəli” düyməsinə basın.
WizardInfoAfter=Məlumat
InfoAfterLabel=Davam etməzdən əvvəl aşağıdakı vacib məlumatı oxuyun.
InfoAfterClickLabel=Quraşdırmaya davam etmək üçün “İrəli” düyməsinə basın.

; *** "User Information" wizard page
WizardUserInfo=İstifadəçi məlumatları
UserInfoDesc=Məlumatlarınızı daxil edin.
UserInfoName=İ&stifadəçi adı:
UserInfoOrg=&Təşkilat:
UserInfoSerial=Seriya &nömrəsi:
UserInfoNameRequired=Adınızı daxil edin.

; *** "Select Destination Location" wizard page
WizardSelectDir=Quraşdırma qovluğunu seçin
SelectDirDesc=[name] harada quraşdırılsın?
SelectDirLabel3=[name] aşağıdakı qovluqda quraşdırılacaq.
SelectDirBrowseLabel=Davam etmək üçün “İrəli” düyməsinə basın. Başqa qovluq seçmək üçün “Bax” düyməsinə basın.
DiskSpaceGBLabel=Diskdə ən azı [gb] GB boş yer tələb olunur.
DiskSpaceMBLabel=Diskdə ən azı [mb] MB boş yer tələb olunur.
CannotInstallToNetworkDrive=Tətbiqi şəbəkə diskinə quraşdırmaq olmaz.
CannotInstallToUNCPath=Tətbiqi UNC yolu ilə göstərilən qovluğa quraşdırmaq olmaz.
InvalidPath=Diskin hərfi ilə başlayan tam yolu daxil edin, məsələn:%n%nC:\APP%n%nvə ya UNC yolunu bu formada göstərin:%n%n\\server\share
InvalidDrive=Seçilmiş disk və ya paylaşılan şəbəkə resursu mövcud deyil və ya əlçatmazdır. Başqasını seçin.
DiskSpaceWarningTitle=Diskdə kifayət qədər boş yer yoxdur
DiskSpaceWarning=Quraşdırma üçün ən azı %1 KB boş yer tələb olunur. Seçilmiş diskdə isə cəmi %2 KB boş yer var.%n%nYenə də davam etmək istəyirsiniz?
DirNameTooLong=Qovluğun adı və ya yolu çox uzundur.
InvalidDirName=Qovluğun adı etibarsızdır.
BadDirName32=Qovluq adında bu simvollardan istifadə etmək olmaz:%n%n%1
DirExistsTitle=Qovluq mövcuddur
DirExists=Aşağıdakı qovluq artıq mövcuddur:%n%n%1%n%nTətbiqi yenə də bu qovluğa quraşdırmaq istəyirsiniz?
DirDoesntExistTitle=Qovluq tapılmadı
DirDoesntExist=Aşağıdakı qovluq tapılmadı:%n%n%1%n%nQovluq yaradılsın?

; *** "Select Components" wizard page
WizardSelectComponents=Komponentləri seçin
SelectComponentsDesc=Hansı komponentlər quraşdırılsın?
SelectComponentsLabel2=Quraşdırmaq istədiyiniz komponentləri işarələyin, digərlərinin işarəsini silin. Davam etmək üçün “İrəli” düyməsinə basın.
FullInstallation=Tam quraşdırma
CompactInstallation=Yığcam quraşdırma
CustomInstallation=Fərdi quraşdırma
NoUninstallWarningTitle=Quraşdırılmış komponentlər
NoUninstallWarning=Aşağıdakı komponentlər artıq kompüterinizdə quraşdırılıb:%n%n%1%n%nBu komponentlərin işarəsini silsəniz, onlar kompüterdən silinməyəcək.%n%nYenə də davam etmək istəyirsiniz?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Seçilmiş komponentlər üçün diskdə ən azı [gb] GB boş yer tələb olunur.
ComponentsDiskSpaceMBLabel=Seçilmiş komponentlər üçün diskdə ən azı [mb] MB boş yer tələb olunur.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Əlavə tapşırıqları seçin
SelectTasksDesc=Hansı əlavə tapşırıqlar yerinə yetirilsin?
SelectTasksLabel2=[name] quraşdırılarkən yerinə yetiriləcək əlavə tapşırıqları seçin və “İrəli” düyməsinə basın.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=“Başlat” menyusunda qovluq seçin
SelectStartMenuFolderDesc=Proqramın qısayolları harada yaradılsın?
SelectStartMenuFolderLabel3=Proqramın qısayolları “Başlat” menyusunun aşağıdakı qovluğunda yaradılacaq.
SelectStartMenuFolderBrowseLabel=Davam etmək üçün “İrəli” düyməsinə basın. Başqa qovluq seçmək üçün “Bax” düyməsinə basın.
MustEnterGroupName=Qovluğun adını daxil edin.
GroupNameTooLong=Qovluğun adı və ya yolu çox uzundur.
InvalidGroupName=Qovluğun adı etibarsızdır.
BadGroupName=Qovluq adında bu simvollardan istifadə etmək olmaz:%n%n%1
NoProgramGroupCheck2=“Başlat” menyusunda &qovluq yaradılmasın

; *** "Ready to Install" wizard page
WizardReady=Quraşdırmağa hazırdır
ReadyLabel1=Artıq [name] proqramını kompüterinizdə quraşdırmaq olar.
ReadyLabel2a=Quraşdırmağa davam etmək üçün “Quraşdır” düyməsinə, parametrləri nəzərdən keçirmək və ya dəyişmək üçün “Geri” düyməsinə basın.
ReadyLabel2b=Quraşdırmağa davam etmək üçün “Quraşdır” düyməsinə basın.
ReadyMemoUserInfo=İstifadəçi məlumatları:
ReadyMemoDir=Quraşdırma qovluğu:
ReadyMemoType=Quraşdırma növü:
ReadyMemoComponents=Seçilmiş komponentlər:
ReadyMemoGroup=“Başlat” menyusundakı qovluq:
ReadyMemoTasks=Əlavə tapşırıqlar:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Fayllar endirilir...
ButtonStopDownload=Endirməni &dayandır
StopDownload=Endirməni dayandırmaq istədiyinizə əminsiniz?
ErrorDownloadAborted=Endirmə dayandırıldı
ErrorDownloadFailed=Endirmək mümkün olmadı: %1 %2
ErrorDownloadSizeFailed=Faylın ölçüsünü müəyyən etmək mümkün olmadı: %1 %2
ErrorProgress=İcra göstəricisi yanlışdır: %1 / %2
ErrorFileSize=Faylın ölçüsü yanlışdır: gözlənilən %1, faktiki %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Fayllar arxivdən çıxarılır...
ButtonStopExtraction=Arxivdən çıxarmağı &dayandır
StopExtraction=Faylların arxivdən çıxarılmasını dayandırmaq istəyirsiniz?
ErrorExtractionAborted=Arxivdən çıxarma dayandırıldı
ErrorExtractionFailed=Arxivdən çıxarmaq mümkün olmadı: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Parol yanlışdır
ArchiveIsCorrupted=Arxiv zədələnib
ArchiveUnsupportedFormat=Arxivin formatı dəstəklənmir

; *** "Preparing to Install" wizard page
WizardPreparing=Quraşdırmaya hazırlıq
PreparingDesc=[name] proqramının kompüterinizdə quraşdırılmasına hazırlıq gedir.
PreviousInstallNotCompleted=Əvvəlki quraşdırma və ya silmə əməliyyatı tamamlanmayıb. Əməliyyatı tamamlamaq üçün kompüteri yenidən başladın.%n%nKompüter yenidən başladıqdan sonra [name] proqramının quraşdırılmasını tamamlamaq üçün quraşdırıcını yenidən işə salın.
CannotContinue=Quraşdırmaya davam etmək mümkün deyil. Çıxmaq üçün “Ləğv et” düyməsinə basın.
ApplicationsFound=Aşağıdakı tətbiqlər quraşdırma zamanı yenilənməli olan fayllardan istifadə edir. Quraşdırıcıya bu tətbiqləri avtomatik bağlamağa icazə verməyiniz tövsiyə olunur.
ApplicationsFound2=Aşağıdakı tətbiqlər quraşdırma zamanı yenilənməli olan fayllardan istifadə edir. Quraşdırıcıya bu tətbiqləri avtomatik bağlamağa icazə verməyiniz tövsiyə olunur. Quraşdırma başa çatdıqdan sonra quraşdırıcı onları yenidən işə salmağa çalışacaq.
CloseApplications=&Tətbiqləri avtomatik bağla
DontCloseApplications=Tətbiqləri &bağlama
ErrorCloseApplications=Quraşdırıcı bütün tətbiqləri avtomatik bağlaya bilmədi. Davam etməzdən əvvəl yenilənməli olan fayllardan istifadə edən bütün tətbiqləri bağlayın.
PrepareToInstallNeedsRestart=Kompüteri yenidən başlatmaq lazımdır. Kompüter yenidən başladıqdan sonra [name] proqramının quraşdırılmasını tamamlamaq üçün quraşdırıcını yenidən işə salın.%n%nKompüter indi yenidən başladılsın?

; *** "Installing" wizard page
WizardInstalling=Quraşdırılır
InstallingLabel=[name] kompüterinizdə quraşdırılana qədər gözləyin.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=[name] quraşdırması başa çatır
FinishedLabelNoIcons=[name] kompüterinizdə quraşdırıldı.
FinishedLabel=[name] kompüterinizdə quraşdırıldı. Tətbiqi yaradılmış qısayollar vasitəsilə işə sala bilərsiniz.
ClickFinish=Quraşdırıcıdan çıxmaq üçün “Bitir” düyməsinə basın.
FinishedRestartLabel=[name] proqramının quraşdırılmasını tamamlamaq üçün kompüteri yenidən başlatmaq lazımdır. İndi yenidən başladılsın?
FinishedRestartMessage=[name] proqramının quraşdırılmasını tamamlamaq üçün kompüteri yenidən başlatmaq lazımdır.%n%nİndi yenidən başladılsın?
ShowReadmeCheck=Bəli, README faylını göstər
YesRadio=&Bəli, kompüter indi yenidən başladılsın
NoRadio=&Xeyr, kompüteri daha sonra yenidən başladacağam
RunEntryExec=%1 tətbiqini işə sal
RunEntryShellExec=%1 faylını göstər

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Növbəti disk tələb olunur
SelectDiskLabel2=%1 nömrəli diski daxil edin və “Tamam” düyməsinə basın.%n%nDiskdəki fayllar aşağıda göstərilən qovluqdan başqa qovluqdadırsa, düzgün yolu daxil edin və ya qovluğu seçmək üçün “Bax” düyməsinə basın.
PathLabel=&Yol:
FileNotInDir2=“%1” faylı “%2” qovluğunda tapılmadı. Düzgün diski daxil edin və ya başqa qovluq seçin.
SelectDirectoryLabel=Növbəti diskin yerini göstərin.

; *** Installation phase messages
SetupAborted=Quraşdırma tamamlanmadı.%n%nProblemi aradan qaldırın və quraşdırıcını yenidən işə salın.
AbortRetryIgnoreSelectAction=Əməliyyatı seçin
AbortRetryIgnoreRetry=&Yenidən cəhd et
AbortRetryIgnoreIgnore=&Xətaya məhəl vermədən davam et
AbortRetryIgnoreCancel=Quraşdırmanı ləğv et
RetryCancelSelectAction=Əməliyyatı seçin
RetryCancelRetry=&Yenidən cəhd et
RetryCancelCancel=Ləğv et

; *** Installation status messages
StatusClosingApplications=Tətbiqlər bağlanır...
StatusCreateDirs=Qovluqlar yaradılır...
StatusExtractFiles=Fayllar çıxarılır...
StatusDownloadFiles=Fayllar endirilir...
StatusCreateIcons=Qısayollar yaradılır...
StatusCreateIniEntries=INI fayllarında qeydlər yaradılır...
StatusCreateRegistryEntries=Reyestrdə qeydlər yaradılır...
StatusRegisterFiles=Fayllar qeydiyyata alınır...
StatusSavingUninstall=Silmə məlumatları saxlanılır...
StatusRunProgram=Quraşdırma tamamlanır...
StatusRestartingApplications=Tətbiqlər yenidən işə salınır...
StatusRollback=Dəyişikliklər geri qaytarılır...

; *** Misc. errors
ErrorInternal2=Daxili xəta: %1
ErrorFunctionFailedNoCode=%1 əməliyyatı uğursuz oldu
ErrorFunctionFailed=%1 əməliyyatı uğursuz oldu. Xəta kodu: %2
ErrorFunctionFailedWithMessage=%1 əməliyyatı uğursuz oldu. Xəta kodu: %2.%n%3
ErrorExecutingProgram=Faylı işə salmaq mümkün olmadı:%n%1

; *** Registry errors
ErrorRegOpenKey=Reyestr açarını açarkən xəta baş verdi:%n%1\%2
ErrorRegCreateKey=Reyestr açarını yaradarkən xəta baş verdi:%n%1\%2
ErrorRegWriteKey=Reyestr açarına yazarkən xəta baş verdi:%n%1\%2

; *** INI errors
ErrorIniEntry=“%1” faylında INI qeydi yaradılarkən xəta baş verdi.

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=Bu &faylı ötür (tövsiyə edilmir)
FileAbortRetryIgnoreIgnoreNotRecommended=&Xətaya məhəl vermədən davam et (tövsiyə edilmir)
SourceIsCorrupted=Mənbə faylı zədələnib
SourceDoesntExist=“%1” mənbə faylı mövcud deyil
SourceVerificationFailed=Mənbə faylını yoxlamaq mümkün olmadı: %1
VerificationSignatureDoesntExist=“%1” imza faylı mövcud deyil
VerificationSignatureInvalid=“%1” imza faylı etibarsızdır
VerificationKeyNotFound=“%1” imza faylında naməlum açardan istifadə olunur
VerificationFileNameIncorrect=Faylın adı yanlışdır
VerificationFileTagIncorrect=Faylın etiketi yanlışdır
VerificationFileSizeIncorrect=Faylın ölçüsü yanlışdır
VerificationFileHashIncorrect=Faylın heş dəyəri yanlışdır
ExistingFileReadOnly2=Mövcud fayl yalnız oxumaq üçün nəzərdə tutulduğuna görə onu əvəz etmək mümkün olmadı.
ExistingFileReadOnlyRetry=“Yalnız &oxumaq üçün” atributunu sil və yenidən cəhd et
ExistingFileReadOnlyKeepExisting=Mövcud faylı &saxla
ErrorReadingExistingDest=Mövcud faylı oxuyarkən xəta baş verdi:
FileExistsSelectAction=Əməliyyatı seçin
FileExists2=Bu fayl artıq mövcuddur.
FileExistsOverwriteExisting=Mövcud faylı &əvəz et
FileExistsKeepExisting=Mövcud faylı &saxla
FileExistsOverwriteOrKeepAll=&Növbəti ziddiyyətlərdə də eyni əməliyyatı yerinə yetir
ExistingFileNewerSelectAction=Əməliyyatı seçin
ExistingFileNewer2=Mövcud fayl quraşdırılacaq fayldan daha yenidir.
ExistingFileNewerOverwriteExisting=Mövcud faylı &əvəz et
ExistingFileNewerKeepExisting=Mövcud faylı &saxla (tövsiyə olunur)
ExistingFileNewerOverwriteOrKeepAll=&Növbəti ziddiyyətlərdə də eyni əməliyyatı yerinə yetir
ErrorChangingAttr=Mövcud faylın atributlarını dəyişərkən xəta baş verdi:
ErrorCreatingTemp=Təyinat qovluğunda fayl yaradarkən xəta baş verdi:
ErrorReadingSource=Mənbə faylını oxuyarkən xəta baş verdi:
ErrorCopying=Faylın surətini çıxararkən xəta baş verdi:
ErrorDownloading=Faylı endirərkən xəta baş verdi:
ErrorExtracting=Faylları arxivdən çıxararkən xəta baş verdi:
ErrorReplacingExistingFile=Mövcud faylı əvəz edərkən xəta baş verdi:
ErrorRestartReplace=RestartReplace əməliyyatı uğursuz oldu:
ErrorRenamingTemp=Təyinat qovluğunda faylın adını dəyişərkən xəta baş verdi:
ErrorRegisterServer=DLL/OCX faylını qeydiyyata almaq mümkün olmadı: %1
ErrorRegSvr32Failed=RegSvr32 əməliyyatı %1 çıxış kodu ilə uğursuz oldu
ErrorRegisterTypeLib=Tip kitabxanasını qeydiyyata almaq mümkün olmadı: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32 bit
UninstallDisplayNameMark64Bit=64 bit
UninstallDisplayNameMarkAllUsers=Bütün istifadəçilər
UninstallDisplayNameMarkCurrentUser=Cari istifadəçi

; *** Post-installation errors
ErrorOpeningReadme=README faylını açarkən xəta baş verdi.
ErrorRestartingComputer=Quraşdırıcı kompüteri yenidən başlada bilmədi. Kompüteri özünüz yenidən başladın.

; *** Uninstaller messages
UninstallNotFound=“%1” faylı tapılmadı. Tətbiqi silmək mümkün deyil.
UninstallOpenError=“%1” faylını açmaq mümkün olmadı. Tətbiqi silmək mümkün deyil.
UninstallUnsupportedVer=Silmə proqramının bu versiyası “%1” jurnal faylının formatını tanımır. Tətbiqi silmək mümkün deyil.
UninstallUnknownEntry=Silmə jurnalında naməlum qeyd (%1) aşkarlandı.
ConfirmUninstall=%1 tətbiqini bütün komponentləri ilə birlikdə silmək istədiyinizə əminsiniz?
UninstallOnlyOnWin64=Bu tətbiqi yalnız 64 bitlik Windows sistemində silmək olar.
OnlyAdminCanUninstall=Bu tətbiqi yalnız inzibatçı hüquqlarına malik istifadəçi silə bilər.
UninstallStatusLabel=%1 tətbiqi kompüterinizdən silinənədək gözləyin.
UninstalledAll=%1 tətbiqi kompüterinizdən tamamilə silindi.
UninstalledMost=%1 tətbiqinin silinməsi başa çatdı.%n%nBəzi elementləri silmək mümkün olmadı. Onları özünüz silə bilərsiniz.
UninstalledAndNeedsRestart=%1 tətbiqinin silinməsini tamamlamaq üçün kompüteri yenidən başlatmaq lazımdır.%n%nİndi yenidən başladılsın?
UninstallDataCorrupted=“%1” faylı zədələnib. Tətbiqi silmək mümkün deyil.

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Paylaşılan fayl silinsin?
ConfirmDeleteSharedFile2=Sistemin məlumatına görə, aşağıdakı paylaşılan fayldan artıq heç bir proqram istifadə etmir. Bu fayl silinsin?%n%nƏgər hansısa proqram hələ də bu fayldan istifadə edirsə, fayl silindikdən sonra düzgün işləməyə bilər. Əmin deyilsinizsə, “Xeyr” düyməsinə basın. Faylı sistemdə saxlamağın zərəri yoxdur.
SharedFileNameLabel=Faylın adı:
SharedFileLocationLabel=Yeri:
WizardUninstalling=Silmə prosesi
StatusUninstalling=%1 silinir...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=%1 quraşdırılır.
ShutdownBlockReasonUninstallingApp=%1 silinir.

[CustomMessages]
NameAndVersion=%1, versiya %2
AdditionalIcons=Əlavə qısayollar:
CreateDesktopIcon=&İş masasında qısayol yarat
CreateQuickLaunchIcon=&Sürətli başlatma panelində qısayol yarat
ProgramOnTheWeb=%1 veb-saytı
UninstallProgram=%1 tətbiqini sil
LaunchProgram=%1 tətbiqini işə sal
AssocFileExtension=%2 uzantılı faylları %1 tətbiqi ilə &əlaqələndir
AssocingFileExtension=%2 uzantılı fayllar %1 tətbiqi ilə əlaqələndirilir...
AutoStartProgramGroupDescription=Avtomatik başlatma:
AutoStartProgram=%1 tətbiqini avtomatik işə sal
AddonHostProgramNotFound=Seçdiyiniz qovluqda %1 tapılmadı.%n%nYenə də davam etmək istəyirsiniz?
ShortcutComment=FolderDock — tapşırıq panelində qovluqlar
UpgradeWithoutElevation=Cari istifadəçi üçün quraşdırılmış versiyanı yeniləmək üçün quraşdırma proqramını inzibatçı hüquqları olmadan işə salın.
UninstallerMissing=Sistemdə qeydiyyatdan keçmiş FolderDock silmə proqramı tapılmadı.
UninstallFailed=Əvvəlki versiyanı silmək mümkün olmadı (çıxış kodu %1).
UninstallTimeout=FolderDock-un əvvəlki versiyasının silinməsi ayrılmış vaxtda tamamlanmadı.
