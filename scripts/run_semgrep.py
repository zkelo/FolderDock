"""Run the native Windows Semgrep CLI and publish a GitHub Actions summary."""

import json
import os
import subprocess
import sysconfig
from html import escape
from pathlib import Path


def scan(directory):
    executable = Path(sysconfig.get_path("scripts")) / "semgrep.exe"
    return subprocess.run([
        executable, "scan", "--config", f"p/{os.environ['RULESET']}",
        "--metrics", "off", "--disable-version-check", "--strict",
        "--json-output", directory / "semgrep.json",
        "--sarif-output", directory / "semgrep.sarif", os.environ["TARGET"],
    ], check=False).returncode


def finding_row(finding):
    extra = finding["extra"]
    metadata = extra.get("metadata") or {}
    fields = (
        finding["check_id"], f"{finding['path']}:{finding['start']['line']}", extra["severity"],
        metadata.get("likelihood") or "Unrated", metadata.get("impact") or "Unrated",
    )
    cells = "".join(f"<td><code>{escape(str(value))}</code></td>" for value in fields)
    return f"<tr>{cells}</tr>"


def summary(report):
    results = report["results"]
    yield f"Scanned {len(report['paths']['scanned'])} files. Findings: {len(results)}."
    for error in report.get("errors", []):
        yield f"<p><strong>Scan diagnostic:</strong> <code>{escape(error['message'])}</code></p>"
    if results:
        yield "Likelihood and impact are estimates from the matching rule. The full report includes all findings."
        yield "<table><tr><th>Rule</th><th>Location</th><th>Severity</th><th>Likelihood</th><th>Impact</th></tr>"
        for finding in results[:100]:
            yield finding_row(finding)
        yield "</table>"


def main():
    directory = Path(os.environ["RUNNER_TEMP"])
    status = scan(directory)
    path = directory / "semgrep.json"
    if not path.is_file() or not path.stat().st_size:
        raise SystemExit(status or "Semgrep did not produce a JSON report.")

    report = json.loads(path.read_text(encoding="utf-8-sig"))
    for error in report.get("errors", []):
        print(json.dumps({key: error.get(key) for key in ("type", "path", "message", "spans")}))
    if status == 3:
        print("::warning::Semgrep could not parse part of the source. See the scan diagnostics above.")
    elif status:
        raise SystemExit(status)
    if not report.get("paths", {}).get("scanned"):
        raise SystemExit("Semgrep did not scan any files.")

    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as output:
        print(*summary(report), sep="\n", file=output)


if __name__ == "__main__":
    main()
