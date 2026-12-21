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
UninstallAppTitle=Pelepas
UninstallAppFullTitle=Pelepasan %1

; *** Misc. common
InformationTitle=Informasi
ConfirmTitle=Konfirmasi
ErrorTitle=Galat

; *** SetupLdr messages
SetupLdrStartupMessage=%1 akan dipasang. Ingin melanjutkan?
LdrCannotCreateTemp=Tidak dapat membuat berkas sementara. Instalasi dibatalkan
LdrCannotExecTemp=Tidak dapat menjalankan berkas di direktori sementara. Instalasi dibatalkan
HelpTextNote=

; *** Startup error messages
LastErrorMessage=%1.%n%nGalat %2: %3
SetupFileMissing=Berkas %1 tidak ditemukan di direktori instalasi. Perbaiki masalah ini atau dapatkan salinan baru program.
SetupFileCorrupt=Berkas instalasi rusak. Dapatkan salinan baru program.
SetupFileCorruptOrWrongVer=Berkas instalasi rusak atau tidak kompatibel dengan versi penginstal ini. Perbaiki masalah ini atau dapatkan salinan baru program.
InvalidParameter=Parameter pada baris perintah tidak valid:%n%n%1
SetupAlreadyRunning=Penginstal sudah berjalan.
WindowsVersionNotSupported=Program ini tidak mendukung versi Windows yang berjalan pada komputer Anda.
WindowsServicePackRequired=Program ini memerlukan %1 Service Pack %2 atau yang lebih baru.
NotOnThisPlatform=Program ini tidak akan berjalan pada %1.
OnlyOnThisPlatform=Program ini harus dijalankan pada %1.
OnlyOnTheseArchitectures=Program ini hanya bisa dipasang pada versi Windows yang didesain untuk arsitektur prosesor berikut:%n%n%1
WinVersionTooLowError=Program ini memerlukan %1 versi %2 atau yang lebih baru.
WinVersionTooHighError=Program ini tidak dapat dipasang pada %1 versi %2 atau yang lebih baru.
AdminPrivilegesRequired=Anda harus masuk sebagai seorang administrator saat memasang program ini.
PowerUserPrivilegesRequired=Anda harus masuk sebagai seorang administrator atau anggota grup Power Users saat memasang program ini.
SetupAppRunningError=Penginstal mendeteksi bahwa %1 sedang berjalan.%n%nTutup semua salinan program yang sedang berjalan, lalu klik OK untuk melanjutkan atau Batal untuk keluar.
UninstallAppRunningError=Program pelepas mendeteksi bahwa %1 sedang berjalan.%n%nTutup semua salinan program yang sedang berjalan, lalu klik OK untuk melanjutkan atau Batal untuk keluar.

; *** Startup questions
PrivilegesRequiredOverrideTitle=Pilih Mode Instalasi
PrivilegesRequiredOverrideInstruction=Pilih mode instalasi
PrivilegesRequiredOverrideText1=%1 dapat dipasang untuk semua pengguna (memerlukan hak administrator) atau hanya untuk Anda.
PrivilegesRequiredOverrideText2=%1 dapat dipasang hanya untuk Anda atau untuk semua pengguna (memerlukan hak administrator).
PrivilegesRequiredOverrideAllUsers=Pasang untuk &semua pengguna
PrivilegesRequiredOverrideAllUsersRecommended=Pasang untuk &semua pengguna (disarankan)
PrivilegesRequiredOverrideCurrentUser=Pasang &hanya untuk saya
PrivilegesRequiredOverrideCurrentUserRecommended=Pasang &hanya untuk saya (disarankan)

; *** Misc. errors
ErrorCreatingDir=Penginstal tidak dapat membuat direktori "%1"
ErrorTooManyFilesInDir=Tidak dapat membuat berkas di direktori "%1" karena berisi terlalu banyak berkas

; *** Setup common messages
ExitSetupTitle=Keluar dari penginstal
ExitSetupMessage=Instalasi belum selesai. Jika Anda keluar sekarang, program tidak akan dipasang.%n%nAnda dapat menjalankan penginstal lagi nanti untuk menyelesaikan instalasi.%n%nKeluar dari penginstal?
AboutSetupMenuItem=&Tentang penginstal...
AboutSetupTitle=Tentang penginstal
AboutSetupMessage=%1 versi %2%n%3%n%nBeranda %1:%n%4
AboutSetupNote=
TranslatorNote=

; *** Buttons
ButtonBack=< &Kembali
ButtonNext=&Berikutnya >
ButtonInstall=&Pasang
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
WelcomeLabel2=[name/ver] akan dipasang di komputer Anda.%n%nSebaiknya tutup semua aplikasi lain sebelum melanjutkan.

; *** "Password" wizard page
WizardPassword=Kata Sandi
PasswordLabel1=Instalasi ini dilindungi kata sandi.
PasswordLabel3=Masukkan kata sandi, lalu klik Berikutnya untuk melanjutkan. Kata sandi membedakan huruf besar dan kecil.
PasswordEditLabel=&Kata Sandi:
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
UserInfoNameRequired=Wajib memasukkan nama.

; *** "Select Destination Location" wizard page
WizardSelectDir=Pilih lokasi instalasi
SelectDirDesc=Di mana Anda ingin memasang [name]?
SelectDirLabel3=[name] akan dipasang di folder berikut.
SelectDirBrowseLabel=Klik Berikutnya untuk melanjutkan. Untuk memilih folder lain, klik Telusuri.
DiskSpaceGBLabel=Diperlukan sedikitnya [gb] GB ruang bebas.
DiskSpaceMBLabel=Diperlukan sedikitnya [mb] MB ruang bebas.
CannotInstallToNetworkDrive=Program tidak dapat dipasang di drive jaringan.
CannotInstallToUNCPath=Program tidak dapat dipasang di jalur UNC.
InvalidPath=Masukkan jalur lengkap beserta huruf drive, misalnya:%n%nC:\APP%n%natau jalur UNC dengan format:%n%n\\server\share
InvalidDrive=Drive atau folder bersama UNC yang dipilih tidak ada atau tidak dapat diakses. Pilih yang lain.
DiskSpaceWarningTitle=Ruang Bebas Tidak Cukup
DiskSpaceWarning=Instalasi memerlukan sedikitnya %1 KB ruang kosong, tetapi drive yang dipilih hanya memiliki %2 KB ruang kosong.%n%nTetap lanjutkan?
DirNameTooLong=Nama atau jalur folder terlalu panjang.
InvalidDirName=Nama folder tidak valid.
BadDirName32=Nama folder tidak boleh berisi karakter berikut:%n%n%1
DirExistsTitle=Folder sudah ada
DirExists=Folder berikut sudah ada:%n%n%1%n%nTetap pasang di folder ini?
DirDoesntExistTitle=Folder tidak ada
DirDoesntExist=Folder berikut tidak ada:%n%n%1%n%nBuat folder ini?

; *** "Select Components" wizard page
WizardSelectComponents=Pilih Komponen
SelectComponentsDesc=Komponen mana sajakah yang sebaiknya dipasang?
SelectComponentsLabel2=Centang komponen yang ingin Anda pasang dan hapus centang pada komponen yang tidak Anda inginkan. Klik Berikutnya jika Anda siap melanjutkan.
FullInstallation=Instalasi penuh
CompactInstallation=Instalasi ringkas
CustomInstallation=Instalasi kustom
NoUninstallWarningTitle=Komponen Terpasang
NoUninstallWarning=Komponen berikut sudah terpasang di komputer Anda:%n%n%1%n%nMenghapus centang tidak akan menghapus komponen yang sudah terpasang.%n%nTetap lanjutkan?
ComponentSize1=%1 KB
ComponentSize2=%1 MB
ComponentsDiskSpaceGBLabel=Pilihan saat ini memerlukan sedikitnya [gb] GB ruang bebas.
ComponentsDiskSpaceMBLabel=Pilihan saat ini memerlukan sedikitnya [mb] MB ruang bebas.

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=Pilih Tugas Tambahan
SelectTasksDesc=Tugas tambahan mana sajakah yang sebaiknya dijalankan?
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
WizardReady=Siap Memasang
ReadyLabel1=Kami siap untuk memulai instalasi [name] pada komputer Anda.
ReadyLabel2a=Klik Pasang untuk melanjutkan instalasi atau klik Kembali untuk meninjau atau mengubah pengaturan.
ReadyLabel2b=Klik Pasang untuk meneruskan instalasi.
ReadyMemoUserInfo=Informasi pengguna:
ReadyMemoDir=Lokasi tujuan:
ReadyMemoType=Tipe instalasi:
ReadyMemoComponents=Komponen terpilih:
ReadyMemoGroup=Folder menu Mulai:
ReadyMemoTasks=Tugas Tambahan:

; *** TDownloadWizardPage wizard page and DownloadTemporaryFile
DownloadingLabel2=Mengunduh berkas...
ButtonStopDownload=&Hentikan unduhan
StopDownload=Anda yakin ingin berhenti mengunduh?
ErrorDownloadAborted=Unduhan dibatalkan
ErrorDownloadFailed=Gagal mengunduh: %1 %2
ErrorDownloadSizeFailed=Gagal mendapatkan ukuran: %1 %2
ErrorProgress=Progres tidak valid: %1 dari %2
ErrorFileSize=Ukuran berkas tidak valid. Seharusnya %1, tetapi ditemukan %2

; *** TExtractionWizardPage wizard page and ExtractArchive
ExtractingLabel=Mengekstrak berkas...
ButtonStopExtraction=&Hentikan ekstraksi
StopExtraction=Anda yakin ingin menghentikan ekstraksi?
ErrorExtractionAborted=Ekstraksi dibatalkan
ErrorExtractionFailed=Ekstraksi gagal: %1

; *** Archive extraction failure details
ArchiveIncorrectPassword=Kata sandi salah
ArchiveIsCorrupted=Arsip rusak
ArchiveUnsupportedFormat=Format arsip tidak didukung

; *** "Preparing to Install" wizard page
WizardPreparing=Bersiap Memasang
PreparingDesc=Kami sedang bersiap memasang [name] pada komputer Anda.
PreviousInstallNotCompleted=Instalasi atau pelepasan program sebelumnya belum selesai. Mulai ulang komputer untuk menyelesaikan proses tersebut.%n%nSetelah komputer dimulai ulang, jalankan kembali penginstal untuk menyelesaikan instalasi [name].
CannotContinue=Kami tidak bisa meneruskan. Klik Batal untuk keluar.
ApplicationsFound=Aplikasi berikut sedang menggunakan berkas yang perlu diperbarui oleh penginstal. Sebaiknya izinkan penginstal menutup aplikasi tersebut secara otomatis.
ApplicationsFound2=Aplikasi berikut sedang menggunakan berkas yang perlu diperbarui oleh penginstal. Sebaiknya izinkan penginstal menutup aplikasi tersebut secara otomatis. Setelah instalasi selesai, penginstal akan mencoba memulai ulang aplikasi tersebut.
CloseApplications=&Otomatis tutup aplikasi
DontCloseApplications=&Jangan tutup aplikasi
ErrorCloseApplications=Kami tidak dapat menutup semua aplikasi secara otomatis. Disarankan agar Anda menutup semua aplikasi yang memakai berkas-berkas yang perlu kami perbarui sebelum meneruskan.
PrepareToInstallNeedsRestart=Penginstal perlu memulai ulang komputer Anda. Setelah komputer dimulai ulang, jalankan kembali penginstal untuk menyelesaikan instalasi [name].%n%nMulai ulang sekarang?

; *** "Installing" wizard page
WizardInstalling=Memasang
InstallingLabel=Silakan tunggu selagi kami memasang [name] pada komputer Anda.

; *** "Setup Completed" wizard page
FinishedHeadingLabel=Mengakhiri Instalasi [name]
FinishedLabelNoIcons=Kami telah selesai memasang [name] pada komputer Anda.
FinishedLabel=Kami telah selesai memasang [name] pada komputer Anda. Aplikasi tersebut bisa dijalankan dengan cara memilih pintasan yang terpasang.
ClickFinish=Klik Selesai untuk keluar dari penginstal.
FinishedRestartLabel=Komputer perlu dimulai ulang untuk menyelesaikan instalasi [name]. Mulai ulang sekarang?
FinishedRestartMessage=Komputer perlu dimulai ulang untuk menyelesaikan instalasi [name].%n%nMulai ulang sekarang?
ShowReadmeCheck=Ya, saya ingin melihat berkas README
YesRadio=&Ya, mulai ulang komputer sekarang
NoRadio=&Tidak, saya akan memulai ulang komputer nanti
RunEntryExec=Jalankan %1
RunEntryShellExec=Lihat %1

; *** "Setup Needs the Next Disk" stuff
ChangeDiskTitle=Penginstal memerlukan disk berikutnya
SelectDiskLabel2=Masukkan Disk %1 dan klik OK.%n%nJika berkas di disk ini ada di folder selain yang ditampilkan di bawah, masukkan jalur yang benar atau klik Telusuri.
PathLabel=&Jalur:
FileNotInDir2=Berkas "%1" tidak ditemukan di "%2". Masukkan disk yang benar atau pilih folder lain.
SelectDirectoryLabel=Tentukan lokasi disk berikutnya.

; *** Installation phase messages
SetupAborted=Instalasi belum selesai.%n%nPerbaiki masalah ini dan jalankan kembali penginstal.
AbortRetryIgnoreSelectAction=Pilih tindakan
AbortRetryIgnoreRetry=&Coba lagi
AbortRetryIgnoreIgnore=&Abaikan galat dan teruskan
AbortRetryIgnoreCancel=Batalkan pemasangan
RetryCancelSelectAction=Pilih tindakan
RetryCancelRetry=&Coba lagi
RetryCancelCancel=Batal

; *** Installation status messages
StatusClosingApplications=Menutup aplikasi...
StatusCreateDirs=Membuat direktori...
StatusExtractFiles=Mengekstrak berkas...
StatusDownloadFiles=Mengunduh berkas...
StatusCreateIcons=Membuat pintasan...
StatusCreateIniEntries=Membuat catatan INI...
StatusCreateRegistryEntries=Membuat catatan Registry...
StatusRegisterFiles=Meregistrasi berkas...
StatusSavingUninstall=Menyimpan informasi pelepas...
StatusRunProgram=Mengakhiri instalasi...
StatusRestartingApplications=Menjalankan ulang aplikasi...
StatusRollback=Membatalkan perubahan...

; *** Misc. errors
ErrorInternal2=Galat internal: %1
ErrorFunctionFailedNoCode=%1 gagal
ErrorFunctionFailed=%1 gagal; kode %2
ErrorFunctionFailedWithMessage=%1 gagal; kode %2.%n%3
ErrorExecutingProgram=Tidak dapat mengeksekusi berkas:%n%1

; *** Registry errors
ErrorRegOpenKey=Galat membuka kunci Registry:%n%1\%2
ErrorRegCreateKey=Galat membuat kunci Registry:%n%1\%2
ErrorRegWriteKey=Galat menulis kunci Registry:%n%1\%2

; *** INI errors
ErrorIniEntry=Galat membuat catatan INI dalam berkas "%1".

; *** File copying errors
FileAbortRetryIgnoreSkipNotRecommended=&Lewati berkas ini (tidak disarankan)
FileAbortRetryIgnoreIgnoreNotRecommended=&Abaikan galat dan teruskan (tidak disarankan)
SourceIsCorrupted=Berkas asal telah rusak
SourceDoesntExist=Berkas asal "%1" tidak ada
SourceVerificationFailed=Verifikasi berkas asal gagal: %1
VerificationSignatureDoesntExist=Berkas tanda tangan "%1" tidak ada
VerificationSignatureInvalid=Berkas tanda tangan "%1" tidak sah
VerificationKeyNotFound=Berkas tanda tangan "%1" memakai kunci yang tidak dikenal
VerificationFileNameIncorrect=Nama berkas tidak sah
VerificationFileTagIncorrect=Tag berkas tidak sah
VerificationFileSizeIncorrect=Ukuran berkas tidak sah
VerificationFileHashIncorrect=Hash berkas tidak sah
ExistingFileReadOnly2=Berkas yang sudah ada tidak bisa ditimpa karena telah ditandai hanya-baca.
ExistingFileReadOnlyRetry=&Hapus atribut hanya-baca dan coba lagi
ExistingFileReadOnlyKeepExisting=&Pertahankan berkas yang sudah ada
ErrorReadingExistingDest=Terjadi galat saat berusaha membaca berkas yang sudah ada:
FileExistsSelectAction=Pilih tindakan
FileExists2=Berkas sudah ada.
FileExistsOverwriteExisting=&Timpa berkas yang sudah ada
FileExistsKeepExisting=&Pertahankan berkas yang sudah ada
FileExistsOverwriteOrKeepAll=&Lakukan hal yang sama untuk konflik berikutnya
ExistingFileNewerSelectAction=Pilih tindakan
ExistingFileNewer2=Berkas yang sudah ada lebih baru dari yang akan kami coba pasang.
ExistingFileNewerOverwriteExisting=&Timpa berkas yang sudah ada
ExistingFileNewerKeepExisting=&Pertahankan berkas yang sudah ada (disarankan)
ExistingFileNewerOverwriteOrKeepAll=&Lakukan hal yang sama untuk konflik berikutnya
ErrorChangingAttr=Terjadi galat saat mengubah atribut berkas yang sudah ada:
ErrorCreatingTemp=Terjadi galat saat berusaha membuat berkas di direktori tujuan:
ErrorReadingSource=Terjadi galat saat berusaha membaca berkas asal:
ErrorCopying=Terjadi galat saat berusaha menyalin berkas:
ErrorDownloading=Terjadi galat saat berusaha mengunduh berkas:
ErrorExtracting=Terjadi galat saat berusaha mengekstrak arsip:
ErrorReplacingExistingFile=Terjadi galat saat berusaha menimpa berkas yang sudah ada:
ErrorRestartReplace=RestartReplace gagal:
ErrorRenamingTemp=Terjadi galat saat berusaha mengubah nama berkas di direktori tujuan:
ErrorRegisterServer=Tidak dapat meregistrasi DLL/OCX: %1
ErrorRegSvr32Failed=RegSvr32 gagal dengan kode akhir %1
ErrorRegisterTypeLib=Tidak dapat mendaftarkan pustaka tipe: %1

; *** Uninstall display name markings
UninstallDisplayNameMark=%1 (%2)
UninstallDisplayNameMarks=%1 (%2, %3)
UninstallDisplayNameMark32Bit=32-bit
UninstallDisplayNameMark64Bit=64-bit
UninstallDisplayNameMarkAllUsers=Semua pengguna
UninstallDisplayNameMarkCurrentUser=Pengguna saat ini

; *** Post-installation errors
ErrorOpeningReadme=Terjadi galat saat berusaha membuka berkas README.
ErrorRestartingComputer=Kami gagal memulai ulang komputer. Silakan lakukan secara manual.

; *** Uninstaller messages
UninstallNotFound=Berkas "%1" tidak ada. Program tidak dapat dilepas.
UninstallOpenError=Berkas "%1" tidak dapat dibuka. Program tidak dapat dilepas
UninstallUnsupportedVer=Format log pelepasan "%1" tidak dikenali oleh versi program pelepas ini. Program tidak dapat dilepas
UninstallUnknownEntry=Entri tak dikenal (%1) ditemukan dalam catatan pelepas
ConfirmUninstall=Anda yakin ingin melepas %1 beserta semua komponennya?
UninstallOnlyOnWin64=Program ini hanya dapat dilepas pada Windows 64-bit.
OnlyAdminCanUninstall=Hanya pengguna dengan hak administrator yang dapat melepas program ini.
UninstallStatusLabel=Silakan tunggu selagi %1 dihapus dari komputer Anda.
UninstalledAll=%1 berhasil dihapus dari komputer Anda.
UninstalledMost=Selesai melepas %1.%n%nBeberapa elemen tidak dapat dihapus. Anda bisa menghapusnya secara manual.
UninstalledAndNeedsRestart=Untuk melengkapi pelepasan %1, komputer Anda perlu dimulai ulang.%n%nMulai ulang sekarang?
UninstallDataCorrupted=Berkas "%1" rusak. Program tidak dapat dilepas

; *** Uninstallation phase messages
ConfirmDeleteSharedFileTitle=Hapus Berkas Bersama?
ConfirmDeleteSharedFile2=Menurut sistem, tidak ada lagi program yang menggunakan berkas bersama berikut. Apakah Anda ingin menghapusnya?%n%nJika ada program yang masih menggunakan berkas ini dan Anda menghapusnya, program tersebut mungkin tidak berfungsi dengan baik. Jika ragu, pilih Tidak. Membiarkan berkas ini di sistem Anda tidak akan menimbulkan masalah.
SharedFileNameLabel=Nama berkas:
SharedFileLocationLabel=Lokasi:
WizardUninstalling=Status Pelepasan
StatusUninstalling=Melepas %1...

; *** Shutdown block reasons
ShutdownBlockReasonInstallingApp=Memasang %1.
ShutdownBlockReasonUninstallingApp=Melepas %1.

[CustomMessages]
UninstallProgram=Lepas %1
LaunchProgram=Jalankan %1
ShortcutComment=FolderDock — folder di taskbar
UpgradeWithoutElevation=Jalankan penginstal tanpa hak administrator untuk memperbarui instalasi khusus pengguna saat ini.
UninstallerMissing=Program pelepas FolderDock yang terdaftar tidak ditemukan.
UninstallFailed=Gagal melepas versi sebelumnya (kode akhir %1).
UninstallTimeout=Pelepasan FolderDock versi sebelumnya tidak selesai dalam batas waktu yang ditentukan.
