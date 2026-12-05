using System;
using FolderDock.Core;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Windowing;
using VirtualKey = Windows.System.VirtualKey;

namespace FolderDock;

/// <summary>Keeps the folder visible across a viewer's foreground window handoff.</summary>
internal sealed class PopupPreviewFocus : IDisposable
{
    private static readonly TimeSpan HandoffTimeout = TimeSpan.FromSeconds(5);
    private static readonly TimeSpan ActivationGrace = TimeSpan.FromMilliseconds(350);
    private readonly PopupChrome _popup;
    private readonly PreviewIntegration _preview;
    private PreviewSettings? _requestedViewer;
    private readonly OverlappedPresenter _presenter;
    private readonly DispatcherQueueTimer _timer;
    private readonly Action _dismiss;
    private long _launchDeadline;
    private long _activationDeadline;
    private bool _viewerIdentified;
    private long? _foregroundChangedAt;
    private bool _followingViewer;
    private nint _viewer;
    private nint _returnWindow;

    public PopupPreviewFocus(PopupChrome popup, DispatcherQueue queue, PreviewIntegration preview, Action dismiss)
    {
        _popup = popup;
        _preview = preview;
        _presenter = (OverlappedPresenter)popup.AppWindow.Presenter;
        _dismiss = dismiss;
        _timer = queue.CreateTimer();
        _timer.Interval = TimeSpan.FromMilliseconds(120);
        _timer.Tick += CheckForeground;
    }

    public void BeginHandoff(PreviewSettings viewer)
    {
        _requestedViewer = viewer;
        _viewer = _returnWindow = 0;
        _followingViewer = false;
        _viewerIdentified = false;
        _foregroundChangedAt = null;
        _launchDeadline = Environment.TickCount64 + (long)HandoffTimeout.TotalMilliseconds;
        Trace("BeginHandoff");
        _timer.Start();
        _presenter.IsAlwaysOnTop = false;
    }

    public bool TryFollowViewer()
    {
        if (_followingViewer) return true;
        if (_requestedViewer is null) return false;

        var now = Environment.TickCount64;
        var foreground = Native.GetForegroundWindow();
        if (ObserveViewerLaunch(foreground, now) == PreviewForegroundChange.Dismiss)
        {
            Reset("outside activation");
            return false;
        }

        // If Windows has not finished switching windows, resolve the owner on
        // the next tick. Known viewers can receive focus long after opening.
        _followingViewer = true;
        _activationDeadline = now + (long)ActivationGrace.TotalMilliseconds;
        _timer.Start();
        return true;
    }

    private bool? IsViewerWindow(nint window)
    {
        if (_requestedViewer is null) return false;
        Native.GetWindowThreadProcessId(window, out var processId);
        return _preview.IsViewerProcess(_requestedViewer, processId);
    }

    public bool CanToggleRequestedViewer(nint window)
    {
        if (window == 0 || _requestedViewer is null) return false;
        Native.GetWindowThreadProcessId(window, out var processId);
        return _preview.CanToggleFromViewer(_requestedViewer, processId);
    }

    public void ReturnToPopup()
    {
        if (!_followingViewer || Native.GetForegroundWindow() != _popup.Hwnd) return;
        Trace("ReturnToPopup");
        // A launcher can briefly return focus between its bootstrap window and
        // the actual preview. Keep the requested viewer identity across that return.
        _followingViewer = false;
        _foregroundChangedAt = null;
        _viewer = _returnWindow = 0;
        if (_viewerIdentified || Environment.TickCount64 >= _launchDeadline)
        {
            _timer.Stop();
            _presenter.IsAlwaysOnTop = true;
        }
        _viewerIdentified = false;
    }

    private void CheckForeground(DispatcherQueueTimer sender, object args)
    {
        var now = Environment.TickCount64;
        if (!_followingViewer)
        {
            // A nonactivating viewer may still cover the popup. Leave the
            // popup below it until the next interaction with the folder.
            if (now >= _launchDeadline) _timer.Stop();
            return;
        }

        var foreground = Native.GetForegroundWindow();
        if (foreground == _popup.Hwnd)
        {
            // Activation notifications may precede the native foreground change.
            if (_viewer != 0 || now >= _activationDeadline) ReturnToPopup();
            return;
        }

        if (_returnWindow != 0)
            ObserveReturnWindow(foreground);
        else if (_viewer != 0)
            ObserveTrackedViewer(foreground, now);
        else if (ObserveViewerLaunch(foreground, now) == PreviewForegroundChange.Dismiss)
            Dismiss("outside foreground before viewer");
    }

    private PreviewForegroundChange ObserveViewerLaunch(nint foreground, long now)
    {
        if (foreground == 0 || foreground == _popup.Hwnd) return PreviewForegroundChange.Wait;

        var belongs = IsViewerWindow(foreground);
        var change = PreviewForeground.OnLaunch(belongs, now < _launchDeadline, IsUserSwitchingAwayFromFolder());
        if (change == PreviewForegroundChange.FollowViewer) TrackWindow(foreground, belongs);
        return change;
    }

    private void ObserveReturnWindow(nint foreground)
    {
        // After the viewer closes, Windows may leave no window in the foreground.
        if (foreground == 0) return;
        if (foreground != _returnWindow && IsViewerWindow(foreground) == true)
            TrackWindow(foreground, true);
        else if (foreground != _returnWindow || IsUserSwitchingAwayFromFolder())
            Dismiss("left return window");
    }

    private void ObserveTrackedViewer(nint foreground, long now)
    {
        var viewerVisible = Native.IsWindowVisible(_viewer);
        if (foreground == _viewer && viewerVisible)
        {
            // Process.Start may return just after the first activation.
            if (!_viewerIdentified) _viewerIdentified = IsViewerWindow(foreground) == true;
            _foregroundChangedAt = null;
            return;
        }

        // A visible viewer may be in the middle of an activation transition.
        // Once its known HWND is hidden, the next physical click can already
        // arrive at the folder, so restore its position without that delay.
        _foregroundChangedAt ??= now;
        var switching = IsUserSwitchingAwayFromFolder();
        if (!switching && (viewerVisible || !_viewerIdentified) && now - _foregroundChangedAt < ActivationGrace.TotalMilliseconds)
            return;
        if (foreground == _viewer) foreground = 0;
        var belongs = foreground == 0 ? null : IsViewerWindow(foreground);
        var change = PreviewForeground.Evaluate(foreground != 0, belongs, viewerVisible,
            _viewerIdentified, now < _launchDeadline, switching);
        ApplyTrackedChange(change, foreground, belongs);
    }

    private void ApplyTrackedChange(PreviewForegroundChange change, nint foreground, bool? belongs)
    {
        switch (change)
        {
            case PreviewForegroundChange.FollowViewer:
                TrackWindow(foreground, belongs);
                break;
            case PreviewForegroundChange.KeepFolder:
                if (_returnWindow != foreground || !_presenter.IsAlwaysOnTop) Trace("KeepFolder");
                _returnWindow = foreground;
                if (!_presenter.IsAlwaysOnTop) _presenter.IsAlwaysOnTop = true;
                break;
            case PreviewForegroundChange.Dismiss:
                Dismiss("left viewer");
                break;
        }
    }

    private void TrackWindow(nint window, bool? belongsToViewer)
    {
        _viewer = window;
        _viewerIdentified = belongsToViewer == true;
        _foregroundChangedAt = null;
        _returnWindow = 0;
        Trace("TrackWindow");
        if (_presenter.IsAlwaysOnTop) _presenter.IsAlwaysOnTop = false;
    }

    private void Dismiss(string reason)
    {
        Reset(reason);
        _dismiss();
    }

    private bool IsUserSwitchingAwayFromFolder()
    {
        if (IsPressed(VirtualKey.Menu) || IsPressed(VirtualKey.LeftWindows) || IsPressed(VirtualKey.RightWindows))
            return true;
        if (!IsPressed(VirtualKey.LeftButton) && !IsPressed(VirtualKey.RightButton) && !IsPressed(VirtualKey.MiddleButton))
            return false;
        return !Native.GetCursorPos(out var cursor) ||
            Native.GetAncestor(Native.WindowFromPoint(cursor), Native.GA_ROOT) != _popup.Hwnd;
    }

    private static bool IsPressed(VirtualKey key) => Native.GetAsyncKeyState((int)key) < 0;

    private void Trace(string stage)
    {
        if (!PopupDiagnostics.IsEnabled) return;
        var foreground = Native.GetForegroundWindow();
        Native.GetWindowThreadProcessId(foreground, out var processId);
        PopupDiagnostics.Write(_popup.Hwnd, "Preview " + stage,
            $"viewer={_requestedViewer?.ViewerId} foreground=0x{foreground:X} foregroundPid={processId} " +
            $"viewer=0x{_viewer:X} identified={_viewerIdentified} returnWindow=0x{_returnWindow:X} " +
            $"following={_followingViewer} launchRemainingMs={_launchDeadline - Environment.TickCount64}");
    }

    public void Reset([System.Runtime.CompilerServices.CallerMemberName] string reason = "")
    {
        if (_requestedViewer is not null) Trace("Reset: " + reason);
        _timer.Stop();
        _requestedViewer = null;
        _followingViewer = false;
        _viewer = _returnWindow = 0;
        _foregroundChangedAt = null;
        if (!_presenter.IsAlwaysOnTop) _presenter.IsAlwaysOnTop = true;
    }

    public void Dispose()
    {
        _timer.Stop();
        _timer.Tick -= CheckForeground;
    }
}
