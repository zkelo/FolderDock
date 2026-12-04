using Xunit;

namespace FolderDock.Shell.Tests;

[Collection("Windows Shell")]
public sealed class ShellIconTests : IDisposable
{
    private readonly ShellIconTestFolder _folder = new();

    [Fact]
    public void ShortcutToCopiedExecutableReturnsVisiblePixels()
    {
        var shortcut = _folder.CreateShortcut("Notepad.lnk");

        ShellIconTestFolder.ReadVisibleIcon(shortcut);
    }

    [Fact]
    public void CustomIconIsUsedForAShortcutToTheSameExecutable()
    {
        var defaultShortcut = _folder.CreateShortcut("Default.lnk");
        var iconLocation = Path.Combine(Environment.SystemDirectory, "shell32.dll") + ",3";
        var customShortcut = _folder.CreateShortcut("Folder icon.lnk", iconLocation);

        var defaultIcon = ShellIconTestFolder.ReadVisibleIcon(defaultShortcut);
        var customIcon = ShellIconTestFolder.ReadVisibleIcon(customShortcut);

        Assert.False(defaultIcon.Pixels.SequenceEqual(customIcon.Pixels),
            "The custom folder icon should differ from the executable's default icon.");
    }

    public void Dispose() => _folder.Dispose();
}
