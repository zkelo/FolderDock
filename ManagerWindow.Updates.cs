using System;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

public sealed partial class ManagerWindow
{
    private async void OnManagerLoaded(object sender, RoutedEventArgs args)
    {
        ManagerRoot.Loaded -= OnManagerLoaded;
        // An available update can immediately open a dialog. Its XamlRoot must be ready.
        if (_settings.Current.AutoCheckUpdates)
            await CheckForUpdatesAsync(silentWhenUpToDate: true);
    }

    private async void OnCheckUpdates(object sender, RoutedEventArgs e) =>
        await CheckForUpdatesAsync(silentWhenUpToDate: false);

    private async Task CheckForUpdatesAsync(bool silentWhenUpToDate)
    {
        if (_isClosed || _updateCheckRunning) return;
        var cancellationToken = _lifetimeToken;
        _updateCheckRunning = true;
        CheckUpdatesButton.IsEnabled = false;
        ShowUpdateStatus(Loc.Get("Update_Checking"));
        try
        {
            var result = await _updates.CheckAsync(cancellationToken);
            await ShowUpdateCheckResultAsync(result, silentWhenUpToDate, cancellationToken);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            // Closing the manager abandons its update workflow.
        }
        finally
        {
            _updateCheckRunning = false;
            if (!_isClosed) CheckUpdatesButton.IsEnabled = true;
        }
    }

    private async Task ShowUpdateCheckResultAsync(UpdateCheckResult result,
        bool silentWhenUpToDate, CancellationToken cancellationToken)
    {
        if (_isClosed) return;

        switch (result)
        {
            case UpdateCheckResult.Failure failure:
                var message = UpdateCheckMessages.Format(failure);
                ShowUpdateStatus(message);
                if (!silentWhenUpToDate)
                    await ShowDialogAsync(Loc.Get("Update_CheckTitle"), message);
                break;

            case UpdateCheckResult.UpToDate:
                ShowUpdateStatus(Loc.Format("Update_UpToDateStatus", AppInfo.Version));
                if (!silentWhenUpToDate)
                    await ShowDialogAsync(Loc.Get("Update_CheckTitle"),
                        Loc.Format("Update_UpToDateDialog", AppInfo.Version));
                break;

            case UpdateCheckResult.Available available:
                ShowUpdateStatus(Loc.Format("Update_AvailableStatus", available.LatestVersion));
                await OfferUpdateAsync(available, cancellationToken);
                break;
        }
    }

    private async Task OfferUpdateAsync(UpdateCheckResult.Available update,
        CancellationToken cancellationToken)
    {
        if (_isClosed) return;
        var dialog = new ContentDialog
        {
            Title = Loc.Get("Update_DialogTitle"),
            Content = Loc.Format("Update_DialogBody", update.LatestVersion, AppInfo.Version),
            PrimaryButtonText = Loc.Get("Update_Now"),
            CloseButtonText = Loc.Get("Update_Later"),
            DefaultButton = ContentDialogButton.Primary,
            XamlRoot = Content.XamlRoot
        };
        var choice = await ShowDialogAsync(dialog);
        if (_isClosed || cancellationToken.IsCancellationRequested || choice != ContentDialogResult.Primary)
            return;

        ShowUpdateStatus(Loc.Format("Update_Downloading", update.LatestVersion));
        try
        {
            await _updates.InstallAsync(update, cancellationToken);
            if (_isClosed) return;
            ShowUpdateStatus(Loc.Get("Update_Installing"));
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            // A cancelled download must not start the installer or show an error.
        }
        catch (Exception ex)
        {
            if (_isClosed) return;
            ShowUpdateStatus(Loc.Get("Update_DownloadFailed"));
            await ShowDialogAsync(Loc.Get("Update_ErrorTitle"), ex.Message);
        }
    }

    private void ShowUpdateStatus(string text)
    {
        if (_isClosed) return;
        UpdateStatusText.Text = text;
        UpdateStatusText.Visibility = Visibility.Visible;
    }
}
