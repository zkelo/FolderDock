namespace FolderDock.Core;

public enum PreviewFailure { NotConfigured, FileMissing, QuickLookUnavailable, PeekUnavailable }

public sealed class PreviewException(PreviewFailure reason, Exception? cause = null)
    : Exception(reason.ToString(), cause)
{
    public PreviewFailure Reason { get; } = reason;
}
