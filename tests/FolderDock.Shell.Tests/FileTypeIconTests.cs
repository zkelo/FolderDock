using Xunit;

namespace FolderDock.Shell.Tests;

public sealed class FileTypeIconTests
{
    [Theory]
    [InlineData("never-created.pdf", false)]
    [InlineData("never-created-folder", true)]
    public void ReadsATypeIconWithoutOpeningTheItem(string name, bool directory)
    {
        var path = Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N"), name);
        var icon = FileTypeIcon.Read(path, directory);
        Assert.True(icon.Width > 0 && icon.Height > 0);
        Assert.Contains(icon.Pixels, value => value != 0);
        Assert.False(Path.Exists(path));
    }
}
