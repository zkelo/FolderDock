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
        return new AppSettings(
            document.AutoInstallUpdates,
            ReadPreview(document.Preview),
            FolderViewJson.ReadDefault(document.DefaultView));
    }

    public void Write(AppSettings settings)
    {
        ArgumentNullException.ThrowIfNull(settings);
        var document = ReadDocument(recoverInvalid: true);
        // The retired check preference was never consent to install updates.
        document.OtherPreferences?.Remove("autoCheckUpdates");
        document.AutoInstallUpdates = settings.AutoInstallUpdates;
        document.DefaultView = FolderViewJson.WriteDefault(settings.DefaultView);
        document.Preview = WritePreview(settings.Preview);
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

    private static JsonElement? WritePreview(PreviewSettings? preview)
    {
        if (preview is null || preview.ViewerId == PreviewSettings.DisabledId) return null;
        return JsonSerializer.SerializeToElement(new { mode = preview.ViewerId, path = preview.Path, name = preview.Name });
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

        [JsonPropertyName("autoInstallUpdates")]
        public bool AutoInstallUpdates { get; set; }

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
