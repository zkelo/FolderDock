using System;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Windowing;
using Windows.System;

namespace FolderDock;

/// <summary>Keeps the folder visible across a viewer's foreground window handoff.</summary>
internal sealed class PopupPreviewFocus : IDisposable
{
    private static readonly TimeSpan HandoffTimeout = TimeSpan.FromSeconds(5);
    private static readonly TimeSpan ActivationGrace = TimeSpan.FromMilliseconds(350);
    private readonly PopupChrome _popup;
    private readonly OverlappedPresenter _presenter;
    private readonly DispatcherQueueTimer _timer;
    private readonly Action _dismiss;
    private long _deadline;
    private long? _foregroundChangedAt;
    private bool _followingViewer;
    private nint _viewer;
    private nint _returnWindow;

    public PopupPreviewFocus(PopupChrome popup, DispatcherQueue queue, Action dismiss)
    {
        _popup = popup;
        _presenter = (OverlappedPresenter)popup.AppWindow.Presenter;
        _dismiss = dismiss;
        _timer = queue.CreateTimer();
        _timer.Interval = TimeSpan.FromMilliseconds(120);
        _timer.Tick += CheckForeground;
    }

    public void BeginHandoff()
    {
        _viewer = _returnWindow = 0;
        _followingViewer = false;
        _foregroundChangedAt = null;
        _deadline = Environment.TickCount64 + (long)HandoffTimeout.TotalMilliseconds;
        _timer.Start();
        _presenter.IsAlwaysOnTop = false;
    }

    public bool TryFollowViewer()
    {
        if (_followingViewer) return true;
        if (!_timer.IsRunning || Environment.TickCount64 >= _deadline || IsUserSwitchingWindows())
        {
            Reset();
            return false;
        }

        // Adapters can forward to a running viewer in another process. Observe
        // the foreground transition without relying on the launcher's PID.
        _followingViewer = true;
        var foreground = Native.GetForegroundWindow();
        if (foreground != _popup.Hwnd) _viewer = foreground;
        return true;
    }

    public void ReturnToPopup()
    {
        if (_followingViewer || !_timer.IsRunning) Reset();
    }

    private void CheckForeground(DispatcherQueueTimer sender, object args)
    {
        var now = Environment.TickCount64;
        if (!_followingViewer)
        {
            // A nonactivating viewer may still cover the popup. Leave the
            // popup below it until the next interaction with the folder.
            if (now >= _deadline) _timer.Stop();
            return;
        }

        var foreground = Native.GetForegroundWindow();
        if (foreground == _popup.Hwnd)
        {
            // Activation notifications may precede the native foreground change.
            if (_viewer != 0 || now >= _deadline) Reset();
            return;
        }

        if (_returnWindow != 0)
        {
            if ((foreground != 0 && foreground != _returnWindow) || IsUserSwitchingWindows())
                Dismiss();
            return;
        }

        if (_viewer == 0 && foreground != 0) _viewer = foreground;
        if (_viewer != 0 && foreground == _viewer)
        {
            _foregroundChangedAt = null;
            return;
        }

        // Windows briefly reports no foreground window during activation, and
        // can activate the underlying app just before the viewer is hidden.
        _foregroundChangedAt ??= now;
        if (now - _foregroundChangedAt < ActivationGrace.TotalMilliseconds) return;
        if (_viewer == 0 && now < _deadline) return;
        if (foreground != 0 && _viewer != 0 && !Native.IsWindowVisible(_viewer) && !IsUserSwitchingWindows())
        {
            // Closing the viewer may restore another window. Keep this folder
            // available without taking keyboard focus away from that window.
            _returnWindow = foreground;
            _presenter.IsAlwaysOnTop = true;
            return;
        }
        Dismiss();
    }

    private void Dismiss()
    {
        Reset();
        _dismiss();
    }

    private static bool IsUserSwitchingWindows() =>
        IsPressed(VirtualKey.LeftButton) || IsPressed(VirtualKey.RightButton) ||
        IsPressed(VirtualKey.MiddleButton) || IsPressed(VirtualKey.Menu) ||
        IsPressed(VirtualKey.LeftWindows) || IsPressed(VirtualKey.RightWindows);

    private static bool IsPressed(VirtualKey key) => Native.GetAsyncKeyState((int)key) < 0;

    public void Reset()
    {
        _timer.Stop();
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
