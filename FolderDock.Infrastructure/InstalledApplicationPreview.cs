using System;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Threading.Tasks;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class InstalledApplicationPreview : IPreviewTarget
{
    private sealed record Launch(string Program, ProcessIdentity Identity);
    private volatile Launch? _lastLaunch;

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
        if (_lastLaunch is { } launch && string.Equals(launch.Program, settings.Path, StringComparison.OrdinalIgnoreCase)
            && launch.Identity.Matches(processId))
            return true;
        return MatchesExecutable(processId, settings.Path) ? true : null;
    }

    public Task ShowAsync(PreviewSettings settings, string file)
    {
        var program = Inspect(settings.Path!).Path!;
        using var process = Process.Start(CreateStartInfo(program, file))
            ?? throw new InvalidOperationException("The preview program could not be started.");
        _lastLaunch = ProcessIdentity.Capture(process) is { } identity ? new Launch(program, identity) : null;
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

    private static bool MatchesExecutable(int processId, string? executable)
    {
        if (processId <= 0 || executable is null) return false;
        try
        {
            using var process = Process.GetProcessById(processId);
            return string.Equals(executable, process.MainModule?.FileName, StringComparison.OrdinalIgnoreCase);
        }
        catch (Exception ex) when (ex is Win32Exception or InvalidOperationException or ArgumentException or
                                       UnauthorizedAccessException or NotSupportedException)
        {
            return false;
        }
    }
}
