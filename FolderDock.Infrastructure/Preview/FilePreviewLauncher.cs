using System.ComponentModel;
using System.Diagnostics;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class FilePreviewLauncher : IFilePreviewLauncher
{
    private volatile uint _quickLookProcessId;
    private volatile string? _peekExecutable;
    private volatile LaunchedAdapter? _launchedAdapter;
    private sealed record LaunchedAdapter(PreviewSettings Settings, int ProcessId);

    public bool? IsViewerProcess(PreviewSettings settings, int processId) => settings.Mode switch
    {
        PreviewMode.QuickLook => processId > 0 && (uint)processId == _quickLookProcessId,
        PreviewMode.Peek => IsExecutableProcess(processId, _peekExecutable),
        PreviewMode.Manifest or PreviewMode.Executable when _launchedAdapter is { } adapter &&
            adapter.Settings == settings && adapter.ProcessId == processId => true,
        PreviewMode.Executable when IsExecutableProcess(processId, settings.Path) => true,
        _ => null
    };

    private static bool IsExecutableProcess(int processId, string? executable)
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
            // The foreground process can exit or deny access during activation.
            return false;
        }
    }

    public PreviewSettings Inspect(PreviewMode mode, string path)
    {
        var adapter = LoadAdapter(mode, path);
        return new PreviewSettings(mode, Path.GetFullPath(path), adapter.Name);
    }

    public Task ShowAsync(PreviewSettings settings, string file) =>
        Task.Run(() => ShowFileAsync(settings, file));

    private async Task ShowFileAsync(PreviewSettings settings, string file)
    {
        if (settings.Mode == PreviewMode.Disabled)
            throw new PreviewException(PreviewFailure.NotConfigured);
        if (!Path.IsPathFullyQualified(file) || !File.Exists(file))
            throw new PreviewException(PreviewFailure.FileMissing);

        switch (settings.Mode)
        {
            case PreviewMode.QuickLook when OperatingSystem.IsWindows():
                try
                {
                    await BuiltInPreviewAdapters.PreviewQuickLookAsync(file, pid => _quickLookProcessId = pid).ConfigureAwait(false);
                }
                catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
                {
                    throw new PreviewException(PreviewFailure.QuickLookUnavailable, ex);
                }
                break;
            case PreviewMode.Peek when OperatingSystem.IsWindows():
                try
                {
                    BuiltInPreviewAdapters.PreviewWithPeek(file, executable => _peekExecutable = executable);
                }
                catch (FileNotFoundException ex)
                {
                    throw new PreviewException(PreviewFailure.PeekUnavailable, ex);
                }
                break;
            case PreviewMode.Manifest:
            case PreviewMode.Executable:
                var processId = LoadAdapter(settings.Mode, settings.Path!).Show(file);
                _launchedAdapter = new LaunchedAdapter(settings, processId);
                break;
            default:
                throw new PlatformNotSupportedException();
        }
    }

    private static PreviewAdapter LoadAdapter(PreviewMode mode, string path) => mode switch
    {
        PreviewMode.Manifest => PreviewAdapter.FromManifest(path),
        PreviewMode.Executable => PreviewAdapter.FromExecutable(path),
        _ => throw new ArgumentOutOfRangeException(nameof(mode))
    };
}
