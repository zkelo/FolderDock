using System.Text.Json;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class JsonUpdateCheckStoreTests : IDisposable
{
    private readonly string _root = Directory.CreateTempSubdirectory("FolderDock-update-check-").FullName;
    private string StatePath => Path.Combine(_root, "update-check.json");

    [Fact]
    public void RoundTripsTheLatestCheckInUtcWithoutChangingSettings()
    {
        const string settings = """{"autoInstallUpdates":false,"other":42}""";
        var settingsPath = Path.Combine(_root, "settings.json");
        File.WriteAllText(settingsPath, settings);
        var checkedAt = new DateTimeOffset(2026, 2, 1, 1, 30, 0, TimeSpan.FromHours(3));

        var store = new JsonUpdateCheckStore(StatePath);
        store.WriteLastCheckUtc(checkedAt.AddDays(-1));
        store.WriteLastCheckUtc(checkedAt);

        var restored = new JsonUpdateCheckStore(StatePath).ReadLastCheckUtc();
        Assert.Equal(checkedAt.ToUniversalTime(), restored);
        Assert.Equal(TimeSpan.Zero, restored?.Offset);
        using var document = JsonDocument.Parse(File.ReadAllText(StatePath));
        Assert.Equal(TimeSpan.Zero, document.RootElement.GetProperty("lastCheckUtc").GetDateTimeOffset().Offset);
        Assert.Equal(settings, File.ReadAllText(settingsPath));
    }

    [Fact]
    public void MissingFileOrDirectoryReturnsNullWithoutCreatingState()
    {
        Assert.Null(new JsonUpdateCheckStore(StatePath).ReadLastCheckUtc());
        Assert.Null(new JsonUpdateCheckStore(Path.Combine(_root, "missing", "update-check.json")).ReadLastCheckUtc());
        Assert.Empty(Directory.EnumerateFileSystemEntries(_root));
    }

    [Theory]
    [InlineData("{")]
    [InlineData("{}")]
    [InlineData("null")]
    [InlineData("""{"lastCheckUtc":"invalid"}""")]
    public void InvalidStateReturnsNullAndCanBeReplaced(string json)
    {
        File.WriteAllText(StatePath, json);
        var store = new JsonUpdateCheckStore(StatePath);

        Assert.Null(store.ReadLastCheckUtc());
        Assert.Equal(json, File.ReadAllText(StatePath));
        store.WriteLastCheckUtc(DateTimeOffset.UnixEpoch);
        Assert.Equal(DateTimeOffset.UnixEpoch, store.ReadLastCheckUtc());
    }

    [Fact]
    public void InaccessibleStateReportsReadAndWriteErrors()
    {
        Directory.CreateDirectory(StatePath);
        var store = new JsonUpdateCheckStore(StatePath);

        Assert.Throws<SettingsStoreException>(() => store.ReadLastCheckUtc());
        Assert.Throws<SettingsStoreException>(() => store.WriteLastCheckUtc(DateTimeOffset.UnixEpoch));
    }

    public void Dispose() => Directory.Delete(_root, recursive: true);
}
