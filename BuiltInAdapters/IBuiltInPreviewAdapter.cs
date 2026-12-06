using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal interface IBuiltInPreviewAdapter : IPreviewTarget
{
    string Id { get; }
    string Name { get; }
    bool TogglesOnRepeat => false;
}
