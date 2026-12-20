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

При загрузке настроек [PreviewSettingsJson](../FolderDock.Infrastructure/PreviewSettingsJson.cs) сверяет идентификаторы с каталогом плагинов. Для отдельной программы [PreviewExecutablePath](../FolderDock.Infrastructure/PreviewExecutablePath.cs) проверяет формат абсолютного пути к `.exe`. При выборе и запуске программа должна существовать. [Тесты настроек](../tests/FolderDock.Infrastructure.Tests/JsonSettingsStoreTests.cs) охватывают в том числе временно недоступный путь.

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
| `Name` | Верните название для меню, например `"QuickLook"`. FolderDock покажет его без изменений на любом языке интерфейса. Название можно менять независимо от сохранённого идентификатора. |
| `ShowAsync(settings, file)` | Получает проверенный каталогом полный путь и передаёт команду переключения просмотра. QuickLook не нужны дополнительные настройки для конкретного файла. |
| `IsViewerProcess(settings, processId)` | Сверяет идентификатор и время запуска процесса активного окна с процессом сервера, принявшего запрос. Если просмотрщик перенаправил запрос неизвестному процессу, плагин может вернуть `null`. |
| `TogglesOnRepeat` | Возвращает `true`, поскольку повторная передача того же файла переключает просмотр. Для программ без такого поведения оставьте значение по умолчанию `false`. |

Имя канала состоит из `QuickLook.App.Pipe.` и идентификатора пользователя Windows (SID). Сообщение — одна строка в UTF-8. Например, для файла `C:\Мои файлы\отчёт.txt` передайте `QuickLook.App.PipeMessages.Toggle|C:\Мои файлы\отчёт.txt` и завершите строку переводом строки. Путь передаётся целиком, без дополнительных кавычек. Формат сообщения можно сверить с [кодом сервера QuickLook](https://github.com/QL-Win/QuickLook/blob/688478dc9beb38c1136510d2b1284454656718d4/QuickLook/PipeServerManager.cs). Успешная запись подтверждает отправку запроса. Способность QuickLook показать конкретный формат проверяется отдельно.

## 4. Создайте файл с полной реализацией

Откройте `BuiltInPlugins/QuickLook/QuickLookPlugin.cs` в учебной копии. Здесь вы воспроизводите существующий пример, поэтому замените содержимое **этого файла** кодом ниже. В проекте должен остаться один класс `QuickLookPlugin`. Команды ниже создают папку и открывают файл из корня репозитория.

```powershell
New-Item -ItemType Directory -Force .\BuiltInPlugins\QuickLook | Out-Null
notepad .\BuiltInPlugins\QuickLook\QuickLookPlugin.cs
```

```csharp
using System;
using System.IO;
using System.IO.Pipes;
using System.Runtime.InteropServices;
using System.Security.Principal;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInPlugins;

internal sealed class QuickLookPlugin : IBuiltInPreviewPlugin
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";
    private volatile ProcessIdentity? _server;

    public string Id => "QuickLook";
    public bool TogglesOnRepeat => true;
    public string Name => "QuickLook";
    public bool? IsViewerProcess(PreviewSettings settings, int processId) => _server?.Matches(processId) == true;

    public Task ShowAsync(PreviewSettings settings, string file)
    {
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        return SendToggleAsync("QuickLook.App.Pipe." + sid, file);
    }

    internal async Task SendToggleAsync(string pipeName, string path)
    {
        try
        {
            using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
                PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
            await pipe.ConnectAsync(1000).ConfigureAwait(false);
            _server = GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId)
                ? ProcessIdentity.Capture((int)processId) : null;
            await WriteToggleAsync(pipe, path).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
        {
            throw new ViewerUnavailableException(Name, ex);
        }
    }

    private static async Task WriteToggleAsync(Stream pipe, string path)
    {
        var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
        using var writeDeadline = new CancellationTokenSource(TimeSpan.FromSeconds(3));
        try
        {
            await pipe.WriteAsync(message, writeDeadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException ex) when (writeDeadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook connected but did not read the preview request in time.", ex);
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);
}
```

Почему при втором просмотре важно проверить процесс ещё раз? Windows может выдать прежний PID другой программе. Поэтому плагин запоминает и PID сервера канала, и время его запуска. Подключение ограничено текущим пользователем, клиент использует анонимный уровень олицетворения. Плагин ждёт подключения одну секунду и даёт до трёх секунд на запись. Если канал недоступен, плагин передаёт в `ViewerUnavailableException` имя программы и исходную ошибку. В том же окне ошибки FolderDock называет просмотрщик и сразу показывает исходный текст ошибки, тип исключения и код HRESULT в шестнадцатеричном виде. Используется непосредственно вложенное исключение, чтобы сохранить сообщение о таймауте подключения или записи. Ошибка соединения не обязательно означает, что просмотрщик не запущен. Файл читает и показывает сам просмотрщик.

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

**Что должно получиться.** В окне управления в разделе **Быстрый просмотр по пробелу** есть пункт **QuickLook**. Выберите его и перезапустите FolderDock. Выбор должен сохраниться. Если сохранённый плагин больше не зарегистрирован, появится **Выключен**. [Формат настроек](../FolderDock.Core/PreviewSettings.cs)

## Как проверить изменение в Windows

Открыть папку в только что собранной версии можно командой `& (Join-Path $out FolderDock.exe) --folder (Get-Location).Path` из корня репозитория. В окне FolderDock появится ваша учебная папка.

1. Запустите QuickLook и выберите в FolderDock пункт **QuickLook**. Нажмите **Проверить на файле…** и укажите текстовый файл с пробелами или кириллицей в имени. Видите ли вы именно его текст?
2. Откройте закреплённую папку. Наведите указатель на файл и нажмите **Пробел** в сетке, затем повторите в списке. Закройте просмотр и продолжите работу в той же папке. Проверьте файл в результатах поиска. Если создать в разных подпапках два одноимённых файла с разным текстом, ошибку в пути будет легко заметить.
3. Повторите запрос просмотра для того же файла и проверьте, что окно QuickLook закрылось. Завершите QuickLook и повторите **Проверить на файле…**. В том же окне ошибки FolderDock должны отображаться имя QuickLook, исходный текст ошибки, тип исключения и код HRESULT. Запустите программу снова и повторите проверку.
4. Изучите [запись визуальной проверки Windows](../.github/workflows/visual.yml) в PR. Тест использует настоящие окна управления и папки. При выборе установленной программы отдельный тестовый просмотрщик получает путь как аргумент. Для QuickLook тестовый процесс принимает сообщение штатного плагина через именованный канал. В Windows на GitHub отдельный сценарий запускает официальную переносимую версию QuickLook и проверяет по пикселям показанный в её окне PNG. Для другой сборки или плагина формата пройдите шаги выше вручную.

## Как предложить поддержку другой программы

Сначала проверьте, как программа принимает файл. Если достаточно передать один путь, пользователи уже могут выбрать установленную программу в FolderDock. Если нужен особый запрос, переделайте пример по шагам ниже.

| Шаг | Что изменить | Как проверить |
| --- | --- | --- |
| 1. Файл | Создайте `BuiltInPlugins/<Name>/<Name>Plugin.cs`. Подставьте имя своей программы вместо обоих `<Name>`. В пространстве имён `FolderDock.BuiltInPlugins` реализуйте `IBuiltInPreviewPlugin`. | Задайте собственные имя класса, отображаемое `Name` и постоянный `Id`. Не занимайте существующие идентификаторы и зарезервированные значения настроек. |
| 2. Запрос | Вместо кода для канала QuickLook в `ShowAsync` используйте команду программы для открытия файла. Установленный просмотрщик найдите по документированному пути или через его API. | Передайте файл поддерживаемого формата с пробелами в имени. Если программе невозможно отправить файл или запрос просмотра через доступный интерфейс, гарантировать интеграцию нельзя. |
| 3. Фокус | В `IsViewerProcess` используйте информацию, по которой можно установить принадлежность процесса. Сохраняйте `TogglesOnRepeat` равным `false`, пока не проверите, что повторный запрос закрывает просмотр. | Проверьте запуск с нуля и передачу в уже запущенную программу. Для подтверждённого просмотрщика верните `true`, для заведомо чужого процесса — `false`. Если запрос перенаправлен неизвестному процессу, верните `null`. |
| 4. Регистрация | В каталоге добавьте `new <Name>Plugin()` рядом с `new QuickLookPlugin()`. Обновите ожидаемый список и название теста `OffersQuickLookAsTheOnlyBuiltInViewer` в [BuiltInPreviewPluginsTests.cs](../tests/FolderDock.Infrastructure.Tests/BuiltInPreviewPluginsTests.cs). | Пересоберите приложение и выберите просмотрщик в окне управления. Проверьте, что и выбор программы, и отключение просмотра сохраняются после перезапуска. |
| 5. Ошибки и тесты | Проверьте точность переданного пути и поведение при недоступном просмотрщике. Если для работы нужна запущенная программа, при ожидаемой ошибке связи используйте `throw new ViewerUnavailableException(Name, cause)`. | Закройте просмотрщик и попробуйте открыть файл. Проверьте, что в том же окне отображаются имя программы, исходный текст ошибки, тип исключения и код HRESULT. Запустите её и повторите просмотр. |

Если просмотрщику нужен флаг, а затем путь, добавьте в плагин поле и методы из примера ниже. Подключите `System`, `System.IO`, `System.Threading.Tasks`, `FolderDock.Core` и `FolderDock.Infrastructure`. В `ShowAsync` верните `LaunchPreviewAsync(installedPath, previewFlag, file)`. Передайте полный путь к программе и флаг из её документации либо `null`, если флаг не нужен. Соблюдайте порядок аргументов, который ожидает программа.

```csharp
private volatile ProcessIdentity? _startedViewer;

public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
    _startedViewer?.Matches(processId) == true ? true : null;

private Task LaunchPreviewAsync(string executable, string? previewFlag, string file)
{
    if (!Path.IsPathFullyQualified(executable) || !File.Exists(executable))
        throw new FileNotFoundException("Could not find the installed viewer.", executable);

    var start = new System.Diagnostics.ProcessStartInfo(executable) { UseShellExecute = false };
    if (!string.IsNullOrEmpty(previewFlag)) start.ArgumentList.Add(previewFlag);
    start.ArgumentList.Add(file);

    using var process = System.Diagnostics.Process.Start(start)
        ?? throw new InvalidOperationException("The viewer did not start.");
    _startedViewer = ProcessIdentity.Capture(process.Id);
    return Task.CompletedTask;
}
```

`ArgumentList` сохраняет весь путь с пробелами как один аргумент. Сразу после запуска просмотрщика FolderDock запоминает PID и время запуска процесса. Если программа передаёт запрос другому процессу, установите получателя через её интерфейс либо верните `null`. Для уже открытых экземпляров выбранного приложения FolderDock также сверяет путь к работающему файлу. [Код запуска выбранного приложения](../FolderDock.Infrastructure/InstalledApplicationPreview.cs)

Обновите обе языковые версии руководства. В запросе на слияние укажите владельцу репозитория версию просмотрщика, поддерживаемые действия и выполненные проверки. После принятия изменения плагин войдёт в сборку FolderDock. Импорт внешних файлов плагинов во время работы не предусмотрен.

[Руководство разработчика](README.ru.md) · [Руководство пользователя](../README.ru.md)
