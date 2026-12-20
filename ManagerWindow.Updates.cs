using System;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

public sealed partial class ManagerWindow
{
    internal event Action? AutomaticInstallPreferenceChanged;
    private UpdateCheckResult? _pendingUpdate;
    private UpdateCheckResult? _lastPresentedUpdate;

    private void OnManagerLoaded(object sender, RoutedEventArgs args)
    {
        ManagerRoot.Loaded -= OnManagerLoaded;
        if (_pendingUpdate is { } result)
        {
            _pendingUpdate = null;
            ReceiveAutomaticUpdate(result);
        }
    }

    internal void ReceiveAutomaticUpdate(UpdateCheckResult result)
    {
        if (_isClosed || _updateCheckRunning ||
            ReferenceEquals(result, _lastPresentedUpdate)) return;
        // A release can be ready before the manager has a XamlRoot to host its dialog.
        if (!ManagerRoot.IsLoaded)
        {
            _pendingUpdate = result;
            return;
        }
        _ = PresentUpdateAsync(result);
    }

    private async void OnCheckUpdates(object sender, RoutedEventArgs e) =>
        await PresentUpdateAsync(null);

    private async Task PresentUpdateAsync(UpdateCheckResult? automaticResult)
    {
        if (_isClosed || _updateCheckRunning) return;
        var cancellationToken = _lifetimeToken;
        _updateCheckRunning = true;
        CheckUpdatesButton.IsEnabled = false;
        try
        {
            if (automaticResult is null) ShowUpdateStatus(Loc.Get("Update_Checking"));
            var result = automaticResult ?? await _updates.CheckManuallyAsync(cancellationToken);
            _lastPresentedUpdate = result;
            await ShowUpdateCheckResultAsync(result, automaticResult is not null, cancellationToken);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            // Closing the manager abandons this window's request and any offer.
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
                ShowUpdateStatus(Loc.Format("Update_UpToDateStatus", AppInfo.DisplayVersion));
                if (!silentWhenUpToDate)
                    await ShowDialogAsync(Loc.Get("Update_CheckTitle"),
                        Loc.Format("Update_UpToDateDialog", AppInfo.DisplayVersion));
                break;

            case UpdateCheckResult.Installing:
                ShowUpdateStatus(Loc.Get("Update_Installing"));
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
            Content = Loc.Format("Update_DialogBody", update.LatestVersion, AppInfo.DisplayVersion),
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
