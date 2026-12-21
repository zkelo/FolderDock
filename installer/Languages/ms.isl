; Adapted for FolderDock from the Inno Setup translation by Shaiffulnizam Mohamad.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Bahasa Melayu
LanguageID=$043E
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Pemasang perisian
SetupWindowTitle=Pemasang perisian - %1
UninstallAppTitle=Nyahpasang
UninstallAppFullTitle=Nyahpasang %1

; *** Misc. common
InformationTitle=Maklumat
ConfirmTitle=Sahkan
ErrorTitle=Ralat

; *** SetupLdr messages
SetupLdrStartupMessage=%1 akan dipasang. Adakah anda mahu meneruskan?
LdrCannotCreateTemp=Tidak dapat mencipta fail sementara. Pemasangan dibatalkan
LdrCannotExecTemp=Tidak dapat menjalankan fail dalam direktori sementara. Pemasangan dibatalkan
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nRalat %2: %3
SetupFileMissing=Fail %1 tiada dalam direktori pemasangan. Sila betulkan masalah ini atau dapatkan salinan baharu perisian ini.
SetupFileCorrupt=Fail pemasangan rosak. Sila dapatkan salinan baharu perisian ini.
SetupFileCorruptOrWrongVer=Fail pemasangan rosak atau tidak serasi dengan versi pemasang ini. Sila betulkan masalah ini atau dapatkan salinan baharu perisian ini.
InvalidParameter=Parameter yang tidak sah telah diberikan pada baris perintah:%n%n%1
SetupAlreadyRunning=Pemasang perisian sudah berjalan.
WindowsVersionNotSupported=Perisian ini tidak menyokong versi Windows pada komputer anda.
WindowsServicePackRequired=Perisian ini memerlukan %1 Service Pack %2 atau versi yang lebih baharu.
NotOnThisPlatform=Perisian ini tidak boleh dijalankan dalam %1.
OnlyOnThisPlatform=Perisian ini mesti dijalankan pada %1.
OnlyOnTheseArchitectures=Perisian ini hanya boleh dipasang pada versi Windows yang direka bentuk untuk seni bina pemproses berikut:%n%n%1
WinVersionTooLowError=Perisian ini memerlukan %1 versi %2 atau versi yang lebih baharu.
WinVersionTooHighError=Perisian ini tidak boleh dipasang pada %1 versi %2 atau versi yang lebih baharu.
AdminPrivilegesRequired=Anda mesti mendaftar masuk sebagai pentadbir untuk memasang perisian ini.
PowerUserPrivilegesRequired=Anda mesti mendaftar masuk sebagai pentadbir atau ahli kumpulan Power Users untuk memasang perisian ini.
SetupAppRunningError=Pemasang mengesan bahawa %1 sedang berjalan.%n%nTutup semua salinan aplikasi ini yang sedang berjalan, kemudian klik OK untuk meneruskan atau Batal untuk keluar.
UninstallAppRunningError=Penyahpasang mengesan bahawa %1 sedang berjalan.%n%nTutup semua salinan aplikasi ini yang sedang berjalan, kemudian klik OK untuk meneruskan atau Batal untuk keluar.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Pilih mod pemasangan perisian
PrivilegesRequiredOverrideInstruction=Pilih mod pemasangan
PrivilegesRequiredOverrideText1=%1 boleh dipasang untuk semua pengguna (memerlukan hak pentadbir) atau untuk anda sahaja.
PrivilegesRequiredOverrideText2=%1 boleh dipasang untuk anda sahaja atau untuk semua pengguna (memerlukan hak pentadbir).
PrivilegesRequiredOverrideAllUsers=Pasang untuk &semua pengguna
PrivilegesRequiredOverrideAllUsersRecommended=Pasang untuk &semua pengguna (disyorkan)
PrivilegesRequiredOverrideCurrentUser=Pasang untuk sa&ya sahaja
PrivilegesRequiredOverrideCurrentUserRecommended=Pasang untuk sa&ya sahaja (disyorkan)

; *** Misc. errors
ErrorCreatingDir=Pemasang tidak dapat mencipta direktori "%1"
ErrorTooManyFilesInDir=Tidak dapat mencipta fail dalam direktori "%1" kerana terdapat terlalu banyak fail di dalamnya

; *** Setup common messages
ExitSetupTitle=Keluar daripada pemasang
ExitSetupMessage=Pemasangan belum selesai. Jika anda keluar sekarang, perisian ini tidak akan dipasang.%n%nAnda boleh menjalankan pemasang sekali lagi pada masa lain untuk melengkapkan pemasangan.%n%nKeluar daripada pemasang?
AboutSetupMenuItem=&Tentang Pemasang Perisian...
AboutSetupTitle=Tentang Pemasang Perisian
AboutSetupMessage=%1 versi %2%n%3%n%nHalaman utama %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Kembali
ButtonNext=&Seterusnya >
ButtonInstall=&Pasang
ButtonOK=OK
ButtonCancel=Batal
ButtonYes=&Ya
ButtonYesToAll=Ya untuk semu&a
ButtonNo=&Tidak
ButtonNoToAll=Tidak untuk &semua
ButtonFinish=Se&lesai
ButtonBrowse=&Semak imbas...
ButtonWizardBrowse=Semak &imbas...
ButtonNewFolder=&Cipta folder baharu

; *** "Select Language" dialog messages
SelectLanguageTitle=Pilih bahasa pemasangan
SelectLanguageLabel=Pilih bahasa yang hendak digunakan semasa pemasangan.

; *** Common wizard text
ClickNext=Klik Seterusnya untuk meneruskan atau Batal untuk keluar daripada pemasang.
BeveledLabel=
BrowseDialogTitle=Semak imbas folder
BrowseDialogLabel=Pilih folder daripada senarai di bawah, kemudian klik OK.
NewFolderName=Folder Baharu

; *** "Welcome" wizard page
WelcomeLabel1=Selamat datang ke Bestari Pemasangan [name]
WelcomeLabel2=[name/ver] akan dipasang pada komputer anda.%n%nAnda disyorkan supaya menutup semua aplikasi lain sebelum meneruskan.

; *** "Password" wizard page
WizardPassword=Kata laluan
PasswordLabel1=Pemasangan ini dilindungi dengan kata laluan.
PasswordLabel3=Masukkan kata laluan, kemudian klik Seterusnya untuk meneruskan. Kata laluan peka huruf besar dan kecil.
PasswordEditLabel=Kata &laluan:
IncorrectPassword=Kata laluan yang anda masukkan salah. Sila cuba lagi.

; *** "License Agreement" wizard page
WizardLicense=Perjanjian lesen
LicenseLabel=Sila baca maklumat penting berikut sebelum meneruskan.
LicenseLabel3=Sila baca perjanjian lesen berikut. Anda mesti menerima terma perjanjian ini untuk meneruskan pemasangan.
LicenseAccepted=Saya &menerima perjanjian ini
LicenseNotAccepted=Saya &tidak menerima perjanjian ini

; *** "Information" wizard pages
WizardInfoBefore=Maklumat
InfoBeforeLabel=Sila baca maklumat penting berikut sebelum meneruskan.
InfoBeforeClickLabel=Klik Seterusnya apabila anda bersedia untuk meneruskan pemasangan.
WizardInfoAfter=Maklumat
InfoAfterLabel=Sila baca maklumat penting berikut sebelum meneruskan.
InfoAfterClickLabel=Klik Seterusnya apabila anda bersedia untuk meneruskan pemasangan.

; *** "User Information" wizard page
WizardUserInfo=Maklumat Pengguna
UserInfoDesc=Sila masukkan maklumat anda.
UserInfoName=&Nama pengguna:
UserInfoOrg=&Organisasi:
UserInfoSerial=Nombor &Siri:
UserInfoNameRequired=Anda mesti memasukkan nama.

; *** "Select Destination Location" wizard page
WizardSelectDir=Pilih lokasi pemasangan
SelectDirDesc=Di manakah anda mahu memasang [name]?
SelectDirLabel3=[name] akan dipasang dalam folder berikut.
SelectDirBrowseLabel=Klik Seterusnya untuk meneruskan. Untuk memilih folder lain, klik Semak imbas.
DiskSpaceGBLabel=Sekurang-kurangnya [gb] GB ruang cakera kosong diperlukan.
DiskSpaceMBLabel=Sekurang-kurangnya [mb] MB ruang cakera kosong diperlukan.
CannotInstallToNetworkDrive=Perisian tidak boleh dipasang pada pemacu rangkaian.
CannotInstallToUNCPath=Perisian tidak boleh dipasang pada laluan UNC.
InvalidPath=Masukkan laluan penuh berserta huruf pemacu, contohnya:%n%nC:\APP%n%natau laluan UNC dalam format berikut:%n%n\\server\share
InvalidDrive=Pemacu atau perkongsian UNC yang anda pilih tidak wujud atau tidak dapat dicapai. Sila pilih yang lain.
DiskSpaceWarningTitle=Ruang cakera tidak mencukupi
DiskSpaceWarning=Pemasangan memerlukan sekurang-kurangnya %1 KB ruang kosong, tetapi pemacu yang dipilih hanya mempunyai %2 KB ruang kosong.%n%nAdakah anda masih mahu meneruskan?
DirNameTooLong=Nama folder atau laluan terlalu panjang.
InvalidDirName=Nama folder tidak sah.
BadDirName32=Nama folder tidak boleh mengandungi mana-mana aksara berikut:%n%n%1
DirExistsTitle=Folder sudah wujud
DirExists=Folder berikut sudah wujud:%n%n%1%n%nAdakah anda masih mahu memasang perisian dalam folder ini?
DirDoesntExistTitle=Folder tidak wujud
DirDoesntExist=Folder berikut tidak wujud:%n%n%1%n%nAdakah anda mahu mencipta folder ini?

; *** "Select Components" wizard page
WizardSelectComponents=Pilih komponen
SelectComponentsDesc=Komponen yang manakah perlu dipasang?
SelectComponentsLabel2=Tandakan komponen yang mahu anda pasang dan kosongkan tanda bagi komponen yang tidak mahu anda pasang. Klik Seterusnya apabila anda bersedia untuk meneruskan.
FullInstallation=Pemasangan penuh
CompactInstallation=Pemasangan padat
CustomInstallation=Pemasangan tersuai
NoUninstallWarningTitle=Komponen sudah dipasang
NoUninstallWarning=Komponen berikut sudah dipasang pada komputer anda:%n%n%1%n%nMengosongkan tanda bagi komponen ini tidak akan menyahpasangnya.%n%nAdakah anda masih mahu meneruskan?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Pilihan semasa memerlukan sekurang-kurangnya [gb] GB ruang cakera.
ComponentsDiskSpaceMBLabel=Pilihan semasa memerlukan sekurang-kurangnya [mb] MB ruang cakera.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Pilih Tugas Tambahan
SelectTasksDesc=Apakah tugas tambahan yang perlu dilaksanakan?
SelectTasksLabel2=Pilih tugas tambahan yang perlu dilaksanakan oleh pemasang semasa memasang [name], kemudian klik Seterusnya.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Pilih folder menu Mula
SelectStartMenuFolderDesc=Di manakah anda mahu meletakkan pintasan perisian?
SelectStartMenuFolderLabel3=Pemasang akan mencipta pintasan perisian dalam folder menu Mula berikut.
SelectStartMenuFolderBrowseLabel=Klik Seterusnya untuk meneruskan. Untuk memilih folder lain, klik Semak imbas.
MustEnterGroupName=Anda mesti memasukkan nama folder.
GroupNameTooLong=Nama folder atau laluan terlalu panjang.
InvalidGroupName=Nama folder tidak sah.
BadGroupName=Nama folder tidak boleh mengandungi mana-mana aksara berikut:%n%n%1
NoProgramGroupCheck2=&Jangan cipta folder menu Mula

; *** "Ready to Install" wizard page
WizardReady=Sedia untuk dipasang
ReadyLabel1=Pemasang kini bersedia untuk memasang [name] pada komputer anda.
ReadyLabel2a=Klik Pasang untuk meneruskan pemasangan atau klik Kembali untuk menyemak atau mengubah tetapan.
ReadyLabel2b=Klik Pasang untuk meneruskan pemasangan.
ReadyMemoUserInfo=Maklumat Pengguna:
ReadyMemoDir=Lokasi pemasangan:
ReadyMemoType=Jenis Pemasangan:
ReadyMemoComponents=Komponen terpilih:
ReadyMemoGroup=Folder menu Mula:
ReadyMemoTasks=Tugas tambahan:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Sedang memuat turun fail...
ButtonStopDownload=&Hentikan muat turun
StopDownload=Adakah anda pasti mahu menghentikan muat turun?
ErrorDownloadAborted=Muat turun dibatalkan
ErrorDownloadFailed=Muat turun gagal: %1 %2
ErrorDownloadSizeFailed=Gagal mendapatkan saiz fail: %1 %2
ErrorProgress=Kemajuan tidak sah: %1 daripada %2
ErrorFileSize=Saiz fail tidak sah. Saiz yang dijangka ialah %1 tetapi saiz sebenar ialah %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Sedang mengekstrak fail...
ButtonStopExtraction=&Hentikan pengekstrakan
StopExtraction=Adakah anda pasti mahu menghentikan pengekstrakan?
ErrorExtractionAborted=Pengekstrakan dibatalkan
ErrorExtractionFailed=Pengekstrakan gagal: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Kata laluan salah
ArchiveIsCorrupted=Arkib rosak
ArchiveUnsupportedFormat=Format arkib tidak disokong

; *** "Preparing to Install" wizard page
WizardPreparing=Bersedia untuk memasang
PreparingDesc=Pemasang sedang bersedia untuk memasang [name] pada komputer anda.
PreviousInstallNotCompleted=Pemasangan atau penyahpasangan perisian terdahulu belum selesai. Anda perlu memulakan semula komputer untuk melengkapkan proses itu.%n%nSelepas komputer dimulakan semula, jalankan pemasang sekali lagi untuk melengkapkan pemasangan [name].
CannotContinue=Pemasangan tidak dapat diteruskan. Sila klik Batal untuk keluar.
ApplicationsFound=Aplikasi berikut sedang menggunakan fail yang perlu dikemas kini oleh pemasang. Anda disyorkan supaya membenarkan pemasang menutup aplikasi ini secara automatik.
ApplicationsFound2=Aplikasi berikut sedang menggunakan fail yang perlu dikemas kini oleh pemasang. Anda disyorkan supaya membenarkan pemasang menutup aplikasi ini secara automatik. Setelah pemasangan selesai, pemasang akan cuba memulakan semula aplikasi tersebut.
CloseApplications=&Tutup aplikasi secara automatik
DontCloseApplications=&Jangan tutup aplikasi
ErrorCloseApplications=Pemasang tidak dapat menutup semua aplikasi secara automatik. Sebelum meneruskan, anda disyorkan supaya menutup semua aplikasi yang menggunakan fail yang perlu dikemas kini oleh pemasang.
PrepareToInstallNeedsRestart=Pemasang perlu memulakan semula komputer anda. Selepas komputer dimulakan semula, jalankan pemasang sekali lagi untuk melengkapkan pemasangan [name].%n%nAdakah anda mahu memulakan semula komputer sekarang?

; *** "Installing" wizard page
WizardInstalling=Sedang memasang
InstallingLabel=Sila tunggu sementara [name] dipasang pada komputer anda.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Melengkapkan Pemasangan [name]
FinishedLabelNoIcons=[name] telah dipasang pada komputer anda.
FinishedLabel=[name] telah dipasang pada komputer anda. Anda boleh membuka aplikasi menggunakan pintasan yang dicipta.
ClickFinish=Klik Selesai untuk keluar daripada pemasang.
FinishedRestartLabel=Komputer anda mesti dimulakan semula untuk melengkapkan pemasangan [name]. Adakah anda mahu memulakan semula komputer sekarang?
FinishedRestartMessage=Komputer anda mesti dimulakan semula untuk melengkapkan pemasangan [name].%n%nAdakah anda mahu memulakan semula komputer sekarang?
ShowReadmeCheck=Ya, saya mahu melihat fail README
YesRadio=&Ya, mulakan semula komputer sekarang
NoRadio=&Tidak, saya akan memulakan semula komputer kemudian
RunEntryExec=Jalankan %1
RunEntryShellExec=Lihat %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Pemasang memerlukan cakera seterusnya
SelectDiskLabel2=Masukkan Cakera %1 dan klik OK.%n%nJika fail pada cakera ini berada dalam folder selain yang ditunjukkan di bawah, masukkan laluan yang betul atau klik Semak imbas.
PathLabel=&Laluan:
FileNotInDir2=Fail "%1" tidak ditemui dalam "%2". Masukkan cakera yang betul atau pilih folder lain.
SelectDirectoryLabel=Sila nyatakan lokasi cakera seterusnya.

; *** Installation phase messages
SetupAborted=Pemasangan tidak selesai.%n%nSila betulkan masalah ini dan jalankan pemasang sekali lagi.
AbortRetryIgnoreSelectAction=Pilih tindakan
AbortRetryIgnoreRetry=&Cuba lagi
AbortRetryIgnoreIgnore=&Abaikan ralat dan teruskan
AbortRetryIgnoreCancel=Batalkan pemasangan
RetryCancelSelectAction=Pilih tindakan
RetryCancelRetry=&Cuba lagi
RetryCancelCancel=Batal

; *** Installation status messages
StatusClosingApplications=Sedang menutup aplikasi...
StatusCreateDirs=Sedang mencipta direktori...
StatusExtractFiles=Sedang mengekstrak fail...
StatusDownloadFiles=Sedang memuat turun fail...
StatusCreateIcons=Sedang mencipta pintasan...
StatusCreateIniEntries=Sedang mencipta entri INI...
StatusCreateRegistryEntries=Sedang mencipta entri daftaran...
StatusRegisterFiles=Sedang mendaftarkan fail...
StatusSavingUninstall=Sedang menyimpan maklumat penyahpasangan...
StatusRunProgram=Sedang melengkapkan pemasangan...
StatusRestartingApplications=Sedang memulakan semula aplikasi...
StatusRollback=Sedang memulihkan keadaan asal...

; *** Misc. errors
ErrorInternal2=Ralat dalaman: %1
ErrorFunctionFailedNoCode=%1 gagal
ErrorFunctionFailed=%1 gagal (kod %2)
ErrorFunctionFailedWithMessage=%1 gagal (kod %2).%n%3
ErrorExecutingProgram=Tidak dapat memulakan fail program:%n%1

; *** Registry errors
ErrorRegOpenKey=Ralat semasa membuka kunci daftaran:%n%1\%2
ErrorRegCreateKey=Ralat semasa mencipta kunci daftaran:%n%1\%2
ErrorRegWriteKey=Ralat semasa menulis pada kunci daftaran:%n%1\%2

; *** INI errors
ErrorIniEntry=Ralat semasa mencipta entri INI dalam fail "%1".

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Langkau fail ini (tidak disyorkan)
FileAbortRetryIgnoreIgnoreNotRecommended=&Abaikan ralat dan teruskan (tidak disyorkan)
SourceIsCorrupted=Fail sumber rosak
SourceDoesntExist=Fail sumber "%1" tidak wujud
SourceVerificationFailed=Pengesahan fail sumber gagal: %1
VerificationSignatureDoesntExist=Fail tandatangan "%1" tidak wujud
VerificationSignatureInvalid=Fail tandatangan "%1" tidak sah
VerificationKeyNotFound=Fail tandatangan "%1" menggunakan kunci yang tidak dikenali
VerificationFileNameIncorrect=Nama fail salah
VerificationFileTagIncorrect=Tag fail salah
VerificationFileSizeIncorrect=Saiz fail salah
VerificationFileHashIncorrect=Nilai cincang fail salah
ExistingFileReadOnly2=Fail sedia ada tidak dapat digantikan kerana ditandakan sebagai baca sahaja.
ExistingFileReadOnlyRetry=&Alih keluar atribut baca sahaja dan cuba lagi
ExistingFileReadOnlyKeepExisting=&Kekalkan fail sedia ada
ErrorReadingExistingDest=Ralat berlaku semasa membaca fail sedia ada:
FileExistsSelectAction=Pilih tindakan
FileExists2=Fail sudah wujud.
FileExistsOverwriteExisting=&Tulis ganti fail sedia ada
FileExistsKeepExisting=&Kekalkan fail sedia ada
FileExistsOverwriteOrKeepAll=&Lakukan perkara yang sama untuk konflik seterusnya
ExistingFileNewerSelectAction=Pilih tindakan
ExistingFileNewer2=Fail sedia ada lebih baharu daripada fail yang cuba dipasang.
ExistingFileNewerOverwriteExisting=&Tulis ganti fail sedia ada
ExistingFileNewerKeepExisting=&Kekalkan fail sedia ada (disyorkan)
ExistingFileNewerOverwriteOrKeepAll=&Lakukan perkara yang sama untuk konflik seterusnya
ErrorChangingAttr=Ralat berlaku semasa mengubah atribut fail sedia ada:
ErrorCreatingTemp=Ralat berlaku semasa mencipta fail dalam direktori destinasi:
ErrorReadingSource=Ralat berlaku semasa membaca fail sumber:
ErrorCopying=Ralat berlaku semasa menyalin fail:
ErrorDownloading=Ralat berlaku semasa memuat turun fail:
ErrorExtracting=Ralat berlaku semasa mengekstrak arkib:
ErrorReplacingExistingFile=Ralat berlaku semasa menggantikan fail sedia ada:
ErrorRestartReplace=RestartReplace gagal:
ErrorRenamingTemp=Ralat berlaku semasa menamakan semula fail dalam direktori destinasi:
ErrorRegisterServer=Tidak dapat mendaftarkan DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 gagal dengan kod keluar %1
ErrorRegisterTypeLib=Tidak dapat mendaftarkan pustaka jenis: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bit
UninstallDisplayNameMark64Bit=64-bit
UninstallDisplayNameMarkAllUsers=Semua pengguna
UninstallDisplayNameMarkCurrentUser=Pengguna semasa

; *** Post-installation errors
ErrorOpeningReadme=Ralat berlaku semasa membuka fail README.
ErrorRestartingComputer=Pemasang tidak dapat memulakan semula komputer. Sila mulakan semula komputer secara manual.

; *** Uninstaller messages
UninstallNotFound=Fail "%1" tidak wujud. Perisian tidak dapat dinyahpasang.
UninstallOpenError=Fail "%1" tidak dapat dibuka. Perisian tidak dapat dinyahpasang
UninstallUnsupportedVer=Format fail log penyahpasangan "%1" tidak dikenali oleh versi penyahpasang ini. Perisian tidak dapat dinyahpasang
UninstallUnknownEntry=Entri yang tidak dikenali (%1) ditemui dalam log penyahpasangan
ConfirmUninstall=Adakah anda pasti mahu mengalih keluar %1 dan semua komponennya?
UninstallOnlyOnWin64=Perisian ini hanya boleh dinyahpasang pada Windows 64-bit.
OnlyAdminCanUninstall=Hanya pengguna dengan hak pentadbir boleh menyahpasang perisian ini.
UninstallStatusLabel=Sila tunggu sementara %1 dialih keluar daripada komputer anda.
UninstalledAll=%1 berjaya dialih keluar daripada komputer anda.
UninstalledMost=Penyahpasangan %1 selesai.%n%nBeberapa item tidak dapat dialih keluar. Anda boleh mengalih keluarnya secara manual.
UninstalledAndNeedsRestart=Komputer anda mesti dimulakan semula untuk melengkapkan penyahpasangan %1.%n%nAdakah anda mahu memulakan semula komputer sekarang?
UninstallDataCorrupted=Fail "%1" rosak. Perisian tidak dapat dinyahpasang

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Alih keluar fail kongsi?
ConfirmDeleteSharedFile2=Menurut sistem, tiada perisian yang masih menggunakan fail kongsi berikut. Adakah anda mahu penyahpasang mengalih keluar fail ini?%n%nJika fail ini dialih keluar ketika masih digunakan oleh perisian lain, perisian tersebut mungkin tidak berfungsi dengan betul. Jika anda tidak pasti, pilih Tidak. Membiarkan fail ini dalam sistem tidak akan mendatangkan mudarat.
SharedFileNameLabel=Nama fail:
SharedFileLocationLabel=Lokasi:
WizardUninstalling=Status penyahpasangan
StatusUninstalling=Sedang menyahpasang %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Sedang memasang %1.
ShutdownBlockReasonUninstallingApp=Sedang menyahpasang %1.

[CustomMessages]
NameAndVersion=%1 versi %2
AdditionalIcons=Pintasan tambahan:
CreateDesktopIcon=Cipta pintasan pada &desktop
CreateQuickLaunchIcon=Cipta pintasan pada &Quick Launch
ProgramOnTheWeb=Laman web %1
UninstallProgram=Nyahpasang %1
LaunchProgram=Jalankan %1
AssocFileExtension=&Kaitkan %1 dengan sambungan fail %2
AssocingFileExtension=Sedang mengaitkan %1 dengan sambungan fail %2...
AutoStartProgramGroupDescription=Permulaan:
AutoStartProgram=Mulakan %1 secara automatik
AddonHostProgramNotFound=%1 tidak ditemui dalam folder yang anda pilih.%n%nAdakah anda masih mahu meneruskan?
ShortcutComment=FolderDock — folder pada bar tugas
UpgradeWithoutElevation=Jalankan pemasang tanpa hak pentadbir untuk menaik taraf pemasangan bagi pengguna semasa sahaja.
UninstallerMissing=Penyahpasang FolderDock yang berdaftar tidak ditemui.
UninstallFailed=Gagal menyahpasang versi terdahulu (kod keluar %1).
UninstallTimeout=Proses menyahpasang versi terdahulu FolderDock tidak selesai dalam masa yang ditetapkan.
