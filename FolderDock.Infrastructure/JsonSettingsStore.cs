using System.Text.Json;
using System.Text.Json.Serialization;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class JsonSettingsStore : ISettingsStore
{
    private readonly string _filePath;

    public JsonSettingsStore(string filePath)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(filePath);
        _filePath = Path.GetFullPath(filePath);
    }

    public AppSettings Read()
    {
        var document = ReadDocument(recoverInvalid: false);
        return new AppSettings(document.AutoCheckUpdates, ReadPreview(document.Preview));
    }

    public void Write(AppSettings settings)
    {
        ArgumentNullException.ThrowIfNull(settings);
        var document = ReadDocument(recoverInvalid: true);
        document.AutoCheckUpdates = settings.AutoCheckUpdates;
        document.Preview = settings.Preview is { Mode: not PreviewMode.Disabled } preview
            ? JsonSerializer.SerializeToElement(new { mode = preview.Mode.ToString(), path = preview.Path, name = preview.Name })
            : null;
        AtomicJsonFile.Write(_filePath, document);
    }

    private static PreviewSettings? ReadPreview(JsonElement? element)
    {
        if (element is not { ValueKind: JsonValueKind.Object } value) return null;
        var modeName = ReadString(value, "mode");
        // Accept only a canonical enum name. TryParse alone also accepts
        // integers and comma-separated combinations of otherwise valid names.
        if (!Enum.TryParse<PreviewMode>(modeName, out var mode) || !Enum.IsDefined(mode) ||
            mode.ToString() != modeName || mode == PreviewMode.Disabled)
            return null;
        if (mode != PreviewMode.Executable) return new PreviewSettings(mode);

        var path = ReadString(value, "path");
        if (string.IsNullOrWhiteSpace(path) || path.Contains('\0') || !Path.IsPathFullyQualified(path) ||
            !string.Equals(Path.GetExtension(path), ".exe", StringComparison.OrdinalIgnoreCase))
            return null;
        return new PreviewSettings(mode, path, ReadString(value, "name"));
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

        [JsonPropertyName("preview")]
        [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public JsonElement? Preview { get; set; }

        [JsonExtensionData]
        public Dictionary<string, JsonElement>? OtherPreferences { get; set; }
    }
}
