using System;
using FolderDock.BuiltInPlugins;
using FolderDock.Core;

namespace FolderDock;

internal static class PreviewErrors
{
    public static string Format(Exception error) => error switch
    {
        PreviewException { Reason: PreviewFailure.NotConfigured } => Loc.Get("Preview_ConfigMissing"),
        PreviewException { Reason: PreviewFailure.FileMissing } => Loc.Get("Preview_FileMissing"),
        ViewerUnavailableException unavailable => FormatUnavailable(unavailable),
        SettingsStoreException => Loc.Format("Settings_SaveFailed", error.Message),
        _ => Loc.Format("Preview_FailureDetails", error.Message)
    };

    private static string FormatUnavailable(ViewerUnavailableException unavailable)
    {
        var cause = unavailable.InnerException ?? unavailable;
        var details = $"{cause.GetType().Name} (0x{cause.HResult:X8}): {cause.Message}";
        return Loc.Format("Preview_ViewerUnavailable", unavailable.ViewerName, details);
    }
}
