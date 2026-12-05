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
        var original = Open(new BuiltInAdapterCatalog([originalAdapter]));
        var choice = Assert.Single(original.AvailableViewers);
        Assert.Equal(id, choice.Id);
        Assert.Equal(originalAdapter.Name, choice.Name);
        original.Configure(choice.Id);

        using var saved = JsonDocument.Parse(File.ReadAllText(SettingsPath));
        Assert.Equal(id, saved.RootElement.GetProperty("preview").GetProperty("mode").GetString());

        // The second process constructs a fresh adapter. Its translated display name may have changed.
        var restoredAdapter = new RecordingViewer(id, "Просмотр в студии", viewerPid, supportsRepeat);
        var restored = Open(new BuiltInAdapterCatalog([restoredAdapter]));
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

    [Fact]
    public void RepeatRequiresAKnownOwningProcessEvenWhenTheAdapterCanToggle()
    {
        var viewer = new RecordingViewer("ForwardingViewer", "Forwarding viewer", null, true);
        var integration = Open(new BuiltInAdapterCatalog([viewer]));
        integration.Configure(viewer.Id);

        Assert.False(integration.CanToggleFromViewer(integration.Settings, 63));
    }

    [Theory]
    [InlineData("ReplacementViewer")]
    [InlineData("removedviewer")]
    public async Task AnUnavailableSavedViewerCannotLaunchOrFallBackToAnotherRegistration(string replacementId)
    {
        var removed = new RecordingViewer("RemovedViewer", "Shared display name", 63, true);
        Open(new BuiltInAdapterCatalog([removed])).Configure(removed.Id);

        var replacement = new RecordingViewer(replacementId, removed.Name, 63, true);
        var restarted = Open(new BuiltInAdapterCatalog([replacement]));
        Assert.False(restarted.IsConfigured);
        Assert.Equal(PreviewSettings.Disabled, restarted.Settings);
        Assert.False(restarted.CanToggleFromViewer(restarted.Settings, 63));
        var target = Path.Combine(_folder.FullName, "file.txt");
        File.WriteAllText(target, "sample");

        var failure = await Assert.ThrowsAsync<PreviewException>(() => restarted.ShowAsync(target));

        Assert.Equal(PreviewFailure.NotConfigured, failure.Reason);
        Assert.Empty(replacement.Shown);
    }

    [Theory]
    [InlineData("QuickLook", "Peek")]
    [InlineData("Peek", "QuickLook")]
    public void ExistingSelectionsKeepTheirIdentifiersWhenOpenedAndSavedAgain(string oldId, string nextId)
    {
        File.WriteAllText(SettingsPath, JsonSerializer.Serialize(new
        {
            autoCheckUpdates = false,
            preview = new { mode = oldId }
        }));
        var restored = Open(new BuiltInAdapterCatalog());
        Assert.Equal(oldId, restored.Settings.ViewerId);

        restored.Configure(nextId);

        var restarted = Open(new BuiltInAdapterCatalog());
        Assert.Equal(nextId, restarted.Settings.ViewerId);
        using var saved = JsonDocument.Parse(File.ReadAllText(SettingsPath));
        Assert.Equal(nextId, saved.RootElement.GetProperty("preview").GetProperty("mode").GetString());
        Assert.False(saved.RootElement.GetProperty("autoCheckUpdates").GetBoolean());
    }

    private PreviewIntegration Open(BuiltInAdapterCatalog catalog)
    {
        var settings = new SettingsService(new JsonSettingsStore(SettingsPath, catalog.Previews.AvailableViewers));
        Assert.Null(settings.Load().Error);
        return new PreviewIntegration(settings, catalog.Previews);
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
