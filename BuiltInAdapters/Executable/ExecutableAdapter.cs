using System;
using System.Diagnostics;
using System.IO;
using System.Threading.Tasks;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal sealed class ExecutableAdapter : IBuiltInPreviewAdapter
{
    private sealed record Launch(string Program, int ProcessId);
    private volatile Launch? _lastLaunch;
    public string Id => PreviewSettings.ExecutableId;
    public string Name => string.Empty;

    public static PreviewSettings Inspect(string programPath)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(programPath);
        if (!Path.IsPathFullyQualified(programPath) ||
            !string.Equals(Path.GetExtension(programPath), ".exe", StringComparison.OrdinalIgnoreCase))
            throw new ArgumentException("Choose an installed .exe file by its full path.", nameof(programPath));
        var program = Path.GetFullPath(programPath);
        if (!File.Exists(program)) throw new FileNotFoundException("The selected program could not be found.", program);
        return new(PreviewSettings.ExecutableId, program, Path.GetFileNameWithoutExtension(program));
    }

    public bool? IsViewerProcess(PreviewSettings settings, int processId)
    {
        if (_lastLaunch is { } launch && launch.ProcessId == processId &&
            string.Equals(launch.Program, settings.Path, StringComparison.OrdinalIgnoreCase))
            return true;
        return ViewerProcess.MatchesExecutable(processId, settings.Path) ? true : null;
    }

    public Task ShowAsync(PreviewSettings settings, string file)
    {
        var program = Inspect(settings.Path!).Path!;
        using var process = Process.Start(CreateStartInfo(program, file))
            ?? throw new InvalidOperationException("The preview program could not be started.");
        _lastLaunch = new(program, process.Id);
        return Task.CompletedTask;
    }

    internal static ProcessStartInfo CreateStartInfo(string programPath, string file)
    {
        var info = new ProcessStartInfo(programPath)
        {
            WorkingDirectory = Path.GetDirectoryName(programPath)!,
            UseShellExecute = false
        };
        info.ArgumentList.Add(file);
        return info;
    }
}
