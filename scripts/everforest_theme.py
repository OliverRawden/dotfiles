#!/usr/bin/env python3
"""Switch Starship and Ghostty from Ayu to an Everforest-grey / Nothing-red scheme.

Edits ~/.config/starship.toml and ~/.config/ghostty/config.ghostty in place,
keeping every glyph and every non-colour setting. Backups are written next to
each file (*.ayu-backup) the first time it runs. Safe to run twice.
Pass a directory as the first argument to work on copies instead of ~/.config.
"""
import pathlib
import re
import shutil
import sys

root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path.home() / ".config"

# ---------------------------------------------------------------- Starship
STAR_PALETTE = """palette = 'everforest_grey'

[palettes.everforest_grey]
color_user = '#C8323A'
color_on_red = '#F4F1EA'
color_dir = '#454B48'
color_fg_light = '#E6E2D6'
color_git = '#A7C080'
color_fg_dark = '#1E2326'
color_lang = '#323735'
color_fg0 = '#D3C6AA'
color_tools = '#272B29'
color_time = '#1E2120'
color_grey = '#9DA9A0'
color_green = '#A7C080'
color_red = '#E5484D'
color_purple = '#D699B6'
color_yellow = '#DBBC7F'
"""

STAR_REPLACEMENTS = [
    ("(color_orange)", "(color_user)"),
    ("bg:color_yellow fg:color_orange", "bg:color_dir fg:color_user"),
    ("fg:color_yellow bg:color_aqua", "fg:color_dir bg:color_git"),
    ("fg:color_aqua bg:color_blue", "fg:color_git bg:color_lang"),
    ("fg:color_blue bg:color_bg3", "fg:color_lang bg:color_tools"),
    ("fg:color_bg3 bg:color_bg1", "fg:color_tools bg:color_time"),
    ("(fg:color_bg1)", "(fg:color_time)"),
    ("bg:color_orange fg:color_fg_dark", "bg:color_user fg:color_on_red"),
    ("fg:color_fg_dark bg:color_yellow", "fg:color_fg_light bg:color_dir"),
    ("fg:color_fg0 bg:color_aqua", "fg:color_fg_dark bg:color_git"),
    ('"bg:color_aqua"', '"bg:color_git"'),
    ("fg:color_fg0 bg:color_blue", "fg:color_fg0 bg:color_lang"),
    ('"bg:color_blue"', '"bg:color_lang"'),
    ("fg:#5A6378 bg:color_bg3", "fg:color_grey bg:color_tools"),
    ("fg:color_fg0 bg:color_bg3", "fg:color_grey bg:color_tools"),
    ('"bg:color_bg3"', '"bg:color_tools"'),
    ("fg:color_fg0 bg:color_bg1", "fg:color_grey bg:color_time"),
    ('"bg:color_bg1"', '"bg:color_time"'),
]

# ---------------------------------------------------------------- Ghostty
GHOSTTY_COLOURS = """# Color Scheme (Everforest grey, Nothing red)
background = #161817
foreground = #D3C6AA
cursor-color = #E5484D
cursor-text = #161817
selection-background = #3A403D
selection-foreground = #EDE6D6
palette = 0=#2A2E2C
palette = 1=#E5484D
palette = 2=#A7C080
palette = 3=#DBBC7F
palette = 4=#7FBBB3
palette = 5=#D699B6
palette = 6=#83C092
palette = 7=#D3C6AA
palette = 8=#757D7A
palette = 9=#F0656A
palette = 10=#B8CF93
palette = 11=#E5CA92
palette = 12=#93C9C1
palette = 13=#E0ABC4
palette = 14=#97CEA4
palette = 15=#EDE6D6"""

COLOUR_LINE = re.compile(
    r"^\s*(#\s*Color Scheme.*|palette\s*=.*|foreground\s*=.*|background\s*=.*|"
    r"cursor-color\s*=.*|cursor-text\s*=.*|selection-(fore|back)ground\s*=.*)$"
)


def backup(path: pathlib.Path) -> None:
    b = path.with_name(path.name + ".ayu-backup")
    if not b.exists():
        shutil.copy2(path, b)
        print(f"  backup: {b}")


def do_starship(path: pathlib.Path) -> None:
    s = path.read_text(encoding="utf-8")
    if "palette = 'everforest_grey'" in s:
        print(f"  {path}: already converted")
        return
    new, n = re.subn(
        r"palette = 'ayu_mirage'\n\n\[palettes\.ayu_mirage\]\n(?:color_\w+ = '#[0-9A-Fa-f]{6}'\n)+",
        STAR_PALETTE,
        s,
    )
    if n != 1:
        sys.exit(f"  {path}: Ayu palette block not found, nothing changed")
    for old, rep in STAR_REPLACEMENTS:
        new = new.replace(old, rep)
    leftovers = re.findall(r"color_(orange|aqua|blue|bg1|bg3)\b|#5A6378", new)
    if leftovers:
        sys.exit(f"  {path}: unexpected leftovers {leftovers}, nothing changed")
    backup(path)
    path.write_text(new, encoding="utf-8")
    print(f"  {path}: converted")


def do_ghostty(path: pathlib.Path) -> None:
    lines = path.read_text(encoding="utf-8").split("\n")
    if any("Everforest grey" in l for l in lines):
        print(f"  {path}: already converted")
        return
    idx = next((i for i, l in enumerate(lines) if COLOUR_LINE.match(l)), None)
    if idx is None:
        sys.exit(f"  {path}: no colour lines found, nothing changed")
    kept = [l for l in lines if not COLOUR_LINE.match(l)]
    # Insert where the first colour line used to be.
    insert_at = sum(1 for l in lines[:idx] if not COLOUR_LINE.match(l))
    out = kept[:insert_at] + GHOSTTY_COLOURS.split("\n") + kept[insert_at:]
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(out))
    backup(path)
    path.write_text(text, encoding="utf-8")
    print(f"  {path}: converted")


print("Applying Everforest grey theme:")
do_starship(root / "starship.toml")
do_ghostty(root / "ghostty" / "config.ghostty")
print("Done. Open a new Ghostty window (or press Cmd+Shift+, to reload config).")
