using System.Text.Json;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal static class FolderViewJson
{
    private const string Grid = "grid";
    private const string List = "list";

    public static FolderViewMode ReadDefault(JsonElement? element)
    {
        var name = element is { ValueKind: JsonValueKind.String } value ? value.GetString() : null;
        return Parse(name) ?? AppSettings.InitialFolderView;
    }

    public static JsonElement? WriteDefault(FolderViewMode view) =>
        view == AppSettings.InitialFolderView ? null : JsonSerializer.SerializeToElement(Format(view));

    public static FolderViewMode? ReadOverride(string? name)
    {
        if (name is null) return null;
        return Parse(name) ?? throw new JsonException($"Unknown folder view '{name}'.");
    }

    public static string? WriteOverride(FolderViewMode? view) =>
        view is { } selected ? Format(selected) : null;

    private static FolderViewMode? Parse(string? name) => name switch
    {
        Grid => FolderViewMode.Grid,
        List => FolderViewMode.List,
        _ => null
    };

    private static string Format(FolderViewMode view) => view switch
    {
        FolderViewMode.Grid => Grid,
        FolderViewMode.List => List,
        _ => throw new ArgumentOutOfRangeException(nameof(view), view, null)
    };
}
