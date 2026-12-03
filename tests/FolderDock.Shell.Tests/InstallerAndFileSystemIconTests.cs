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
    public void AdvertisedInstallerShortcutHasAnIcon()
    {
        // The WiX fixture uses a local icon path and a Windows Installer descriptor.
        // Its upstream source and redistribution notice are in Fixtures/AdvertisedShortcut.LICENSE.txt.
        var path = Path.Combine(_folder.Root, "Installer feature.lnk");
        using (var fixture = typeof(InstallerAndFileSystemIconTests).Assembly
            .GetManifestResourceStream("AdvertisedShortcut.bin")!)
        using (var copy = File.Create(path))
            fixture.CopyTo(copy);

        var product = new StringBuilder(39);
        var feature = new StringBuilder(39);
        var component = new StringBuilder(39);
        // Windows Installer reads advertised shortcuts from a single-threaded apartment.
        uint result = uint.MaxValue;
        var installer = new Thread(() => result = MsiGetShortcutTargetW(path, product, feature, component))
            { IsBackground = true };
        installer.SetApartmentState(ApartmentState.STA);
        installer.Start();
        Assert.True(installer.Join(TimeSpan.FromSeconds(20)), "Windows Installer did not return the shortcut target.");
        Assert.Equal(0u, result);
        Assert.Equal(new Guid("91120000-0030-0000-0000-0000000FF1CE"), Guid.Parse(product.ToString()));
        Assert.Equal("EXCELFiles", feature.ToString());
        Assert.Equal(new Guid("0638C49D-BB8B-4CD1-B191-052E8F325736"), Guid.Parse(component.ToString()));

        ShellIconTestFolder.ReadVisibleIcon(path);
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
        RunCommand("mklink " + arguments);
        try { ShellIconTestFolder.ReadVisibleIcon(Path.Combine(_folder.Root, name)); }
        finally
        {
            if (name == "Junction") RunCommand("rmdir Junction");
        }
    }

    private void RunCommand(string command)
    {
        using var process = Process.Start(new ProcessStartInfo
        {
            FileName = Path.Combine(Environment.SystemDirectory, "cmd.exe"),
            Arguments = "/d /c " + command,
            WorkingDirectory = _folder.Root,
            UseShellExecute = false,
            RedirectStandardError = true,
            CreateNoWindow = true
        })!;
        var error = process.StandardError.ReadToEnd();
        process.WaitForExit();
        Assert.True(process.ExitCode == 0, error);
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
                (ex is IOException && (ex.HResult & 0xFFFF) == 1314))
            {
                Skip = "The current user cannot create symbolic links.";
            }
            finally { File.Delete(probe); }
        }
    }

    public void Dispose() => _folder.Dispose();
}
