using System.Text.Json;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class PreviewAdapterTests : IDisposable
{
    private readonly string _directory = Directory.CreateTempSubdirectory("FolderDock-preview-").FullName;

    [Fact]
    public void DirectViewerReceivesAnAbsolutePathAsOneArgument()
    {
        var executable = CreateFile("My Viewer.exe");
        var file = CreateFile("годовой отчёт & (copy).pdf");
        var adapter = PreviewAdapter.FromExecutable(executable);

        var launch = adapter.CreateStartInfo(file);

        Assert.Equal("My Viewer", adapter.Name);
        Assert.Equal(executable, launch.FileName);
        Assert.Equal(_directory, launch.WorkingDirectory);
        Assert.False(launch.UseShellExecute);
        Assert.Equal(new[] { file }, launch.ArgumentList);
    }

    [Fact]
    public void PluginResolvesItsExecutableFromTheManifestAndKeepsArgumentBoundaries()
    {
        var executable = CreateFile(Path.Combine("tools", "Viewer.exe"));
        var file = CreateFile("my photo.jpg");
        var manifest = WriteManifest(new
        {
            version = 1, name = "Photos", program = Path.Combine("tools", "Viewer.exe"),
            arguments = new[] { "--preview", "{file}", "extra argument" }
        });

        var adapter = PreviewAdapter.FromManifest(manifest);
        var launch = adapter.CreateStartInfo(file);

        Assert.Equal("Photos", adapter.Name);
        Assert.Equal(executable, adapter.ProgramPath);
        Assert.Equal(_directory, launch.WorkingDirectory);
        Assert.False(launch.UseShellExecute);
        Assert.Equal(new[] { "--preview", file, "extra argument" }, launch.ArgumentList);
    }

    [Fact]
    public void PluginCanUseAnAbsoluteViewerWithTheDefaultFileArgument()
    {
        var executable = CreateFile("Viewer.exe");
        var file = CreateFile("test.txt");
        var manifest = WriteManifest(new { version = 1, name = "Viewer", program = executable });

        Assert.Equal(new[] { file }, PreviewAdapter.FromManifest(manifest).CreateStartInfo(file).ArgumentList);
    }

    [Fact]
    public void ScriptAdapterPassesTheDocumentAfterTheFixedCompanionScript()
    {
        var interpreter = CreateFile(Path.Combine("tools", "python.exe"));
        CreateFile("preview.py");
        var file = CreateFile("draft & final.py");
        var manifest = WriteManifest(new
        {
            version = 1, name = "Script viewer", program = interpreter,
            arguments = new[] { "preview.py", "{file}" }
        });

        var launch = PreviewAdapter.FromManifest(manifest).CreateStartInfo(file);

        Assert.Equal(interpreter, launch.FileName);
        Assert.Equal(_directory, launch.WorkingDirectory);
        Assert.Equal(new[] { "preview.py", file }, launch.ArgumentList);
    }

    [Theory]
    [InlineData("[]")]
    [InlineData("[null, \"{file}\"]")]
    [InlineData("[\"{file}\", \"{file}\"]")]
    [InlineData("[\"--open={file}\"]")]
    [InlineData("[\"{file}\", \"--open={file}\"]")]
    [InlineData("null")]
    [InlineData("\"{file}\"")]
    public void InvalidArgumentTemplatesAreRejected(string arguments)
    {
        CreateFile("Viewer.exe");
        var manifest = CreateFile("plugin.json",
            $$"""{"version":1,"name":"Viewer","program":"Viewer.exe","arguments":{{arguments}}}""");

        Assert.Throws<FormatException>(() => PreviewAdapter.FromManifest(manifest));
    }

    [Theory]
    [InlineData("{")]
    [InlineData("null")]
    [InlineData("{}")]
    [InlineData("""{"version":2,"name":"Viewer","program":"Viewer.exe"}""")]
    [InlineData("""{"version":1,"name":" ","program":"Viewer.exe"}""")]
    [InlineData("""{"version":1,"name":"Viewer","program":"{file}.exe"}""")]
    [InlineData("""{"version":1,"name":"Viewer","program":"../Viewer.exe"}""")]
    [InlineData("""{"version":1,"name":"Viewer","program":"Viewer.cmd"}""")]
    public void InvalidManifestsGiveAFormatError(string json)
    {
        var manifest = CreateFile("plugin.json", json);

        Assert.Throws<FormatException>(() => PreviewAdapter.FromManifest(manifest));
    }

    [Fact]
    public void MissingProgramAndDeletedFileAreReported()
    {
        var program = Path.Combine(_directory, "missing.exe");
        Assert.Throws<FileNotFoundException>(() => PreviewAdapter.FromExecutable(program));

        var adapter = PreviewAdapter.FromExecutable(CreateFile("Viewer.exe"));
        Assert.Throws<FileNotFoundException>(() => adapter.CreateStartInfo(Path.Combine(_directory, "missing.pdf")));
        Assert.Throws<ArgumentException>(() => adapter.CreateStartInfo("relative.pdf"));
    }

    private string WriteManifest(object value) => CreateFile("plugin.json", JsonSerializer.Serialize(value));

    private string CreateFile(string name, string content = "")
    {
        var path = Path.Combine(_directory, name);
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        File.WriteAllText(path, content);
        return path;
    }

    public void Dispose() => Directory.Delete(_directory, recursive: true);
}
