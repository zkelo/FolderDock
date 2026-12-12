using System;
using System.Diagnostics;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI;
using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Windows.UI.ViewManagement;
using WinRT.Interop;

namespace FolderDock;

public sealed partial class ManagerWindow : Window
{
    private const int DefaultWidth = 720;
    private const int DefaultHeight = 620;

    private readonly SettingsService _settings;
    private readonly PinnedFolderService _pinnedFolders;
    private readonly UpdateCheckCoordinator _updates;
    private readonly PreviewIntegration _preview;
    private readonly UISettings _uiSettings = new();
    private readonly LoginStartupService _loginStartup;
    private readonly CancellationTokenSource _lifetimeCancellation = new();
    private readonly CancellationToken _lifetimeToken;
    private readonly SemaphoreSlim _dialogGate = new(1, 1);
    private ContentDialog? _activeDialog;
    private bool _updateCheckRunning;
    private bool _isClosed;
    private bool _refreshingStartup;

    public ManagerWindow(LoginStartupService loginStartup, SettingsService settings,
        PinnedFolderService pinnedFolders, UpdateCheckCoordinator updates, PreviewIntegration preview)
    {
        ArgumentNullException.ThrowIfNull(loginStartup);
        ArgumentNullException.ThrowIfNull(settings);
        ArgumentNullException.ThrowIfNull(pinnedFolders);
        ArgumentNullException.ThrowIfNull(updates);
        ArgumentNullException.ThrowIfNull(preview);
        _loginStartup = loginStartup;
        _settings = settings;
        _pinnedFolders = pinnedFolders;
        _updates = updates;
        _preview = preview;
        _lifetimeToken = _lifetimeCancellation.Token;
        InitializeComponent();
        Closed += OnClosed;
        // Настоящий desktop acrylic: Windows управляет размытием, темой,
        // активацией и непрозрачным фоном при отключённой прозрачности.
        SystemBackdrop = new DesktopAcrylicBackdrop();
        InitializeTitleBar();
        WindowAumid.Apply(WindowNative.GetWindowHandle(this), WindowAumid.AppId);
        SetAppIcon();
        ApplyAppInfo();
        InitializePreviewOptions();
        ApplySettings();
        PinsList.ItemsSource = _pins;
        AppWindow.Resize(new Windows.Graphics.SizeInt32(DefaultWidth, DefaultHeight));
        Activated += OnActivated;

        ManagerRoot.Loaded += OnManagerLoaded;
    }

    private void InitializeTitleBar()
    {
        if (!AppWindowTitleBar.IsCustomizationSupported())
        {
            TitleBarDragRegion.Visibility = Visibility.Collapsed;
            return;
        }

        ExtendsContentIntoTitleBar = true;
        SetTitleBar(TitleBarDragRegion);
        ManagerRoot.Loaded += OnTitleBarLoaded;
        ManagerRoot.ActualThemeChanged += OnTitleBarThemeChanged;
        _uiSettings.ColorValuesChanged += OnSystemColorsChanged;
        UpdateTitleBarColors();
    }

    private void OnTitleBarLoaded(object sender, RoutedEventArgs e) => UpdateTitleBarColors();

    private void OnTitleBarThemeChanged(FrameworkElement sender, object args) => UpdateTitleBarColors();

    private void OnSystemColorsChanged(UISettings sender, object args)
    {
        // Событие Windows приходит с фонового потока, в том числе при смене
        // контрастной темы. Цвета читаем заново только в очереди окна.
        DispatcherQueue.TryEnqueue(UpdateTitleBarColors);
    }

    private void UpdateTitleBarColors()
    {
        if (_isClosed) return;
        var titleBar = AppWindow.TitleBar;
        var foreground = _uiSettings.GetColorValue(UIColorType.Foreground);
        titleBar.ButtonForegroundColor = foreground;
        titleBar.ButtonHoverForegroundColor = foreground;
        titleBar.ButtonPressedForegroundColor = foreground;
        titleBar.ButtonInactiveForegroundColor = _uiSettings.UIElementColor(UIElementType.GrayText);
        titleBar.ButtonBackgroundColor = Colors.Transparent;
        titleBar.ButtonInactiveBackgroundColor = Colors.Transparent;
        // Hover/pressed backgrounds and the close button retain native behavior.
    }

    private void OnClosed(object sender, WindowEventArgs args)
    {
        _isClosed = true;
        Activated -= OnActivated;
        ManagerRoot.Loaded -= OnManagerLoaded;
        _uiSettings.ColorValuesChanged -= OnSystemColorsChanged;
        ManagerRoot.Loaded -= OnTitleBarLoaded;
        ManagerRoot.ActualThemeChanged -= OnTitleBarThemeChanged;
        Closed -= OnClosed;
        try
        {
            _lifetimeCancellation.Cancel();
        }
        finally
        {
            // Async operations retain the captured token, never this source.
            _lifetimeCancellation.Dispose();
        }
        try
        {
            _activeDialog?.Hide();
        }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: closing dialog failed: {exception}");
        }
    }

    private void ApplySettings()
    {
        // Checked/Unchecked подписаны в XAML и сработают на этой установке,
        // но запишут то же самое значение — безвредно
        AutoUpdateCheck.IsChecked = _settings.Current.AutoCheckUpdates;
        RefreshPreviewSetting();
        ToolTipService.SetToolTip(StartAtLoginCheck, Loc.Get("Startup_Help"));
        RefreshStartupSetting();
    }

    private void RefreshStartupSetting() => RenderStartupResult(_loginStartup.GetStatus());

    public void ShowStartupResult(LoginStartupResult result)
    {
        if (_isClosed) return;
        // A failed write can partially succeed. Query the actual registration
        // before showing that operation's error, without storing a global error.
        if (result is LoginStartupResult.Failure)
            RefreshStartupSetting();
        RenderStartupResult(result);
    }

    private void RenderStartupResult(LoginStartupResult result)
    {
        if (result is LoginStartupResult.Success status)
        {
            _refreshingStartup = true;
            try
            {
                StartAtLoginCheck.IsChecked = status.IsRegistered;
            }
            finally
            {
                _refreshingStartup = false;
            }
            StartupStatusText.Visibility = Visibility.Collapsed;
            ToolTipService.SetToolTip(StartupStatusText, null);
        }
        else if (result is LoginStartupResult.Failure failure)
        {
            StartupStatusText.Text = Loc.Get("Startup_StatusFailed");
            StartupStatusText.Visibility = Visibility.Visible;
            ToolTipService.SetToolTip(StartupStatusText, failure.Details);
        }
    }

    private async void OnStartAtLoginToggled(object sender, RoutedEventArgs e)
    {
        if (_isClosed || _refreshingStartup) return;
        var enabled = StartAtLoginCheck.IsChecked == true;
        var result = _loginStartup.SetEnabled(enabled);
        ShowStartupResult(result);
        if (result is LoginStartupResult.Failure failure)
            await ShowDialogAsync(Loc.Get("Startup_ErrorTitle"),
                Loc.Format("Startup_ErrorBody", failure.Details));
    }

    private void OnAutoUpdateToggled(object sender, RoutedEventArgs e)
    {
        if (_isClosed) return;
        var enabled = AutoUpdateCheck.IsChecked == true;
        var changed = enabled != _settings.Current.AutoCheckUpdates;
        SettingsDiagnostics.Report(_settings.SetAutoCheckUpdates(enabled).Error);
        if (changed) AutomaticCheckPreferenceChanged?.Invoke();
    }

    private void ApplyAppInfo()
    {
        // Заголовок: имя + версия (из трёх пунктов футера — только версия)
        Title = $"FolderDock {AppInfo.Version}";

        VersionText.Text = $"v{AppInfo.Version}";
        var stamp = AppInfo.BuildStampText;
        if (stamp.Length > 0)
        {
            BuildStampText.Text = Loc.Format("Build_Label", stamp);
        }
        else
        {
            // Локальная сборка без метаданных — не показываем пустой сегмент
            BuildStampText.Visibility = Visibility.Collapsed;
            BuildStampSeparator.Visibility = Visibility.Collapsed;
        }
        ToolTipService.SetToolTip(RepositoryLink, AppInfo.RepositoryUrl);
        RepositoryLink.Click += (_, _) => Shell.Open(AppInfo.RepositoryUrl);
    }

    private void SetAppIcon()
    {
        try
        {
            // Иконка заголовка/панели задач: .ico лежит рядом с exe (Content copy)
            var ico = Path.Combine(AppContext.BaseDirectory, "Assets", "FolderDock.ico");
            if (File.Exists(ico)) AppWindow.SetIcon(ico);
        }
        catch
        {
            // Иконка — украшение; окно полноценно работает и без неё
        }
    }

    private void OnActivated(object sender, WindowActivatedEventArgs e)
    {
        if (_isClosed) return;
        TitleBarText.Opacity = e.WindowActivationState == WindowActivationState.Deactivated ? 0.6 : 1;
        // Актуализируем список при каждом возврате к окну:
        // ярлыки и папки могли удалить, пока менеджер был в фоне
        if (e.WindowActivationState != WindowActivationState.Deactivated)
        {
            RefreshStartupSetting();
            _ = RefreshShortcutsAsync();
        }
    }

    private async Task ShowDialogAsync(string title, string message)
    {
        if (_isClosed) return;
        var dialog = new ContentDialog
        {
            Title = title,
            Content = message,
            CloseButtonText = "OK",
            XamlRoot = Content.XamlRoot
        };
        await ShowDialogAsync(dialog);
    }

    private async Task<ContentDialogResult> ShowDialogAsync(ContentDialog dialog)
    {
        if (_isClosed) return ContentDialogResult.None;
        try
        {
            await _dialogGate.WaitAsync(_lifetimeToken);
        }
        catch (OperationCanceledException) when (_isClosed)
        {
            return ContentDialogResult.None;
        }

        try
        {
            if (_isClosed) return ContentDialogResult.None;
            _activeDialog = dialog;
            var result = await dialog.ShowAsync();
            return _isClosed ? ContentDialogResult.None : result;
        }
        catch (Exception) when (_isClosed)
        {
            // Destroying a window can cancel or invalidate its native dialog.
            return ContentDialogResult.None;
        }
        finally
        {
            _activeDialog = null;
            _dialogGate.Release();
        }
    }
}
