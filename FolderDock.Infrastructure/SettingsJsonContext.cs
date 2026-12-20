using System.Text.Json.Serialization;

namespace FolderDock.Infrastructure;

// Generate the metadata for the settings documents before startup.
[JsonSourceGenerationOptions(WriteIndented = true)]
[JsonSerializable(typeof(JsonSettingsStore.SettingsDocument))]
[JsonSerializable(typeof(JsonFolderPreferencesStore.Document), TypeInfoPropertyName = "FolderPreferences")]
[JsonSerializable(typeof(JsonUpdateCheckStore.Document), TypeInfoPropertyName = "UpdateCheck")]
[JsonSerializable(typeof(PreviewSettingsJson.Selection))]
internal sealed partial class SettingsJsonContext : JsonSerializerContext { }
