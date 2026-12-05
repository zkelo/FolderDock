using System;
using System.IO;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Windows.Storage.Pickers;
using WinRT.Interop;

namespace FolderDock;

public sealed partial class ManagerWindow
{
    private void RefreshPreviewSetting()
    {
        var settings = _preview.Settings;
        var path = settings.Path;
        PreviewChoiceText.Text = settings.Mode switch
        {
            PreviewMode.QuickLook => QuickLookOption.Text,
            PreviewMode.Peek => PeekOption.Text,
            PreviewMode.Executable or PreviewMode.Manifest =>
                settings.Name ?? Path.GetFileName(path) ?? Loc.Get("Preview_ConfigMissing"),
            _ => PreviewOff.Text
        };
        PreviewPath.Text = path ?? string.Empty;
        PreviewPath.Visibility = string.IsNullOrEmpty(path) ? Visibility.Collapsed : Visibility.Visible;
        ToolTipService.SetToolTip(PreviewPath, path);
        TestPreview.IsEnabled = settings.Mode != PreviewMode.Disabled;
    }

    private async void OnChoosePreview(object sender, RoutedEventArgs e)
    {
        if (sender is MenuFlyoutItem { Tag: string tag } && Enum.TryParse<PreviewMode>(tag, out var mode))
            await RunPreviewActionAsync(() => ConfigurePreviewAsync(mode));
    }

    private async Task ConfigurePreviewAsync(PreviewMode mode)
    {
        string? path = null;
        if (mode is PreviewMode.Executable or PreviewMode.Manifest)
        {
            path = await PickPreviewFileAsync(mode == PreviewMode.Executable ? ".exe" : ".json");
            if (_isClosed || path is null) return;
        }
        _preview.Configure(mode, path);
    }

    private async void OnTestPreview(object sender, RoutedEventArgs e) =>
        await RunPreviewActionAsync(TestPreviewAsync);

    private async Task TestPreviewAsync()
    {
        var path = await PickPreviewFileAsync("*");
        if (!_isClosed && path is not null)
            await _preview.ShowAsync(path);
    }

    private async Task<string?> PickPreviewFileAsync(string filter)
    {
        var picker = new FileOpenPicker();
        picker.FileTypeFilter.Add(filter);
        InitializeWithWindow.Initialize(picker, WindowNative.GetWindowHandle(this));
        var file = await picker.PickSingleFileAsync();
        return file?.Path;
    }

    private async Task RunPreviewActionAsync(Func<Task> action)
    {
        if (_isClosed || !PreviewSelector.IsEnabled) return;
        PreviewSelector.IsEnabled = false;
        TestPreview.IsEnabled = false;
        try
        {
            await action();
        }
        catch (Exception error)
        {
            if (!_isClosed)
                await ShowDialogAsync(Loc.Get("Preview_ErrorTitle"), PreviewErrors.Format(error));
        }
        finally
        {
            if (!_isClosed)
            {
                PreviewSelector.IsEnabled = true;
                RefreshPreviewSetting();
            }
        }
    }
}
