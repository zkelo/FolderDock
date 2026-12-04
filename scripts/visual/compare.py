"""Compare visual scenario results in the GitHub Actions run summary."""
import argparse
import html
import json
import os
from pathlib import Path

from scenario_titles import scenario_title


def collect(folder, version):
    results = json.loads((folder / "scenarios.json").read_text(encoding="utf-8-sig"))
    if not results:
        raise ValueError(f"No scenarios reported for {version}")
    timeline_file = folder / "timeline.json"
    timeline = json.loads(timeline_file.read_text(encoding="utf-8-sig")) if timeline_file.is_file() else {}
    scenarios = {row["Name"]: [row["Status"], timeline.get(row["Name"])] for row in results}
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
        out.write(f"{version}={json.dumps(scenarios)}\n")


def video_time(milliseconds):
    if not isinstance(milliseconds, int) or milliseconds < 0:
        return "—"
    total_seconds, fraction = divmod(milliseconds, 1000)
    hours, remainder = divmod(total_seconds, 3600)
    minutes, seconds = divmod(remainder, 60)
    stamp = f"{hours}:{minutes:02}:{seconds:02}" if hours else f"{minutes:02}:{seconds:02}"
    return stamp + (f".{fraction:03}".rstrip("0") if fraction else "")


def summarize():
    before = json.loads(os.environ["BEFORE"] or "{}")
    after = json.loads(os.environ["AFTER"] or "{}")
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out:
        out.write("| Scenario | Before | Video start (before) | After | Video start (after) |\n"
                  "| --- | --- | --- | --- | --- |\n")
        for name in dict.fromkeys([*after, *before]):
            title = html.escape(scenario_title(name)).replace("|", "&#124;")
            before_status, before_start = before.get(name, ("Missing", None))
            after_status, after_start = after.get(name, ("Missing", None))
            out.write(f"| {title} | {before_status} | {video_time(before_start)} "
                      f"| {after_status} | {video_time(after_start)} |\n")
    if not before or not after:
        raise SystemExit("Missing scenario results for a revision")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    capture = commands.add_parser("collect")
    capture.add_argument("folder", type=Path)
    capture.add_argument("version", choices=("before", "after"))
    commands.add_parser("summarize")
    args = parser.parse_args()
    if args.command == "collect":
        collect(args.folder, args.version)
    else:
        summarize()
