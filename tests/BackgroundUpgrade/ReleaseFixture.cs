using System;
using System.IO;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

namespace FolderDock;

// Only the disposable 0.0.1 build includes this implementation. The target installer is unmodified.
public partial class App
{
    static partial void ConfigureUpdateTransport(ref HttpMessageHandler? handler) =>
        handler = new ReleaseFixture();

    private sealed class ReleaseFixture : HttpMessageHandler
    {
        private const string Latest = "https://api.github.com/repos/zkelo/FolderDock/releases/latest";
        private static readonly string Root = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "FolderDock", "BackgroundUpgrade");

        protected override async Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request, CancellationToken cancellationToken)
        {
            if (request.Method != HttpMethod.Get || request.RequestUri is null)
                return new HttpResponseMessage(HttpStatusCode.BadRequest);

            var url = request.RequestUri.AbsoluteUri;
            File.AppendAllText(Path.Combine(Root, "requests.txt"), $"{Environment.ProcessId} {url}\n");
            if (url == Latest)
            {
                // Let the test observe the original resident process before returning the release.
                var release = Path.Combine(Root, "latest.json");
                while (!File.Exists(release))
                    await Task.Delay(100, cancellationToken).ConfigureAwait(false);
                var json = await File.ReadAllTextAsync(release, cancellationToken).ConfigureAwait(false);
                return new HttpResponseMessage(HttpStatusCode.OK)
                {
                    Content = new StringContent(json, System.Text.Encoding.UTF8, "application/json")
                };
            }

            if (url != File.ReadAllText(Path.Combine(Root, "download-url.txt")))
                return new HttpResponseMessage(HttpStatusCode.NotFound);

            return new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StreamContent(File.OpenRead(Path.Combine(Root, "installer.exe")))
            };
        }
    }
}
