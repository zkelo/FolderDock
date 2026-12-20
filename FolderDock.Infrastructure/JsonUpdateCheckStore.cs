using System.Text.Json;
using System.Text.Json.Serialization;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class JsonUpdateCheckStore : IUpdateCheckStore
{
    private readonly string _filePath;

    public JsonUpdateCheckStore(string filePath)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(filePath);
        _filePath = Path.GetFullPath(filePath);
    }

    public DateTimeOffset? ReadLastCheckUtc()
    {
        try
        {
            return AtomicJsonFile.Read<Document>(_filePath)?.LastCheckUtc?.ToUniversalTime();
        }
        catch (Exception exception) when (exception is FileNotFoundException or DirectoryNotFoundException or JsonException)
        {
            return null;
        }
        catch (Exception exception) when (AtomicJsonFile.IsStorageFailure(exception))
        {
            throw new SettingsStoreException(exception.Message, exception);
        }
    }

    public void WriteLastCheckUtc(DateTimeOffset checkedAtUtc) =>
        AtomicJsonFile.Write(_filePath, new Document(checkedAtUtc.ToUniversalTime()));

    internal sealed record Document([property: JsonPropertyName("lastCheckUtc")] DateTimeOffset? LastCheckUtc);
}
