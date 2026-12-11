"""Compare visual scenario results in the GitHub Actions run summary."""
import argparse
import html
import json
import os
from pathlib import Path

from comparison_report import comparison_rows, video_time, write_report


def collect(folder, version):
    results = json.loads((folder / "scenarios.json").read_text(encoding="utf-8-sig"))
    if not results:
        raise ValueError(f"No scenarios reported for {version}")
    timeline_file = folder / "timeline.json"
    timeline = json.loads(timeline_file.read_text(encoding="utf-8-sig")) if timeline_file.is_file() else {}
    scenarios = {row["Name"]: [row["Status"], timeline.get(row["Name"])] for row in results}
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
        out.write(f"{version}={json.dumps(scenarios)}\n")


def summarize(html_path=None):
    before = json.loads(os.environ["BEFORE"] or "{}")
    after = json.loads(os.environ["AFTER"] or "{}")
    rows = comparison_rows(before, after)
    if html_path is not None:
        write_report(html_path, rows, before_available=bool(before), after_available=bool(after))
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out:
        out.write("## Windows desktop UI tests\n\n"
                  "| Scenario | Before | Video start (before) | After | Video start (after) |\n"
                  "| --- | --- | --- | --- | --- |\n")
        for row in rows:
            title = html.escape(row.title).replace("|", "&#124;")
            before_status = html.escape(row.before_status).replace("|", "&#124;")
            after_status = html.escape(row.after_status).replace("|", "&#124;")
            out.write(f"| {title} | {before_status} | {video_time(row.before_start)} "
                      f"| {after_status} | {video_time(row.after_start)} |\n")
    if not before or not after:
        raise SystemExit("Missing scenario results for a revision")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    capture = commands.add_parser("collect")
    capture.add_argument("folder", type=Path)
    capture.add_argument("version", choices=("before", "after"))
    summary = commands.add_parser("summarize")
    summary.add_argument("--html", type=Path, help="Write a self-contained interactive comparison report")
    args = parser.parse_args()
    if args.command == "collect":
        collect(args.folder, args.version)
    else:
        summarize(args.html)

