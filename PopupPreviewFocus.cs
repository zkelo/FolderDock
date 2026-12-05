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
    private bool _acceptUnidentifiedWindow;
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
        _timer.Start();
        _presenter.IsAlwaysOnTop = false;
    }

    public bool TryFollowViewer()
    {
        if (_followingViewer) return true;
        if (_requestedViewer is null) return false;

        var now = Environment.TickCount64;
        _acceptUnidentifiedWindow = now < _launchDeadline && !IsUserSwitchingWindows();
        var foreground = Native.GetForegroundWindow();
        if (foreground != 0 && foreground != _popup.Hwnd)
        {
            var belongsToViewer = IsViewerWindow(foreground);
            if (!(belongsToViewer ?? _acceptUnidentifiedWindow))
            {
                Reset();
                return false;
            }
            TrackWindow(foreground, belongsToViewer);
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

    public bool IsRequestedQuickLookWindow(nint window) =>
        window != 0 && _requestedViewer?.Mode == PreviewMode.QuickLook && IsViewerWindow(window) == true;

    public void ReturnToPopup()
    {
        if (!_followingViewer) return;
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

        // The desktop can stay without a foreground HWND after a viewer
        // closes. No outside window has been chosen until one actually exists.
        if (foreground == 0 && (_viewer == 0 || _returnWindow != 0)) return;

        if (_returnWindow != 0)
        {
            if (foreground != _returnWindow && IsViewerWindow(foreground) == true)
                TrackWindow(foreground, true);
            else if (foreground != _returnWindow || IsUserSwitchingWindows())
                Dismiss();
            return;
        }

        if (_viewer == 0)
        {
            var belongsToViewer = IsViewerWindow(foreground);
            if (belongsToViewer ?? _acceptUnidentifiedWindow)
                TrackWindow(foreground, belongsToViewer);
            else if (now >= _activationDeadline)
                Dismiss();
            return;
        }

        if (foreground == _viewer)
        {
            // Process.Start may return just after the first activation.
            if (!_viewerIdentified) _viewerIdentified = IsViewerWindow(foreground) == true;
            _foregroundChangedAt = null;
            return;
        }

        // Windows briefly reports no foreground window during activation, and
        // can activate the underlying app just before the viewer is hidden.
        _foregroundChangedAt ??= now;
        if (now - _foregroundChangedAt < ActivationGrace.TotalMilliseconds) return;
        var belongs = foreground == 0 ? null : IsViewerWindow(foreground);
        switch (PreviewForeground.Evaluate(foreground != 0, belongs, Native.IsWindowVisible(_viewer),
            _viewerIdentified, now < _launchDeadline, IsUserSwitchingWindows()))
        {
            case PreviewForegroundChange.FollowViewer:
                TrackWindow(foreground, belongs);
                break;
            case PreviewForegroundChange.KeepFolder:
                _returnWindow = foreground;
                _presenter.IsAlwaysOnTop = true;
                break;
            case PreviewForegroundChange.Dismiss:
                Dismiss();
                break;
        }
    }

    private void TrackWindow(nint window, bool? belongsToViewer)
    {
        _viewer = window;
        _viewerIdentified = belongsToViewer == true;
        _foregroundChangedAt = null;
        _returnWindow = 0;
        if (_presenter.IsAlwaysOnTop) _presenter.IsAlwaysOnTop = false;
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
