using System.Text.Json;
using System.Text.Json.Serialization;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class JsonSettingsStore : ISettingsStore
{
    private readonly string _filePath;
    private readonly PreviewSettingsJson _previewJson;

    public JsonSettingsStore(string filePath, IEnumerable<PreviewViewer> availableViewers)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(filePath);
        _filePath = Path.GetFullPath(filePath);
        _previewJson = new PreviewSettingsJson(availableViewers);
    }

    public AppSettings Read()
    {
        var document = ReadDocument(recoverInvalid: false);
        return new AppSettings(
            document.AutoInstallUpdates,
            _previewJson.Read(document.Preview),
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
        document.Preview = PreviewSettingsJson.Write(settings.Preview);
        AtomicJsonFile.Write(_filePath, document);
    }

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

    internal sealed class SettingsDocument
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
