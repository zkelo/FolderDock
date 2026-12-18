using System;
using System.Diagnostics;
using System.IO;
using System.Net.Http;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.BuiltInPlugins;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Xaml;

namespace FolderDock;

public partial class App : Application
{
    private readonly ActivationQueue _activations;
    private readonly DispatcherQueue _uiQueue;
    private readonly LoginStartupService _loginStartup;
    private readonly string _dataDirectory = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "FolderDock");
    private readonly SettingsService _settings;
    private readonly PreviewIntegration _preview;
    private readonly FolderPreferencesService _folderPreferences;
    // One client for the application's lifetime keeps pooled connections reusable.
    private readonly HttpClient _updateHttp = new() { Timeout = TimeSpan.FromSeconds(30) };
    private readonly UpdateCheckCoordinator _updates;
    private readonly DispatcherQueueTimer _updateTimer;
    private readonly CancellationTokenSource _shutdown = new();
    private CancellationTokenSource? _automaticChecks;
    private UpdateCheckResult? _pendingUpdate;
    private PopupWindow? _popup;
    private ManagerWindow? _manager;
    private bool _startupConfigurationQueued;

    public App(ActivationQueue activations)
    {
        _activations = activations;
        _loginStartup = new LoginStartupService(
            new WindowsLoginStartupStore(Environment.ProcessPath ?? string.Empty));
        var viewers = new BuiltInPreviewCatalog();
        var settingsPath = Path.Combine(_dataDirectory, "settings.json");
        _settings = new SettingsService(new JsonSettingsStore(settingsPath, viewers.AvailableViewers));
        SettingsDiagnostics.Report(_settings.Load().Error);
        var folderStore = new JsonFolderPreferencesStore(Path.Combine(_dataDirectory, "FolderPreferences"));
        _folderPreferences = new FolderPreferencesService(folderStore, () => _settings.Current.DefaultView);
        _preview = new PreviewIntegration(_settings, viewers);
        InitializeComponent();
        _uiQueue = DispatcherQueue.GetForCurrentThread();
        _updates = CreateUpdateChecks();
        _updateTimer = _uiQueue.CreateTimer();
        _updateTimer.IsRepeating = true;
        // Re-evaluate the UTC deadline after sleep or a clock change.
        _updateTimer.Interval = TimeSpan.FromMinutes(5);
        _updateTimer.Tick += OnUpdateTimer;
        _uiQueue.ShutdownStarting += (_, _) => StopUpdateChecks();
    }

    protected override void OnLaunched(LaunchActivatedEventArgs args)
    {
        Route(Environment.CommandLine);
        _activations.Start(arguments => _uiQueue.TryEnqueue(() => Route(arguments)));
        _uiQueue.TryEnqueue(DispatcherQueuePriority.Low, ConfigureUpdateChecks);
    }

    private void Route(string arguments)
    {
        var request = CommandLine.Parse(arguments);
        if (request.Kind == LaunchKind.Background)
        {
            PreparePopup();
            return;
        }

        var folder = request.FolderPath is { } path ? NormalizeFolderPath(path) : null;
        if (folder is not null)
            TogglePopup(folder);
        else
            ShowManager();

        QueueStartupPreparation();
    }

    private static string? NormalizeFolderPath(string folder)
    {
        try
        {
            // Normalize without touching the filesystem. Invalid command-line
            // paths keep the old manager fallback; missing folders reach the
            // popup's asynchronous read and its ordinary error state.
            return Path.GetFullPath(folder);
        }
        catch (Exception ex) when (ex is ArgumentException or NotSupportedException
                                   or IOException or System.Security.SecurityException)
        {
            return null;
        }
    }

    private void QueueStartupPreparation()
    {
        if (_startupConfigurationQueued) return;
        _startupConfigurationQueued = _uiQueue.TryEnqueue(DispatcherQueuePriority.Low, () =>
        {
            ConfigureLoginStartup();
            PreparePopup();
        });
    }

    private void ConfigureLoginStartup()
    {
        var result = _loginStartup.EnsureConfigured();
        if (result is LoginStartupResult.Failure failure)
            Debug.WriteLine($"FolderDock: login startup failed ({failure.Error}): {failure.Details}");
        _manager?.ShowStartupResult(result);
    }

    private void PreparePopup()
    {
        if (_popup is not null) return;
        _popup = CreatePopup();
        _popup.PrepareForFirstShow();
    }

    private PopupWindow CreatePopup()
    {
        var popup = new PopupWindow(
            new FolderLoadSession(new FileSystemFolderSnapshotReader()),
            new FolderSearchSession(new FileSystemFolderSearch()),
            new ShellDragDrop(), new FileSystemFolderChangeSource(), _folderPreferences, _preview);
        popup.Closed += (_, _) => _popup = null;
        return popup;
    }

    private void TogglePopup(string folder)
    {
        if (_popup is not null)
        {
            if (_popup.IsOpenFor(folder))
            {
                _popup.Dismiss();
                return;
            }
            if (_popup.WasJustDismissed(folder))
                return;
        }
        _popup ??= CreatePopup();
        _popup.ShowForFolder(folder);
    }

    private void ShowManager()
    {
        if (_manager is null)
        {
            _manager = CreateManager();
            _manager.Closed += (_, _) => _manager = null;
        }
        _manager.Activate();
    }

    private ManagerWindow CreateManager()
    {
        var pinnedFolders = new PinnedFolderService(
            new WindowsFolderShortcutStore(Path.Combine(_dataDirectory, "Shortcuts"),
                ShortcutFactory.CreateFolderShortcut));
        var manager = new ManagerWindow(_loginStartup, _settings, pinnedFolders, _updates, _preview);
        manager.AutomaticCheckPreferenceChanged += ConfigureUpdateChecks;
        if (_pendingUpdate is { } result)
        {
            _pendingUpdate = null;
            manager.ReceiveAutomaticUpdate(result);
        }
        return manager;
    }

    private UpdateCheckCoordinator CreateUpdateChecks()
    {
        var updates = new UpdateService(
            new GitHubReleaseSource(_updateHttp, AppInfo.Version),
            new DownloadedUpdateInstaller(_updateHttp, new ProcessUpdateInstallerLauncher(),
                Path.GetTempPath()),
            AppInfo.Version,
            RuntimeInformation.ProcessArchitecture == Architecture.Arm64 ? "arm64" : "x64");
        return new UpdateCheckCoordinator(updates,
            new JsonUpdateCheckStore(Path.Combine(_dataDirectory, "update-check.json")), TimeProvider.System, _shutdown.Token);
    }

    private void ConfigureUpdateChecks()
    {
        if (!_settings.Current.AutoCheckUpdates)
        {
            DisableAutomaticChecks();
            return;
        }

        _automaticChecks ??= new CancellationTokenSource();
        _updateTimer.Start();
        _ = CheckForUpdatesIfDueAsync();
    }

    private void OnUpdateTimer(DispatcherQueueTimer sender, object args) => _ = CheckForUpdatesIfDueAsync();

    private async Task CheckForUpdatesIfDueAsync()
    {
        if (_automaticChecks is null) return;
        var token = _automaticChecks.Token;
        var enabled = _settings.Current.AutoCheckUpdates;
        try
        {
            // Keep the first state-file read and the daily write off the dispatcher.
            var result = await Task.Run(() => _updates.CheckIfDueAsync(enabled, token), token);
            if (result is null || token.IsCancellationRequested || !_settings.Current.AutoCheckUpdates) return;
            if (_manager is not null)
                _manager.ReceiveAutomaticUpdate(result);
            else
                _pendingUpdate = result;
        }
        catch (OperationCanceledException) when (token.IsCancellationRequested) { }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: background update check failed: {exception}");
        }
    }

    private void DisableAutomaticChecks()
    {
        _updateTimer.Stop();
        _automaticChecks?.Cancel();
        _automaticChecks?.Dispose();
        _automaticChecks = null;
        _pendingUpdate = null;
    }

    private void StopUpdateChecks()
    {
        DisableAutomaticChecks();
        _updateTimer.Tick -= OnUpdateTimer;
        _shutdown.Cancel();
        _shutdown.Dispose();
        _updateHttp.Dispose();
    }
}
