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

        var settings = OpenStore(path).Read();

        Assert.False(settings.AutoInstallUpdates);
        Assert.Equal(FolderViewMode.Grid, settings.DefaultView);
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

        var settings = OpenStore(path).Read();

        Assert.False(settings.AutoInstallUpdates);
        Assert.Equal(json, File.ReadAllText(path));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void LegacyDailyCheckPreferenceDoesNotOptIntoInstallationAndIsRetiredOnSave(bool enabled)
    {
        var json = JsonSerializer.Serialize(new { autoCheckUpdates = enabled, futurePreference = 42 });
        var path = WriteSettings(json);
        var settings = new SettingsService(OpenStore(path));

        Assert.False(settings.Load().Settings.AutoInstallUpdates);
        Assert.Equal(json, File.ReadAllText(path));
        Assert.Null(settings.SetDefaultView(FolderViewMode.List).Error);

        using var updated = JsonDocument.Parse(File.ReadAllText(path));
        Assert.False(updated.RootElement.TryGetProperty("autoCheckUpdates", out _));
        Assert.False(updated.RootElement.GetProperty("autoInstallUpdates").GetBoolean());
        Assert.Equal(42, updated.RootElement.GetProperty("futurePreference").GetInt32());
    }

    [Theory]
    [InlineData("")]
    [InlineData("{")]
    [InlineData("[]")]
    [InlineData("\"settings\"")]
    [InlineData("{\"autoInstallUpdates\":\"false\"}")]
    [InlineData("{\"autoInstallUpdates\":null}")]
    public void InvalidSettingsReportFailureWithoutReplacingTheFile(string json)
    {
        var path = WriteSettings(json);

        var exception = Assert.Throws<SettingsStoreException>(() => OpenStore(path).Read());

        Assert.IsAssignableFrom<JsonException>(exception.InnerException);
        Assert.Equal(json, File.ReadAllText(path));
    }

    [Fact]
    public void ExplicitGlobalSettingChangeRepairsInvalidJson()
    {
        var path = WriteSettings("{");
        var store = OpenStore(path);

        Assert.Throws<SettingsStoreException>(() => store.Read());
        store.Write(new AppSettings(false));

        Assert.False(store.Read().AutoInstallUpdates);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void WritesCompatibleSchemaAndRoundTripsThePreference(bool enabled)
    {
        var path = Path.Combine(_root, "settings.json");
        var store = OpenStore(path);

        store.Write(new AppSettings(enabled));

        using var json = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal(enabled, json.RootElement.GetProperty("autoInstallUpdates").GetBoolean());
        Assert.Single(json.RootElement.EnumerateObject());
        Assert.Equal(new AppSettings(enabled), store.Read());
        Assert.Equal(new[] { path }, Directory.EnumerateFileSystemEntries(_root));
    }

    [Fact]
    public void ListUsesTheStableNameAndSurvivesAnUnrelatedSettingsChange()
    {
        var path = WriteSettings("""{"autoInstallUpdates":false,"preview":{"mode":"QuickLook"},"future":42}""");
        var settings = new SettingsService(OpenStore(path));
        Assert.Equal(FolderViewMode.Grid, settings.Load().Settings.DefaultView);
        Assert.Null(settings.SetDefaultView(FolderViewMode.List).Error);

        var restarted = new SettingsService(OpenStore(path));
        var viewer = new PreviewSettings("QuickLook");
        Assert.Equal(new AppSettings(false, viewer, FolderViewMode.List), restarted.Load().Settings);
        Assert.Null(restarted.SetAutoInstallUpdates(true).Error);

        using var saved = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal("list", saved.RootElement.GetProperty("defaultView").GetString());
        Assert.Equal(42, saved.RootElement.GetProperty("future").GetInt32());
        Assert.Equal(new AppSettings(true, viewer, FolderViewMode.List), OpenStore(path).Read());
    }

    [Fact]
    public void ReturningToGridRemovesOnlyTheDefaultView()
    {
        var path = WriteSettings("""{"defaultView":"list","preview":{"mode":"QuickLook"},"future":42}""");
        var settings = new SettingsService(OpenStore(path));
        Assert.Equal(FolderViewMode.List, settings.Load().Settings.DefaultView);

        Assert.Null(settings.SetDefaultView(FolderViewMode.Grid).Error);

        using var saved = JsonDocument.Parse(File.ReadAllText(path));
        Assert.False(saved.RootElement.TryGetProperty("defaultView", out _));
        Assert.Equal(42, saved.RootElement.GetProperty("future").GetInt32());
        Assert.Equal(new AppSettings(false, new PreviewSettings("QuickLook")), OpenStore(path).Read());
    }

    [Theory]
    [InlineData("null")]
    [InlineData("42")]
    [InlineData("\"unknown\"")]
    public void InvalidDefaultViewFallsBackToGridWithoutDiscardingOtherSettings(string view)
    {
        var json = $$"""{"autoInstallUpdates":false,"preview":{"mode":"QuickLook"},"defaultView":{{view}}}""";
        var path = WriteSettings(json);

        Assert.Equal(new AppSettings(false, new PreviewSettings("QuickLook")), OpenStore(path).Read());
        Assert.Equal(json, File.ReadAllText(path));
    }

    [Fact]
    public void ChangingAutomaticInstallationPreservesTheSavedViewerAndUnrelatedSettings()
    {
        var path = WriteSettings("""{"autoInstallUpdates":true,"future":{"key":42}}""");
        var selection = new PreviewSettings(PreviewSettings.ExecutableId, Path.Combine(_root, "My Viewer.exe"), "My viewer");
        var settings = new SettingsService(OpenStore(path));
        settings.Load();
        Assert.Null(settings.SetPreview(selection).Error);
        var restarted = new SettingsService(OpenStore(path));
        Assert.Equal(selection, restarted.Load().Settings.Preview);

        Assert.Null(restarted.SetAutoInstallUpdates(false).Error);

        using var document = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal(42, document.RootElement.GetProperty("future").GetProperty("key").GetInt32());
        Assert.Equal(new AppSettings(false, selection), OpenStore(path).Read());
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
        var json = $$"""{"autoInstallUpdates":false,"future":"keep","preview":{{preview}}}""";
        var path = WriteSettings(json);
        var settings = new SettingsService(OpenStore(path));

        Assert.Equal(new SettingsResult(new AppSettings(false)), settings.Load());
        Assert.Equal(json, File.ReadAllText(path));
        Assert.Null(settings.SetAutoInstallUpdates(true).Error);

        using var updated = JsonDocument.Parse(File.ReadAllText(path));
        Assert.Equal("keep", updated.RootElement.GetProperty("future").GetString());
        Assert.True(updated.RootElement.GetProperty("autoInstallUpdates").GetBoolean());
        Assert.False(updated.RootElement.TryGetProperty("preview", out _));
    }

    [Fact]
    public void MissingViewerCanBeRestoredButFailsInspection()
    {
        var program = Path.Combine(_root, "Missing Viewer.EXE");
        var viewer = new PreviewSettings(PreviewSettings.ExecutableId, program, "Missing Viewer");
        var store = OpenStore(Path.Combine(_root, "settings.json"));
        store.Write(new AppSettings(Preview: viewer));

        Assert.Equal(viewer, store.Read().Preview);
        Assert.Throws<FileNotFoundException>(() => InstalledApplicationPreview.Inspect(program));
    }

    [Fact]
    public void StoredAndSelectedViewersRejectEmbeddedNullCharacters()
    {
        var program = $"{_root}{Path.DirectorySeparatorChar}invalid\0viewer.exe";
        var json = JsonSerializer.Serialize(new { preview = new { mode = PreviewSettings.ExecutableId, path = program } });

        Assert.Null(OpenStore(WriteSettings(json)).Read().Preview);
        Assert.Throws<ArgumentException>(() => InstalledApplicationPreview.Inspect(program));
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
            autoInstallUpdates = false,
            preview = new { mode, path, name = "Previous adapter" }
        });
        var settings = OpenStore(WriteSettings(json)).Read();

        Assert.Equal(new AppSettings(false), settings);
    }

    [Fact]
    public void DisablingPreviewRemovesOnlyTheSavedViewer()
    {
        var path = WriteSettings("""{"autoInstallUpdates":false,"future":"keep","preview":{"mode":"QuickLook"}}""");
        var settings = new SettingsService(OpenStore(path));
        Assert.Equal("QuickLook", settings.Load().Settings.Preview?.ViewerId);

        Assert.Null(settings.SetPreview(PreviewSettings.Disabled).Error);

        Assert.Equal(new AppSettings(false), OpenStore(path).Read());
        using var updated = JsonDocument.Parse(File.ReadAllText(path));
        Assert.False(updated.RootElement.TryGetProperty("preview", out _));
        Assert.Equal("keep", updated.RootElement.GetProperty("future").GetString());
    }

    [Fact]
    public void WriteCreatesTheSettingsDirectory()
    {
        var path = Path.Combine(_root, "nested", "FolderDock", "settings.json");
        var store = OpenStore(path);

        store.Write(new AppSettings(false));

        Assert.False(store.Read().AutoInstallUpdates);
        Assert.Equal(new[] { path }, Directory.EnumerateFileSystemEntries(Path.GetDirectoryName(path)!));
    }

    [Fact]
    public void SuccessfulWriteReplacesExistingSettingsWithoutLeavingTemporaryFiles()
    {
        var path = WriteSettings("{\"autoInstallUpdates\":true}");
        var store = OpenStore(path);

        store.Write(new AppSettings(false));

        Assert.False(store.Read().AutoInstallUpdates);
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
            OpenStore(destination).Write(new AppSettings(false)));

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
            OpenStore(path).Write(new AppSettings(false)));

        Assert.Equal("preserve this", File.ReadAllText(obstruction));
        Assert.Equal(new[] { obstruction }, Directory.EnumerateFileSystemEntries(_root));
    }

    private static JsonSettingsStore OpenStore(string path) =>
        new(path, new FolderDock.BuiltInPlugins.BuiltInPreviewCatalog().AvailableViewers);

    private string WriteSettings(string json)
    {
        var path = Path.Combine(_root, "settings.json");
        File.WriteAllText(path, json);
        return path;
    }

    public void Dispose() => Directory.Delete(_root, recursive: true);
}
