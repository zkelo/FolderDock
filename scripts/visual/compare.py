"""Build the review gallery from screenshots of the two actual Windows runs."""
import base64
import html
import json
import os
import sys
from pathlib import Path

from scenario_titles import scenario_title


def read_run(folder):
    manifest = folder / "scenarios.json"
    if not manifest.exists():
        return {}
    results = json.loads(manifest.read_text(encoding="utf-8-sig"))
    return {result["Name"]: result for result in results}


def read_timeline(folder):
    timeline = folder / "timeline.json"
    if not timeline.is_file():
        return {}
    return json.loads(timeline.read_text(encoding="utf-8-sig"))


def video_time(timeline, name):
    milliseconds = timeline.get(name)
    if not isinstance(milliseconds, int) or milliseconds < 0:
        return "—"
    total_seconds, fraction = divmod(milliseconds, 1000)
    hours, remainder = divmod(total_seconds, 3600)
    minutes, seconds = divmod(remainder, 60)
    stamp = f"{hours}:{minutes:02}:{seconds:02}" if hours else f"{minutes:02}:{seconds:02}"
    return stamp + (f".{fraction:03}".rstrip("0") if fraction else "")


def render_result(out, folder, result):
    if result is None:
        out.write("<p>No result received for this revision.</p>")
        return
    out.write(f"<p><strong>{html.escape(result['Status'])}</strong></p>")
    if result.get("Detail"):
        out.write(f"<pre>{html.escape(result['Detail'])}</pre>")
    for frame in result["Frames"]:
        # A capture can only refer to a PNG in its own evidence directory.
        file = folder / Path(frame["File"]).name
        if file.suffix.lower() != ".png" or not file.is_file():
            out.write("<p>Screenshot missing.</p>")
            continue
        caption = html.escape(frame["Caption"])
        data = base64.b64encode(file.read_bytes()).decode("ascii")
        out.write(f'<figure><figcaption>{caption}</figcaption>'
                  f'<img loading="lazy" alt="{caption}" src="data:image/png;base64,{data}"></figure>')


def main():
    root, destination = map(Path, sys.argv[1:3])
    labels = ("before", "after")
    runs = {label: read_run(root / label) for label in labels}
    timelines = {label: read_timeline(root / label) for label in labels}
    names = dict.fromkeys(name for label in reversed(labels) for name in runs[label])
    with destination.open("w", encoding="utf-8") as out:
        out.write('<!doctype html><html lang="en"><meta charset="utf-8">'
                  '<meta name="viewport" content="width=device-width, initial-scale=1">'
                  '<title>FolderDock visual comparison</title><style>'
                  'body{font:16px system-ui;margin:2rem auto;max-width:100rem;padding:0 1rem}'
                  'section{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:1rem}'
                  'img{max-width:100%;height:auto}figure{margin:1rem 0}pre{white-space:pre-wrap}'
                  'details{border-top:1px solid #aaa;padding:.7rem 0}summary{cursor:pointer}'
                  '@media(max-width:640px){section{grid-template-columns:1fr}}'
                  '</style><h1>FolderDock visual comparison</h1>')
        for label in labels:
            revision = (root / label / "revision.txt")
            marker = revision.read_text(encoding="utf-8-sig").strip() if revision.exists() else "unavailable"
            out.write(f"<p>{label.title()}: <code>{html.escape(marker)}</code></p>")
            topology = root / label / "displays.json"
            if topology.is_file():
                for display in json.loads(topology.read_text(encoding="utf-8-sig")):
                    out.write(f"<div>{html.escape(display)}</div>")
        for name in names:
            status = [runs[label].get(name, {}).get("Status", "Missing") for label in labels]
            expanded = " open" if "Failed" in status or "Missing" in status else ""
            out.write(f"<details{expanded}><summary><b>{html.escape(scenario_title(name))}</b> "
                      f"({html.escape(' → '.join(status))})</summary><small><code>{html.escape(name)}</code></small><section>")
            for label in labels:
                start = video_time(timelines[label], name)
                out.write(f"<article><h3>{label.title()}</h3><p>Video start: <code>{start}</code></p>")
                render_result(out, root / label, runs[label].get(name))
                out.write("</article>")
            out.write("</section></details>")
        if not names:
            out.write("<p>No desktop evidence was produced. See the capture job logs.</p>")
        out.write("</html>")
    summary = os.getenv("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as out:
            out.write("| Scenario | Before | Video start (before) | After | Video start (after) |\n"
                      "| --- | --- | --- | --- | --- |\n")
            for name in names:
                states = [runs[label].get(name, {}).get("Status", "Missing") for label in labels]
                starts = [video_time(timelines[label], name) for label in labels]
                title = html.escape(scenario_title(name)).replace("|", "&#124;")
                out.write(f"| {title} | {states[0]} | {starts[0]} | {states[1]} | {starts[1]} |\n")
    if any(not runs[label] for label in labels):
        sys.exit("Missing scenario manifest for a revision")


if __name__ == "__main__":
    main()
