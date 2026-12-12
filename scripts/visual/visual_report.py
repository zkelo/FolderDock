"""Build the GitHub summary and interactive report for one desktop test run."""
import json
import sys
from dataclasses import dataclass
from html import escape
from pathlib import Path

from scenario_titles import scenario_title


STATUSES = ("Passed", "Failed", "Skipped", "Missing")


def valid_time(value):
    return isinstance(value, int) and not isinstance(value, bool) and value >= 0


def video_time(milliseconds):
    if not valid_time(milliseconds):
        return "—"
    total_seconds, fraction = divmod(milliseconds, 1000)
    hours, remainder = divmod(total_seconds, 3600)
    minutes, seconds = divmod(remainder, 60)
    stamp = f"{hours}:{minutes:02}:{seconds:02}" if hours else f"{minutes:02}:{seconds:02}"
    return stamp + (f".{fraction:03}".rstrip("0") if fraction else "")


@dataclass(frozen=True)
class Scenario:
    slug: str
    status: str
    start: int | None

    @property
    def title(self):
        return scenario_title(self.slug)


def read_scenarios(folder):
    results = folder / "scenarios.json"
    if not results.is_file():
        return []
    timeline = folder / "timeline.json"
    starts = json.loads(timeline.read_text(encoding="utf-8-sig")) if timeline.is_file() else {}
    rows = json.loads(results.read_text(encoding="utf-8-sig"))
    return [Scenario(row["Name"], row.get("Status") or "Missing", starts.get(row["Name"]))
            for row in rows]


def row_markup(row):
    color = row.status.lower() if row.status in STATUSES else "unknown"
    start = str(row.start) if valid_time(row.start) else ""
    return (f'<tr class="scenario" data-slug="{escape(row.slug)}" data-title="{escape(row.title)}" '
            f'data-status="{escape(row.status)}" data-time="{start}">'
            f'<th scope="row"><span class="scenario-title">{escape(row.title)}</span>'
            f'<span class="scenario-slug">{escape(row.slug)}</span></th>'
            f'<td><span class="status {color}">{escape(row.status)}</span></td>'
            f'<td class="time">{video_time(row.start)}</td></tr>')


def render_report(rows, warning):
    template = Path(__file__).with_name("visual_report.html").read_text(encoding="utf-8")
    statuses = sorted({row.status for row in rows})
    replacements = {
        "<!-- REPORT_WARNING -->": f'<p class="warning" role="status">{escape(warning)}</p>' if warning else "",
        "<!-- STATUS_OPTIONS -->": "\n".join(
            f'<option value="{escape(status)}">{escape(status)}</option>' for status in statuses),
        "<!-- REPORT_COUNT -->": f"{len(rows)} of {len(rows)} scenarios",
        "<!-- REPORT_ROWS -->": "\n".join(row_markup(row) for row in rows),
        "<!-- EMPTY_STATE_HIDDEN -->": "hidden" if rows else "",
    }
    for placeholder, content in replacements.items():
        template = template.replace(placeholder, content)
    return template


def write_summary(path, rows, warning):
    with path.open("w", encoding="utf-8") as out:
        out.write("## Windows desktop UI tests\n\n")
        if warning:
            out.write(f"{warning}\n\n")
        out.write("| Scenario | Status | Video start |\n| --- | --- | --- |\n")
        for row in rows:
            title = escape(row.title).replace("|", "&#124;")
            status = escape(row.status).replace("|", "&#124;")
            out.write(f"| {title} | {status} | {video_time(row.start)} |\n")


def generate(folder):
    rows = read_scenarios(folder)
    warning = ""
    if not rows:
        warning = "The desktop test run produced no scenario results."
    elif (folder / "scenarios.checkpoint.json").is_file():
        warning = "The test run stopped early. Only scenarios that started are listed."
    elif any(row.status not in ("Passed", "Failed", "Skipped") for row in rows):
        warning = "Some scenarios have incomplete results."

    report = folder / "FolderDock-visual-report.html"
    report.write_text(render_report(rows, warning), encoding="utf-8")
    write_summary(folder / "visual-summary.md", rows, warning)
    if warning:
        raise SystemExit(warning)


if __name__ == "__main__":
    generate(Path(sys.argv[1]))
