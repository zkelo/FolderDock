"""Readable video and report titles for the desktop checks."""
import re

TITLES = {
    "secondary-popup-placement": "Open the folder on the secondary monitor",
    "primary-popup-placement": "Open a folder on the primary monitor",
    "outside-click-dismisses-popup": "Click outside to close the popup",
    "quicklook-preview-plugin": "Preview files with the QuickLook plugin",
    "quicklook-application": "Open the selected image in QuickLook",
    "preview-executable": "Press Space to preview files in the selected application",
    "grid-list": "Switch between grid and list views",
    "shortcut-icon-grid": "Check default and custom shortcut icons in grid view",
    "shortcut-icon-list": "Check default and custom shortcut icons in list view",
    "keep-single-selection": "Keep the selected file when switching views or sorting",
    "keep-group-selection": "Keep selected files and folders when switching views or sorting",
    "keep-scroll-position": "Keep the same files in view when changing layout or sorting",
    "folder-navigation": "Open a subfolder and go back",
    "keyboard-folder-selection": "Select folder items with arrow keys and open with Enter",
    "folder-search-focus": "Open a folder and click to start searching",
    "popup-theme-light": "Select an item in the Windows light theme",
    "popup-theme-dark": "Select an item in the Windows dark theme",
    "popup-high-contrast": "Distinguish keyboard focus and selection in a Windows contrast theme",
    "popup-language-ru": "Open a folder with Russian interface text",
    "popup-language-uk": "Open a folder with Ukrainian interface text",
    "search-click-outside": "Click outside Search to return to the files",
    "pinned-arrow-grid": "Use arrows in a grid immediately after pinning and unpinning",
    "pinned-arrow-list": "Use arrows in a list immediately after pinning and unpinning",
    "keyboard-outline-grid": "Show one thin keyboard outline on a tile",
    "keyboard-outline-list": "Show one thin keyboard outline on a row",
    "recursive-search": "Search a folder and its subfolders",
    "sort-order": "Sort by name or date modified",
    "pinned-popup": "Keep a pinned popup open after clicking outside",
    "live-folder-refresh": "Refresh the file list when files change",
    "close-button-and-escape": "Close the popup with the Close button or Esc",
    "reopen-after-window-close": "Reopen a folder after Windows closes its window",
    "adaptive-search-header": "Check the search box layout in each view",
    "sort-by-date-added": "Sort by date added",
    "open-current-folder-in-explorer": "Open the current folder in File Explorer",
    "open-document-in-default-app": "Open a file in its registered Windows application",
    "toggle-with-folder-shortcut": "Close and reopen a pinned folder using the same shortcut",
    "reveal-shortcut-in-explorer": "Reveal a shortcut in File Explorer and rename it with F2",
    "delete-manager-shortcut": "Delete a shortcut from the manager and preserve its target",
    "shell-context-menu": "Dismiss a file's context menu with Esc, then click outside",
    "shell-context-outside-dismiss": "Click outside an open context menu to close the unpinned popup",
    "shell-context-copy-dismiss": "Copy a file from its context menu, then click outside to close the popup",
    "shell-context-copy-pinned": "Keep a pinned popup open after context-menu Copy and an outside click",
    "explorer-drag-copy": "Drag a file into File Explorer to copy it",
    "explorer-drag-move": "Drag a file into File Explorer to move it",
    "explorer-drag-link": "Drag a file to create a shortcut",
    "explorer-drag-cancel": "Press Esc to cancel a drag",
    "explorer-drag-group-copy": "Select and copy multiple files",
    "explorer-drag-folder-copy": "Copy a folder and its contents",
    "explorer-drag-shortcut-copy": "Copy a shortcut file",
    "explorer-drag-search-copy": "Copy a file from search results",
    "desktop-drag-copy": "Copy a file onto the Windows desktop",
    "desktop-recycle-bin-drop": "Drop a disposable file into the Windows Recycle Bin and restore it",
    "manager-window": "Open the FolderDock manager",
    "background-update-schedule": "Check for updates at background startup and keep the schedule after restarting",
    "automatic-update-preference": "Turn automatic update checks on or off",
    "sign-in-startup-preference": "Change whether FolderDock starts at sign-in",
    "default-folder-view": "Choose a default view and keep a separate view for one folder",
    "preview-viewer-preference": "Choose a quick preview app, restart FolderDock, and turn preview off",
    "manual-update-check": "Check for updates manually",
    "folder-picker-elevated": "Add a folder while running as administrator",
    "create-folder-shortcut": "Create a folder shortcut",
    "shortcut-context-menu": "Open a shortcut's context menu",
    "filter-a-missing-shortcut-target": "Hide a shortcut when its folder is deleted",
    "test-environment": "Set up the test desktop",
    "cleanup": "Clean up after the test",
}

for group, subject in {
    "targets": "file and folder shortcuts",
    "missing": "shortcuts to missing and network targets",
    "namespace": "shortcuts to Windows folders and apps",
    "internet": "internet and app protocol shortcuts",
    "web-icons": "custom and fallback internet shortcut icons",
    "legacy": "installer and legacy shortcut formats",
    "filesystem": "NTFS links and junctions",
}.items():
    for view in ("grid", "list"):
        TITLES[f"shortcut-icons-{group}-{view}"] = f"Check {subject} in {view} view"


def scenario_title(slug):
    secondary = re.fullmatch(r"secondary-popup-placement-(\d+)", slug)
    if secondary:
        return f"Open a folder on secondary monitor {secondary[1]}"
    return TITLES.get(slug, slug.replace("-", " ").capitalize())
