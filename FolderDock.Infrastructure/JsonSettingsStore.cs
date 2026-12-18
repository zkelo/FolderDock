using System.Text.Json;
using System.Text.Json.Serialization;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class JsonSettingsStore : ISettingsStore
{
    private readonly string _filePath;
    private readonly HashSet<string> _viewerIds;

    public JsonSettingsStore(string filePath, IEnumerable<PreviewViewer> availableViewers)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(filePath);
        _filePath = Path.GetFullPath(filePath);
        _viewerIds = availableViewers.Select(viewer => viewer.Id).ToHashSet(StringComparer.Ordinal);
    }

    public AppSettings Read()
    {
        var document = ReadDocument(recoverInvalid: false);
        var defaultView = document.DefaultView is { ValueKind: JsonValueKind.String } view && view.GetString() == "list"
            ? FolderViewMode.List : FolderViewMode.Grid;
        return new AppSettings(document.AutoCheckUpdates, ReadPreview(document.Preview), defaultView);
    }

    public void Write(AppSettings settings)
    {
        ArgumentNullException.ThrowIfNull(settings);
        var document = ReadDocument(recoverInvalid: true);
        document.AutoCheckUpdates = settings.AutoCheckUpdates;
        document.DefaultView = settings.DefaultView == FolderViewMode.List
            ? JsonSerializer.SerializeToElement("list") : null;
        document.Preview = settings.Preview is { ViewerId: not PreviewSettings.DisabledId } preview
            ? JsonSerializer.SerializeToElement(new { mode = preview.ViewerId, path = preview.Path, name = preview.Name })
            : null;
        AtomicJsonFile.Write(_filePath, document);
    }

    private PreviewSettings? ReadPreview(JsonElement? element)
    {
        if (element is not { ValueKind: JsonValueKind.Object } value) return null;
        var id = ReadString(value, "mode");
        if (id is null || id == PreviewSettings.DisabledId) return null;
        if (id != PreviewSettings.ExecutableId)
            return _viewerIds.Contains(id) ? new PreviewSettings(id) : null;

        var path = ReadString(value, "path");
        if (string.IsNullOrWhiteSpace(path) || path.Contains('\0') || !Path.IsPathFullyQualified(path) ||
            !string.Equals(Path.GetExtension(path), ".exe", StringComparison.OrdinalIgnoreCase))
            return null;
        return new PreviewSettings(id, path, ReadString(value, "name"));
    }

    private static string? ReadString(JsonElement element, string property) =>
        element.TryGetProperty(property, out var value) && value.ValueKind == JsonValueKind.String
            ? value.GetString() : null;

    private SettingsDocument ReadDocument(bool recoverInvalid)
    {
        try
        {
            return AtomicJsonFile.Read<SettingsDocument>(_filePath) ?? new SettingsDocument();
        }
        catch (Exception exception) when (exception is FileNotFoundException or DirectoryNotFoundException)
        {
            return new SettingsDocument();
        }
        catch (JsonException) when (recoverInvalid)
        {
            // An explicit global settings change repairs an unreadable JSON document.
            return new SettingsDocument();
        }
        catch (Exception exception) when (exception is JsonException || AtomicJsonFile.IsStorageFailure(exception))
        {
            throw new SettingsStoreException(exception.Message, exception);
        }
    }

    private sealed class SettingsDocument
    {
        public SettingsDocument() { }

        [JsonPropertyName("autoCheckUpdates")]
        public bool AutoCheckUpdates { get; set; } = true;

        [JsonPropertyName("defaultView")]
        [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public JsonElement? DefaultView { get; set; }

        [JsonPropertyName("preview")]
        [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public JsonElement? Preview { get; set; }

        [JsonExtensionData]
        public Dictionary<string, JsonElement>? OtherPreferences { get; set; }
    }
}
