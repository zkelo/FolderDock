using System;

namespace FolderDock;

public static class ShortcutFactory
{
    public static string CreateFolderShortcut(string folderPath, string outputDir)
    {
        var executable = Environment.ProcessPath ?? throw new InvalidOperationException(Loc.Get("Exe_PathError"));
        return ShellFolderLink.Create(folderPath, outputDir, executable, drive => Loc.Format("Drive_Name", drive));
    }

    public static string? ReadFolderFromShortcut(string lnkPath) => ShellFolderLink.ReadFolder(lnkPath);
}
