using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class FolderSearchTests
{
    [Theory]
    [InlineData(null, "")]
    [InlineData("", "")]
    [InlineData("  \t\r\n ", "")]
    [InlineData("  annual report ", "annual report")]
    public void NormalizesTheQueryBeforeScanning(string? query, string expected) =>
        Assert.Equal(expected, FolderSearch.NormalizeQuery(query));

    [Theory]
    [InlineData("AnnualReport.TXT", "rEp", true)]
    [InlineData("Отчёт за октябрь.txt", "оТчЁ", true)]
    [InlineData("Документы", "кУмЕн", true)]
    [InlineData("Photo.JPEG", ".jPe", true)]
    [InlineData("Report.txt", "missing", false)]
    [InlineData("Report.txt", "", false)]
    public void MatchesNamesAndExtensionsIgnoringCase(string name, string query, bool expected) =>
        Assert.Equal(expected, FolderSearch.MatchesName(name, query));
}
