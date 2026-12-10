using System;
using System.Diagnostics;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Windows.Storage;
using Windows.Storage.Search;
using Windows.System;

namespace FolderDock;

public static class Shell
{
    /// Открытие файла с контекстом соседей по папке: просмотрщики («Фото»
    /// и другие) получают NeighboringFilesQuery и включают листание
    /// стрелками — ровно как при открытии из Проводника. Обычный
    /// ShellExecute открывает файл «в вакууме», и стрелки не работают.
    /// false — запуск не удался (Launcher, в частности, отказывается
    /// запускать исполняемые файлы) → вызывающий откатывается на Open().
    public static async Task<bool> OpenWithNeighborsAsync(string path)
    {
        try
        {
            // «Фото» Windows 11 игнорирует NeighboringFilesQuery при обычном
            // запуске (баг известен, у Files тот же обход): если картинка
            // ассоциирована с «Фото» — открываем через URI ms-photos:viewer,
            // тогда приложение само строит контекст папки и стрелки работают
            if (FileAssociation.IsMicrosoftPhotosDefault(Path.GetExtension(path)))
            {
                var uri = new Uri($"ms-photos:viewer?fileName={Uri.EscapeDataString(path)}");
                if (await Launcher.LaunchUriAsync(uri))
                    return true;
                // «Фото» удалено, но ассоциация осталась — идём общим путём
            }

            var directory = Path.GetDirectoryName(path);
            if (string.IsNullOrEmpty(directory)) return false;

            var file = await StorageFile.GetFileFromPathAsync(path);
            var folder = await StorageFolder.GetFolderFromPathAsync(directory);
            var options = new LauncherOptions
            {
                // Без фильтра типов: приёмник сам выберет, какие соседние
                // файлы ему интересны. Работает для Windows 10 Photos,
                // «Кино и ТВ» и других UWP-просмотрщиков
                NeighboringFilesQuery = folder.CreateFileQueryWithOptions(new QueryOptions())
            };
            return await Launcher.LaunchFileAsync(file, options);
        }
        catch (Exception exception)
        {
            // Папка недоступна/файл исчез/тип не поддержан Launcher'ом —
            // фолбэк на обычный ShellExecute у вызывающего
            Debug.WriteLine($"FolderDock: neighboring-file launch failed: {exception}");
            return false;
        }
    }

    public static void Open(string path)
    {
        try
        {
            using var process = Process.Start(new ProcessStartInfo
            {
                FileName = path,
                UseShellExecute = true
            });
        }
        catch (Exception exception)
        {
            // Ассоциация сломана или файл удалён между показом и кликом;
            // shell сам показывает свой диалог ошибки в большинстве случаев
            Debug.WriteLine($"FolderDock: shell launch failed: {exception}");
        }
    }

    public static void OpenFolder(string folder) =>
        StartExplorer($"\"{folder}\"");

    public static async Task RevealInExplorerAsync(string path, CancellationToken cancellation)
    {
        try
        {
            await ExplorerSelection.RevealAsync(path, cancellation);
        }
        catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { }
        catch (Exception exception)
        {
            Debug.WriteLine($"FolderDock: selecting the shortcut in Explorer failed: {exception}");
        }
    }

    private static void StartExplorer(string arguments)
    {
        try
        {
            using var process = Process.Start(new ProcessStartInfo
            {
                FileName = "explorer.exe",
                Arguments = arguments,
                UseShellExecute = true
            });
        }
        catch (Exception exception)
        {
            // explorer.exe недоступен только в сильно урезанных средах;
            // падать из-за вспомогательного действия не стоит
            Debug.WriteLine($"FolderDock: Explorer launch failed: {exception}");
        }
    }
}
