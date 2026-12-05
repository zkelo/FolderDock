using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

public static class BuiltInPreviewCatalog
{
    public static byte[] ReadManifest(PreviewMode mode)
    {
        var resource = mode switch
        {
            PreviewMode.QuickLook => "QuickLook.adapter.json",
            PreviewMode.Peek => "Peek.adapter.json",
            _ => throw new ArgumentOutOfRangeException(nameof(mode))
        };
        using var source = typeof(BuiltInPreviewCatalog).Assembly.GetManifestResourceStream(resource)
            ?? throw new InvalidOperationException($"Missing built-in adapter description {resource}.");
        using var copy = new MemoryStream();
        source.CopyTo(copy);
        return copy.ToArray();
    }
}
