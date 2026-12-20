using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using System.Text;
using Windows.Management.Deployment;
using Xunit;

namespace FolderDock.Shell.Tests;

[Collection("Windows Shell")]
public sealed class ShortcutFormatIconTests : IDisposable
{
    private const string SettingsPackage = "windows.immersivecontrolpanel_cw5n1h2txyewy";
    private readonly ShellIconTestFolder _folder = new();

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ShortcutToFileOrFolderHasAnIcon(bool directory)
    {
        var target = Path.Combine(_folder.Root, directory ? "Folder with spaces" : "Notes.txt");
        if (directory) Directory.CreateDirectory(target);
        else File.WriteAllText(target, "Notes");

        var shortcut = Path.Combine(_folder.Root, "Ярлык.LNK");
        File.Move(_folder.CreateShortcut("Shortcut.lnk", target: target), shortcut);

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    [Fact]
    public void ShortcutWithArgumentsHasAnIcon()
    {
        var shortcut = _folder.CreateShortcut("Open notes.lnk", arguments: "\"Meeting notes.txt\"");

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    [Fact]
    public void RelativeShortcutMovedWithItsTargetRetainsItsIcon()
    {
        var original = Directory.CreateDirectory(Path.Combine(_folder.Root, "Original")).FullName;
        var target = Path.Combine(original, "notepad.exe");
        File.Copy(_folder.Target, target);
        var shortcut = _folder.CreateShortcut(Path.Combine("Original", "Notepad.lnk"), target: target);
        var originalIcon = ShellIconTestFolder.ReadVisibleIcon(shortcut);
        // MS-SHLLINK stores LinkFlags at 0x14. HasRelativePath confirms the fixture.
        Assert.True((BitConverter.ToUInt32(File.ReadAllBytes(shortcut), 0x14) & 0x8) != 0);

        var moved = Path.Combine(_folder.Root, "Moved");
        Directory.Move(original, moved);
        var movedIcon = ShellIconTestFolder.ReadVisibleIcon(Path.Combine(moved, "Notepad.lnk"));

        Assert.Equal(originalIcon.Pixels, movedIcon.Pixels);
    }

    [Fact]
    public void EnvironmentVariableIconLocationMatchesExpandedLocation()
    {
        const string icon = @"%SystemRoot%\System32\shell32.dll,3";
        var expandable = _folder.CreateShortcut("Expandable icon.lnk", icon);
        var expanded = _folder.CreateShortcut("Expanded icon.lnk", Environment.ExpandEnvironmentVariables(icon));

        Assert.Equal(ShellIconTestFolder.ReadVisibleIcon(expanded).Pixels,
            ShellIconTestFolder.ReadVisibleIcon(expandable).Pixels);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ShortcutStillHasAnIconAfterItsTargetIsDeleted(bool customIcon)
    {
        var icon = customIcon ? Path.Combine(Environment.SystemDirectory, "shell32.dll") + ",3" : null;
        var shortcut = _folder.CreateShortcut("Missing target.lnk", icon);
        File.Delete(_folder.Target);

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    [Fact]
    public void ShortcutToUnavailableNetworkShareCanUseALocalIcon()
    {
        var icon = Path.Combine(Environment.SystemDirectory, "shell32.dll") + ",3";
        var shortcut = _folder.CreateShortcut("Network folder.lnk", icon,
            target: @"\\127.0.0.1\FolderDock-missing-share\Documents");

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    [Theory]
    [InlineData("shell:MyComputerFolder")]
    [InlineData("shell:AppsFolder")]
    public void ShortcutToVirtualShellFolderHasAnIcon(string parsingName)
    {
        var shortcut = Path.Combine(_folder.Root, "Virtual folder.lnk");
        NamespaceShortcut.Save(parsingName, shortcut);

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    [InstalledSettingsFact]
    public void ShortcutToPackagedSettingsApplicationHasAnIcon()
    {
        var shortcut = Path.Combine(_folder.Root, "Settings.lnk");
        NamespaceShortcut.Save(@"shell:AppsFolder\" + SettingsPackage +
            "!microsoft.windows.immersivecontrolpanel", shortcut);

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    public sealed class InstalledSettingsFactAttribute : FactAttribute
    {
        public InstalledSettingsFactAttribute()
        {
            if (!new PackageManager().FindPackagesForUser(string.Empty, SettingsPackage).Any())
                Skip = "The Windows Settings package is not registered for this user.";
        }
    }

    [Theory]
    [InlineData("Website.url", "https://127.0.0.1/")]
    [InlineData("Mail.URL", "mailto:recipient@example.invalid")]
    [InlineData("Settings.url", "ms-settings:display")]
    [InlineData("Game.url", "steam://rungameid/730")]
    [InlineData("Local file.url", null)]
    [InlineData("Pinned site.website", "https://127.0.0.1/")]
    public void InternetShortcutHasAnIcon(string name, string? url)
    {
        url ??= new Uri(_folder.Target).AbsoluteUri;
        var path = Path.Combine(_folder.Root, Path.GetFileName(name));
        File.WriteAllText(path, $"[InternetShortcut]\r\nURL={url}\r\n");

        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    [Fact]
    public async Task ConcurrentInternetShortcutRequestsAllProduceVisibleIcons()
    {
        string[] targets = ["steam://rungameid/730", "http://127.0.0.1/", "https://127.0.0.1/"];
        var paths = targets.Select((target, index) =>
        {
            var path = Path.Combine(_folder.Root, $"Link {index}.URL");
            File.WriteAllText(path, $"[InternetShortcut]\r\nURL={target}\r\n", Encoding.Unicode);
            return path;
        }).ToArray();

        var icons = await Task.WhenAll(paths.Select(path => ShellIcon.ReadAsync(path, 64, CancellationToken.None)));

        foreach (var icon in icons)
            Assert.Contains(icon.Pixels.Take(icon.Pixels.Length / 2).Where((_, i) => i % 4 == 3), alpha => alpha > 0);
    }

    [Fact]
    public void InternetShortcutsToTheSameUrlCanUseDifferentLocalIcons()
    {
        ShellIcon ReadInternetIcon(string name, string iconPath, int index)
        {
            var path = Path.Combine(_folder.Root, Path.GetFileName(name));
            File.WriteAllText(path,
                $"[InternetShortcut]\r\nURL=https://127.0.0.1/\r\nIconFile={iconPath}\r\nIconIndex={index}\r\n");
            return ShellIconTestFolder.ReadVisibleIcon(path);
        }

        var folder = ReadInternetIcon("Folder icon.url", Path.Combine(Environment.SystemDirectory, "shell32.dll"), 3);
        var notepad = ReadInternetIcon("Notepad icon.url", _folder.Target, 0);

        Assert.False(folder.Pixels.SequenceEqual(notepad.Pixels));
    }

    [Fact]
    public void InternetShortcutCanUseAStandaloneIconWithoutAnIndex()
    {
        var resource = Path.Combine(_folder.Root, "Значок.ico");
        using (var fixture = GetType().Assembly.GetManifestResourceStream("CustomShortcut.ico")!)
        using (var file = File.Create(resource))
            fixture.CopyTo(file);

        var path = Path.Combine(_folder.Root, "Local icon.url");
        File.WriteAllText(path, $"[InternetShortcut]\r\nURL=https://127.0.0.1/\r\nIconFile={resource}\r\n", Encoding.Unicode);

        var icon = Assert.IsType<ShellIcon>(InternetShortcutIcon.TryRead(path, 64));
        Assert.Contains(Enumerable.Range(0, icon.Width * icon.Height), pixel =>
        {
            int offset = pixel * 4;
            return icon.Pixels[offset] == 161 && icon.Pixels[offset + 1] == 17 &&
                icon.Pixels[offset + 2] == 232 && icon.Pixels[offset + 3] == 255;
        });
    }

    [Fact]
    public void InternetZoneShortcutUsesTheSystemIconHandler()
    {
        var path = Path.Combine(_folder.Root, "Downloaded.url");
        File.WriteAllText(path, $"[InternetShortcut]\r\nURL=https://127.0.0.1/\r\nIconFile={_folder.Target}\r\n");
        File.WriteAllText(path + ":Zone.Identifier", "[ZoneTransfer]\r\nZoneId=3\r\n");

        Assert.Null(InternetShortcutIcon.TryRead(path, 64));
        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    [Fact]
    public void MissingInternetShortcutIconFallsBackToTheShellIcon()
    {
        var path = Path.Combine(_folder.Root, "Missing icon.url");
        var missing = Path.Combine(_folder.Root, "Deleted.ico");
        File.WriteAllText(path, $"[InternetShortcut]\r\nURL=https://127.0.0.1/\r\nIconFile={missing}\r\nIconIndex=0\r\n");

        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    [Fact]
    public void ScriptHostSettingsFileHasAnIcon()
    {
        var script = Path.Combine(_folder.Root, "Empty.vbs");
        File.WriteAllText(script, "' Empty script for icon lookup.");
        var path = Path.Combine(_folder.Root, "Empty.wsh");
        File.WriteAllText(path, $"[ScriptFile]\r\nPath={script}\r\n[Options]\r\nDisplayLogo=0\r\n");

        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    public void Dispose() => _folder.Dispose();

    private static class NamespaceShortcut
    {
        public static void Save(string parsingName, string path)
        {
            SHParseDisplayName(parsingName, IntPtr.Zero, out var itemId, 0, out _);
            try
            {
                var link = (IShellLinkW)new ShellLink();
                try
                {
                    link.SetIDList(itemId);
                    ((IPersistFile)link).Save(path, true);
                }
                finally { Marshal.ReleaseComObject(link); }
            }
            finally { Marshal.FreeCoTaskMem(itemId); }
        }

        [DllImport("shell32.dll", ExactSpelling = true, CharSet = CharSet.Unicode, PreserveSig = false)]
        private static extern void SHParseDisplayName(string name, IntPtr bindContext,
            out IntPtr itemId, uint requestedAttributes, out uint attributes);

        [ComImport, Guid("00021401-0000-0000-C000-000000000046")]
        private class ShellLink { }

        [ComImport, Guid("000214F9-0000-0000-C000-000000000046"),
         InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
        private interface IShellLinkW
        {
            void GetPath([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder path,
                int capacity, IntPtr findData, uint flags);
            void GetIDList(out IntPtr itemId);
            void SetIDList(IntPtr itemId);
        }
    }
}
