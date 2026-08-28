#!/usr/bin/env python3
"""Render command + output as a terminal-style PNG for exam evidence."""

from __future__ import annotations

import argparse
import datetime as dt
import os
import re
from dataclasses import dataclass
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

# Neutral dark-terminal palette (no operator-specific branding required).
BG = (39, 39, 35)
FG = (204, 204, 204)
USER = (173, 114, 247)
PATH = (165, 252, 78)
LAMBDA = (210, 131, 67)
MUTED = (204, 204, 204)
RED = (235, 110, 110)

PADDING = 20
LINE_HEIGHT = 18
MAX_COLS = 100
MAX_LINES = 42
CHAR_W = 7.6


@dataclass
class Segment:
    text: str
    color: tuple[int, int, int]


@dataclass
class Line:
    segments: list[Segment]


def _font(size: int = 13) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = [
        "/System/Library/Fonts/Menlo.ttc",
        "/System/Library/Fonts/SFNSMono.ttf",
        "/Library/Fonts/Menlo Regular.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
    ]
    for path in candidates:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except OSError:
                continue
    return ImageFont.load_default()


def _text_width(draw: ImageDraw.ImageDraw, text: str, font) -> float:
    if hasattr(draw, "textlength"):
        return draw.textlength(text, font=font)
    bbox = draw.textbbox((0, 0), text, font=font)
    return bbox[2] - bbox[0]


def _short_cwd(cwd: str, home: str | None = None) -> str:
    home = home or os.path.expanduser("~")
    if cwd.startswith(home):
        rest = cwd[len(home) :]
        return f"~{rest}" if rest else "~"
    return cwd


def _wrap(line: str, width: int) -> list[str]:
    if len(line) <= width:
        return [line]
    out: list[str] = []
    while line:
        out.append(line[:width])
        line = line[width:]
    return out


def _parse_log(text: str) -> tuple[str, str, int | None]:
    """Extract command, output, and exit code from an osai-run log."""
    lines = text.splitlines()
    command = ""
    output_lines: list[str] = []
    exit_code: int | None = None
    in_output = False

    prompt_re = re.compile(r"^[\w.-]+ in .+ λ (.+)$")
    for line in lines:
        if line.startswith("$ "):
            command = line[2:]
            in_output = True
            continue
        m = prompt_re.match(line)
        if m:
            command = m.group(1)
            in_output = True
            continue
        if line.startswith("exit:"):
            try:
                exit_code = int(line.split(":", 1)[1].strip())
            except ValueError:
                pass
            break
        if line.startswith("# ") or line.startswith("time:") or line.startswith("cwd:"):
            continue
        if in_output:
            output_lines.append(line)

    output = "\n".join(output_lines).strip("\n")
    return command, output, exit_code


def prompt_segments(user: str, cwd: str, command: str) -> list[Segment]:
    short = _short_cwd(cwd)
    return [
        Segment(user, USER),
        Segment(" in ", MUTED),
        Segment(short, PATH),
        Segment(" λ ", LAMBDA),
        Segment(command, FG),
    ]


def render_terminal(
    *,
    user: str,
    cwd: str,
    command: str,
    output: str,
    exit_code: int,
) -> list[Line]:
    rows: list[Line] = []
    rows.append(Line(prompt_segments(user, cwd, command)))

    body = output.rstrip("\n")
    if not body:
        rows.append(Line([Segment("<no output>", MUTED)]))
    else:
        count = 0
        for raw in body.splitlines():
            for part in _wrap(raw, MAX_COLS):
                rows.append(Line([Segment(part, FG)]))
                count += 1
                if count >= MAX_LINES:
                    rows.append(Line([Segment(f"... truncated ({MAX_LINES} lines) ...", MUTED)]))
                    if exit_code != 0:
                        rows.append(Line([Segment(f"exit {exit_code}", RED)]))
                    return rows

    if exit_code != 0:
        rows.append(Line([Segment(f"exit {exit_code}", RED)]))
    return rows


def write_png(path: Path, rows: list[Line]) -> None:
    font = _font()
    width = int(PADDING * 2 + MAX_COLS * CHAR_W)
    height = PADDING * 2 + LINE_HEIGHT * max(len(rows), 1)
    img = Image.new("RGB", (width, height), BG)
    draw = ImageDraw.Draw(img)
    y = PADDING
    for row in rows:
        x = float(PADDING)
        for seg in row.segments:
            draw.text((x, y), seg.text, fill=seg.color, font=font)
            x += _text_width(draw, seg.text, font)
        y += LINE_HEIGHT
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)


def main() -> None:
    parser = argparse.ArgumentParser(description="Render terminal evidence PNG")
    parser.add_argument("--slug", required=True)
    parser.add_argument("--command", default="")
    parser.add_argument("--user", default=os.environ.get("OSAI_PROMPT_USER", os.environ.get("USER", "candidate")))
    parser.add_argument("--cwd", default=os.environ.get("PRIVATE_WORKSPACE", os.getcwd()))
    parser.add_argument("--exit-code", type=int, default=0)
    parser.add_argument("--output-file", help="stdout/stderr or osai-run log")
    parser.add_argument("--output-text", help="inline output")
    parser.add_argument("--log", help="rewrite transcript with prompt style")
    parser.add_argument("--png-dir", default="evidence/screenshots")
    parser.add_argument("--timestamp", default="")
    args = parser.parse_args()

    command = args.command
    output = args.output_text or ""
    exit_code = args.exit_code

    if args.output_file:
        raw = Path(args.output_file).read_text(encoding="utf-8", errors="replace")
        parsed_cmd, parsed_out, parsed_exit = _parse_log(raw)
        if parsed_cmd:
            command = parsed_cmd
        if parsed_out:
            output = parsed_out
        if parsed_exit is not None:
            exit_code = parsed_exit
        elif not args.output_text and not parsed_cmd:
            output = raw

    if not command:
        parser.error("--command is required unless log contains a command line")

    short_cwd = _short_cwd(args.cwd)
    rows = render_terminal(
        user=args.user,
        cwd=args.cwd,
        command=command,
        output=output,
        exit_code=exit_code,
    )

    png_dir = Path(args.png_dir)
    png_path = png_dir / f"{args.slug}.png"
    write_png(png_path, rows)

    if args.log:
        log_path = Path(args.log)
        log_path.parent.mkdir(parents=True, exist_ok=True)
        ts = args.timestamp or dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        log_path.write_text(
            f"# {args.slug}\n"
            f"time: {ts}\n"
            f"cwd: {args.cwd}\n\n"
            f"{args.user} in {short_cwd} λ {command}\n\n"
            f"{output}\n\n"
            f"exit: {exit_code}\n",
            encoding="utf-8",
        )

    print(str(png_path))


if __name__ == "__main__":
    main()
