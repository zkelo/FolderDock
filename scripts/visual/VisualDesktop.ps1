Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes, WindowsBase

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class DesktopProbe
{
    private delegate bool EnumProc(IntPtr hwnd, IntPtr data);

    [DllImport("user32.dll")] private static extern bool EnumWindows(EnumProc callback, IntPtr data);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hwnd);
    [DllImport("user32.dll", ExactSpelling=true)] private static extern bool PostMessageW(IntPtr hwnd, uint message, IntPtr wParam, IntPtr lParam);
    [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll", SetLastError=true)] public static extern bool GetWindowRect(IntPtr hwnd, out Rect rect);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr hwnd, out int id);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] private static extern int GetClassName(IntPtr hwnd, StringBuilder text, int length);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
    [DllImport("user32.dll")] private static extern IntPtr MonitorFromPoint(Point point, uint flags);
    [DllImport("shcore.dll")] private static extern int GetScaleFactorForMonitor(IntPtr monitor, out int factor);

    [StructLayout(LayoutKind.Sequential)]
    private struct Point { public int X, Y; }

    public static string DescribeWindow(IntPtr hwnd)
    {
        var name = new StringBuilder(128);
        GetClassName(hwnd, name, name.Capacity);
        return string.Format("0x{0:X} ({1}, PID {2}, visible={3})",
            hwnd.ToInt64(), name, Owner(hwnd), IsWindowVisible(hwnd));
    }

    public static int MonitorScale(int x, int y)
    {
        int factor;
        IntPtr monitor = MonitorFromPoint(new Point { X = x, Y = y }, 0);
        return monitor != IntPtr.Zero && GetScaleFactorForMonitor(monitor, out factor) == 0 ? factor : 0;
    }

    [DllImport("advapi32.dll")] private static extern bool OpenProcessToken(IntPtr process, uint access, out IntPtr token);
    [DllImport("advapi32.dll", SetLastError=true)] private static extern bool GetTokenInformation(IntPtr token, int kind, IntPtr data, int length, out int size);
    [DllImport("advapi32.dll")] private static extern IntPtr GetSidSubAuthorityCount(IntPtr sid);
    [DllImport("advapi32.dll")] private static extern IntPtr GetSidSubAuthority(IntPtr sid, uint index);
    [DllImport("kernel32.dll")] private static extern bool CloseHandle(IntPtr handle);

    // A drag between differently elevated applications can behave differently from a normal desktop.
    public static int IntegrityLevel(IntPtr process)
    {
        IntPtr token;
        if (!OpenProcessToken(process, 0x0008, out token)) return -1; // TOKEN_QUERY
        try {
            int size;
            const int tokenIntegrityLevel = 25;
            GetTokenInformation(token, tokenIntegrityLevel, IntPtr.Zero, 0, out size);
            if (size <= 0) return -1;
            var data = Marshal.AllocHGlobal(size);
            try {
                if (!GetTokenInformation(token, tokenIntegrityLevel, data, size, out size)) return -1;
                var sid = Marshal.ReadIntPtr(data);
                byte count = Marshal.ReadByte(GetSidSubAuthorityCount(sid));
                return count == 0 ? -1 : Marshal.ReadInt32(GetSidSubAuthority(sid, (uint)(count - 1)));
            } finally { Marshal.FreeHGlobal(data); }
        } finally { CloseHandle(token); }
    }

    public static int Owner(IntPtr hwnd)
    {
        int id;
        GetWindowThreadProcessId(hwnd, out id);
        return id;
    }

    public static bool RequestClose(IntPtr hwnd)
    {
        const uint WM_CLOSE = 0x0010;
        return PostMessageW(hwnd, WM_CLOSE, IntPtr.Zero, IntPtr.Zero);
    }

    private static bool IsWinUIWindow(IntPtr hwnd)
    {
        var name = new StringBuilder(128);
        GetClassName(hwnd, name, name.Capacity);
        return name.ToString() == "WinUIDesktopWin32WindowClass";
    }

    public static bool HasWinUIWindow(int processId, bool visible)
    {
        bool found = false;
        EnumWindows(delegate(IntPtr hwnd, IntPtr unused) {
            found = Owner(hwnd) == processId && IsWindowVisible(hwnd) == visible && IsWinUIWindow(hwnd);
            return !found;
        }, IntPtr.Zero);
        return found;
    }

    public static IntPtr VisibleAppWindow(int processId)
    {
        IntPtr found = IntPtr.Zero;
        IntPtr largest = IntPtr.Zero;
        long largestArea = 0;
        EnumWindows(delegate(IntPtr hwnd, IntPtr unused) {
            if (!IsWindowVisible(hwnd) || Owner(hwnd) != processId) return true;
            if (!IsWinUIWindow(hwnd))
            {
                Rect bounds;
                if (GetWindowRect(hwnd, out bounds))
                {
                    long area = (long)(bounds.Right - bounds.Left) * (bounds.Bottom - bounds.Top);
                    if (area > largestArea) { largest = hwnd; largestArea = area; }
                }
                return true;
            }
            found = hwnd;
            return false;
        }, IntPtr.Zero);
        return found != IntPtr.Zero ? found : largest;
    }
}
'@

function Wait-VisualCondition([string] $Description, [scriptblock] $Condition, [int] $TimeoutSeconds = 12,
    [int] $PollMilliseconds = 150) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $lastError = ''
    do {
        try {
            $value = & $Condition
            if ($value) { return $value }
        } catch {
            $lastError = $_.Exception.Message
        }
        Start-Sleep -Milliseconds $PollMilliseconds
    } while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds)
    throw "Timed out waiting for $Description. $lastError"
}

function Get-PopupElement {
    if (-not $script:AppProcess -or $script:AppProcess.HasExited) { throw 'FolderDock is not running.' }
    $windowHandle = [DesktopProbe]::VisibleAppWindow($script:AppProcess.Id)
    if ($windowHandle -eq [IntPtr]::Zero) { throw 'No visible FolderDock window.' }
    [Windows.Automation.AutomationElement]::FromHandle($windowHandle)
}

function Get-VisualAppWindows {
    $resident = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::ProcessIdProperty, $script:AppProcess.Id)
    [Windows.Automation.AutomationElement]::RootElement.FindAll([Windows.Automation.TreeScope]::Children, $resident)
}

function Get-VisualForegroundElement {
    [Windows.Automation.AutomationElement]::FromHandle([DesktopProbe]::GetForegroundWindow())
}

function Find-VisualElement {
    [CmdletBinding(DefaultParameterSetName='Id')]
    param(
        [Parameter(Position=0, Mandatory)] $Root,
        [Parameter(ParameterSetName='Id', Mandatory)] [string] $Id,
        [Parameter(ParameterSetName='Name', Mandatory)] [string] $Name
    )
    $property = [Windows.Automation.AutomationElement]::AutomationIdProperty
    $value = $Id
    if ($PSCmdlet.ParameterSetName -eq 'Name') {
        $property = [Windows.Automation.AutomationElement]::NameProperty
        $value = $Name
    }
    $filter = [Windows.Automation.PropertyCondition]::new($property, $value)
    foreach ($item in $Root.FindAll([Windows.Automation.TreeScope]::Descendants, $filter)) {
        if (!$item.Current.IsOffscreen -and !$item.Current.BoundingRectangle.IsEmpty) { return $item }
    }
}

function Wait-VisualMenuItem([string] $MenuItemId, [string] $EnglishName) {
    # A pointer-opened flyout can have its own window and no focused menu item.
    $position = @{ Bounds = $null }
    Wait-VisualCondition "a visible and stationary menu item $MenuItemId" {
        foreach ($window in Get-VisualAppWindows) {
            $item = Find-VisualElement $window -Id $MenuItemId
            if (!$item -and $EnglishName) { $item = Find-VisualElement $window -Name $EnglishName }
            if (!$item -or $item.Current.ControlType -ne [Windows.Automation.ControlType]::MenuItem) { continue }

            # Let the opening animation finish before clicking the option.
            $bounds = $item.Current.BoundingRectangle
            if ($bounds.Width -gt 0 -and $bounds.Height -gt 0 -and $bounds.Equals($position.Bounds)) { return $item }
            $position.Bounds = $bounds
        }
    }
}

function Click-VisualPoint([int] $X, [int] $Y, [switch] $Right, [int] $HoldMilliseconds = 0) {
    if (![DesktopProbe]::SetCursorPos($X, $Y)) { throw 'Could not move the cursor on the interactive desktop.' }
    $down = 2
    $up = 4
    if ($Right) { $down = 8; $up = 16 }
    [DesktopProbe]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero)
    try {
        if ($HoldMilliseconds -gt 0) { Start-Sleep -Milliseconds $HoldMilliseconds }
    } finally {
        [DesktopProbe]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero)
    }
}

function Click-VisualElement($Element, [int] $HoldMilliseconds = 0) {
    if (!$Element) { throw 'Cannot click a missing element.' }
    $rect = $Element.Current.BoundingRectangle
    if ($rect.IsEmpty -or $Element.Current.IsOffscreen) { throw 'Cannot click an off-screen element.' }
    Click-VisualPoint ($rect.X + $rect.Width / 2) ($rect.Y + $rect.Height / 2) -HoldMilliseconds $HoldMilliseconds
}

function Send-VisualKeys([string] $Keys) {
    [Windows.Forms.SendKeys]::SendWait($Keys)
}

function Stop-VisualApp {
    if ($script:AppProcess) {
        if (!$script:AppProcess.HasExited) {
            $script:AppProcess.Kill()
            if (!$script:AppProcess.WaitForExit(5000)) { throw 'FolderDock did not stop.' }
        }
        $script:AppProcess.Dispose()
        $script:AppProcess = $null
    }
}

function Start-VisualApp([string] $Folder) {
    Stop-VisualApp
    $launchPath = $AppPath
    if ($Folder) {
        $launchPath = Join-Path $script:WorkPath 'Open sample folder.lnk'
        $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($launchPath)
        $shortcut.TargetPath = $AppPath
        $shortcut.Arguments = '--folder "' + $Folder + '"'
        $shortcut.WorkingDirectory = Split-Path $AppPath
        $shortcut.Save()
    }
    Start-Process -FilePath $launchPath | Out-Null
    $script:AppProcess = Wait-VisualCondition 'FolderDock process' {
        Get-Process -Name FolderDock -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $AppPath } | Select-Object -First 1
    }
    if (!$script:LoggedDesktopContext) {
        $runnerProcess = [Diagnostics.Process]::GetCurrentProcess()
        $explorer = Get-Process -Name explorer -ErrorAction SilentlyContinue |
            Where-Object { $_.SessionId -eq $runnerProcess.SessionId } | Select-Object -First 1
        foreach ($process in @($runnerProcess, $script:AppProcess, $explorer)) {
            if (!$process) { continue }
            try {
                $integrity = [DesktopProbe]::IntegrityLevel($process.Handle)
                Write-Host ("Desktop context: {0}, session {1}, integrity RID {2} (8192=medium, 12288=high)." -f $process.ProcessName, $process.SessionId, $integrity)
            } catch { Write-Warning "Could not read integrity for $($process.ProcessName): $($_.Exception.Message)" }
        }
        $script:LoggedDesktopContext = $true
    }
    Wait-VisualCondition 'visible FolderDock window' { Get-PopupElement } 25
}

function Open-VisualPopup([string] $Folder = $script:FixturePath, $Display = [Windows.Forms.Screen]::PrimaryScreen) {
    $area = $Display.WorkingArea
    if (![DesktopProbe]::SetCursorPos(($area.Left + $area.Width / 2), ($area.Bottom - 4))) {
        throw 'Cannot position the cursor on the target display.'
    }
    Start-VisualApp -Folder $Folder
}

function Open-VisualManager { Start-VisualApp }

function Click-OutsidePopup {
    $root = Get-PopupElement
    $null = Wait-VisualCondition 'the popup to have focus before clicking outside' {
        [DesktopProbe]::Owner([DesktopProbe]::GetForegroundWindow()) -eq $script:AppProcess.Id
    }
    $rect = $root.Current.BoundingRectangle
    $screen = [Windows.Forms.Screen]::FromHandle([IntPtr]$root.Current.NativeWindowHandle).WorkingArea
    foreach ($x in @($screen.Left + 8; $screen.Right - 8)) {
        foreach ($y in @($screen.Top + 8; $screen.Bottom - 8)) {
            if (!$rect.Contains([double]$x, [double]$y)) {
                Click-VisualPoint $x $y
                $null = Wait-VisualCondition 'a window outside FolderDock to receive focus' {
                    $foreground = [DesktopProbe]::GetForegroundWindow()
                    $foreground -ne [IntPtr]::Zero -and [DesktopProbe]::Owner($foreground) -ne $script:AppProcess.Id
                }
                return
            }
        }
    }
    throw 'No visible desktop area outside the popup.'
}
