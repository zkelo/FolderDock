"""Make a portable, illustrated report from VSTest's actual test results."""
import base64
import html
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from defusedxml.ElementTree import parse

STYLE = """body{font:16px system-ui,sans-serif;color:#192331;background:white;margin:2rem}
table{border-collapse:collapse;width:100%;table-layout:fixed}td,th{text-align:left;vertical-align:top;
overflow-wrap:anywhere;border-bottom:1px solid #d5dbe1;padding:.45em}th:first-child{width:14%}
th:last-child{width:16%}pre{white-space:pre-wrap}img{max-width:100%}details{margin:.6em 0}
.fail{color:#9e2525}summary{cursor:pointer}"""
HEADER = '<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Unit and integration tests | FolderDock</title><style>' + STYLE + '</style>'


def browser():
    for command in ("google-chrome", "chromium", "msedge", "chrome"):
        if found := shutil.which(command):
            return found
    for variable in ("ProgramFiles", "ProgramFiles(x86)"):
        for binary in ("Google/Chrome/Application/chrome.exe", "Microsoft/Edge/Application/msedge.exe"):
            path = Path(os.environ.get(variable, "")) / binary
            if path.is_file():
                return str(path)
    raise RuntimeError("Install Chromium, Chrome or Edge to render test result screenshots.")


def read_cases(trx):
    root = parse(trx, forbid_dtd=True).getroot()
    cases = []
    for node in root.findall(".//{*}UnitTestResult"):
        error = node.find("./{*}Output/{*}ErrorInfo/{*}Message")
        cases.append((node.get("testName", ""), node.get("outcome", "Unknown"), node.get("duration", ""),
                      (error.text or "") if error is not None else ""))
    if not cases:
        raise ValueError(f"No completed test cases in {trx.name}")
    return cases


def render_table(cases):
    rows = ["<table><thead><tr><th>Outcome</th><th>Test case</th><th>Duration</th></tr></thead><tbody>"]
    for name, result, duration, _ in cases:
        css = '' if result == 'Passed' else ' class="fail"'
        rows.append(f"<tr><td{css}>{html.escape(result)}</td><td>{html.escape(name)}</td><td>{html.escape(duration)}</td></tr>")
    return "".join(rows) + "</tbody></table>"


def screenshot(chrome, temp, markup, count):
    page = temp / "page.html"
    png = temp / "page.png"
    png.unlink(missing_ok=True)
    page.write_text(HEADER + markup + "</html>", encoding="utf-8")
    subprocess.run([chrome, "--headless", "--disable-gpu", "--hide-scrollbars", "--no-first-run",
                    "--disable-extensions", f"--user-data-dir={temp / 'profile'}",
                    f"--window-size=1600,{200 + count * 96}", f"--screenshot={png}", page.as_uri()],
                   stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, timeout=40, check=True)
    return base64.b64encode(png.read_bytes()).decode("ascii")


def main():
    source, destination = map(Path, sys.argv[1:3])
    files = sorted(source.rglob("*.trx"))
    if not files:
        sys.exit("No TRX results available.")
    chrome = browser()
    total = 0
    with tempfile.TemporaryDirectory() as directory, destination.open("w", encoding="utf-8") as report:
        report.write(HEADER + "<h1>Unit and integration tests</h1><p>The tables and screenshots show .NET test runner results for this platform. Windows desktop UI tests have a separate report.</p>")
        for path in files:
            suite = html.escape(str(path.parent.relative_to(source)))
            cases = sorted(read_cases(path), key=lambda case: (case[1] == "Passed", case[0]))
            total += len(cases)
            report.write(f"<h2>{suite} ({len(cases)} tests)</h2>")
            for offset in range(0, len(cases), 16):
                batch = cases[offset:offset + 16]
                heading = f"{suite} · {offset + 1}–{offset + len(batch)} of {len(cases)}"
                table = render_table(batch)
                encoded = screenshot(chrome, Path(directory), f"<h1>{heading}</h1>{table}", len(batch))
                report.write(f"<h3>{heading}</h3>{table}<details><summary>Screenshot of these test results</summary>"
                             f'<img alt="Rendered test results" src="data:image/png;base64,{encoded}"></details>')
                for name, _, _, error in batch:
                    if error:
                        report.write(f"<details open><summary>{html.escape(name)}</summary><pre>{html.escape(error)}</pre></details>")
        report.write("</html>")
    print(f"Published {total} test results from {len(files)} TRX files.")


if __name__ == "__main__":
    main()
