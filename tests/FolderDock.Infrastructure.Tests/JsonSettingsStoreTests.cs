using System.Text.Json;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class JsonSettingsStoreTests : IDisposable
{
    private readonly string _root = Path.Combine(
        Path.GetTempPath(), "FolderDock-settings-tests-" + Guid.NewGuid().ToString("N"));

    public JsonSettingsStoreTests() => Directory.CreateDirectory(_root);

    [Fact]
    public void MissingFileUsesDefaultsWithoutCreatingAnything()
    {
        var path = Path.Combine(_root, "not-created", "settings.json");

        var settings = new JsonSettingsStore(path).Read();

        Assert.True(settings.AutoCheckUpdates);
        Assert.Null(settings.Preview);
        Assert.Empty(Directory.EnumerateFileSystemEntries(_root));
    }

    [Theory]
    [InlineData("null")]
    [InlineData("{}")]
    [InlineData("{\"futurePreference\":123}")]
    public void MissingPreferenceUsesTheExistingDefault(string json)
    {
        var path = WriteSettings(json);

        var settings = new JsonSettingsStore(path).Read();

        Assert.True(settings.AutoCheckUpdates);
        Assert.Equal(json, File.ReadAllText(path));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ReadsExistingSettingsSchemaAndIgnoresUnknownProperties(bool enabled)
    {
        var path = WriteSettings(
            $"{{\"autoCheckUpdates\":{enabled.ToString().ToLowerInvariant()},\"futurePreference\":{{\"nested\":true}}}}");

        var settings = new JsonSettingsStore(path).Read();

        Assert.Equal(enabled, settings.AutoCheckUpdates);
        Assert.Null(settings.Preview);
    }

    [Theory]
    [InlineData("")]
    [InlineData("{")]
    [InlineData("[]")]
    [InlineData("\"settings\"")]
    [InlineData("{\"autoCheckUpdates\":\"false\"}")]
    [InlineData("{\"autoCheckUpdates\":null}")]
    public void InvalidSettingsReportFailureWithoutReplacingTheFile(string json)
    {
        var path = WriteSettings(json);

        var exception = Assert.Throws<SettingsStoreException>(() => new JsonSettingsStore(path).Read());

        Assert.IsAssignableFrom<JsonException>(exception.InnerException);
        Assert.Equal(json, File.ReadAllText(path));
    }

    [Fact]
    public void ExplicitGlobalSettingChangeRepairsInvalidJson()
    {
        var path = WriteSettings("{");
        var store = new JsonSettingsStore(path);

        Assert.Throws<SettingsStoreException>(() => store.Read());
        store.Write(new AppSettings(false));

        Assert.False(store.Read().AutoCheckUpdates);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void WritesCompatibleSchemaAndRoundTripsThePreference(bool enabled)
    {
        var path = Path.Combine(_root, "settings.json");
        var store = new JsonSettingsStore(path);

        store.Write(new AppSettings(enabled));

        using var json = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal(enabled, json.RootElement.GetProperty("autoCheckUpdates").GetBoolean());
        Assert.Single(json.RootElement.EnumerateObject());
        Assert.Equal(new AppSettings(enabled), store.Read());
        Assert.Equal(new[] { path }, Directory.EnumerateFileSystemEntries(_root));
    }

    [Fact]
    public void ChangingUpdateChecksPreservesTheSavedViewerAndUnrelatedSettings()
    {
        var path = WriteSettings("""{"autoCheckUpdates":true,"future":{"key":42}}""");
        var selection = new PreviewSettings(PreviewMode.Executable, Path.Combine(_root, "My Viewer.exe"), "My viewer");
        var settings = new SettingsService(new JsonSettingsStore(path));
        settings.Load();
        Assert.Null(settings.SetPreview(selection).Error);
        var restarted = new SettingsService(new JsonSettingsStore(path));
        Assert.Equal(selection, restarted.Load().Settings.Preview);

        Assert.Null(restarted.SetAutoCheckUpdates(false).Error);

        using var document = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal(42, document.RootElement.GetProperty("future").GetProperty("key").GetInt32());
        Assert.Equal(new AppSettings(false, selection), new JsonSettingsStore(path).Read());
    }

    [Theory]
    [InlineData("false")]
    [InlineData("""{"mode":"UnknownViewer"}""")]
    [InlineData("""{"mode":"42"}""")]
    [InlineData("""{"mode":"1"}""")]
    [InlineData("""{"mode":"3"}""")]
    [InlineData("""{"mode":1}""")]
    [InlineData("""{"mode":3}""")]
    [InlineData("""{"mode":"Executable","path":"  "}""")]
    [InlineData("""{"mode":"Executable","path":"relative/viewer.exe"}""")]
    [InlineData("""{"mode":"Executable","path":42}""")]
    public void InvalidPreviewProfileLeavesOtherPreferencesUsable(string preview)
    {
        var json = $$"""{"autoCheckUpdates":false,"future":"keep","preview":{{preview}}}""";
        var path = WriteSettings(json);
        var settings = new SettingsService(new JsonSettingsStore(path));

        Assert.Equal(new SettingsResult(new AppSettings(false)), settings.Load());
        Assert.Equal(json, File.ReadAllText(path));
        Assert.Null(settings.SetAutoCheckUpdates(true).Error);

        using var updated = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal("keep", updated.RootElement.GetProperty("future").GetString());
        Assert.True(updated.RootElement.GetProperty("autoCheckUpdates").GetBoolean());
        Assert.False(updated.RootElement.TryGetProperty("preview", out _));
    }

    [Theory]
    [InlineData("Manifest", true)]
    [InlineData("Manifest", false)]
    [InlineData("Executable", true)]
    public void PreviousManifestSelectionsAreDisabledWithoutDisturbingOtherSettings(string mode, bool useManifestFile)
    {
        var path = useManifestFile ? Path.Combine(_root, "adapter.json") : Path.Combine(_root, "viewer.exe");
        File.WriteAllText(path, "{}");
        var json = JsonSerializer.Serialize(new
        {
            autoCheckUpdates = false,
            preview = new { mode, path, name = "Previous adapter" }
        });
        var settings = new JsonSettingsStore(WriteSettings(json)).Read();

        Assert.Equal(new AppSettings(false), settings);
    }

    [Fact]
    public void DisablingPreviewRemovesOnlyTheSavedViewer()
    {
        var path = WriteSettings("""{"autoCheckUpdates":false,"future":"keep","preview":{"mode":"QuickLook"}}""");
        var settings = new SettingsService(new JsonSettingsStore(path));
        Assert.Equal(PreviewMode.QuickLook, settings.Load().Settings.Preview?.Mode);

        Assert.Null(settings.SetPreview(PreviewSettings.Disabled).Error);

        Assert.Equal(new AppSettings(false), new JsonSettingsStore(path).Read());
        using var updated = JsonDocument.Parse(File.ReadAllText(path));
        Assert.False(updated.RootElement.TryGetProperty("preview", out _));
        Assert.Equal("keep", updated.RootElement.GetProperty("future").GetString());
    }

    [Fact]
    public void WriteCreatesTheSettingsDirectory()
    {
        var path = Path.Combine(_root, "nested", "FolderDock", "settings.json");
        var store = new JsonSettingsStore(path);

        store.Write(new AppSettings(false));

        Assert.False(store.Read().AutoCheckUpdates);
        Assert.Equal(new[] { path }, Directory.EnumerateFileSystemEntries(Path.GetDirectoryName(path)!));
    }

    [Fact]
    public void SuccessfulWriteReplacesExistingSettingsWithoutLeavingTemporaryFiles()
    {
        var path = WriteSettings("{\"autoCheckUpdates\":true}");
        var store = new JsonSettingsStore(path);

        store.Write(new AppSettings(false));

        Assert.False(store.Read().AutoCheckUpdates);
        Assert.Equal(new[] { path }, Directory.EnumerateFileSystemEntries(_root));
    }

    [Fact]
    public void FailedReplacementPreservesTheDestinationAndCleansUpTemporaryFiles()
    {
        var destination = Path.Combine(_root, "settings.json");
        Directory.CreateDirectory(destination);
        var existingFile = Path.Combine(destination, "existing.txt");
        File.WriteAllText(existingFile, "preserve this");

        var exception = Assert.Throws<SettingsStoreException>(() =>
            new JsonSettingsStore(destination).Write(new AppSettings(false)));

        Assert.NotNull(exception.InnerException);
        Assert.Equal("preserve this", File.ReadAllText(existingFile));
        Assert.Equal(new[] { destination }, Directory.EnumerateFileSystemEntries(_root));
        Assert.Equal(new[] { existingFile }, Directory.EnumerateFileSystemEntries(destination));
    }

    [Fact]
    public void FailureToCreateTheDirectoryDoesNotReplaceTheObstructingFile()
    {
        var obstruction = Path.Combine(_root, "not-a-directory");
        File.WriteAllText(obstruction, "preserve this");
        var path = Path.Combine(obstruction, "settings.json");

        Assert.Throws<SettingsStoreException>(() =>
            new JsonSettingsStore(path).Write(new AppSettings(false)));

        Assert.Equal("preserve this", File.ReadAllText(obstruction));
        Assert.Equal(new[] { obstruction }, Directory.EnumerateFileSystemEntries(_root));
    }

    private string WriteSettings(string json)
    {
        var path = Path.Combine(_root, "settings.json");
        File.WriteAllText(path, json);
        return path;
    }

    public void Dispose() => Directory.Delete(_root, recursive: true);
}
