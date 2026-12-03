using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using Xunit;

namespace FolderDock.Shell.Tests;

[Collection("Windows Shell")]
public sealed class InstallerAndFileSystemIconTests : IDisposable
{
    private readonly ShellIconTestFolder _folder = new();

    [Fact]
    public void ClickOnceReferenceHasAnIconWithoutAnInstalledDeployment()
    {
        var path = Path.Combine(_folder.Root, "Offline.appref-ms");
        var manifest = new Uri(Path.Combine(_folder.Root, "Offline.application"));
        File.WriteAllText(path, manifest.AbsoluteUri +
            "#Offline.application, Culture=neutral, PublicKeyToken=0011223344556677, processorArchitecture=msil",
            Encoding.Unicode);

        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    [Fact]
    public void DosProgramInformationFileHasAnIcon()
    {
        var path = Path.Combine(_folder.Root, "Editor.pif");
        // The original 369-byte PIF record stores the window title and DOS executable name.
        var record = new byte[369];
        Encoding.ASCII.GetBytes("Editor").CopyTo(record, 2);
        Encoding.ASCII.GetBytes("EDIT.COM").CopyTo(record, 0x24);
        record[1] = unchecked((byte)record.Sum(value => (int)value));
        File.WriteAllBytes(path, record);

        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    [Fact]
    public void AdvertisedInstallerShortcutHasAnIconWithoutAnInstalledProduct()
    {
        var path = Path.Combine(_folder.Root, "Installer feature.lnk");
        WriteAdvertisedShortcut(path);

        var product = new StringBuilder(39);
        var component = new StringBuilder(39);
        var feature = new StringBuilder(39);
        Assert.Equal(0u, MsiGetShortcutTargetW(path, product, feature, component));
        Assert.Equal(new Guid("00000001-0000-0000-0000-000000000000"), Guid.Parse(product.ToString()));
        Assert.Equal("Editor", feature.ToString());
        Assert.Equal(new Guid("00000002-0000-0000-0000-000000000000"), Guid.Parse(component.ToString()));

        ShellIconTestFolder.ReadVisibleIcon(path);
    }

    private static void WriteAdvertisedShortcut(string path)
    {
        // MS-SHLLINK sections 2.1, 2.4 and 2.5.3. The advertised target has no filesystem path.
        using var writer = new BinaryWriter(File.Create(path));
        writer.Write(0x4C);
        writer.Write(new Guid("00021401-0000-0000-C000-000000000046").ToByteArray());
        writer.Write(0x1000 | 0x80 | 0x40); // HasDarwinID | IsUnicode | HasIconLocation
        writer.BaseStream.Position = 60;
        writer.Write(3); // IconIndex in shell32.dll
        writer.Write(1); // SW_SHOWNORMAL
        writer.BaseStream.Position = 0x4C;
        var iconPath = Path.Combine(Environment.SystemDirectory, "shell32.dll");
        writer.Write((ushort)iconPath.Length);
        writer.Write(Encoding.Unicode.GetBytes(iconPath));

        // Windows Installer encodes each GUID in 20 base-85 digits.
        var zeroDigits = new string('!', 19);
        var descriptor = "$" + zeroDigits + "Editor>%" + zeroDigits;
        writer.Write(0x314);
        writer.Write(0xA0000006u);
        writer.Write(Encoding.ASCII.GetBytes(descriptor.PadRight(260, '\0')));
        writer.Write(Encoding.Unicode.GetBytes(descriptor.PadRight(260, '\0')));
        writer.Write(0); // TerminalBlock
    }

    [DllImport("msi.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern uint MsiGetShortcutTargetW(string path, StringBuilder product,
        StringBuilder feature, StringBuilder component);

    [Theory]
    [InlineData("/H Shortcut.exe notepad.exe", "Shortcut.exe")]
    [InlineData("/J Junction Directory", "Junction")]
    public void HardLinkAndDirectoryJunctionHaveIcons(string arguments, string name)
    {
        Directory.CreateDirectory(Path.Combine(_folder.Root, "Directory"));
        using var createLink = Process.Start(new ProcessStartInfo
        {
            FileName = Path.Combine(Environment.SystemDirectory, "cmd.exe"),
            Arguments = "/d /c mklink " + arguments,
            WorkingDirectory = _folder.Root,
            UseShellExecute = false,
            RedirectStandardError = true,
            CreateNoWindow = true
        })!;
        var error = createLink.StandardError.ReadToEnd();
        createLink.WaitForExit();
        Assert.True(createLink.ExitCode == 0, error);

        ShellIconTestFolder.ReadVisibleIcon(Path.Combine(_folder.Root, name));
    }

    [SymbolicLinksTheory]
    [InlineData(false)]
    [InlineData(true)]
    public void SymbolicLinkHasAnIcon(bool pointsToDirectory)
    {
        var link = pointsToDirectory
            ? Directory.CreateSymbolicLink(Path.Combine(_folder.Root, "Folder symlink"),
                Directory.CreateDirectory(Path.Combine(_folder.Root, "Folder")).FullName)
            : File.CreateSymbolicLink(Path.Combine(_folder.Root, "File symlink.exe"), _folder.Target);

        ShellIconTestFolder.ReadVisibleIcon(link.FullName);
    }

    public sealed class SymbolicLinksTheoryAttribute : TheoryAttribute
    {
        public SymbolicLinksTheoryAttribute()
        {
            var probe = Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N"));
            try { File.CreateSymbolicLink(probe, probe + ".target"); }
            catch (Exception ex) when (ex is UnauthorizedAccessException ||
                ex is IOException && (ex.HResult & 0xFFFF) == 1314)
            {
                Skip = "The current user cannot create symbolic links.";
            }
            finally { File.Delete(probe); }
        }
    }

    public void Dispose() => _folder.Dispose();
}
