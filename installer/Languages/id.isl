; Adapted for FolderDock from the Inno Setup translation by MozaikTM, Edward Tie.
; See LICENSE.txt for the original license.

[LangOptions]
LanguageName=Bahasa Indonesia
LanguageID=$0421
LanguageCodePage=0

[Messages]

; *** Application titles
SetupAppTitle=Instalasi
SetupWindowTitle=Instalasi - %1
UninstallAppTitle=Hapus instalan
UninstallAppFullTitle=Hapus instalan %1

; *** Misc. common
InformationTitle=Informasi
ConfirmTitle=Konfirmasi
ErrorTitle=Galat

; *** SetupLdr messages
SetupLdrStartupMessage=%1 akan diinstal. Ingin melanjutkan?
LdrCannotCreateTemp=Tidak dapat membuat file sementara. Instalasi dibatalkan
LdrCannotExecTemp=Tidak dapat menjalankan file di direktori sementara. Instalasi dibatalkan
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nGalat %2: %3
SetupFileMissing=File %1 tidak ditemukan di direktori instalasi. Perbaiki masalah ini atau dapatkan salinan baru program.
SetupFileCorrupt=File instalasi rusak. Dapatkan salinan baru program.
SetupFileCorruptOrWrongVer=File instalasi rusak atau tidak kompatibel dengan versi penginstal ini. Perbaiki masalah ini atau dapatkan salinan baru program.
InvalidParameter=Parameter pada baris perintah tidak valid:%n%n%1
SetupAlreadyRunning=Penginstal sudah berjalan.
WindowsVersionNotSupported=Program ini tidak mendukung versi Windows yang berjalan pada komputer Anda.
WindowsServicePackRequired=Program ini memerlukan %1 Service Pack %2 atau yang lebih baru.
NotOnThisPlatform=Program ini tidak akan berjalan pada %1.
OnlyOnThisPlatform=Program ini harus dijalankan pada %1.
OnlyOnTheseArchitectures=Program ini hanya bisa diinstal pada versi Windows yang didesain untuk arsitektur prosesor berikut:%n%n%1
WinVersionTooLowError=Program ini memerlukan %1 versi %2 atau yang lebih baru.
WinVersionTooHighError=Program ini tidak dapat diinstal pada %1 versi %2 atau yang lebih baru.
AdminPrivilegesRequired=Anda harus masuk sebagai administrator untuk menginstal program ini.
PowerUserPrivilegesRequired=Anda harus masuk sebagai administrator atau anggota grup Power Users untuk menginstal program ini.
SetupAppRunningError=Penginstal mendeteksi bahwa %1 sedang berjalan.%n%nTutup semua jendela program tersebut, lalu klik OK untuk melanjutkan atau Batal untuk keluar.
UninstallAppRunningError=%1 masih berjalan.%n%nTutup semua jendela program tersebut, lalu klik OK untuk melanjutkan atau Batal untuk keluar.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Pilih Mode Instalasi
PrivilegesRequiredOverrideInstruction=Pilih mode instalasi
PrivilegesRequiredOverrideText1=%1 dapat diinstal untuk semua pengguna (memerlukan hak administrator) atau hanya untuk Anda.
PrivilegesRequiredOverrideText2=%1 dapat diinstal hanya untuk Anda atau untuk semua pengguna (memerlukan hak administrator).
PrivilegesRequiredOverrideAllUsers=Instal untuk &semua pengguna
PrivilegesRequiredOverrideAllUsersRecommended=Instal untuk &semua pengguna (disarankan)
PrivilegesRequiredOverrideCurrentUser=Instal &hanya untuk saya
PrivilegesRequiredOverrideCurrentUserRecommended=Instal &hanya untuk saya (disarankan)

; *** Misc. errors
ErrorCreatingDir=Penginstal tidak dapat membuat direktori "%1"
ErrorTooManyFilesInDir=Tidak dapat membuat file di direktori "%1" karena berisi terlalu banyak file

; *** Setup common messages
ExitSetupTitle=Keluar dari penginstal
ExitSetupMessage=Instalasi belum selesai. Jika Anda keluar sekarang, program tidak akan diinstal.%n%nAnda dapat menjalankan penginstal lagi nanti untuk menyelesaikan instalasi.%n%nKeluar dari penginstal?
AboutSetupMenuItem=&Tentang penginstal...
AboutSetupTitle=Tentang penginstal
AboutSetupMessage=%1 versi %2%n%3%n%nBeranda %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Kembali
ButtonNext=&Berikutnya >
ButtonInstall=&Instal
ButtonOK=OK
ButtonCancel=Batal
ButtonYes=&Ya
ButtonYesToAll=Y&a untuk semua
ButtonNo=&Tidak
ButtonNoToAll=T&idak untuk semua
ButtonFinish=&Selesai
ButtonBrowse=&Telusuri...
ButtonWizardBrowse=Te&lusuri...
ButtonNewFolder=&Buat folder baru

; *** "Select Language" dialog messages
SelectLanguageTitle=Pilih bahasa instalasi
SelectLanguageLabel=Pilih bahasa yang akan digunakan selama instalasi.

; *** Common wizard text
ClickNext=Klik Berikutnya untuk melanjutkan atau Batal untuk keluar dari penginstal.
BeveledLabel=
BrowseDialogTitle=Telusuri folder
BrowseDialogLabel=Pilih folder dari daftar berikut, lalu klik OK.
NewFolderName=Folder Baru

; *** "Welcome" wizard page
WelcomeLabel1=Selamat datang di Pemandu Instalasi [name]
WelcomeLabel2=[name/ver] akan diinstal di komputer Anda.%n%nSebaiknya tutup semua aplikasi lain sebelum melanjutkan.

; *** "Password" wizard page
WizardPassword=Kata Sandi
PasswordLabel1=Instalasi ini dilindungi kata sandi.
PasswordLabel3=Masukkan kata sandi, lalu klik Berikutnya untuk melanjutkan. Kata sandi membedakan huruf besar dan kecil.
PasswordEditLabel=Kata &sandi:
IncorrectPassword=Kata sandi yang Anda masukkan salah. Silakan coba lagi.

; *** "License Agreement" wizard page
WizardLicense=Perjanjian lisensi
LicenseLabel=Baca informasi penting berikut sebelum melanjutkan.
LicenseLabel3=Baca perjanjian lisensi berikut. Anda harus menyetujui ketentuan perjanjian ini untuk melanjutkan instalasi.
LicenseAccepted=Saya &menyetujui perjanjian ini
LicenseNotAccepted=Saya &tidak menyetujui perjanjian ini

; *** "Information" wizard pages
WizardInfoBefore=Informasi
InfoBeforeLabel=Silakan baca informasi penting berikut sebelum meneruskan.
InfoBeforeClickLabel=Klik Berikutnya jika Anda siap melanjutkan instalasi.
WizardInfoAfter=Informasi
InfoAfterLabel=Silakan baca informasi penting berikut sebelum meneruskan.
InfoAfterClickLabel=Klik Berikutnya jika Anda siap melanjutkan instalasi.

; *** "User Information" wizard page
WizardUserInfo=Informasi Pengguna
UserInfoDesc=Silakan masukkan informasi Anda.
UserInfoName=&Nama Pengguna:
UserInfoOrg=&Organisasi:
UserInfoSerial=Nomor &Seri:
UserInfoNameRequired=Masukkan nama Anda.

; *** "Select Destination Location" wizard page
WizardSelectDir=Pilih lokasi instalasi
SelectDirDesc=Di mana Anda ingin menginstal [name]?
SelectDirLabel3=[name] akan diinstal di folder berikut.
SelectDirBrowseLabel=Klik Berikutnya untuk melanjutkan. Untuk memilih folder lain, klik Telusuri.
DiskSpaceGBLabel=Diperlukan setidaknya [gb] GB ruang kosong pada disk.
DiskSpaceMBLabel=Diperlukan setidaknya [mb] MB ruang kosong pada disk.
CannotInstallToNetworkDrive=Program tidak dapat diinstal di drive jaringan.
CannotInstallToUNCPath=Program tidak dapat diinstal di jalur UNC.
InvalidPath=Masukkan jalur lengkap beserta huruf drive, misalnya:%n%nC:\APP%n%natau jalur UNC dengan format:%n%n\\server\share
InvalidDrive=Drive atau folder bersama UNC yang dipilih tidak ada atau tidak dapat diakses. Pilih yang lain.
DiskSpaceWarningTitle=Ruang disk tidak cukup
DiskSpaceWarning=Instalasi memerlukan sedikitnya %1 KB ruang kosong, tetapi drive yang dipilih hanya memiliki %2 KB ruang kosong.%n%nTetap lanjutkan?
DirNameTooLong=Nama atau jalur folder terlalu panjang.
InvalidDirName=Nama folder tidak valid.
BadDirName32=Nama folder tidak boleh berisi karakter berikut:%n%n%1
DirExistsTitle=Folder sudah ada
DirExists=Folder berikut sudah ada:%n%n%1%n%nTetap instal di folder ini?
DirDoesntExistTitle=Folder tidak ada
DirDoesntExist=Folder berikut tidak ada:%n%n%1%n%nBuat folder ini?

; *** "Select Components" wizard page
WizardSelectComponents=Pilih Komponen
SelectComponentsDesc=Komponen mana yang ingin Anda instal?
SelectComponentsLabel2=Centang komponen yang ingin Anda instal dan hapus centang pada komponen yang tidak Anda inginkan. Klik Berikutnya jika Anda siap melanjutkan.
FullInstallation=Instalasi penuh
CompactInstallation=Instalasi ringkas
CustomInstallation=Instalasi kustom
NoUninstallWarningTitle=Komponen Terinstal
NoUninstallWarning=Komponen berikut sudah terinstal di komputer Anda:%n%n%1%n%nMenghapus centang tidak akan menghapus komponen yang sudah terinstal.%n%nTetap lanjutkan?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Pilihan saat ini memerlukan sedikitnya [gb] GB ruang kosong pada disk.
ComponentsDiskSpaceMBLabel=Pilihan saat ini memerlukan sedikitnya [mb] MB ruang kosong pada disk.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Pilih Tugas Tambahan
SelectTasksDesc=Tugas tambahan apa yang ingin Anda jalankan?
SelectTasksLabel2=Pilih tugas tambahan yang perlu dilakukan selama instalasi [name], lalu klik Berikutnya.

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=Pilih folder menu Mulai
SelectStartMenuFolderDesc=Di mana Anda ingin menyimpan pintasan program?
SelectStartMenuFolderLabel3=Pintasan program akan dibuat di folder menu Mulai berikut.
SelectStartMenuFolderBrowseLabel=Klik Berikutnya untuk melanjutkan. Untuk memilih folder lain, klik Telusuri.
MustEnterGroupName=Anda harus memasukkan nama folder.
GroupNameTooLong=Nama atau jalur folder terlalu panjang.
InvalidGroupName=Nama folder tidak valid.
BadGroupName=Nama folder tidak boleh berisi karakter berikut:%n%n%1
NoProgramGroupCheck2=&Jangan buat folder di menu Mulai

; *** "Ready to Install" wizard page
WizardReady=Siap menginstal
ReadyLabel1=[name] siap diinstal di komputer Anda.
ReadyLabel2a=Klik Instal untuk melanjutkan instalasi atau klik Kembali untuk meninjau atau mengubah pengaturan.
ReadyLabel2b=Klik Instal untuk melanjutkan instalasi.
ReadyMemoUserInfo=Informasi pengguna:
ReadyMemoDir=Lokasi tujuan:
ReadyMemoType=Tipe instalasi:
ReadyMemoComponents=Komponen terpilih:
ReadyMemoGroup=Folder menu Mulai:
ReadyMemoTasks=Tugas Tambahan:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Mengunduh file...
ButtonStopDownload=&Hentikan unduhan
StopDownload=Anda yakin ingin berhenti mengunduh?
ErrorDownloadAborted=Unduhan dibatalkan
ErrorDownloadFailed=Gagal mengunduh: %1 %2
ErrorDownloadSizeFailed=Gagal mendapatkan ukuran: %1 %2
ErrorProgress=Progres tidak valid: %1 dari %2
ErrorFileSize=Ukuran file tidak valid. Seharusnya %1, tetapi ditemukan %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Mengekstrak file...
ButtonStopExtraction=&Hentikan ekstraksi
StopExtraction=Anda yakin ingin menghentikan ekstraksi?
ErrorExtractionAborted=Ekstraksi dibatalkan
ErrorExtractionFailed=Ekstraksi gagal: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Kata sandi salah
ArchiveIsCorrupted=Arsip rusak
ArchiveUnsupportedFormat=Format arsip tidak didukung

; *** "Preparing to Install" wizard page
WizardPreparing=Menyiapkan instalasi
PreparingDesc=Penginstal sedang bersiap untuk menginstal [name] di komputer Anda.
PreviousInstallNotCompleted=Instalasi atau penghapusan instalan program sebelumnya belum selesai. Mulai ulang komputer untuk menyelesaikan proses tersebut.%n%nSetelah komputer dimulai ulang, jalankan kembali penginstal untuk menyelesaikan instalasi [name].
CannotContinue=Instalasi tidak dapat dilanjutkan. Klik Batal untuk keluar.
ApplicationsFound=Aplikasi berikut sedang menggunakan file yang perlu diperbarui oleh penginstal. Sebaiknya izinkan penginstal menutup aplikasi tersebut secara otomatis.
ApplicationsFound2=Aplikasi berikut sedang menggunakan file yang perlu diperbarui oleh penginstal. Sebaiknya izinkan penginstal menutup aplikasi tersebut secara otomatis. Setelah instalasi selesai, penginstal akan mencoba memulai ulang aplikasi tersebut.
CloseApplications=&Otomatis tutup aplikasi
DontCloseApplications=&Jangan tutup aplikasi
ErrorCloseApplications=Penginstal tidak dapat menutup semua aplikasi secara otomatis. Sebelum melanjutkan, tutup semua aplikasi yang menggunakan file yang perlu diperbarui.
PrepareToInstallNeedsRestart=Penginstal perlu memulai ulang komputer Anda. Setelah komputer dimulai ulang, jalankan kembali penginstal untuk menyelesaikan instalasi [name].%n%nMulai ulang sekarang?

; *** "Installing" wizard page
WizardInstalling=Menginstal
InstallingLabel=Tunggu hingga [name] selesai diinstal di komputer Anda.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Instalasi [name] selesai
FinishedLabelNoIcons=[name] telah diinstal di komputer Anda.
FinishedLabel=[name] telah diinstal di komputer Anda. Anda dapat membuka aplikasi melalui pintasan yang telah dibuat.
ClickFinish=Klik Selesai untuk keluar dari penginstal.
FinishedRestartLabel=Komputer perlu dimulai ulang untuk menyelesaikan instalasi [name]. Mulai ulang sekarang?
FinishedRestartMessage=Komputer perlu dimulai ulang untuk menyelesaikan instalasi [name].%n%nMulai ulang sekarang?
ShowReadmeCheck=Ya, saya ingin melihat file README
YesRadio=&Ya, mulai ulang komputer sekarang
NoRadio=&Tidak, saya akan memulai ulang komputer nanti
RunEntryExec=Jalankan %1
RunEntryShellExec=Lihat %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Penginstal memerlukan disk berikutnya
SelectDiskLabel2=Masukkan Disk %1 dan klik OK.%n%nJika file di disk ini ada di folder selain yang ditampilkan di bawah, masukkan jalur yang benar atau klik Telusuri.
PathLabel=&Jalur:
FileNotInDir2=File "%1" tidak ditemukan di "%2". Masukkan disk yang benar atau pilih folder lain.
SelectDirectoryLabel=Tentukan lokasi disk berikutnya.

; *** Installation phase messages
SetupAborted=Instalasi belum selesai.%n%nPerbaiki masalah ini dan jalankan kembali penginstal.
AbortRetryIgnoreSelectAction=Pilih tindakan
AbortRetryIgnoreRetry=&Coba lagi
AbortRetryIgnoreIgnore=&Abaikan galat dan teruskan
AbortRetryIgnoreCancel=Batalkan instalasi
RetryCancelSelectAction=Pilih tindakan
RetryCancelRetry=&Coba lagi
RetryCancelCancel=Batal

; *** Installation status messages
StatusClosingApplications=Menutup aplikasi...
StatusCreateDirs=Membuat direktori...
StatusExtractFiles=Mengekstrak file...
StatusDownloadFiles=Mengunduh file...
StatusCreateIcons=Membuat pintasan...
StatusCreateIniEntries=Membuat entri INI...
StatusCreateRegistryEntries=Membuat entri registri...
StatusRegisterFiles=Mendaftarkan file...
StatusSavingUninstall=Menyimpan informasi penghapusan instalan...
StatusRunProgram=Mengakhiri instalasi...
StatusRestartingApplications=Menjalankan ulang aplikasi...
StatusRollback=Membatalkan perubahan...

; *** Misc. errors
ErrorInternal2=Galat internal: %1
ErrorFunctionFailedNoCode=%1 gagal
ErrorFunctionFailed=%1 gagal; kode %2
ErrorFunctionFailedWithMessage=%1 gagal; kode %2.%n%3
ErrorExecutingProgram=Tidak dapat menjalankan file:%n%1

; *** Registry errors
ErrorRegOpenKey=Gagal membuka kunci registri:%n%1\%2
ErrorRegCreateKey=Gagal membuat kunci registri:%n%1\%2
ErrorRegWriteKey=Gagal menulis ke kunci registri:%n%1\%2

; *** INI errors
ErrorIniEntry=Gagal membuat entri INI dalam file "%1".

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Lewati file ini (tidak disarankan)
FileAbortRetryIgnoreIgnoreNotRecommended=&Abaikan galat dan teruskan (tidak disarankan)
SourceIsCorrupted=File asal telah rusak
SourceDoesntExist=File asal "%1" tidak ada
SourceVerificationFailed=Verifikasi file asal gagal: %1
VerificationSignatureDoesntExist=File tanda tangan "%1" tidak ada
VerificationSignatureInvalid=File tanda tangan "%1" tidak sah
VerificationKeyNotFound=File tanda tangan "%1" memakai kunci yang tidak dikenal
VerificationFileNameIncorrect=Nama file salah
VerificationFileTagIncorrect=Tag file salah
VerificationFileSizeIncorrect=Ukuran file salah
VerificationFileHashIncorrect=Nilai hash file salah
ExistingFileReadOnly2=File yang sudah ada tidak dapat ditimpa karena ditandai sebagai baca-saja.
ExistingFileReadOnlyRetry=&Hapus atribut baca-saja dan coba lagi
ExistingFileReadOnlyKeepExisting=&Pertahankan file yang sudah ada
ErrorReadingExistingDest=Terjadi galat saat membaca file yang sudah ada:
FileExistsSelectAction=Pilih tindakan
FileExists2=File sudah ada.
FileExistsOverwriteExisting=&Timpa file yang sudah ada
FileExistsKeepExisting=&Pertahankan file yang sudah ada
FileExistsOverwriteOrKeepAll=&Lakukan hal yang sama untuk semua konflik berikutnya
ExistingFileNewerSelectAction=Pilih tindakan
ExistingFileNewer2=File yang sudah ada lebih baru daripada file yang akan diinstal.
ExistingFileNewerOverwriteExisting=&Timpa file yang sudah ada
ExistingFileNewerKeepExisting=&Pertahankan file yang sudah ada (disarankan)
ExistingFileNewerOverwriteOrKeepAll=&Lakukan hal yang sama untuk semua konflik berikutnya
ErrorChangingAttr=Terjadi galat saat mengubah atribut file yang sudah ada:
ErrorCreatingTemp=Terjadi galat saat membuat file di direktori tujuan:
ErrorReadingSource=Terjadi galat saat membaca file asal:
ErrorCopying=Terjadi galat saat menyalin file:
ErrorDownloading=Terjadi galat saat mengunduh file:
ErrorExtracting=Terjadi galat saat mengekstrak arsip:
ErrorReplacingExistingFile=Terjadi galat saat menimpa file yang sudah ada:
ErrorRestartReplace=RestartReplace gagal:
ErrorRenamingTemp=Terjadi galat saat mengubah nama file di direktori tujuan:
ErrorRegisterServer=Tidak dapat mendaftarkan DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 gagal dengan kode keluar %1
ErrorRegisterTypeLib=Tidak dapat mendaftarkan pustaka tipe: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bit
UninstallDisplayNameMark64Bit=64-bit
UninstallDisplayNameMarkAllUsers=Semua pengguna
UninstallDisplayNameMarkCurrentUser=Pengguna saat ini

; *** Post-installation errors
ErrorOpeningReadme=Terjadi galat saat membuka file README.
ErrorRestartingComputer=Penginstal tidak dapat memulai ulang komputer. Silakan mulai ulang komputer secara manual.

; *** Uninstaller messages
UninstallNotFound=File "%1" tidak ada. Instalan program tidak dapat dihapus.
UninstallOpenError=File "%1" tidak dapat dibuka. Instalan program tidak dapat dihapus
UninstallUnsupportedVer=Versi penghapus instalan ini tidak mengenali format log penghapusan instalan "%1". Instalan program tidak dapat dihapus
UninstallUnknownEntry=Ditemukan entri tak dikenal (%1) dalam log penghapusan instalan
ConfirmUninstall=Anda yakin ingin menghapus instalan %1 beserta semua komponennya?
UninstallOnlyOnWin64=Instalan program ini hanya dapat dihapus di Windows 64-bit.
OnlyAdminCanUninstall=Hanya pengguna dengan hak administrator yang dapat menghapus instalan program ini.
UninstallStatusLabel=Silakan tunggu selagi %1 dihapus dari komputer Anda.
UninstalledAll=%1 berhasil dihapus dari komputer Anda.
UninstalledMost=Instalan %1 telah dihapus.%n%nBeberapa item tidak dapat dihapus secara otomatis. Anda dapat menghapusnya secara manual.
UninstalledAndNeedsRestart=Komputer perlu dimulai ulang untuk menyelesaikan penghapusan instalan %1.%n%nMulai ulang sekarang?
UninstallDataCorrupted=File "%1" rusak. Instalan program tidak dapat dihapus

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Hapus File Bersama?
ConfirmDeleteSharedFile2=Menurut sistem, tidak ada lagi program yang menggunakan file bersama berikut. Apakah Anda ingin menghapusnya?%n%nJika ada program yang masih menggunakan file ini dan Anda menghapusnya, program tersebut mungkin tidak berfungsi dengan baik. Jika ragu, pilih Tidak. Membiarkan file ini di sistem Anda tidak akan menimbulkan masalah.
SharedFileNameLabel=Nama file:
SharedFileLocationLabel=Lokasi:
WizardUninstalling=Status penghapusan instalan
StatusUninstalling=Menghapus instalan %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Menginstal %1.
ShutdownBlockReasonUninstallingApp=Menghapus instalan %1.

[CustomMessages]
NameAndVersion=%1 versi %2
AdditionalIcons=Pintasan tambahan:
CreateDesktopIcon=Buat pintasan di &desktop
CreateQuickLaunchIcon=Buat pintasan di &Quick Launch
ProgramOnTheWeb=Situs web %1
UninstallProgram=Hapus instalan %1
LaunchProgram=Jalankan %1
AssocFileExtension=&Kaitkan %1 dengan ekstensi file %2
AssocingFileExtension=Mengaitkan %1 dengan ekstensi file %2...
AutoStartProgramGroupDescription=Saat memulai:
AutoStartProgram=Jalankan %1 secara otomatis
AddonHostProgramNotFound=%1 tidak ditemukan di folder yang Anda pilih.%n%nTetap lanjutkan?
ShortcutComment=FolderDock — folder di taskbar
UpgradeWithoutElevation=Jalankan penginstal tanpa hak administrator untuk memperbarui instalasi khusus pengguna saat ini.
UninstallerMissing=Penghapus instalan FolderDock yang terdaftar tidak ditemukan.
UninstallFailed=Gagal menghapus instalan versi sebelumnya (kode keluar %1).
UninstallTimeout=Waktu tunggu untuk menghapus instalan FolderDock versi sebelumnya telah habis.
