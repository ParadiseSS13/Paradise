"""
Draws the map tiles that maplint or a station map test complained about, for CI.

    python -m tools.ci.map_problem_pictures -o data/maplint_problems.html
    python -m tools.ci.map_problem_pictures --station boxstation -o data/map_problems_boxstation.html

Without --station it runs maplint on every map. With --station it reads the map test failures in data/test_run-*.log.
The page has a close-up of every problem tile, boxed in red.
Needs Linux (tools/github-actions/dmm-tools-para renders the maps), Pillow and PyYAML.
"""

import argparse
import base64
import glob
import html
import io
import pathlib
import re
import subprocess

import yaml
from PIL import Image, ImageDraw

TILE = 32
MAX_PROBLEMS = 40
RENDERS = pathlib.Path("data/map_problem_renders")
SPOT = re.compile(r"\((\d+), (\d+), (\d+)\)")
TEST_HEADER = re.compile(r"^(?:PASS|FAIL) (\S+)")
TEST_TILE = re.compile(r"^\t(\d+),(\d+),(\d+): (.*)")


def maplint_problems():
    from tools.maplint.source import lint
    from tools.maplint.source.__main__ import process_dmm

    lints = {path: lint.Lint(yaml.safe_load(path.read_text())) for path in pathlib.Path("tools/maplint/lints").glob("*.yml")}
    for map_file in glob.glob("_maps/**/*.dmm", recursive = True):
        for error in process_dmm(map_file, lints):
            for x, y, z in SPOT.findall(error.coordinates or ""):
                yield (pathlib.Path(map_file).as_posix(), int(x), int(y), int(z), str(error))


def test_problems(station):
    test = None
    for log in glob.glob("data/test_run-*.log"):
        for line in pathlib.Path(log).read_text(errors = "replace").splitlines():
            if header := TEST_HEADER.match(line):
                test = header[1].split("/")[-1] if "/map_per_tile_test/" in header[1] else None
            # Map tests only run on the station. It's loaded on z-level 2 and lines up with the .dmm's x and y.
            elif test and (tile := TEST_TILE.match(line)) and tile[3] == "2":
                yield (f"_maps/map_files/stations/{station}.dmm", int(tile[1]), int(tile[2]), 1, f"{test}: {tile[4]}")


def as_img(picture):
    buffer = io.BytesIO()
    picture.convert("RGB").save(buffer, "PNG")
    return f"<img src='data:image/png;base64,{base64.b64encode(buffer.getvalue()).decode()}'>"


def main():
    parser = argparse.ArgumentParser(description = "Draws the map tiles that maplint or a station map test complained about.")
    parser.add_argument("--station", help = "Read the map test log for this station instead of running maplint")
    parser.add_argument("-o", "--output", required = True)
    args = parser.parse_args()

    problems = sorted(set(test_problems(args.station) if args.station else maplint_problems()))
    if not problems:
        print("No map problems with a tile to draw.")
        return
    shown = problems[:MAX_PROBLEMS]

    maps = sorted({problem[0] for problem in shown})
    # Give each map its own folder. boxstation.dmm and submaps/boxstation.dmm would overwrite each other's render.
    for index, map_file in enumerate(maps):
        # hide-space crashes on our maps (it expects tg's /turf/open/space).
        command = ["tools/github-actions/dmm-tools-para", "minimap", "--disable", "hide-space", "-o", (RENDERS / str(index)).as_posix(), map_file]
        result = subprocess.run(command, capture_output = True, text = True)
        if result.returncode:
            print(f"dmm-tools could not draw {map_file}:", *result.stderr.strip().splitlines()[-2:], sep = "\n")

    page = ["<!DOCTYPE html><meta charset='utf-8'><title>Map problems</title>",
            "<style>body{font-family:sans-serif;background:#222;color:#ddd}</style>"]
    render_name = None
    for map_file, x, y, z, message in shown:
        name = RENDERS / str(maps.index(map_file)) / f"{pathlib.Path(map_file).stem}-{z}.png"
        page.append(f"<h3>{html.escape(map_file)} ({x}, {y}, {z})</h3><pre>{html.escape(message)}</pre>")
        if not name.exists():
            page.append("<p>dmm-tools could not draw this map.</p>")
            continue
        if name != render_name:
            render, render_name = Image.open(name), name
        left, top = (x - 1) * TILE, render.height - y * TILE
        close_up = render.crop((left - 7 * TILE, top - 7 * TILE, left + 8 * TILE, top + 8 * TILE))
        ImageDraw.Draw(close_up).rectangle((7 * TILE - 3, 7 * TILE - 3, 8 * TILE + 2, 8 * TILE + 2), outline = "red", width = 3)
        page.append(as_img(close_up))

    if len(problems) > MAX_PROBLEMS:
        page.append(f"<p>{len(problems) - MAX_PROBLEMS} more problems not drawn.</p>")
    pathlib.Path(args.output).write_text("\n".join(page), encoding = "utf-8")
    print(f"Drew {len(shown)} map problems in {args.output}")


if __name__ == "__main__":
    main()
