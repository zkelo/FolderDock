using System.Diagnostics;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace FolderDock.Infrastructure;

public sealed class PreviewAdapter
{
    private const string FileArgument = "{file}";
    private static readonly JsonSerializerOptions ManifestOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow
    };

    private readonly string _workingDirectory;
    private readonly string[] _arguments;

    private PreviewAdapter(string name, string programPath, string workingDirectory, string[] arguments)
    {
        Name = name;
        ProgramPath = programPath;
        _workingDirectory = workingDirectory;
        _arguments = arguments;
    }

    public string Name { get; }
    public string ProgramPath { get; }

    public static PreviewAdapter FromExecutable(string absoluteExePath)
    {
        var programPath = RequireExecutable(RequireAbsolutePath(absoluteExePath));
        return new PreviewAdapter(Path.GetFileNameWithoutExtension(programPath), programPath,
            Path.GetDirectoryName(programPath)!, [FileArgument]);
    }

    public static PreviewAdapter FromManifest(string absoluteManifestPath)
    {
        var path = RequireAbsolutePath(absoluteManifestPath);
        using var stream = File.OpenRead(path);
        Manifest? manifest;
        try
        {
            manifest = JsonSerializer.Deserialize<Manifest>(stream, ManifestOptions);
        }
        catch (JsonException ex)
        {
            throw new FormatException($"Invalid preview plugin manifest: {ex.Message}", ex);
        }

        if (manifest?.Version != 1)
            throw new FormatException("The preview plugin manifest must specify version 1.");
        if (string.IsNullOrWhiteSpace(manifest.Name))
            throw new FormatException("The preview plugin manifest must specify a name.");
        if (string.IsNullOrWhiteSpace(manifest.Program) || manifest.Program.Contains(FileArgument, StringComparison.Ordinal))
            throw new FormatException("The preview plugin manifest must specify a fixed executable in 'program'.");

        var directory = Path.GetDirectoryName(path)!;
        var programPath = RequireExecutable(ResolveProgram(manifest.Program, directory));
        var arguments = ValidateArguments(manifest.Arguments);
        return new PreviewAdapter(manifest.Name.Trim(), programPath, directory, arguments);
    }

    internal ProcessStartInfo CreateStartInfo(string file)
    {
        var path = RequireAbsolutePath(file);
        if (!File.Exists(path))
            throw new FileNotFoundException("The file to preview is no longer available.", path);

        var startInfo = new ProcessStartInfo(ProgramPath)
        {
            UseShellExecute = false,
            WorkingDirectory = _workingDirectory
        };
        foreach (var argument in _arguments)
            startInfo.ArgumentList.Add(argument == FileArgument ? path : argument);
        return startInfo;
    }

    public int Show(string file)
    {
        using var process = Process.Start(CreateStartInfo(file)) ??
            throw new InvalidOperationException("The preview program could not be started.");
        return process.Id;
    }

    private static string[] ValidateArguments(string[]? arguments)
    {
        if (arguments is null || arguments.Count(value => value == FileArgument) != 1)
            throw new FormatException("The 'arguments' array must contain one standalone {file} argument.");
        foreach (var value in arguments)
        {
            if (value is null || value.Contains('\0'))
                throw new FormatException("Every preview plugin argument must be a string without null characters.");
            if (value != FileArgument && value.Contains(FileArgument, StringComparison.Ordinal))
                throw new FormatException("{file} must be a separate argument.");
        }
        return arguments;
    }

    private static string ResolveProgram(string program, string directory)
    {
        if (Path.IsPathFullyQualified(program)) return Path.GetFullPath(program);
        if (Path.IsPathRooted(program))
            throw new FormatException("The program must be an absolute path or a path inside the plugin folder.");

        var fullPath = Path.GetFullPath(program, directory);
        var relative = Path.GetRelativePath(directory, fullPath);
        if (relative == ".." || relative.StartsWith(".." + Path.DirectorySeparatorChar, StringComparison.Ordinal))
            throw new FormatException("A relative program path must stay inside the plugin folder.");
        return fullPath;
    }

    private static string RequireAbsolutePath(string path)
    {
        if (string.IsNullOrWhiteSpace(path) || !Path.IsPathFullyQualified(path))
            throw new ArgumentException("An absolute path is required.", nameof(path));
        return Path.GetFullPath(path);
    }

    private static string RequireExecutable(string path)
    {
        if (!string.Equals(Path.GetExtension(path), ".exe", StringComparison.OrdinalIgnoreCase))
            throw new FormatException("The preview program must be an .exe file.");
        if (!File.Exists(path))
            throw new FileNotFoundException("The preview program could not be found.", path);
        return path;
    }

    private sealed class Manifest
    {
        public int Version { get; init; }
        public string? Name { get; init; }
        public string? Program { get; init; }
        public string[]? Arguments { get; init; } = [FileArgument];
    }
}
