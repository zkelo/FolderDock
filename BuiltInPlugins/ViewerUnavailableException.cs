using System;

namespace FolderDock.BuiltInPlugins;

internal sealed class ViewerUnavailableException(string viewerName, Exception cause)
    : Exception($"The {viewerName} viewer is unavailable.", cause)
{
    public string ViewerName { get; } = viewerName;
}
