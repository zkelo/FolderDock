# Как написать плагин быстрого просмотра с нуля

[English](preview-plugins.md) · **Русский**

В этом руководстве вы соберёте [плагин QuickLook](../BuiltInPlugins/QuickLook/QuickLookPlugin.cs). Это единственный встроенный пример для конкретной программы. В конце можно будет навести указатель на файл и нажать **Пробел** в FolderDock. QuickLook откроет именно этот файл в своём окне. Форматы и содержимое окна определяет сам QuickLook.

## 1. Выясните, нужен ли программе плагин

Может ли программа открыть файл, если передать ей путь через командную строку? Нажмите **Быстрый просмотр по пробелу → Выбрать установленную программу…**, укажите её и нажмите **Проверить на файле…**. Если нужный файл открылся, программой уже можно пользоваться. [FolderDock передаёт полный путь одним аргументом](../FolderDock.Infrastructure/InstalledApplicationPreview.cs), в том числе когда в нём есть пробелы.

QuickLook показывает, зачем может понадобиться отдельный плагин. Запущенная программа слушает именованный канал Windows. По одному и тому же каналу FolderDock может передать файл для просмотра и попросить закрыть его повторной командой.

```mermaid
flowchart TD
    Hover["Пробел над файлом"] --> Choice{"Что выбрано?"}
    Test["Проверить на файле"] --> Choice
    Choice -->|Выключен| Stop["Просмотр выключен"]
    Choice -->|QuickLook| Toggle["Передать путь через канал"]
    Choice -->|Указанная программа| Launch["Запустить с путём к файлу"]
    Toggle --> Display["Программа показывает файл"]
    Launch --> Display
    Toggle -->|Нет связи| Error["FolderDock сообщает об ошибке"]
```

## 2. Подготовьте рабочую копию в Windows

Понадобятся Windows 11, Git, [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) и [QuickLook для Windows](https://github.com/QL-Win/QuickLook). Откройте PowerShell в папке, где хотите выполнить упражнение. Команды создадут новую рабочую копию. Исходные файлы в вашей основной папке останутся на месте.

```powershell
git clone https://github.com/zkelo/FolderDock.git FolderDock-lab
Set-Location FolderDock-lab
git switch -c learn-quicklook
```

Проверьте наличие интерфейса командой `Test-Path .\BuiltInPlugins\IBuiltInPreviewPlugin.cs`. Результат `False` означает, что в текущей версии механизм ещё отсутствует. Пока открыт [PR № 28](https://github.com/zkelo/FolderDock/pull/28), в новой копии выполните `git fetch origin pull/28/head`, а затем `git switch -c learn-quicklook-pr FETCH_HEAD`. Интерфейс должен появиться.

## 3. Определите, что должен уметь плагин

Откройте [IBuiltInPreviewPlugin](../BuiltInPlugins/IBuiltInPreviewPlugin.cs) и базовый интерфейс [IPreviewTarget](../FolderDock.Core/IPreviewTarget.cs). Для QuickLook нужно определить пять вещей.

| Член интерфейса | Для чего нужен в QuickLook |
| --- | --- |
| `Id` | Строка `"QuickLook"` сохраняется в поле `preview.mode`. Для нового плагина выберите постоянный уникальный идентификатор с учётом регистра. Значения `Disabled` и `Executable` зарезервированы. Неизвестный идентификатор отключает просмотр. |
| `Name` | Верните название программы `"QuickLook"`. В русском интерфейсе FolderDock покажет **Плагин QuickLook**. Название можно менять независимо от сохранённого идентификатора. |
| `ShowAsync(settings, file)` | Получает проверенный каталогом полный путь и передаёт команду переключения просмотра. QuickLook не нужны дополнительные настройки для конкретного файла. |
| `IsViewerProcess(settings, processId)` | Сравнивает идентификатор процесса активного окна с идентификатором сервера, полученным при подключении к каналу. В другом плагине допустимо вернуть `null`, если программа могла передать запрос неизвестному процессу. |
| `TogglesOnRepeat` | Возвращает `true`, поскольку повторная передача того же файла переключает просмотр. Для программ без такого поведения оставьте значение по умолчанию `false`. |

Имя канала состоит из `QuickLook.App.Pipe.` и идентификатора пользователя Windows (SID). Сообщение — одна строка в UTF-8. Например, для файла `C:\Мои файлы\отчёт.txt` передайте `QuickLook.App.PipeMessages.Toggle|C:\Мои файлы\отчёт.txt` и завершите строку переводом строки. Путь передаётся целиком, без дополнительных кавычек. Формат сообщения можно сверить с [кодом сервера QuickLook](https://github.com/QL-Win/QuickLook/blob/688478dc9beb38c1136510d2b1284454656718d4/QuickLook/PipeServerManager.cs). Успешная запись подтверждает отправку запроса. Способность QuickLook показать конкретный формат проверяется отдельно.

## 4. Создайте файл с полной реализацией

Откройте `BuiltInPlugins/QuickLook/QuickLookPlugin.cs` в учебной копии. Здесь вы воспроизводите существующий пример, поэтому замените содержимое **этого файла** кодом ниже. В проекте должен остаться один класс `QuickLookPlugin`. Команды ниже создают папку и открывают файл из корня репозитория.

```powershell
New-Item -ItemType Directory -Force .\BuiltInPlugins\QuickLook | Out-Null
notepad .\BuiltInPlugins\QuickLook\QuickLookPlugin.cs
```

```csharp
using System.IO.Pipes;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Security.Principal;
using System.Text;
using System.Threading.Tasks;
using System.Threading;
using System;
using FolderDock.Core;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInPlugins;

internal sealed class QuickLookPlugin : IBuiltInPreviewPlugin
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";

    private volatile uint _serverProcessId;

    public string Id => "QuickLook";
    public bool TogglesOnRepeat => true;
    public string Name => "QuickLook";
    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        processId > 0 && (uint)processId == _serverProcessId;

    public async Task ShowAsync(PreviewSettings settings, string file)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException();
        try
        {
            await SendToCurrentUserAsync(file, pid => _serverProcessId = pid).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
        {
            throw new PreviewException(PreviewFailure.QuickLookUnavailable, ex);
        }
    }

    [SupportedOSPlatform("windows")]
    private static async Task SendToCurrentUserAsync(string path, Action<uint> connected)
    {
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        await SendToggleAsync("QuickLook.App.Pipe." + sid, path, connected).ConfigureAwait(false);
    }

    internal static async Task SendToggleAsync(string pipeName, string path, Action<uint>? connected = null)
    {
        using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
            PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
        await pipe.ConnectAsync(1000).ConfigureAwait(false);
        if (connected is not null && OperatingSystem.IsWindows() &&
            GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId))
            connected(processId);

        var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
        using var writeDeadline = new CancellationTokenSource(TimeSpan.FromSeconds(3));
        try
        {
            await pipe.WriteAsync(message, writeDeadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (writeDeadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook connected but did not read the preview request in time.");
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);
}
```

Зачем ограничивать время ожидания? QuickLook может быть закрыт, а запущенная программа может не прочитать запрос. Плагин ждёт подключения одну секунду и даёт до трёх секунд на запись. Канал ограничен текущим пользователем, клиент использует анонимный уровень олицетворения, а идентификатор процесса QuickLook берётся у уже подключённого канала. При ожидаемой ошибке связи плагин сообщает `QuickLookUnavailable`. По этому значению [PreviewErrors](../PreviewErrors.cs) подбирает сообщение на языке пользователя. Сам файл читает QuickLook.

## 5. Зарегистрируйте плагин

В [BuiltInPlugins/BuiltInPreviewCatalog.cs](../BuiltInPlugins/BuiltInPreviewCatalog.cs) найдите конструктор без параметров. Регистрация QuickLook занимает в нём одну строку.

```csharp
public BuiltInPreviewCatalog() : this([new QuickLookPlugin()]) { }
```

В учебной копии эта строка уже есть. Оставьте QuickLook в списке один раз. Когда будете добавлять поддержку другой программы, впишите экземпляр её плагина в этот список рядом с QuickLook. Окно управления получит новые пункты из каталога, поэтому менять его XAML не потребуется. Пункты **Выключен** и **Выбрать установленную программу…** FolderDock добавляет отдельно. [Основной проект](../FolderDock.csproj) компилирует плагин в `FolderDock.exe`.

## 6. Соберите, протестируйте и запустите

Выполните команды из корня репозитория в PowerShell. Выберите архитектуру компьютера, на котором будете запускать FolderDock. Первая строка подходит для x64. На ARM64 используйте вместо неё закомментированную пару значений.

```powershell
$platform, $rid = 'x64', 'win-x64'
# $platform, $rid = 'ARM64', 'win-arm64'
$out = Join-Path $env:TEMP "FolderDock-plugin-lab-$rid"
dotnet restore .\FolderDock.csproj -r $rid -p:Platform=$platform -p:Configuration=Release
dotnet build .\FolderDock.csproj -c Release -r $rid -p:Platform=$platform --no-restore
dotnet test .\tests\FolderDock.Core.Tests\FolderDock.Core.Tests.csproj -c Release
dotnet test .\tests\FolderDock.Infrastructure.Tests\FolderDock.Infrastructure.Tests.csproj -c Release
dotnet publish .\FolderDock.csproj -c Release -r $rid -p:Platform=$platform --no-restore -o $out
```

Когда тесты пройдут, закончите текущие операции в FolderDock и закройте установленную копию. Команда `Get-Process FolderDock -ErrorAction SilentlyContinue | Select-Object Id, Path` покажет оставшийся фоновый процесс и путь к нему. Если нужно, завершите в Диспетчере задач именно прежнюю копию FolderDock. Затем запустите приложение из папки сборки. Иначе запрос может получить уже запущенная версия.

```powershell
& (Join-Path $out FolderDock.exe)
```

**Что должно получиться.** В окне управления в разделе **Быстрый просмотр по пробелу** есть пункт **Плагин QuickLook**. Выберите его и перезапустите FolderDock. Выбор должен сохраниться. Если сохранённый плагин больше не зарегистрирован, появится **Выключен**. [Формат настроек](../FolderDock.Core/PreviewSettings.cs)

## Как проверить изменение в Windows

Открыть папку в только что собранной версии можно командой `& (Join-Path $out FolderDock.exe) --folder (Get-Location).Path` из корня репозитория. В окне FolderDock появится ваша учебная папка.

1. Запустите QuickLook и выберите в FolderDock пункт **Плагин QuickLook**. Нажмите **Проверить на файле…** и укажите текстовый файл с пробелами или кириллицей в имени. Видите ли вы именно его текст?
2. Откройте закреплённую папку. Наведите указатель на файл и нажмите **Пробел** в сетке, затем повторите в списке. Закройте просмотр и продолжите работу в той же папке. Проверьте файл в результатах поиска. Если создать в разных подпапках два одноимённых файла с разным текстом, ошибку в пути будет легко заметить.
3. Повторите запрос просмотра для того же файла и проверьте, что окно QuickLook закрылось. Завершите QuickLook и повторите **Проверить на файле…**. FolderDock должен предложить запустить QuickLook. Запустите программу снова и повторите проверку.
4. Изучите [запись визуальной проверки Windows](../.github/workflows/visual.yml) в PR. Тест использует настоящие окна управления и папки. При выборе установленной программы отдельный тестовый просмотрщик получает путь как аргумент. Для QuickLook тестовый процесс принимает сообщение штатного плагина через именованный канал. Поддержку форматов и поведение окна установленного QuickLook проверьте вручную по шагам выше.

## Как предложить поддержку другой программы

Сначала проверьте, как программа принимает файл. Если достаточно передать один путь, пользователи уже могут выбрать установленную программу в FolderDock. Если нужен особый запрос, переделайте пример по шагам ниже.

| Шаг | Что изменить | Как проверить |
| --- | --- | --- |
| 1. Файл | Создайте `BuiltInPlugins/<Name>/<Name>Plugin.cs`. Подставьте имя своей программы вместо обоих `<Name>`. В пространстве имён `FolderDock.BuiltInPlugins` реализуйте `IBuiltInPreviewPlugin`. | Задайте собственные имя класса, отображаемое `Name` и постоянный `Id`. Не занимайте существующие идентификаторы и зарезервированные значения настроек. |
| 2. Запрос | Вместо кода для канала QuickLook в `ShowAsync` используйте команду программы для открытия файла. Установленный просмотрщик найдите по документированному пути или через его API. | Передайте файл поддерживаемого формата с пробелами в имени. Если программе невозможно отправить файл или запрос просмотра через доступный интерфейс, гарантировать интеграцию нельзя. |
| 3. Фокус | В `IsViewerProcess` используйте информацию, по которой можно установить принадлежность процесса. Сохраняйте `TogglesOnRepeat` равным `false`, пока не проверите, что повторный запрос закрывает просмотр. | Проверьте запуск с нуля и передачу в уже запущенную программу. Для подтверждённого просмотрщика верните `true`, для заведомо чужого процесса — `false`. Если запрос перенаправлен неизвестному процессу, верните `null`. |
| 4. Регистрация | В каталоге добавьте `new <Name>Plugin()` рядом с `new QuickLookPlugin()`. Обновите ожидаемый список и название теста `OffersQuickLookAsTheOnlyBuiltInViewer` в [BuiltInPreviewPluginsTests.cs](../tests/FolderDock.Infrastructure.Tests/BuiltInPreviewPluginsTests.cs). | Пересоберите приложение и выберите просмотрщик в окне управления. Проверьте, что и выбор программы, и отключение просмотра сохраняются после перезапуска. |
| 5. Ошибки и тесты | Добавьте тесты для полного пути и недоступного или зависшего просмотрщика. Для собственной подсказки добавьте причину в [PreviewException.cs](../FolderDock.Core/PreviewException.cs), подберите сообщение в [PreviewErrors.cs](../PreviewErrors.cs) и внесите переводы в [Strings/](../Strings/). | Если программа недоступна, пользователь должен понять, что делать дальше. Сообщение `QuickLookUnavailable` предлагает запустить именно QuickLook. Проверьте пробел над файлом и возврат в окно папки. |

Если по документации просмотрщику нужен флаг, а затем путь, можно использовать в плагине такой вспомогательный метод. Подключите `System`, `System.IO` и `System.Threading.Tasks`. В `ShowAsync` верните результат `LaunchPreviewAsync(installedPath, previewFlag, file, pid => _startedPid = pid)`, где `_startedPid` — поле `private volatile int`. Берите полный путь к установленному приложению и точное значение флага из документации программы. Если флаг не нужен, передайте `null`. При другом порядке аргументов переставьте их согласно документации.

```csharp
private static Task LaunchPreviewAsync(string executable, string? previewFlag,
    string file, Action<int> rememberStartedProcess)
{
    if (!Path.IsPathFullyQualified(executable) || !File.Exists(executable))
        throw new FileNotFoundException("Could not find the installed viewer.", executable);

    var start = new System.Diagnostics.ProcessStartInfo(executable) { UseShellExecute = false };
    if (!string.IsNullOrEmpty(previewFlag)) start.ArgumentList.Add(previewFlag);
    start.ArgumentList.Add(file);

    using var process = System.Diagnostics.Process.Start(start)
        ?? throw new InvalidOperationException("The viewer did not start.");
    rememberStartedProcess(process.Id);
    return Task.CompletedTask;
}
```

Благодаря `ArgumentList` путь с пробелами остаётся одним аргументом. Освобождение дескриптора процесса оставляет просмотрщик работать. Его PID относится к запущенному процессу. Если он передаёт запрос уже открытому окну, установите процесс этого окна через интерфейс программы либо оставьте его неизвестным. При последующих событиях фокуса проверьте, что процесс по-прежнему принадлежит просмотрщику. Эти проверки можно посмотреть в [коде запуска выбранного приложения](../FolderDock.Infrastructure/InstalledApplicationPreview.cs).

Обновите обе языковые версии руководства. В запросе на слияние укажите владельцу репозитория версию просмотрщика, поддерживаемые действия и выполненные проверки. После принятия изменения плагин войдёт в сборку FolderDock. Импорт внешних файлов плагинов во время работы не предусмотрен.

[Руководство разработчика](README.ru.md) · [Руководство пользователя](../README.ru.md)
