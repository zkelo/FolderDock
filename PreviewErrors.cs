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
        ViewerUnavailableException unavailable => Loc.Format("Preview_ViewerUnavailable", unavailable.ViewerName),
        SettingsStoreException => Loc.Format("Preview_SaveFailed", error.Message),
        _ => Loc.Format("Preview_FailureDetails", error.Message)
    };
}
