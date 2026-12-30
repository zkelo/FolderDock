![FolderDock logo](Assets/FolderDock.png)

# FolderDock

[![GitHub License](https://img.shields.io/github/license/zkelo/folderdock)](LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/zkelo/folderdock)](https://github.com/zkelo/FolderDock/releases)
![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/zkelo/folderdock/total)
[![CodeFactor](https://www.codefactor.io/repository/github/zkelo/folderdock/badge)](https://www.codefactor.io/repository/github/zkelo/folderdock)
[![XERJ Corpus Hub contributor](https://hub.xerj.org/contributors/zkelo/badge.svg)](https://hub.xerj.org/contributors/zkelo)

**English** | [Русский](README.ru.md)

Give each folder its own button on the Windows 11 taskbar. One click opens its contents beside the taskbar on that monitor.

## Getting started

1. Download the **x64** or **ARM64** installer for your PC from [Releases](https://github.com/zkelo/FolderDock/releases).
2. Open FolderDock, choose **Add folder**, and pick a folder.
3. Right-click the folder and choose **Pin to taskbar** if Windows offers it. Otherwise, click **Show shortcut** and use the shortcut’s context menu in File Explorer. Click the pinned icon to see the folder’s contents.

Future releases require signing through [SignPath.io](https://about.signpath.io) with a certificate from [SignPath Foundation](https://signpath.org). [Code signing policy](developer/README.md#code-signing-policy)

## What you can do

- **Browse folders.** Scroll through every visible item, even in folders with thousands of files. FolderDock loads nearby thumbnails as you scroll. Switch between thumbnails and a compact list, enter subfolders, go back, or open the current folder in File Explorer. Files open in their default apps, and supported viewers can browse neighboring files.
- **Default folder view.** Choose **Grid** or **List** in the manager. The choice applies to folders and subfolders without a saved view. Switching views in a folder saves that choice for that folder, even if you change the default later.
- **Search and sort.** Click the search box or press **Ctrl+F** to search names across subfolders. Results show relative paths for the first 500 matches. Each folder remembers its view and sort order by name, date added, or date modified, with folders first or mixed with files. Switching views or sorting keeps your selection and your place in the folder.
- **Navigate with the keyboard.** Press **↑** from the first list item or top row of tiles to focus search. **↓** in search selects the first item. Press **↑** again from search to reach Pin. Use **←** and **→** to move between header controls, including Back in a subfolder. In search, these keys move the caret until it reaches the edge of the text.
- **Work with files.** Use the arrow keys to select items, **Shift+arrow** to extend the selection, and **Enter** to open the focused item. A soft background marks every selected row or tile. A short bar at the leading edge shows keyboard focus, even when **Ctrl+arrow** moves it outside the selection. Drag a selection box around several items and hold **Ctrl** to add more. Drag files, folders, or shortcuts to Explorer, the desktop, the Recycle Bin, or another app to copy, move, or create shortcuts. Right-click for Explorer commands, sharing, and installed extensions. The folder refreshes after changes.
- **Control the popup.** Pin it to keep it on top. An unpinned popup closes when you click outside. Click its taskbar button or **×** to close it. **Esc** clears a search first, then closes the popup.
- **Manage shortcuts.** Click **Show shortcut** to select it in File Explorer, where **F2** renames it. To remove the shortcut, right-click its row in the manager and choose **Delete**. Shortcuts to missing folders drop from the list. Grid and list views show the Windows icons assigned to shortcuts.
- **Use your Windows setup.** The popup follows the taskbar edge and scaling on each monitor. It uses your preferred Windows language, accent color, light or dark theme, transparency, and contrast settings.
- **Background startup.** Enable background startup for faster opening after Windows sign-in.

## Quick file previews

1. In the FolderDock manager, find **Quick preview with Space**. Preview is off by default.
2. Select **QuickLook** and start [QuickLook for Windows](https://github.com/QL-Win/QuickLook). For a different viewer, select **Choose an installed application…** and pick an `.exe` that opens a file passed to it. Try the choice with **Test with a file…**.
3. In a folder, point to a file or select it with the arrow keys in the grid, list, or search results, then press **Space**. Your viewer opens the preview.

## Languages

FolderDock and its installer support **75 languages**, including both Simplified and Traditional Chinese, Brazilian and European Portuguese, and Cyrillic and Latin Serbian. Arabic, Hebrew, Persian, Pashto and Urdu use a right-to-left layout.

Choose the installer language when Setup starts. The app follows your Windows preferred languages independently. To change it, move your language up in **Settings → Time & language → Language & region** and restart FolderDock. English is the fallback.

## Updates

FolderDock checks GitHub for updates every 24 hours while it runs, even with the manager closed. If the PC was asleep or FolderDock was stopped, it catches up after wake or on the next launch. You can also use **Check for updates** at any time.

Turn on **Download and install updates automatically** to let FolderDock download, verify and install new versions in the background. FolderDock restarts without opening the manager. Windows may ask for administrator approval if the app is installed for all users.

Automatic installation is off by default. In that case the manager asks for confirmation before downloading. If it is closed, you’ll see the offer the next time you open it during that session.

## For developers

[Developer guide](developer/README.md) · [Developing plugins](developer/preview-plugins.md) · [Architecture](developer/architecture.md)
