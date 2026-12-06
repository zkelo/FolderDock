using System.Text.Json;
using FolderDock.BuiltInAdapters;
using FolderDock.Core;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class RegisteredViewerTests : IDisposable
{
    private readonly DirectoryInfo _folder = Directory.CreateTempSubdirectory("FolderDock-registered-viewer-");
    private string SettingsPath => Path.Combine(_folder.FullName, "settings.json");

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AnInTreeViewerCanBeSelectedReloadedAndUsedThroughTheSharedCatalog(bool supportsRepeat)
    {
        const string id = "StudioPreview";
        const int viewerPid = 132;
        var originalAdapter = new RecordingViewer(id, "Studio Preview", viewerPid, supportsRepeat);
        var original = Open(new BuiltInPreviewCatalog([originalAdapter]));
        var choice = Assert.Single(original.AvailableViewers);
        Assert.Equal(id, choice.Id);
        Assert.Equal(originalAdapter.Name, choice.Name);
        original.Configure(choice.Id);

        using var saved = JsonDocument.Parse(File.ReadAllText(SettingsPath));
        Assert.Equal(id, saved.RootElement.GetProperty("preview").GetProperty("mode").GetString());

        // The second process constructs a fresh adapter. Its translated display name may have changed.
        var restoredAdapter = new RecordingViewer(id, "Просмотр в студии", viewerPid, supportsRepeat);
        var restored = Open(new BuiltInPreviewCatalog([restoredAdapter]));
        Assert.True(restored.IsConfigured);
        Assert.Equal(id, restored.Settings.ViewerId);
        Assert.Equal(restoredAdapter.Name, Assert.Single(restored.AvailableViewers).Name);
        var target = Path.Combine(_folder.FullName, "летний отчёт (1) & фото.pdf");
        File.WriteAllText(target, "example");

        await restored.ShowAsync(target);

        var request = Assert.Single(restoredAdapter.Shown);
        Assert.Equal(restored.Settings, request.Selection);
        Assert.Equal(target, request.File);
        Assert.Empty(originalAdapter.Shown);
        Assert.Equal(supportsRepeat, restored.CanToggleFromViewer(restored.Settings, viewerPid));
        Assert.False(restored.CanToggleFromViewer(restored.Settings, viewerPid + 1));
    }

    [Theory]
    [InlineData(PreviewSettings.DisabledId)]
    [InlineData(PreviewSettings.ExecutableId)]
    public void NamedAdaptersCannotClaimTheIdsForOffOrTheInstalledApplication(string reservedId)
    {
        var viewer = new RecordingViewer(reservedId, "Unrelated viewer", null, false);
        Assert.Throws<ArgumentException>(() => new BuiltInPreviewCatalog([viewer]));
    }

    [Fact]
    public void RepeatRequiresAKnownOwningProcessEvenWhenTheAdapterCanToggle()
    {
        var viewer = new RecordingViewer("ForwardingViewer", "Forwarding viewer", null, true);
        var integration = Open(new BuiltInPreviewCatalog([viewer]));
        integration.Configure(viewer.Id);

        Assert.False(integration.CanToggleFromViewer(integration.Settings, 63));
    }

    [Theory]
    [InlineData("ReplacementViewer")]
    [InlineData("removedviewer")]
    public async Task AnUnavailableSavedViewerCannotLaunchOrFallBackToAnotherRegistration(string replacementId)
    {
        var removed = new RecordingViewer("RemovedViewer", "Shared display name", 63, true);
        Open(new BuiltInPreviewCatalog([removed])).Configure(removed.Id);

        var replacement = new RecordingViewer(replacementId, removed.Name, 63, true);
        var restarted = Open(new BuiltInPreviewCatalog([replacement]));
        Assert.False(restarted.IsConfigured);
        Assert.Equal(PreviewSettings.Disabled, restarted.Settings);
        Assert.False(restarted.CanToggleFromViewer(restarted.Settings, 63));
        var target = Path.Combine(_folder.FullName, "file.txt");
        File.WriteAllText(target, "sample");

        var failure = await Assert.ThrowsAsync<PreviewException>(() => restarted.ShowAsync(target));

        Assert.Equal(PreviewFailure.NotConfigured, failure.Reason);
        Assert.Empty(replacement.Shown);
    }

    [Fact]
    public async Task SavedPeekSelectionStaysDisabledUntilTheUserChoosesAnotherViewer()
    {
        var targetPath = Path.Combine(_folder.FullName, "file.txt");
        File.WriteAllText(targetPath, "preview target");
        var settingsJson = """{"autoCheckUpdates":false,"futureSetting":"preserve","preview":{"mode":"Peek"}}""";
        File.WriteAllText(SettingsPath, settingsJson);

        var restarted = Open(new BuiltInPreviewCatalog());
        Assert.False(restarted.IsConfigured);
        var failure = await Assert.ThrowsAsync<PreviewException>(() => restarted.ShowAsync(targetPath));
        Assert.Equal(PreviewFailure.NotConfigured, failure.Reason);
        Assert.Equal(settingsJson, File.ReadAllText(SettingsPath));

        restarted.Configure("QuickLook");

        Assert.Equal(new PreviewSettings("QuickLook"), Open(new BuiltInPreviewCatalog()).Settings);
        using var saved = JsonDocument.Parse(File.ReadAllText(SettingsPath));
        Assert.Equal("QuickLook", saved.RootElement.GetProperty("preview").GetProperty("mode").GetString());
        Assert.False(saved.RootElement.GetProperty("autoCheckUpdates").GetBoolean());
        Assert.Equal("preserve", saved.RootElement.GetProperty("futureSetting").GetString());
    }

    private PreviewIntegration Open(BuiltInPreviewCatalog catalog)
    {
        var settings = new SettingsService(new JsonSettingsStore(SettingsPath, catalog.AvailableViewers));
        Assert.Null(settings.Load().Error);
        return new PreviewIntegration(settings, catalog);
    }

    private sealed class RecordingViewer(string id, string name, int? processId, bool togglesOnRepeat) : IBuiltInPreviewAdapter
    {
        public string Id => id;
        public string Name => name;
        public bool TogglesOnRepeat => togglesOnRepeat;
        public List<(PreviewSettings Selection, string File)> Shown { get; } = [];

        public Task ShowAsync(PreviewSettings settings, string file)
        {
            Shown.Add((settings, file));
            return Task.CompletedTask;
        }

        public bool? IsViewerProcess(PreviewSettings settings, int candidate) => processId is null ? null : candidate == processId;
    }

    public void Dispose() => _folder.Delete(recursive: true);
}
