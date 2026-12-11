# Dot-sourced by the interactive visual test harness.
function Initialize-ShellGesture {
    if ('VisualShellGesture' -as [type]) { return }
    Add-Type -ReferencedAssemblies 'System.dll', 'Accessibility.dll' -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Threading;

public static class VisualShellGesture
{
    [StructLayout(LayoutKind.Sequential)]
    public struct Point { public int X, Y; }
    [StructLayout(LayoutKind.Sequential)]
    struct MouseInput { public int X, Y; public uint Data, Flags, Time; public UIntPtr Extra; }
    [StructLayout(LayoutKind.Sequential)]
    struct KeyboardInput { public ushort VirtualKey, ScanCode; public uint Flags, Time; public UIntPtr Extra; }
    [StructLayout(LayoutKind.Explicit)]
    struct InputData {
        [FieldOffset(0)] public MouseInput Mouse;
        [FieldOffset(0)] public KeyboardInput Keyboard;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct Input { public uint Kind; public InputData Data; }
    [DllImport("user32.dll", SetLastError=true)]
    static extern uint SendInput(uint count, Input[] inputs, int size);
    [DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
    static void SendMouse(int x, int y, uint flags)
    {
        var packet = new Input { Data = new InputData { Mouse = new MouseInput { X = x, Y = y, Flags = flags } } };
        if (SendInput(1, new[] { packet }, Marshal.SizeOf(typeof(Input))) != 1)
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error(), "Cannot deliver mouse input.");
    }
    public static bool PrimaryDown()
    {
        return GetAsyncKeyState(GetSystemMetrics(23) != 0 ? 2 : 1) < 0;
    }
    [DllImport("user32.dll")] static extern uint MapVirtualKey(uint code, uint mapType);
    public static bool KeyDown(int key) { return GetAsyncKeyState(key) < 0; }
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(Point point);
    [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr window, uint flags);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr window, System.Text.StringBuilder value, int size);
    public static string ClassAt(int x, int y)
    {
        var name = new System.Text.StringBuilder(256);
        GetClassName(WindowFromPoint(new Point { X = x, Y = y }), name, name.Capacity);
        return name.ToString();
    }
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int index);
    [DllImport("user32.dll")] public static extern uint GetClipboardSequenceNumber();
    [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr window, int command);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string className, string title);
    public static IntPtr DesktopItems()
    {
        foreach (string host in new[] { "Progman", "WorkerW" }) {
            IntPtr window = IntPtr.Zero;
            while ((window = FindWindowEx(IntPtr.Zero, window, host, null)) != IntPtr.Zero) {
                var view = FindWindowEx(window, IntPtr.Zero, "SHELLDLL_DefView", null);
                if (view == IntPtr.Zero) continue;
                var items = FindWindowEx(view, IntPtr.Zero, "SysListView32", null);
                if (items != IntPtr.Zero && IsWindowVisible(items)) return items;
            }
        }
        return IntPtr.Zero;
    }
    public static IntPtr WindowAt(int x, int y) { return WindowFromPoint(new Point { X = x, Y = y }); }
    [DllImport("oleacc.dll")]
    static extern int AccessibleObjectFromWindow(IntPtr window, uint objectId, ref Guid interfaceId,
        [MarshalAs(UnmanagedType.Interface)] out Accessibility.IAccessible accessible);
    public static Point? DesktopIconPoint(IntPtr window, string[] names)
    {
        Guid iid = typeof(Accessibility.IAccessible).GUID;
        Accessibility.IAccessible list;
        const uint clientObject = 0xfffffffc;
        if (AccessibleObjectFromWindow(window, clientObject, ref iid, out list) != 0 || list == null) return null;
        try {
            for (int child = 1; child <= list.accChildCount; child++) {
                string label = list.get_accName(child);
                if (String.IsNullOrEmpty(label) || !Array.Exists(names, name =>
                    String.Equals(label, name, StringComparison.OrdinalIgnoreCase) ||
                    label.StartsWith(name + " (", StringComparison.OrdinalIgnoreCase))) continue;
                int x, y, width, height;
                list.accLocation(out x, out y, out width, out height, child);
                if (width <= 0 || height <= 0) continue;
                var point = new Point { X = x + width / 2, Y = y + height / 2 };
                if (WindowFromPoint(point) == window) return point;
            }
            return null;
        } catch (COMException) {
            return null;
        } catch (ArgumentException) {
            return null;
        } finally { Marshal.ReleaseComObject(list); }
    }
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint pid);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
    public static IntPtr RootAt(int x, int y)
    {
        return GetAncestor(WindowFromPoint(new Point { X = x, Y = y }), 2);
    }
    public static IntPtr ActiveMenu(uint pid)
    {
        IntPtr window = IntPtr.Zero;
        while ((window = FindWindowEx(IntPtr.Zero, window, "#32768", null)) != IntPtr.Zero)
        {
            uint owner; GetWindowThreadProcessId(window, out owner);
            if (owner == pid && IsWindowVisible(window)) return window;
        }
        return IntPtr.Zero;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct Bounds { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] static extern int GetMenuItemCount(IntPtr menu);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    static extern int GetMenuString(IntPtr menu, uint index, System.Text.StringBuilder label, int size, uint flags);
    [DllImport("user32.dll")] static extern uint GetMenuState(IntPtr menu, uint index, uint flags);
    [DllImport("user32.dll")] static extern bool GetMenuItemRect(IntPtr window, IntPtr menu, uint index, out Bounds bounds);
    public static Point CopyMenuPoint(IntPtr window)
    {
        const uint byPosition = 0x400;
        IntPtr menu = SendMessage(window, 0x01E1, IntPtr.Zero, IntPtr.Zero);
        string[] captions = { "Copy", "\u041A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C", "\u041A\u043E\u043F\u0456\u044E\u0432\u0430\u0442\u0438" };
        var labels = new System.Text.StringBuilder();
        for (uint index = 0; index < GetMenuItemCount(menu); index++) {
            var name = new System.Text.StringBuilder(256);
            GetMenuString(menu, index, name, name.Capacity, byPosition);
            string text = name.ToString().Replace("&", "").Split('\t')[0].Trim();
            if (text.Length != 0) labels.Append(text).Append(" | ");
            Bounds bounds;
            if (Array.IndexOf(captions, text) >= 0 && (GetMenuState(menu, index, byPosition) & 3) == 0 &&
                GetMenuItemRect(IntPtr.Zero, menu, index, out bounds))
                return new Point { X = (bounds.Left + bounds.Right) / 2, Y = (bounds.Top + bounds.Bottom) / 2 };
        }
        throw new InvalidOperationException("Native context menu has no enabled Copy command: " + labels);
    }
    public static void Move(int x, int y)
    {
        int left = GetSystemMetrics(76), top = GetSystemMetrics(77);
        int width = GetSystemMetrics(78), height = GetSystemMetrics(79);
        if (x < left || y < top || x >= left + width || y >= top + height)
            throw new ArgumentOutOfRangeException("point", "The target is outside the virtual desktop.");
        // Send real motion events; just warping the cursor need not deliver WinUI PointerMoved.
        int absoluteX = (int)(((long)(x - left) * 65536 + 32768) / width);
        int absoluteY = (int)(((long)(y - top) * 65536 + 32768) / height);
        SendMouse(Math.Min(65535, absoluteX), Math.Min(65535, absoluteY), 0xC001);
    }
    public static void Sweep(int x, int y, int endX, int endY)
    {
        const int steps = 24;
        for (int i = 1; i <= steps; i++)
        {
            Move(x + (endX - x) * i / steps, y + (endY - y) * i / steps);
            Thread.Sleep(22);
        }
    }
    public static void Press(bool primary, bool down)
    {
        bool left = primary != (GetSystemMetrics(23) != 0);
        uint flags = left ? (down ? 2u : 4u) : (down ? 8u : 16u);
        SendMouse(0, 0, flags);
    }
    public static void Key(byte key, bool down)
    {
        // Use physical scan codes for the left modifiers, as a hardware keyboard does.
        ushort scan = (ushort)MapVirtualKey(key, 0);
        if (scan == 0) throw new ArgumentOutOfRangeException("key");
        var data = new KeyboardInput { ScanCode = scan, Flags = down ? 8u : 10u };
        var packet = new Input { Kind = 1, Data = new InputData { Keyboard = data } };
        if (SendInput(1, new[] { packet }, Marshal.SizeOf(typeof(Input))) != 1)
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error(), "Cannot deliver keyboard input.");
    }
    public static void TypeCharacter(char character)
    {
        const uint unicode = 4, keyUp = 2;
        var down = new Input { Kind = 1, Data = new InputData {
            Keyboard = new KeyboardInput { ScanCode = character, Flags = unicode } } };
        var up = down;
        up.Data.Keyboard.Flags |= keyUp;
        if (SendInput(2, new[] { down, up }, Marshal.SizeOf(typeof(Input))) != 2)
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error(), "Cannot deliver text input.");
    }
}
'@
}

function Get-ShellElementCenter($Element) {
    $rect = $Element.Current.BoundingRectangle
    if ($rect.IsEmpty -or $rect.Width -le 0 -or $rect.Height -le 0) { throw "The expected item has no visible bounds." }
    return [Windows.Point]::new([Math]::Floor($rect.Left + $rect.Width/2), [Math]::Floor($rect.Top + $rect.Height/2))
}

function New-ShellTestFolder([string]$Name) {
    $path = Join-Path $script:FixturePath ("{0}-{1}" -f $Name, [Guid]::NewGuid().ToString('N').Substring(0, 8))
    return [IO.Directory]::CreateDirectory($path).FullName
}

function Get-ShellFixtureItem($Popup, [string]$Name) {
    return Wait-VisualCondition "Waiting for $Name in the folder popup" { Find-VisualElement $Popup -Name $Name }
}

function Open-ShellContextMenu($Popup, [string] $Name) {
    $window = [IntPtr]$Popup.Current.NativeWindowHandle
    $point = Wait-VisualCondition 'the fixture row to finish layout' {
        $item = Find-VisualElement $Popup -Name $Name
        if (!$item) { return }
        $position = Get-ShellElementCenter $item
        [VisualShellGesture]::Move($position.X, $position.Y)
        Start-Sleep -Milliseconds 250
        $item = Find-VisualElement $Popup -Name $Name
        if ($item -and (Get-ShellElementCenter $item) -eq $position -and
            [VisualShellGesture]::RootAt($position.X, $position.Y) -eq $window) {
            return $position
        }
    }
    if ([VisualShellGesture]::RootAt($point.X, $point.Y) -ne $window) { throw 'The fixture item is obscured.' }
    [VisualShellGesture]::Move($point.X, $point.Y)
    try {
        [VisualShellGesture]::Press($false, $true)
        Start-Sleep -Milliseconds 90
    } finally { [VisualShellGesture]::Press($false, $false) }
    return Wait-VisualCondition 'the native Windows context menu owned by FolderDock' {
        $menu = [VisualShellGesture]::ActiveMenu($Popup.Current.ProcessId)
        if ($menu -ne [IntPtr]::Zero) { return $menu }
    }
}

function Click-OutsideShellPopup([IntPtr] $Window, $Bounds, $Screen) {
    # Do not activate the popup: the regression leaves it visible but already inactive.
    foreach ($x in @($Screen.Left + 8; $Screen.Right - 8)) {
        foreach ($y in @($Screen.Top + 8; $Screen.Bottom - 8)) {
            if ($Bounds.Contains([double]$x, [double]$y) -or
                [VisualShellGesture]::RootAt($x, $y) -eq $Window) { continue }
            Write-Host "Outside click after native menu: popup=$([DesktopProbe]::DescribeWindow($Window)), foreground=$([DesktopProbe]::DescribeWindow([DesktopProbe]::GetForegroundWindow()))"
            [VisualShellGesture]::Move($x, $y)
            try {
                [VisualShellGesture]::Press($true, $true)
                Start-Sleep -Milliseconds 90
            } finally { [VisualShellGesture]::Press($true, $false) }
            $null = Wait-VisualCondition 'a window outside FolderDock to receive the physical click' {
                $foreground = [DesktopProbe]::GetForegroundWindow()
                $foreground -ne [IntPtr]::Zero -and [DesktopProbe]::Owner($foreground) -ne $script:AppProcess.Id
            }
            return
        }
    }
    throw 'No exposed desktop area outside the original popup bounds.'
}

function Test-ShellClipboardFile([string] $Path) {
    if (![Windows.Forms.Clipboard]::ContainsFileDropList()) { return $false }
    $files = [Windows.Forms.Clipboard]::GetFileDropList()
    return $files.Count -eq 1 -and [StringComparer]::OrdinalIgnoreCase.Equals($files[0], $Path)
}

function Test-ShellContextMenu([switch] $Copy, [switch] $Pinned, [switch] $DismissOutside) {
    $source = New-ShellTestFolder 'Shell-menu'
    $name = 'Context menu example.txt'
    $path = Join-Path $source $name
    [IO.File]::WriteAllText($path, 'Context menu test')
    $popup = Open-VisualPopup -Folder $source
    $null = Get-ShellFixtureItem $popup $name
    $button = Wait-FolderControl $popup -Id 'PinToggle'
    if ((Get-CheckboxState $button) -ne [Windows.Automation.ToggleState]::Off) {
        throw 'A freshly opened popup should start unpinned.'
    }
    $window = [IntPtr]$popup.Current.NativeWindowHandle
    if ($Pinned) {
        $unpinnedLabel = $button.Current.Name
        # The header can move while the folder loads. Activate its real Click handler with Enter.
        $null = Wait-VisualCondition 'the original popup and its Pin button to receive keyboard input' {
            $pin = Find-VisibleFolderControl $popup -Id 'PinToggle'
            if (!$pin -or !$pin.Current.IsEnabled) { return }
            if (!$pin.Current.HasKeyboardFocus) { $pin.SetFocus(); return }
            [DesktopProbe]::GetForegroundWindow() -eq $window
        }
        Send-VisualKeys '{ENTER}'
        $pinnedLabel = Wait-VisualCondition 'the folder popup to be pinned before opening its menu' {
            $pin = Find-VisibleFolderControl $popup -Id 'PinToggle'
            if ($pin -and $pin.Current.Name -and $pin.Current.Name -cne $unpinnedLabel -and
                (Get-CheckboxState $pin) -eq [Windows.Automation.ToggleState]::On) { $pin.Current.Name }
        }
    }
    $bounds = $popup.Current.BoundingRectangle
    $screen = [Windows.Forms.Screen]::FromHandle($window).WorkingArea
    $processId = $popup.Current.ProcessId
    $menu = [IntPtr]::Zero
    $originalClipboard = $null
    $copiedSequence = $null
    try {
        if ($Copy) { $originalClipboard = [Windows.Forms.Clipboard]::GetDataObject() }
        $menu = Open-ShellContextMenu $popup $name
        Save-VisualFrame 'Native Explorer context menu for the test file'
        if ($Copy) {
            $point = Wait-VisualCondition 'the enabled Copy command in the native context menu' {
                $position = [VisualShellGesture]::CopyMenuPoint($menu)
                if ([VisualShellGesture]::WindowAt($position.X, $position.Y) -eq $menu) { return $position }
            }
            $beforeSequence = [VisualShellGesture]::GetClipboardSequenceNumber()
            Click-VisualPoint $point.X $point.Y
            $copiedSequence = Wait-VisualCondition 'Copy to place only the exact fixture path on the clipboard' {
                if ([VisualShellGesture]::GetClipboardSequenceNumber() -ne $beforeSequence -and (Test-ShellClipboardFile $path)) {
                    return [VisualShellGesture]::GetClipboardSequenceNumber()
                }
            }
            Write-Host "Native Copy updated clipboard sequence $beforeSequence -> $copiedSequence with $path"
        } elseif ($DismissOutside) {
            Click-OutsideShellPopup $window $bounds $screen
        } else {
            Send-VisualKeys '{ESC}'
        }
        $null = Wait-VisualCondition 'the native context menu to close' {
            [VisualShellGesture]::ActiveMenu($processId) -eq [IntPtr]::Zero
        }
        if (!$Copy -and !$DismissOutside) {
            Assert-PreviewOwnerVisible $window 'Esc should dismiss only the native context menu'
            $null = Wait-VisualCondition 'Esc to return input to the original popup' {
                [DesktopProbe]::GetForegroundWindow() -eq $window
            }
        }
        if ([IO.File]::ReadAllText($path) -cne 'Context menu test') { throw 'The native menu changed the source file.' }
        if (!$DismissOutside) { Click-OutsideShellPopup $window $bounds $screen }
        if ($Pinned) {
            # Give deferred dismissal callbacks time to run before checking the pinned invariant.
            Start-Sleep -Milliseconds 350
            Assert-PreviewOwnerVisible $window 'A pinned popup must survive Copy followed by an outside click'
            $pin = Find-VisibleFolderControl $popup -Id 'PinToggle'
            if (!$pin -or $pin.Current.Name -cne $pinnedLabel -or
                (Get-CheckboxState $pin) -ne [Windows.Automation.ToggleState]::On) {
                throw 'Copy or the outside click changed the pin state.'
            }
            Save-VisualFrame 'The pinned folder remains visible after native Copy and an outside click'
        } else {
            $null = Wait-VisualCondition 'the unpinned popup to disappear after the native menu and an outside click' {
                !$script:AppProcess.HasExited -and ![DesktopProbe]::IsWindowVisible($window)
            }
        }
    } finally {
        if ($menu -ne [IntPtr]::Zero -and [VisualShellGesture]::ActiveMenu($processId) -eq $menu) { Send-VisualKeys '{ESC}' }
        # Restore only our own clipboard change, leaving any later external change intact.
        if ($null -ne $copiedSequence -and [VisualShellGesture]::GetClipboardSequenceNumber() -eq $copiedSequence) {
            try {
                if (Test-ShellClipboardFile $path) {
                    if ($null -ne $originalClipboard) { [Windows.Forms.Clipboard]::SetDataObject($originalClipboard, $true) }
                    else { [Windows.Forms.Clipboard]::Clear() }
                }
            } catch { Write-Warning "Could not restore the clipboard: $($_.Exception.Message)" }
        }
    }
}

function Open-TestExplorer([string]$Folder, [string]$Address = $Folder) {
    $shell = New-Object -ComObject Shell.Application
    $previousHandles = @($shell.Windows() | ForEach-Object { $_.HWND })
    Start-Process -FilePath "$env:WINDIR\explorer.exe" -ArgumentList ('/n,"{0}"' -f $Address)
    $window = Wait-VisualCondition "A separate Explorer window must open at $Folder" {
        foreach ($candidate in $shell.Windows()) {
            if ($candidate.HWND -notin $previousHandles -and $candidate.Document.Folder.Self.Path -eq $Folder) {
                return $candidate
            }
        }
    }
    [void][VisualShellGesture]::ShowWindowAsync([IntPtr]$window.HWND, 3)
    $null = Wait-VisualCondition 'Explorer showing the disposable destination' {
        $active = [DesktopProbe]::GetForegroundWindow()
        if ($active -ne [IntPtr]$window.HWND) { return $false }
        return Get-ShellDestinationPoint $window $Folder
    }
    return $window
}

function Get-ShellDestinationPoint($Window, [string]$ExpectedFolder, [switch]$BackgroundOnly) {
    if ($Window.Document.Folder.Self.Path -ne $ExpectedFolder) { throw 'Explorer left the disposable destination.' }
    $handle = [IntPtr]$Window.HWND
    $root = [Windows.Automation.AutomationElement]::FromHandle($handle)
    $view = Find-VisualElement $root -Id 'ItemsView'
    foreach ($className in @('UIItemsView', 'SysListView32', 'SHELLDLL_DefView')) {
        if ($view -and !$view.Current.IsOffscreen) { break }
        $condition = [Windows.Automation.PropertyCondition]::new(
            [Windows.Automation.AutomationElement]::ClassNameProperty, $className)
        $view = $root.FindFirst([Windows.Automation.TreeScope]::Descendants, $condition)
    }
    if (!$view -or $view.Current.IsOffscreen) { return }
    $rect = $view.Current.BoundingRectangle
    if ($rect.Width -lt 20 -or $rect.Height -lt 20) { return }
    foreach ($vertical in @(0.66, 0.35, 0.85, 0.2)) {
        foreach ($horizontal in @(0.65, 0.25, 0.85)) {
            $x = [int]($rect.Left + $horizontal * $rect.Width)
            $y = [int]($rect.Top + $vertical * $rect.Height)
            if ([VisualShellGesture]::RootAt($x, $y) -ne $handle) { continue }
            $point = [Windows.Point]::new($x, $y)
            if (!$BackgroundOnly -or (Test-ShellViewBackground $point $view)) { return $point }
        }
    }
}

function Test-ShellViewBackground($Point, $View) {
    $item = [Windows.Automation.AutomationElement]::FromPoint($Point)
    while ($item) {
        if ([Windows.Automation.Automation]::Compare($item, $View)) { return $true }
        if ($item.Current.ControlType -in [Windows.Automation.ControlType]::ListItem,
            [Windows.Automation.ControlType]::DataItem) { return $false }
        $item = [Windows.Automation.TreeWalker]::RawViewWalker.GetParent($item)
    }
    return $false
}

function Select-ShellGroup($Popup, $First, $Last) {
    $view = Find-VisualElement $Popup -Id 'ItemsGrid'
    if (!$view) { $view = Find-VisualElement $Popup -Id 'ItemsList' }
    if (!$view) { throw 'The popup grid or list is missing.' }
    $firstPoint = Get-ShellElementCenter $First
    $lastPoint = Get-ShellElementCenter $Last
    # The popup reserves a three-DIP left margin between ItemsHost and its view for the marquee.
    $sx = [int][Math]::Floor($view.Current.BoundingRectangle.Left) - 1
    $sy = [int][Math]::Min($firstPoint.Y, $lastPoint.Y) - 3
    if ([VisualShellGesture]::RootAt($sx, $sy) -ne [IntPtr]$Popup.Current.NativeWindowHandle) {
        throw 'The selection margin is outside the popup.'
    }
    [VisualShellGesture]::Move($sx, $sy)
    [VisualShellGesture]::Press($true, $true)
    try {
        [VisualShellGesture]::Sweep($sx, $sy, [int][Math]::Max($firstPoint.X, $lastPoint.X) + 3,
            [int][Math]::Max($firstPoint.Y, $lastPoint.Y) + 3)
        Save-VisualFrame 'Selection rectangle across two source items'
    } finally { [VisualShellGesture]::Press($true, $false) }
}

function Open-ShellTransferPopup([string]$Folder, [string]$CompletionLog) {
    if (!$CompletionLog) { return Open-VisualPopup -Folder $Folder }

    $previous = $env:FOLDERDOCK_POPUP_LOG
    try {
        $env:FOLDERDOCK_POPUP_LOG = $CompletionLog
        Open-VisualPopup -Folder $Folder
    } finally { $env:FOLDERDOCK_POPUP_LOG = $previous }
}

function Invoke-ShellDrag($From, $To, [string]$Operation, [scriptblock]$CheckTarget,
                          [scriptblock]$TransferCompleted, [string]$CompletionLog) {
    $keys = @(switch ($Operation) {
        'cancel' { }
        'recycle' { }
        'move' { 0xa0 }
        'link' { 0xa2; 0xa0 }
        default { 0xa2 }
    })
    $held = $false
    $escapeDown = $false
    try {
        [VisualShellGesture]::Move($From.X, $From.Y)
        Start-Sleep -Milliseconds 120
        foreach ($key in $keys) { [VisualShellGesture]::Key($key, $true) }
        $null = Wait-VisualCondition 'The drag modifiers are down before pressing the mouse' {
            foreach ($key in $keys) { if (![VisualShellGesture]::KeyDown($key)) { return $false } }
            return $true
        } 2
        [VisualShellGesture]::Press($true, $true)
        $held = $true
        $null = Wait-VisualCondition 'The primary mouse button is held before dragging' {
            [VisualShellGesture]::PrimaryDown()
        } 2
        Start-Sleep -Milliseconds 120
        [VisualShellGesture]::Sweep($From.X, $From.Y, $From.X + 20, $From.Y)
        Start-Sleep -Milliseconds 200
        [VisualShellGesture]::Sweep($From.X + 20, $From.Y, $To.X, $To.Y)
        Start-Sleep -Milliseconds 250
        Save-VisualFrame "Pointer over the drop target during $Operation"
        & $CheckTarget
        if ($Operation -eq 'cancel') {
            # Ctrl+Esc opens Start. Hold plain Escape until FolderDock's native drag returns.
            if ([VisualShellGesture]::KeyDown(0x11)) { throw 'Ctrl is still pressed before cancelling the drag.' }
            [VisualShellGesture]::Key(0x1b, $true)
            $escapeDown = $true
            $null = Wait-VisualCondition 'FolderDock to finish the drag while Escape and the mouse are held' {
                [IO.File]::Exists($CompletionLog) -and
                    [IO.File]::ReadAllText($CompletionLog) -match 'RequestDismiss .*reason=DragCompleted\b'
            }
        }
        foreach ($key in $keys) {
            if (![VisualShellGesture]::KeyDown($key)) { throw "Modifier $key was released before the drop." }
        }
        Write-Host ("Drop modifiers: Ctrl={0}, Shift={1}" -f [VisualShellGesture]::KeyDown(0x11), [VisualShellGesture]::KeyDown(0x10))
        [VisualShellGesture]::Press($true, $false)
        $held = $false
        if ($Operation -ne 'cancel') {
            # Input and the Shell drop callback run asynchronously. Keep the keys held
            # until Explorer has committed an operation, then verify its exact effect.
            $null = Wait-VisualCondition 'the destination to complete the transfer' $TransferCompleted
        }
    } finally {
        foreach ($key in $keys) { [VisualShellGesture]::Key($key, $false) }
        try {
            if ($held) {
                if (!$escapeDown) {
                    [VisualShellGesture]::Key(0x1b, $true)
                    $escapeDown = $true
                }
                [VisualShellGesture]::Press($true, $false)
            }
        } finally {
            if ($escapeDown) { [VisualShellGesture]::Key(0x1b, $false) }
        }
    }
}

function Invoke-ExplorerDrag($From, $To, $Window, [string]$Folder, [string]$Operation, [string]$CompletionLog) {
    Invoke-ShellDrag $From $To $Operation {
        if ($Window.Document.Folder.Self.Path -ne $Folder) { throw 'The Explorer folder changed.' }
        if ([VisualShellGesture]::RootAt($To.X, $To.Y) -ne [IntPtr]$Window.HWND) {
            throw "Explorer drop surface obscured by $([VisualShellGesture]::ClassAt($To.X, $To.Y)) at $To."
        }
    } { @(Get-ChildItem -LiteralPath $Folder -Force).Count -gt 0 } $CompletionLog
}

function Test-ShellTransfer([string]$Operation) {
    $source = New-ShellTestFolder "Source-$Operation"
    $destination = New-ShellTestFolder "Target-$Operation"
    $name = 'FolderDock sample.txt'
    $fixture = Join-Path $source $name
    [IO.File]::WriteAllText($fixture, [Guid]::NewGuid().ToString())
    $displayName = $name
    $expectedNames = @($name)
    $original = $fixture
    switch ($Operation) {
        'group-copy' {
            $expectedNames += 'Group second.txt'
            [IO.File]::WriteAllText((Join-Path $source $expectedNames[1]), [Guid]::NewGuid().ToString())
        }
        'folder-copy' {
            $displayName = 'Nested folder'
            $directory = [IO.Directory]::CreateDirectory((Join-Path $source $displayName))
            [IO.File]::Move($fixture, (Join-Path $directory.FullName $name))
            $expectedNames = @(Join-Path $displayName $name)
        }
        'shortcut-copy' {
            $displayName = 'Test shortcut.lnk'
            $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $source $displayName))
            $shortcut.TargetPath = $fixture
            $shortcut.Save()
            $expectedNames = @($displayName)
        }
        'search-copy' {
            $nested = [IO.Directory]::CreateDirectory((Join-Path $source 'Nested'))
            $original = Join-Path $nested.FullName $name
            [IO.File]::Move($fixture, $original)
        }
    }
    $hashes = @{}
    foreach ($entry in $expectedNames) {
        $sourcePath = if ($Operation -eq 'search-copy') { $original } else { Join-Path $source $entry }
        $hashes[$entry] = (Get-FileHash -LiteralPath $sourcePath).Hash
    }
    $sessionId = (Get-Process -Id $PID).SessionId
    if (!(Get-Process -Name explorer -ErrorAction SilentlyContinue | Where-Object SessionId -eq $sessionId)) {
        Skip-VisualScenario 'Explorer is not running in this Windows desktop.'
        return
    }
    $explorer = Open-TestExplorer $destination
    try {
        $completionLog = if ($Operation -eq 'cancel') {
            Join-Path $script:WorkPath ("drag-{0}.log" -f [Guid]::NewGuid().ToString('N'))
        }
        $popup = Open-ShellTransferPopup $source $completionLog
        # Explorer can still be activating as the new popup is created. Start only
        # after FolderDock owns foreground and its filesystem entry has appeared.
        $null = Wait-VisualCondition 'The fixture folder popup owns the foreground' {
            [DesktopProbe]::Owner([DesktopProbe]::GetForegroundWindow()) -eq $popup.Current.ProcessId
        }
        $null = Get-ShellFixtureItem $popup $(if ($Operation -eq 'search-copy') { 'Nested' } else { $displayName })
        if ($Operation -eq 'move') { $null = Set-FolderTestView $popup 'ItemsList' }
        if ($Operation -eq 'search-copy') {
            Send-VisualKeys '^f'
            Send-VisualKeys 'FolderDock sample'
        }
        if ($Operation -in @('group-copy', 'move')) { Click-VisualElement (Find-VisualElement $popup -Id 'PinToggle') }
        $first = Get-ShellFixtureItem $popup $displayName
        $start = Get-ShellElementCenter $first
        if ([VisualShellGesture]::RootAt($start.X,$start.Y) -ne [IntPtr]$popup.Current.NativeWindowHandle) {
            throw 'The drag source is not exposed on the popup.'
        }
        if ($Operation -eq 'group-copy') {
            $last = Get-ShellFixtureItem $popup $expectedNames[1]
            Select-ShellGroup $popup $first $last
        }
        $target = Wait-VisualCondition 'Finding an exposed point in the empty Explorer folder' {
            Get-ShellDestinationPoint $explorer $destination
        }
        Write-Host ("Shell transfer {0}: popup {1} at {2}; Explorer {3} at {4} ({5})" -f $Operation,
            $popup.Current.NativeWindowHandle, $start, $explorer.HWND, $target, [VisualShellGesture]::ClassAt($target.X, $target.Y))
        Save-VisualFrame 'Popup source and empty Explorer destination'
        Invoke-ExplorerDrag $start $target $explorer $destination $Operation $completionLog
        switch ($Operation) {
            'cancel' {
                if (@(Get-ChildItem -LiteralPath $destination -Force).Count -ne 0) { throw 'Esc allowed a drop.' }
                if ((Get-FileHash -LiteralPath $fixture).Hash -ne $hashes[$name]) { throw 'Esc changed the source.' }
                Save-VisualFrame 'Esc left the destination empty'
                # Verify that a subsequent Ctrl-drag can copy the same source into the same folder.
                $popup = Open-VisualPopup -Folder $source
                $start = Get-ShellElementCenter (Get-ShellFixtureItem $popup $displayName)
                $target = Wait-VisualCondition 'Locating Explorer for the control copy' { Get-ShellDestinationPoint $explorer $destination }
                Invoke-ExplorerDrag $start $target $explorer $destination 'copy'
            }
            'link' {
                $link = Wait-VisualCondition 'Waiting for the shortcut in Explorer' {
                    Get-ChildItem -LiteralPath $destination -Filter '*.lnk' | Select-Object -First 1
                }
                $targetPath = (New-Object -ComObject WScript.Shell).CreateShortcut($link.FullName).TargetPath
                if ($targetPath -ne $fixture) { throw "Shortcut points to $targetPath." }
                if ((Get-FileHash -LiteralPath $fixture).Hash -ne $hashes[$name]) { throw 'Creating a shortcut changed the source.' }
                Save-VisualFrame 'Explorer contains the shortcut to the original file'
                return
            }
        }
        foreach ($entry in $expectedNames) {
            $targetPath = Join-Path $destination $entry
            $null = Wait-VisualCondition "Verifying the transferred bytes of $entry" {
                [IO.File]::Exists($targetPath) -and (Get-FileHash -LiteralPath $targetPath).Hash -eq $hashes[$entry]
            }
            if ($Operation -eq 'move') {
                $null = Wait-VisualCondition 'Waiting for source removal and popup refresh after a move' {
                    ![IO.File]::Exists($fixture) -and !(Find-VisualElement $popup -Name $displayName)
                }
            } else {
                $sourcePath = if ($Operation -eq 'search-copy') { $original } else { Join-Path $source $entry }
                if ((Get-FileHash -LiteralPath $sourcePath).Hash -ne $hashes[$entry]) {
                    throw "Copy failed to preserve the source bytes of $entry."
                }
            }
        }
        Save-VisualFrame 'Verified transfer in Explorer'
    } finally {
        if ($explorer.Document.Folder.Self.Path -eq $destination) { $explorer.Quit() }
    }
}

function Get-DesktopBackgroundPoint([IntPtr]$ItemsHandle) {
    foreach ($screen in [Windows.Forms.Screen]::AllScreens) {
        $area = $screen.WorkingArea
        foreach ($fraction in @(0.75, 0.25, 0.5)) {
            $point = [Windows.Point]::new([int]($area.Left + $area.Width * $fraction), [int]($area.Top + $area.Height / 3))
            if ([VisualShellGesture]::WindowAt($point.X, $point.Y) -ne $ItemsHandle) { continue }
            $hit = [Windows.Automation.AutomationElement]::FromPoint($point)
            if ([IntPtr]$hit.Current.NativeWindowHandle -eq $ItemsHandle) { return $point }
        }
    }
}

function Find-RecycledFixture($Bin, [string]$SourceDirectory, [string]$FileName) {
    $displayNames = @($FileName, [IO.Path]::GetFileNameWithoutExtension($FileName))
    foreach ($item in $Bin.Items()) {
        if ($item.ExtendedProperty('System.Recycle.DeletedFrom') -eq $SourceDirectory -and
            $item.Name -in $displayNames) { return $item }
    }
}

function Get-DesktopRecyclePoint($View, $Bin) {
    $names = @($Bin.Self.Name, 'Recycle Bin') | Where-Object { $_ } | Select-Object -Unique
    $handle = [IntPtr]$View.Current.NativeWindowHandle
    # The classic desktop list may expose its children through MSAA only.
    $native = [VisualShellGesture]::DesktopIconPoint($handle, [string[]]@($names))
    if ($native) { return [Windows.Point]::new($native.X, $native.Y) }
    $entries = $View.FindAll([Windows.Automation.TreeScope]::Descendants, [Windows.Automation.Condition]::TrueCondition)
    foreach ($entry in $entries) {
        if ($entry.Current.IsOffscreen -or $entry.Current.BoundingRectangle.IsEmpty) { continue }
        $label = [string]$entry.Current.Name
        foreach ($name in $names) {
            # Explorer can append the bin's state to the accessible name.
            if ($label -ne $name -and !$label.StartsWith("$name (", [StringComparison]::OrdinalIgnoreCase)) { continue }
            $point = Get-ShellElementCenter $entry
            if ([VisualShellGesture]::WindowAt($point.X, $point.Y) -eq $handle) { return $point }
        }
    }
}

function Test-DesktopTransfer([switch]$Recycle) {
    $folder = New-ShellTestFolder 'Desktop transfer'
    $name = 'FolderDock-' + [Guid]::NewGuid().ToString('N') + '.txt'
    $source = Join-Path $folder $name
    $desktopCopy = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) $name
    $message = 'Disposable FolderDock transfer ' + [Guid]::NewGuid().ToString('N')
    [IO.File]::WriteAllText($source, $message)
    if ([IO.File]::Exists($desktopCopy)) { throw 'The disposable desktop name already exists.' }

    $shell = New-Object -ComObject Shell.Application
    $bin = $shell.NameSpace(10)
    $binWindow = $null
    $shell.MinimizeAll()
    try {
        $items = Wait-VisualCondition 'the Windows desktop icon view' {
            $handle = [VisualShellGesture]::DesktopItems()
            if ($handle -ne [IntPtr]::Zero) { return $handle }
        }
        $view = [Windows.Automation.AutomationElement]::FromHandle($items)
        if ($Recycle) {
            $iconPoint = Get-DesktopRecyclePoint $view $bin
            if ($iconPoint) {
                Write-Host 'Recycle Bin drop target: exposed desktop icon.'
            } else {
                Write-Host 'Recycle Bin drop target: open Recycle Bin window (the desktop icon has no accessible bounds).'
                $binWindow = Open-TestExplorer $bin.Self.Path 'shell:RecycleBinFolder'
                Save-VisualFrame 'The actual Windows Recycle Bin is open for the drop'
            }
        }
        $popup = Open-VisualPopup -Folder $folder
        $from = Get-ShellElementCenter (Get-ShellFixtureItem $popup $name)
        if ([VisualShellGesture]::RootAt($from.X, $from.Y) -ne [IntPtr]$popup.Current.NativeWindowHandle) {
            throw 'The disposable source is not exposed.'
        }
        if ($Recycle) {
            $to = if ($binWindow) {
                Wait-VisualCondition 'an exposed empty part of the Recycle Bin window' {
                    Get-ShellDestinationPoint $binWindow $bin.Self.Path -BackgroundOnly
                }
            } else { $iconPoint }
            $operation = 'recycle'
        } else {
            $to = Wait-VisualCondition 'an exposed empty part of the Windows desktop' { Get-DesktopBackgroundPoint $items }
            $operation = 'copy'
        }
        Write-Host "Desktop transfer: delivering $operation to the checked Shell target."
        Invoke-ShellDrag $from $to $operation {
            if ($binWindow) {
                if ($binWindow.Document.Folder.Self.Path -ne $bin.Self.Path -or
                    [VisualShellGesture]::RootAt($to.X, $to.Y) -ne [IntPtr]$binWindow.HWND) {
                    throw 'The Recycle Bin window moved or was obscured before the drop.'
                }
                return
            }
            if ([VisualShellGesture]::WindowAt($to.X, $to.Y) -ne $items) { throw 'Desktop drop point is obscured.' }
            if ($Recycle) {
                if ((Get-DesktopRecyclePoint $view $bin) -ne $to) { throw 'The Recycle Bin icon moved.' }
            } elseif ([IntPtr]([Windows.Automation.AutomationElement]::FromPoint($to)).Current.NativeWindowHandle -ne $items) {
                throw 'The desktop drop point is no longer empty.'
            }
        } {
            if ($Recycle) { return ![IO.File]::Exists($source) }
            [IO.File]::Exists($desktopCopy)
        }
        Write-Host "Desktop transfer: $operation completed at the filesystem."
        if ($Recycle) {
            Write-Host 'Recycle Bin: looking up the exact disposable file and its original directory.'
            $recycled = Wait-VisualCondition 'the unique test file and its original directory in the Recycle Bin' {
                Find-RecycledFixture $bin $folder $name
            }
            Write-Host 'Recycle Bin: found the disposable file.'
            Save-VisualFrame 'The Windows Recycle Bin received the disposable file'
            Write-Host 'Recycle Bin: requesting restoration of that file.'
            $recycled.InvokeVerb('undelete')
            Write-Host 'Recycle Bin: restore request returned.'
            $null = Wait-VisualCondition 'restoring that file with its original contents' {
                [IO.File]::Exists($source) -and [IO.File]::ReadAllText($source) -ceq $message
            }
        } else {
            if ([IO.File]::ReadAllText($source) -cne $message -or [IO.File]::ReadAllText($desktopCopy) -cne $message) {
                throw 'Copying to the desktop did not preserve the file contents.'
            }
            Save-VisualFrame 'Verified the copy on the Windows desktop'
        }
    } finally {
        try {
            if ($Recycle -and ![IO.File]::Exists($source)) {
                $remaining = Find-RecycledFixture $bin $folder $name
                if ($remaining) { $remaining.InvokeVerb('undelete') }
            }
            if ([IO.File]::Exists($desktopCopy) -and [IO.File]::ReadAllText($desktopCopy) -ceq $message) {
                [IO.File]::Delete($desktopCopy)
            }
        } finally {
            if ($binWindow -and $binWindow.Document.Folder.Self.Path -eq $bin.Self.Path) { $binWindow.Quit() }
            Write-Host 'Desktop transfer: restoring minimized windows.'
            $shell.UndoMinimizeALL()
            Write-Host 'Desktop transfer: cleanup finished.'
        }
    }
}

function Invoke-ShellInteractions {
    Initialize-ShellGesture
    Invoke-VisualScenario 'shell-context-menu' { Test-ShellContextMenu }
    Invoke-VisualScenario 'shell-context-outside-dismiss' { Test-ShellContextMenu -DismissOutside }
    Invoke-VisualScenario 'shell-context-copy-dismiss' { Test-ShellContextMenu -Copy }
    Invoke-VisualScenario 'shell-context-copy-pinned' { Test-ShellContextMenu -Copy -Pinned }
    foreach ($operation in @('copy', 'move', 'link', 'cancel', 'group-copy', 'folder-copy', 'shortcut-copy', 'search-copy')) {
        Invoke-VisualScenario "explorer-drag-$operation" { Test-ShellTransfer $operation }
    }
    Invoke-VisualScenario 'desktop-drag-copy' { Test-DesktopTransfer }
    Invoke-VisualScenario 'desktop-recycle-bin-drop' { Test-DesktopTransfer -Recycle }
}
