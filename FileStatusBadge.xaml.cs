using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

public sealed partial class FileStatusBadge : UserControl
{
    private string _state = string.Empty;

    public FileStatusBadge()
    {
        InitializeComponent();
        Visibility = Visibility.Collapsed;
        Loaded += (_, _) => RenderState();
    }

    public string State
    {
        get => _state;
        set
        {
            _state = value ?? string.Empty;
            Visibility = _state.Length == 0 ? Visibility.Collapsed : Visibility.Visible;
            RenderState();
        }
    }

    private void RenderState()
    {
        if (_state.Length > 0) VisualStateManager.GoToState(this, _state, false);
    }
}
