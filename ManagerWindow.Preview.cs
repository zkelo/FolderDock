using System;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;
using Microsoft.Windows.Storage.Pickers;

namespace FolderDock;

public sealed partial class ManagerWindow
{
    private void InitializePreviewOptions()
    {
        var index = PreviewMenu.Items.IndexOf(PreviewOff) + 1;
        foreach (var viewer in _preview.AvailableViewers)
        {
            var item = new MenuFlyoutItem { Text = Loc.Format("Preview_PluginName", viewer.Name), Tag = viewer.Id };
            AutomationProperties.SetAutomationId(item, $"{viewer.Id}Option");
            item.Click += OnChoosePreview;
            PreviewMenu.Items.Insert(index++, item);
        }
        var help = Loc.Get("Preview_Help");
        ToolTipService.SetToolTip(PreviewSelector, help);
        AutomationProperties.SetHelpText(PreviewSelector, help);
    }

    private void RefreshPreviewSetting()
    {
        var settings = _preview.Settings;
        var path = settings.Path;
        PreviewChoiceText.Text = settings.ViewerId switch
        {
            PreviewSettings.ExecutableId =>
                settings.Name ?? Path.GetFileName(path) ?? Loc.Get("Preview_ConfigMissing"),
            _ => PreviewMenu.Items.OfType<MenuFlyoutItem>()
                .FirstOrDefault(item => Equals(item.Tag, settings.ViewerId))?.Text ?? PreviewOff.Text
        };
        AutomationProperties.SetItemStatus(PreviewSelector, PreviewChoiceText.Text);
        PreviewPath.Text = path ?? string.Empty;
        PreviewPath.Visibility = string.IsNullOrEmpty(path) ? Visibility.Collapsed : Visibility.Visible;
        ToolTipService.SetToolTip(PreviewPath, path);
        TestPreview.IsEnabled = settings.ViewerId != PreviewSettings.DisabledId;
    }

    private async void OnChoosePreview(object sender, RoutedEventArgs e)
    {
        if (sender is MenuFlyoutItem { Tag: string viewerId })
            await RunPreviewActionAsync(() => ConfigurePreviewAsync(viewerId));
    }

    private async Task ConfigurePreviewAsync(string viewerId)
    {
        string? path = null;
        if (viewerId == PreviewSettings.ExecutableId)
        {
            path = await PickPreviewFileAsync(".exe");
            if (_isClosed || path is null) return;
        }
        _preview.Configure(viewerId, path);
    }

    private async void OnTestPreview(object sender, RoutedEventArgs e) =>
        await RunPreviewActionAsync(TestPreviewAsync);

    private async Task TestPreviewAsync()
    {
        var path = await PickPreviewFileAsync();
        if (!_isClosed && path is not null)
            await _preview.ShowAsync(path);
    }

    private async Task<string?> PickPreviewFileAsync(string? filter = null)
    {
        var picker = new FileOpenPicker(AppWindow.Id);
        if (filter is not null) picker.FileTypeFilter.Add(filter);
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
