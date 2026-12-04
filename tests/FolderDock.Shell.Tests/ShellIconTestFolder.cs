using System.Runtime.InteropServices;
using Xunit;

namespace FolderDock.Shell.Tests;

internal sealed class ShellIconTestFolder : IDisposable
{
    private readonly DirectoryInfo _folder = Directory.CreateTempSubdirectory("FolderDock-icons-");

    public string Root => _folder.FullName;
    public string Target => Path.Combine(Root, "notepad.exe");

    public ShellIconTestFolder() =>
        File.Copy(Path.Combine(Environment.SystemDirectory, "notepad.exe"), Target);

    public static ShellIcon ReadVisibleIcon(string path)
    {
        var icon = ShellIcon.Read(path, 64);
        Assert.NotNull(icon);
        Assert.True(icon.Width > 0 && icon.Height > 0);
        Assert.Equal(icon.Width * icon.Height * 4, icon.Pixels.Length);
        // Check the upper half so the shortcut arrow alone cannot pass the test.
        var upperHalf = icon.Pixels.Take(icon.Pixels.Length / 2);
        Assert.Contains(upperHalf.Where((_, index) => index % 4 == 3), alpha => alpha > 0);
        return icon;
    }

    public string CreateShortcut(string name, string? iconLocation = null,
        string? arguments = null, string? target = null)
    {
        var path = Path.Combine(Root, name);
        var shellType = Type.GetTypeFromProgID("WScript.Shell", throwOnError: true)!;
        dynamic shell = Activator.CreateInstance(shellType)!;
        try
        {
            dynamic shortcut = shell.CreateShortcut(path);
            try
            {
                shortcut.TargetPath = target ?? Target;
                if (arguments is not null) shortcut.Arguments = arguments;
                if (iconLocation is not null) shortcut.IconLocation = iconLocation;
                shortcut.Save();
            }
            finally { Marshal.ReleaseComObject(shortcut); }
        }
        finally { Marshal.ReleaseComObject(shell); }
        return path;
    }

    public void Dispose() => _folder.Delete(recursive: true);
}
