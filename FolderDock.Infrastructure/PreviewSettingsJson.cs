using System.Text.Json;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal sealed class PreviewSettingsJson(IEnumerable<PreviewViewer> availableViewers)
{
    private readonly HashSet<string> _viewerIds = availableViewers.Select(viewer => viewer.Id)
        .ToHashSet(StringComparer.Ordinal);

    public PreviewSettings? Read(JsonElement? element)
    {
        if (element is not { ValueKind: JsonValueKind.Object } value) return null;
        var id = ReadString(value, "mode");
        if (id is null || id == PreviewSettings.DisabledId) return null;
        if (id != PreviewSettings.ExecutableId)
            return _viewerIds.Contains(id) ? new PreviewSettings(id) : null;

        var path = ReadString(value, "path");
        return PreviewExecutablePath.IsValid(path)
            ? new PreviewSettings(id, path, ReadString(value, "name"))
            : null;
    }

    public static JsonElement? Write(PreviewSettings? preview)
    {
        if (preview is null || preview.ViewerId == PreviewSettings.DisabledId) return null;
        return JsonSerializer.SerializeToElement(new { mode = preview.ViewerId, path = preview.Path, name = preview.Name });
    }

    private static string? ReadString(JsonElement element, string property) =>
        element.TryGetProperty(property, out var value) && value.ValueKind == JsonValueKind.String
            ? value.GetString() : null;
}
