"""Assemble the desktop recordings, title cards and review timeline for one revision."""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import textwrap
from decimal import Decimal
from pathlib import Path

from scenario_titles import scenario_title

CARD_MS = 2000
FPS = 10
VIDEO_ENCODING = Path(__file__).with_name("hevc.args").read_text(encoding="ascii").split()
OUTCOME_COLORS = {
    "Passed": "98E6B9",
    "Failed": "FFA39E",
    "Skipped": "FAD48A",
}


def probe(path, entries):
    command = ["ffprobe", "-v", "error", "-select_streams", "v:0",
               "-show_entries", entries, "-of", "json", str(path)]
    return json.loads(subprocess.check_output(command))


def ffmpeg(work, *args):
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-nostdin", *args],
                   cwd=work, check=True)


def draw_line(file, size, color, center):
    return (f"drawtext=fontfile=card.ttf:textfile={file}:expansion=none:fontsize={size}:"
            f"fontcolor=0x{color}:x=(w-text_w)/2:y=h*{center:.5f}-text_h/2")


def card(work, file, size, index, total, title, status=None, missing=False):
    width, height = size
    headline = max(12, min(height // 13, width // 17))
    max_chars = max(12, int(width * 0.86 / (headline * 0.78)))
    lines = textwrap.wrap(title, width=max_chars)
    # Give each line an explicit baseline region across FFmpeg builds on Windows.
    spacing = min(headline * 1.3 / height, 0.44 / len(lines))
    title_size = min(headline, max(1, int(height * spacing / 1.25)))
    (work / "counter.txt").write_text(f"FolderDock   ·   {index} / {total}", encoding="utf-8")
    filters = [draw_line("counter.txt", max(12, headline // 2), "AFBBD0", 0.14)]
    for number, line in enumerate(lines):
        filename = f"heading-{number}.txt"
        (work / filename).write_text(line, encoding="utf-8")
        center = 0.46 + (number - (len(lines) - 1) / 2) * spacing
        filters.append(draw_line(filename, title_size, "F3F6FC", center))
    if status:
        color = OUTCOME_COLORS[status]
        (work / "result.txt").write_text(status, encoding="utf-8")
        filters.append(draw_line("result.txt", headline, color, 0.77))
        if missing:
            (work / "missing.txt").write_text("Screen recording unavailable", encoding="utf-8")
            filters.append(draw_line("missing.txt", max(12, headline // 2), "AFBBD0", 0.91))
    ffmpeg(work, "-f", "lavfi", "-i", f"color=c=0x182333:s={width}x{height}:r={FPS}",
           "-vf", ",".join(filters), "-frames:v", str(CARD_MS * FPS // 1000),
           "-an", *VIDEO_ENCODING, file)


def video_stream(data, path):
    stream = data["streams"][0]
    if (stream["codec_name"], stream["codec_tag_string"], stream["pix_fmt"]) != ("hevc", "hvc1", "yuv420p"):
        raise ValueError(f"Expected HEVC (hvc1, yuv420p) in {path.name}, got {stream}")
    return stream


def clip_info(folder, slug):
    if not re.fullmatch(r"[a-z0-9-]+", slug):
        raise ValueError(f"Invalid scenario identifier: {slug!r}")
    clip = folder / f"{slug}.mp4"
    if not clip.is_file() or not clip.stat().st_size:
        return None
    data = probe(clip, "stream=codec_name,codec_tag_string,pix_fmt,width,height:format=duration")
    stream = video_stream(data, clip)
    return (stream["width"], stream["height"]), round(Decimal(data["format"]["duration"]) * 1000)


def assemble(folder):
    results = json.loads((folder / "scenarios.json").read_text(encoding="utf-8-sig"))
    if not results:
        return
    clips = {row["Name"]: clip_info(folder, row["Name"]) for row in results}
    default_size = next((info[0] for info in clips.values() if info), (1280, 720))
    with tempfile.TemporaryDirectory(dir=folder) as directory:
        work = Path(directory)
        shutil.copyfile(Path(os.environ["WINDIR"]) / "Fonts" / "segoeui.ttf", work / "card.ttf")
        segments = []
        chapters = [";FFMETADATA1"]
        timeline = {}
        end = 0
        for index, row in enumerate(results, 1):
            name = row["Name"]
            title = scenario_title(name)
            clip = clips[name]
            size, duration = clip or (default_size, 0)
            intro, outro = f"{index}-title.mp4", f"{index}-result.mp4"
            card(work, intro, size, index, len(results), title)
            card(work, outro, size, index, len(results), title, row["Status"], missing=clip is None)
            segments.append(f"file '{intro}'")
            if clip:
                segments.append(f"file '../{name}.mp4'")
            segments.append(f"file '{outro}'")
            start = end
            end += CARD_MS * 2 + duration
            timeline[name] = start
            chapters.extend(("[CHAPTER]", "TIMEBASE=1/1000", f"START={start}", f"END={end}", f"title={title}"))

        (work / "clips.txt").write_text("\n".join(segments) + "\n", encoding="utf-8")
        (work / "chapters.txt").write_text("\n".join(chapters) + "\n", encoding="utf-8")
        video = work / "FolderDock UI tests.mp4"
        ffmpeg(work, "-f", "concat", "-safe", "0", "-i", "clips.txt", "-f", "ffmetadata", "-i", "chapters.txt",
               "-map", "0:v:0", "-map_metadata", "1", "-map_chapters", "1", "-c", "copy",
               "-tag:v", "hvc1", "-movflags", "+faststart", video.name)
        data = probe(video, "chapter=start_time,end_time:stream=codec_name,codec_tag_string,pix_fmt,duration")
        stream = video_stream(data, video)
        starts = [round(Decimal(ch["start_time"]) * 1000) for ch in data["chapters"]]
        duration = Decimal(stream["duration"]) * 1000
        if starts != list(timeline.values()) or abs(duration - end) > 1000 / FPS:
            raise ValueError("The encoded video and scenario timestamps disagree.")
        recorded = sum(clip is not None for clip in clips.values())
        print(f"{video.name} verified by ffprobe: {stream['codec_name']} ({stream['codec_tag_string']}), "
              f"{stream['pix_fmt']}, {recorded}/{len(results)} clips, {len(starts)} chapters, {duration / 1000:.1f} s")
        timing = work / "timeline.json"
        timing.write_text(json.dumps(timeline, indent=2), encoding="utf-8")
        video.replace(folder / video.name)
        timing.replace(folder / timing.name)


if __name__ == "__main__":
    assemble(Path(sys.argv[1]).resolve())
