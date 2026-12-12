using System.IO.Pipes;
using System.Text.Json;

if (args.Length == 0 || Directory.GetParent(args[0]) is not { } folder) return 1;

using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(15));
using var pipe = new NamedPipeClientStream(".", folder.Name, PipeDirection.InOut, PipeOptions.Asynchronous);
await pipe.ConnectAsync(deadline.Token);

using var writer = new StreamWriter(pipe) { AutoFlush = true };
var message = JsonSerializer.Serialize(new { Environment.ProcessId, Arguments = args });
await writer.WriteLineAsync(message.AsMemory(), deadline.Token);

// Stay alive until the test has checked the process identity or disconnected.
return await pipe.ReadAsync(new byte[1], deadline.Token) == 1 ? 0 : 1;
