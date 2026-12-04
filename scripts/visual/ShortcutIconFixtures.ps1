function New-ShortcutIconCase([string] $Name, [string] $Kind = 'Visible', [string] $Reason = '', [string] $Reference = '') {
    [pscustomobject]@{ Name = $Name; Kind = $Kind; Reason = $Reason; Reference = $Reference }
}

function Write-VisualShellLink([string] $Path, [string] $Target, [string] $Icon, [string] $Arguments) {
    $shell = New-Object -ComObject WScript.Shell
    try {
        $link = $shell.CreateShortcut($Path)
        try {
            $link.TargetPath = $Target
            if ($Icon) { $link.IconLocation = $Icon }
            if ($Arguments) { $link.Arguments = $Arguments }
            $link.Save()
        } finally { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($link) }
    } finally { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($shell) }
}

function Write-VisualInternetLink([string] $Path, [string] $Url, [string] $Icon, [string] $Index) {
    $content = "[InternetShortcut]`r`nURL=$Url`r`n"
    if ($Icon) { $content += "IconFile=$Icon`r`n" }
    if ($Index) { $content += "IconIndex=$Index`r`n" }
    [IO.File]::WriteAllText($Path, $content, [Text.Encoding]::Unicode)
}

function Initialize-ShortcutIconInterop {
    if ('VisualShortcutFixtures' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using System.Text;

public static class VisualShortcutFixtures
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct ShellFileInfo
    {
        public IntPtr Icon;
        public int IconIndex;
        public uint Attributes;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string DisplayName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 80)] public string TypeName;
    }

    [DllImport("shell32.dll", ExactSpelling = true, CharSet = CharSet.Unicode)]
    private static extern IntPtr SHGetFileInfoW(string path, uint attributes, out ShellFileInfo info, uint size, uint flags);

    [DllImport("user32.dll", ExactSpelling = true)]
    public static extern bool DestroyIcon(IntPtr icon);

    public static int GetShellIconIndex(string path)
    {
        const uint SHGFI_SYSICONINDEX = 0x4000;
        ShellFileInfo info;
        if (SHGetFileInfoW(path, 0, out info, (uint)Marshal.SizeOf(typeof(ShellFileInfo)), SHGFI_SYSICONINDEX) == IntPtr.Zero)
            throw new InvalidOperationException("Windows Shell could not identify the icon for " + path);
        return info.IconIndex;
    }

    public static IntPtr GetShellIconHandle(string path)
    {
        const uint SHGFI_ICON = 0x100;
        ShellFileInfo info;
        if (SHGetFileInfoW(path, 0, out info, (uint)Marshal.SizeOf(typeof(ShellFileInfo)), SHGFI_ICON) == IntPtr.Zero ||
            info.Icon == IntPtr.Zero)
            throw new InvalidOperationException("Windows Shell could not read the icon for " + path);
        return info.Icon;
    }

    [ComImport, Guid("00021401-0000-0000-C000-000000000046")]
    private class ShellLink { }

    [ComImport, Guid("000214F9-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IShellLinkW
    {
        void GetPath([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder path, int capacity, IntPtr findData, uint flags);
        void GetIDList(out IntPtr id);
        void SetIDList(IntPtr id);
    }

    [DllImport("shell32.dll", ExactSpelling = true, CharSet = CharSet.Unicode, PreserveSig = false)]
    private static extern void SHParseDisplayName(string name, IntPtr context, out IntPtr id, uint request, out uint attributes);

    public static void SaveNamespaceLink(string name, string path)
    {
        IntPtr id;
        uint attributes;
        SHParseDisplayName(name, IntPtr.Zero, out id, 0, out attributes);
        try {
            var link = (IShellLinkW)new ShellLink();
            try {
                link.SetIDList(id);
                ((IPersistFile)link).Save(path, true);
            } finally { Marshal.ReleaseComObject(link); }
        } finally { Marshal.FreeCoTaskMem(id); }
    }

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.U1)]
    private static extern bool CreateSymbolicLinkW(string path, string target, int flags);

    public static bool TryCreateSymlink(string path, string target, bool directory)
    {
        if (CreateSymbolicLinkW(path, target, 2 | (directory ? 1 : 0))) return true;
        int error = Marshal.GetLastWin32Error();
        if (error == 1314 || error == 5) return false;
        throw new Win32Exception(error);
    }
}
'@
}

function Draw-WindowsShellIcon([string] $Path, [Drawing.Bitmap] $Bitmap) {
    Initialize-ShortcutIconInterop
    $handle = [VisualShortcutFixtures]::GetShellIconHandle($Path)
    try {
        $icon = [Drawing.Icon]::FromHandle($handle)
        try {
            $graphics = [Drawing.Graphics]::FromImage($Bitmap)
            try { $graphics.DrawIcon($icon, [Drawing.Rectangle]::new(0, 0, $Bitmap.Width, $Bitmap.Height)) }
            finally { $graphics.Dispose() }
        } finally { $icon.Dispose() }
    } finally { [void][VisualShortcutFixtures]::DestroyIcon($handle) }
}

function Remove-ShortcutIconReparsePoints([string] $Folder) {
    foreach ($name in 'Junction', 'Linked folder') {
        $path = Join-Path $Folder $name
        if ([IO.Directory]::Exists($path)) { [IO.Directory]::Delete($path, $false) }
    }
    [IO.File]::Delete((Join-Path $Folder 'Linked file.exe'))
}

function New-ShortcutIconCases([string] $Group, [string] $Folder) {
    $support = [IO.Directory]::CreateDirectory("$Folder fixtures").FullName
    $notepad = Join-Path ([Environment]::SystemDirectory) 'notepad.exe'
    $pink = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot 'fixtures/shortcut-icon.ico')).Path
    $folderIcon = '%SystemRoot%\System32\shell32.dll,3'
    $localPage = 'https://127.0.0.1/'

    switch ($Group) {
        'targets' {
            # Move the containing directory so the link and target keep their relative path.
            $original = Join-Path $support 'Original'
            [IO.Directory]::Move($Folder, $original)
            $exe = Join-Path $original 'Notepad.exe'
            $link = Join-Path $original 'Relative.lnk'
            [IO.File]::Copy($notepad, $exe)
            Write-VisualShellLink $link $exe
            if (([BitConverter]::ToUInt32([IO.File]::ReadAllBytes($link), 0x14) -band 8) -eq 0) {
                throw 'Expected a Shell link with a stored relative path.'
            }
            [IO.Directory]::Move($original, $Folder)
            # The deleted target supplies an independent same-size control for Windows' generic shortcut icon.
            $removed = Join-Path $support 'Removed.exe'
            [IO.File]::Copy($notepad, $removed)
            Write-VisualShellLink (Join-Path $Folder 'Relative control.lnk') $removed
            [IO.File]::Delete($removed)
            New-ShortcutIconCase 'Notepad.exe'
            New-ShortcutIconCase 'Relative.lnk' 'Shell' -Reference 'Relative control.lnk'

            $doc = Join-Path $support 'Notes.txt'
            [IO.File]::WriteAllText($doc, 'Notes')
            $unicode = 'Notes ' + [char]0x0416 + '.LNK'
            $ascii = Join-Path $support 'Notes.lnk'
            Write-VisualShellLink $ascii $doc
            [IO.File]::Move($ascii, (Join-Path $Folder $unicode))
            New-ShortcutIconCase $unicode
            Write-VisualShellLink (Join-Path $Folder 'Folder.lnk') $support
            New-ShortcutIconCase 'Folder.lnk'
            Write-VisualShellLink (Join-Path $Folder 'Arguments.lnk') $notepad -Arguments '"Meeting notes.txt"'
            New-ShortcutIconCase 'Arguments.lnk' 'Matches' -Reference 'Notepad.exe'
            Write-VisualShellLink (Join-Path $Folder 'Variable icon.lnk') $notepad -Icon $folderIcon
            New-ShortcutIconCase 'Variable icon.lnk'

        }
        'missing' {
            $deleted = Join-Path $support 'Deleted.exe'
            [IO.File]::Copy($notepad, $deleted)
            Write-VisualShellLink (Join-Path $Folder 'Deleted.lnk') $deleted
            Write-VisualShellLink (Join-Path $Folder 'Deleted pink.lnk') $deleted -Icon "$pink,0"
            [IO.File]::Delete($deleted)
            New-ShortcutIconCase 'Deleted.lnk'
            New-ShortcutIconCase 'Deleted pink.lnk' 'Custom'
            Write-VisualShellLink (Join-Path $Folder 'Network.lnk') '\\127.0.0.1\FolderDock-missing-share\Documents' -Icon "$pink,0"
            New-ShortcutIconCase 'Network.lnk' 'Custom'
            Write-VisualShellLink (Join-Path $Folder 'Missing icon.lnk') $notepad -Icon "$(Join-Path $support 'Missing.ico'),0"
            New-ShortcutIconCase 'Missing icon.lnk'
        }
        'namespace' {
            Initialize-ShortcutIconInterop
            foreach ($entry in @{'This PC.lnk'='shell:MyComputerFolder'; 'Apps folder.lnk'='shell:AppsFolder'}.GetEnumerator()) {
                [VisualShortcutFixtures]::SaveNamespaceLink($entry.Value, (Join-Path $Folder $entry.Key))
                New-ShortcutIconCase $entry.Key
            }
            $name = 'Settings app.lnk'
            $package = Get-AppxPackage -Name 'windows.immersivecontrolpanel' -ErrorAction Stop
            if ($package) {
                $id = $package.PackageFamilyName + '!microsoft.windows.immersivecontrolpanel'
                [VisualShortcutFixtures]::SaveNamespaceLink("shell:AppsFolder\$id", (Join-Path $Folder $name))
                New-ShortcutIconCase $name
            } else {
                New-ShortcutIconCase $name 'Skipped' 'The Settings package is not registered for this user.'
            }
        }
        'internet' {
            $urls = [ordered]@{
                'HTTP.url' = 'http://127.0.0.1/'; 'HTTPS.url' = $localPage
                'Game.url' = 'steam://rungameid/730'; 'Mail.URL' = 'mailto:recipient@example.invalid'
                'Settings.url' = 'ms-settings:display'; 'Local file.url' = ([uri]$notepad).AbsoluteUri
            }
            foreach ($name in $urls.Keys) {
                Write-VisualInternetLink (Join-Path $Folder $name) $urls[$name]
                New-ShortcutIconCase $name
            }
        }
        'web-icons' {
            Write-VisualInternetLink (Join-Path $Folder 'Pink.url') $localPage $pink
            New-ShortcutIconCase 'Pink.url' 'Custom'
            Write-VisualInternetLink (Join-Path $Folder 'Notepad.url') $localPage $notepad '0'
            [IO.File]::Copy($notepad, (Join-Path $Folder 'Notepad.exe'))
            New-ShortcutIconCase 'Notepad.url' 'Matches' -Reference 'Notepad.exe'
            Write-VisualInternetLink (Join-Path $Folder 'Missing icon.url') $localPage (Join-Path $support 'Missing.ico')
            New-ShortcutIconCase 'Missing icon.url'
            $downloaded = Join-Path $Folder 'Downloaded.url'
            Write-VisualInternetLink $downloaded $localPage $pink
            Set-Content -LiteralPath $downloaded -Stream Zone.Identifier -Encoding Ascii -Value '[ZoneTransfer]', 'ZoneId=3' -ErrorAction Stop
            New-ShortcutIconCase 'Downloaded.url'
        }
        'legacy' {
            Write-VisualInternetLink (Join-Path $Folder 'Pinned site.website') $localPage
            New-ShortcutIconCase 'Pinned site.website'
            $scriptFile = Join-Path $support 'Empty.vbs'
            [IO.File]::WriteAllText($scriptFile, "' Empty icon fixture.")
            [IO.File]::WriteAllText((Join-Path $Folder 'Script.wsh'), "[ScriptFile]`r`nPath=$scriptFile`r`n[Options]`r`nDisplayLogo=0`r`n")
            New-ShortcutIconCase 'Script.wsh'
            $record = New-Object 'byte[]' 369
            [Text.Encoding]::ASCII.GetBytes('Editor').CopyTo($record, 2)
            [Text.Encoding]::ASCII.GetBytes('EDIT.COM').CopyTo($record, 0x24)
            $record[1] = ($record | Measure-Object -Sum).Sum -band 255
            [IO.File]::WriteAllBytes((Join-Path $Folder 'Editor.pif'), $record)
            New-ShortcutIconCase 'Editor.pif'
            $manifest = ([uri](Join-Path $support 'Offline.application')).AbsoluteUri
            $reference = "$manifest#Offline.application, Culture=neutral, PublicKeyToken=0011223344556677, processorArchitecture=msil"
            [IO.File]::WriteAllText((Join-Path $Folder 'Offline.appref-ms'), $reference, [Text.Encoding]::Unicode)
            New-ShortcutIconCase 'Offline.appref-ms'
            $advertised = Join-Path $PSScriptRoot '../../tests/FolderDock.Shell.Tests/Fixtures/AdvertisedShortcut.bin'
            [IO.File]::Copy($advertised, (Join-Path $Folder 'Installer.lnk'))
            New-ShortcutIconCase 'Installer.lnk'
        }
        'filesystem' {
            Initialize-ShortcutIconInterop
            $exe = Join-Path $support 'Notepad.exe'
            [IO.File]::Copy($notepad, $exe)
            $directory = [IO.Directory]::CreateDirectory((Join-Path $support 'Directory')).FullName
            $null = New-Item -ItemType HardLink -Path (Join-Path $Folder 'Hard link.exe') -Target $exe -ErrorAction Stop
            New-ShortcutIconCase 'Hard link.exe'
            $null = New-Item -ItemType Junction -Path (Join-Path $Folder 'Junction') -Target $directory -ErrorAction Stop
            New-ShortcutIconCase 'Junction'
            foreach ($name in 'Linked file.exe', 'Linked folder') {
                $isDirectory = $name -eq 'Linked folder'
                $target = if ($isDirectory) { $directory } else { $exe }
                if ([VisualShortcutFixtures]::TryCreateSymlink((Join-Path $Folder $name), $target, $isDirectory)) {
                    New-ShortcutIconCase $name
                } else {
                    New-ShortcutIconCase $name 'Skipped' 'The current account cannot create symbolic links.'
                }
            }
        }
        default { throw "Unknown shortcut fixture group: $Group" }
    }
}
