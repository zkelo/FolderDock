![FolderDock logo](Assets/FolderDock.png)

# FolderDock

[![GitHub License](https://img.shields.io/github/license/zkelo/folderdock)](LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/zkelo/folderdock)](https://github.com/zkelo/FolderDock/releases)
![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/zkelo/folderdock/total)
[![CodeFactor](https://www.codefactor.io/repository/github/zkelo/folderdock/badge)](https://www.codefactor.io/repository/github/zkelo/folderdock)

**English** | [Русский](README.ru.md)

Give each folder its own button on the Windows 11 taskbar. One click opens its contents beside the taskbar on that monitor.

## Getting started

1. Download the **x64** or **ARM64** installer for your PC from [Releases](https://github.com/zkelo/FolderDock/releases).
2. Open FolderDock, choose **Add folder**, and pick a folder.
3. Right-click that folder in the manager and choose **Pin to taskbar**. Click its taskbar icon to see its contents.

## What you can do

- **Browse folders.** Switch between thumbnails and a compact list, enter subfolders, go back, or open the current folder in File Explorer. Files open in their default apps, and supported viewers can browse neighboring files.
- **Search and sort.** Press **Ctrl+F** to search names across subfolders. Results show relative paths. Each folder remembers its view and sort order by name, date added, or date modified, with folders first or mixed with files.
- **Work with files.** Drag a selection box around several items and hold **Ctrl** to add more. Drag files, folders, or shortcuts to Explorer, the desktop, the Recycle Bin, or another app to copy, move, or create shortcuts. Right-click for Explorer commands, sharing, and installed extensions. The folder refreshes after changes.
- **Control the popup.** Pin it to keep it on top. An unpinned popup closes when you click outside. Click its taskbar button or **×** to close it. **Esc** clears a search first, then closes the popup.
- **Manage shortcuts.** In the manager, reveal, rename, or delete a folder shortcut. Shortcuts to missing folders drop from the list. Grid and list views show the Windows icons assigned to shortcuts.
- **Use your Windows setup.** The popup follows the taskbar edge and scaling on each monitor. It uses the system language (English, Russian, or Ukrainian), accent color, light or dark theme, transparency, and contrast settings.
- **Startup and updates.** Enable background startup for faster opening after sign-in. Check for updates manually or automatically and choose when to install an available version.

## Quick file previews

Point to a file in the grid, list, or search results and press **Space**. The selected application opens its own preview window.

1. Open **Quick preview with Space** in the FolderDock manager. The default is **Off**.
2. Select **QuickLook**, **PowerToys Peek**, or **Choose an installed application…**. For the last option, pick a viewer whose `.exe` accepts a file path.
3. Choose **Test with a file…** and select a file the viewer supports.

Start QuickLook before using it. For Peek, install PowerToys 0.96 or later. [QuickLook](https://github.com/QL-Win/QuickLook) · [PowerToys Peek](https://learn.microsoft.com/en-us/windows/powertoys/peek)

## Yandex Disk sync status

Pin the folder registered by Yandex Disk 4.0 in Windows, or one of its subfolders. Small indicators beside files and folders show the status reported by Windows in grid view, list view and search results. For example, an item can be cloud-only or available on this PC. A clock means the item is waiting to upload or download. The syncing indicator appears during a transfer. Items with an unknown status have no indicator.

Status appears automatically, even with quick preview turned off. FolderDock reads status information locally. For files Windows marks as needing a download to read, FolderDock uses a file-type icon in place of a content thumbnail. [Yandex Disk on Windows](https://yandex.com/support/yandex-360/customers/disk/4/windows/en/synchronization/status)

## For developers

[Developer guide](developer/README.md) · [Developing adapters](developer/preview-plugins.md) · [Architecture](developer/architecture.md)
