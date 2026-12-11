"""Render a self-contained, interactive comparison of desktop scenario results."""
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
class ComparisonRow:
    slug: str
    title: str
    before_status: str
    before_start: int | None
    after_status: str
    after_start: int | None

    @property
    def changed(self):
        return self.before_status != self.after_status


def comparison_rows(before, after):
    rows = []
    for slug in dict.fromkeys([*after, *before]):
        before_status, before_start = before.get(slug, ("Missing", None))
        after_status, after_start = after.get(slug, ("Missing", None))
        rows.append(ComparisonRow(
            slug, scenario_title(slug), before_status, before_start, after_status, after_start))
    return rows


def status_options(rows, attribute):
    additional = sorted({getattr(row, attribute) for row in rows} - set(STATUSES))
    return "\n".join(
        f'<option value="{escape(status, quote=True)}">{escape(status)}</option>'
        for status in (*STATUSES, *additional))


def status_cell(status):
    color = status.lower() if status in STATUSES else "unknown"
    return f'<td><span class="status {color}">{escape(status)}</span></td>'


def time_attribute(value):
    return str(value) if valid_time(value) else ""


def row_markup(row):
    attributes = {
        "slug": row.slug,
        "title": row.title,
        "before-status": row.before_status,
        "before-time": time_attribute(row.before_start),
        "after-status": row.after_status,
        "after-time": time_attribute(row.after_start),
        "changed": str(row.changed).lower(),
    }
    data = " ".join(f'data-{key}="{escape(value, quote=True)}"' for key, value in attributes.items())
    marker = '<span class="changed-label">Changed</span>' if row.changed else ""
    return (f'<tr class="scenario" {data}>'
            f'<th scope="row"><span class="scenario-title">{escape(row.title)}</span>{marker}'
            f'<span class="scenario-slug">{escape(row.slug)}</span></th>'
            f'{status_cell(row.before_status)}<td class="time">{video_time(row.before_start)}</td>'
            f'{status_cell(row.after_status)}<td class="time">{video_time(row.after_start)}</td></tr>')


def render_report(rows, *, before_available, after_available):
    missing = []
    if not before_available:
        missing.append("Before (base revision)")
    if not after_available:
        missing.append("After (PR tested merge commit)")
    warning = (f'<p class="warning" role="status">No results were reported for {escape(" and ".join(missing))}. '
               'The table contains the available results; missing results are not passes.</p>') if missing else ""
    template = Path(__file__).with_name("comparison_report.html").read_text(encoding="utf-8")
    replacements = {
        "<!-- REPORT_WARNING -->": warning,
        "<!-- BEFORE_STATUS_OPTIONS -->": status_options(rows, "before_status"),
        "<!-- AFTER_STATUS_OPTIONS -->": status_options(rows, "after_status"),
        "<!-- REPORT_COUNT -->": f"{len(rows)} of {len(rows)} scenarios",
        "<!-- REPORT_ROWS -->": "\n".join(row_markup(row) for row in rows),
        "<!-- EMPTY_STATE_HIDDEN -->": "hidden" if rows else "",
    }
    for placeholder, content in replacements.items():
        template = template.replace(placeholder, content)
    return template


def write_report(destination, rows, *, before_available, after_available):
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text(render_report(rows, before_available=before_available,
                                         after_available=after_available), encoding="utf-8")
