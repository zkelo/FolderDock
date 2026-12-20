# Performance audit

[Developer guide](README.md) · [Architecture](architecture.md)

## Local measurements

These are component timings on Windows x64, .NET 8 Release, with local files and a warm filesystem cache. The baseline is [faa6edf](https://github.com/zkelo/FolderDock/commit/faa6edfe5ed3b6d0dca2aa61b398d399a81bce30). Results depend on the machine, filesystem, Windows Shell extensions and concurrent activity.

| Operation | Items | Before, ms | After, ms |
| --- | ---: | ---: | ---: |
| Read and order by name | 1,000 | 1.51 | 0.95 |
| Read and order by name | 10,000 | 20.96 | 9.01 |
| Read and order by modification time | 10,000 | 12.52 | 8.97 |
| Change from name to modification time | 1,000 | 1.34 | 0.14 |
| Change from name to modification time | 10,000 | 13.19 | 1.81 |
| Search names with 2% matches | 1,000 | 3.43 | 2.82 |
| Search names with 2% matches | 10,000 | 28.60 | 21.73 |
| Read and validate pinned links | 1,000 | 1,485 | 573 |
| Prepare a Shell drag data object for siblings | 1,000 | 4,009 | 144 |

The timings exclude WinUI layout and drawing, the 180 ms typing delay, file transfer and third-party viewers. The old browser exposed only 500 entries, so a deep scroll to item 1,200 has no equivalent baseline.

### Measurement procedure

- Use an isolated directory and the same inputs for both builds. For listing and search, create empty files named `item-{i:D6}-sample.txt`, starting from zero. Substitute `target` for `sample` every 50th file. Set the last write time to 1 January 2020 UTC plus `(i * 97) % count` hours. Check the returned ordered paths against the baseline. Compare the old second read with [ordering the existing snapshot](../FolderDock.Core/FolderSnapshot.cs) on a worker. Query `target` in the same flat folder.
- On .NET 8.0.29, warm up five times and take the median of 15 pairs, alternating which build runs first. Measure elapsed time with `Stopwatch` and allocation deltas with `GC.GetTotalAllocatedBytes(true)`. For 10,000 files, managed allocation per listing fell from 9.62 to 5.33 MB, per re-sort from 6.13 to 0.08 MB and per search from 5.41 to 0.11 MB. These figures cover reader and ordering operations. The row objects and index add memory proportional to the number of items.
- For the manager, use 1,000 real local shortcuts to distinct existing directories. Measure [GetAvailable](../FolderDock.Core/PinnedFolderService.cs) after three warm-ups over 11 alternating pairs on .NET 8.0.30. Check the same links in the same order.
- On a Windows STA thread, time [CreateDataObject](../ShellSelection.cs) for 1,000 sibling text files. Take the median of three warm runs. Verify ordered paths in both CF_HDROP and Shell IDList Array outside the timed interval. Mixed-parent selections still use absolute identifiers.
- For startup, launch fresh .NET 8.0.29 console processes with a saved list preference and an unknown JSON field. After one warm-up pair, the median first settings read across 15 pairs fell from 66.9 to 50.7 ms. The shipped app also uses ReadyToRun. Measure the complete application separately before drawing conclusions about launch time.

## Work that scales with the viewport

The [reader](../FolderDock.Infrastructure/FileSystemFolderEntry.cs) filters before allocating paths and collects timestamps in one pass. [FolderContents](../FolderContents.cs) prepares row objects and their lookup table on a worker. A monitored folder or completed query can be sorted in memory. A new search, disk refresh or dismissal invalidates older requests. The popup retains the direct listing while searching and reconciles it when the query clears. Recursive search keeps the existing 500-match safety limit. A broad search with few matches can still visit the entire accessible subtree.

Only the active WinUI view is bound. [ThumbnailWindow](../ThumbnailWindow.cs) starts with the visible keyboard focus or, if absent, the first visible selection. The remaining visible items come before up to one page on each side. At most three readers run concurrently. A 30-item viewport in a 10,000-item folder schedules 60 reads at the top and up to 90 in the middle. These counts are covered by [tests](../tests/FolderDock.Shell.Tests/ThumbnailWindowTests.cs). Windows Internet Shortcut icon requests run one at a time to prevent blank icons from overlapping requests. Other formats can still load concurrently. Distant items release their bitmaps. A late Shell read can finish after cancellation, but its result is discarded.

The manager reads up to four shortcuts in parallel and checks each exact target once per refresh. It leaves unchanged rows in place. Slow network targets can still delay this background operation. Each Shell operation resolves sibling paths relative to one parent where supported. Cancelling a native menu skips the command refresh.

Settings use generated JSON metadata. The update client is created on a worker at the first due or manual check. The resident schedule, installer verification, update preferences and preview protocol are unchanged. The application adds no performance telemetry or persistent file index.

## Desktop regression checks

The [presentation scenario](../scripts/visual/Test-FolderPresentation.ps1) creates 1,200 files. It scrolls beyond the old cutoff, changes view and order, checks selection at the far end, then searches for the last numbered file. In each view it makes three rapid scroll passes. The timer starts at the last jump and stops once the correct selected item is fully in view, with the name, image and highlight in one captured frame. The probe polls at 16 ms intervals between attempts and reports all three observations and their median. Look for `Large folder` in the Windows desktop job log. Durations include UI Automation, polling and synchronization. Use them to investigate regressions, without a fixed time threshold on shared runners.

For further profiling, record a Windows Performance Recorder trace on a dedicated test desktop. Separate cold and resident opens, monitor UI-thread stalls and working set through repeated scroll and hide cycles, and repeat with images and a network share. Cache state, thumbnail providers and remote latency can dominate those cases.
