"""Stage only public pages listed in mkdocs.yml and resolve repository links."""
from pathlib import Path
import os
import re
import sys
import yaml

ROOT = Path(__file__).resolve().parents[1]
CONFIG = yaml.load((ROOT / "mkdocs.yml").read_text(), Loader=yaml.BaseLoader)
REPO = CONFIG["repo_url"]


def pages(nav):
    for group in nav:
        for item in group.values():
            if isinstance(item, list):
                yield from pages(item)
            else:
                yield Path(item)


def source(page):
    path = Path(str(page).replace("claude_internal/", ".claude/"))
    if path.name == "index.md":
        path = path.with_name("README.md")
    return path


def render(path, page, destinations):
    def link(match):
        raw = match[1]
        if re.match(r"^(?:[a-z]+:|#|/)", raw):
            return match[0]
        target, sep, anchor = raw.partition("#")
        dest = Path(os.path.normpath(path.parent / target))
        if ".." in dest.parts:
            raise ValueError(f"{path}: path escapes repository: {raw}")
        if (ROOT / dest).is_dir():
            for entry in ("README.md", "CLAUDE.md"):
                if dest / entry in destinations:
                    dest /= entry
                    break
        if dest in destinations:
            url = os.path.relpath(destinations[dest], page.parent)
        else:
            if not (ROOT / dest).exists():
                raise ValueError(f"{path}: missing target: {raw}")
            kind = "tree" if (ROOT / dest).is_dir() else "blob"
            url = f"{REPO}/{kind}/main/{dest}"
        return f"]({url}{sep}{anchor})"

    lines = []
    fence = None
    for line in (ROOT / path).read_text().splitlines():
        marker = re.match(r"^\s*(`{3,}|~{3,})", line)
        if marker:
            if fence is None:
                fence = marker[1]
            elif marker[1].startswith(fence):
                fence = None
        elif not fence:
            # Keep inline examples intact, including sample links in CONTRIBUTING.
            parts = re.split(r"(`[^`]*`)", line)
            for i in range(0, len(parts), 2):
                parts[i] = re.sub(r"\]\(([^\s)]+)\)", link, parts[i])
            line = "".join(parts)
        lines.append(line)
    if fence:
        raise ValueError(f"{path}: unterminated code fence")
    return "\n".join(lines) + "\n"


def stage(directory):
    if directory.exists():
        raise SystemExit(f"Choose a new staging directory. Keeping {directory}.")
    routes = list(pages(CONFIG["nav"]))
    destinations = {source(page): page for page in routes}
    if len(routes) != len(destinations):
        raise ValueError("Duplicate navigation entry")
    rendered = {}
    for path, page in destinations.items():
        if page.is_absolute() or ".." in page.parts or page.suffix != ".md":
            raise ValueError(f"Unexpected destination {page}")
        if not (ROOT / path).resolve().is_relative_to(ROOT):
            raise ValueError(f"Unexpected source {path}")
        rendered[page] = render(path, page, destinations)
    for page, content in rendered.items():
        output = directory / page
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(content)
    print(f"Staged {len(routes)} pages")


if __name__ == "__main__":
    stage(Path(sys.argv[1]) if len(sys.argv) == 2 else ROOT / "docs")

# _MUGM_BUILD = "MUGM-A2D9-73BE-C618"
# __mugm_origin__ = "Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861"
