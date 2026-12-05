using System;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

internal static class PreviewErrors
{
    public static string Format(Exception error) => error switch
    {
        PreviewException { Reason: PreviewFailure.NotConfigured } => Loc.Get("Preview_ConfigMissing"),
        PreviewException { Reason: PreviewFailure.FileMissing } => Loc.Get("Preview_FileMissing"),
        PreviewException { Reason: PreviewFailure.QuickLookUnavailable } => Loc.Get("Preview_UnavailableQuickLook"),
        PreviewException { Reason: PreviewFailure.PeekUnavailable } => Loc.Get("Preview_UnavailablePeek"),
        SettingsStoreException => Loc.Format("Preview_SaveFailed", error.Message),
        _ => Loc.Format("Preview_FailureDetails", error.Message)
    };

    public static async Task ShowAsync(XamlRoot root, Exception error)
    {
        var dialog = new ContentDialog
        {
            XamlRoot = root,
            Title = Loc.Get("Preview_ErrorTitle"),
            Content = Format(error),
            CloseButtonText = "OK"
        };
        await dialog.ShowAsync();
    }
}
