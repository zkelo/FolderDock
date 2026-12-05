using System.Runtime.InteropServices;

namespace FolderDock.Infrastructure;

public readonly ref struct WindowsPlaceholderVisibility
{
    private readonly sbyte _previous;
    private readonly bool _restore;

    private WindowsPlaceholderVisibility(sbyte previous)
    {
        _previous = previous;
        _restore = previous >= 0;
    }

    // Expose cloud attributes during synchronous metadata queries. A thread-pool
    // worker must return to its caller's compatibility mode before it is reused.
    public static WindowsPlaceholderVisibility Expose() => OperatingSystem.IsWindowsVersionAtLeast(10, 0, 16299)
        ? new(RtlSetThreadPlaceholderCompatibilityMode(2)) : default;

    public void Dispose()
    {
        if (_restore) RtlSetThreadPlaceholderCompatibilityMode(_previous);
    }

    [DllImport("ntdll.dll", ExactSpelling = true)]
    private static extern sbyte RtlSetThreadPlaceholderCompatibilityMode(sbyte mode);
}
