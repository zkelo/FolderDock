using System;
using System.Globalization;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;
using Microsoft.Windows.ApplicationModel.Resources;
using Windows.Foundation;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private readonly TextBlock _buildLabel = new()
    {
        Margin = new Thickness(8, 0, 8, 7),
        FontSize = 12,
        TextAlignment = TextAlignment.Center,
        TextWrapping = TextWrapping.Wrap,
        Opacity = 0.7
    };

    partial void InitializeBuildLabel()
    {
        var resources = new ResourceLoader(ResourceLoader.GetDefaultResourceFilePath(), "PullRequest");
        var template = resources.GetString("Build_TestPullRequest");
        _buildLabel.Text = string.Format(CultureInfo.CurrentCulture, template, AppInfo.PullRequestNumber);
        AutomationProperties.SetAutomationId(_buildLabel, "TestBuildLabel");

        Grid.SetRow(_buildLabel, Root.RowDefinitions.Count);
        Root.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
        Root.Children.Add(_buildLabel);
    }

    partial void AddBuildLabelHeight(int width, ref int height)
    {
        var contentWidth = Math.Max(0, width - Root.BorderThickness.Left - Root.BorderThickness.Right);
        _buildLabel.Measure(new Size(contentWidth, double.PositiveInfinity));
        height += (int)Math.Ceiling(_buildLabel.DesiredSize.Height);
    }
}
