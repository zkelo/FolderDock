using FolderDock.Core;

namespace FolderDock.BuiltInPlugins;

internal interface IBuiltInPreviewPlugin : IPreviewTarget
{
    string Id { get; }
    string Name { get; }
    bool TogglesOnRepeat => false;
}
