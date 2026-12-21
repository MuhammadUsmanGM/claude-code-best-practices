"""Offline cross-checks for the handbook, site, kits and model examples."""
from pathlib import Path
from tempfile import TemporaryDirectory
from datetime import date
import json
import re
import runpy
import yaml

ROOT = Path(__file__).resolve().parents[1]
site = runpy.run_path(str(ROOT / "tools/prepare-docs.py"))


def check(condition, message):
    if not condition:
        raise ValueError(message)


def validate_settings(path):
    settings = json.loads(path.read_text())
    for key in ("allow", "deny", "ask"):
        rules = settings["permissions"].get(key, [])
        check(isinstance(rules, list) and all(isinstance(x, str) for x in rules), path)
    check("Read(./.env)" in settings["permissions"]["deny"], path)
    for event in ("PreToolUse", "PostToolUse"):
        for group in settings["hooks"][event]:
            for hook in group["hooks"]:
                check(hook["type"] == "command", path)
                target = hook["command"].removeprefix("bash ")
                check((path.parent.parent / target).is_file(), f"{path}: missing {target}")


def validate():
    readme = (ROOT / "README.md").read_text()
    routes = set(site["pages"](site["CONFIG"]["nav"]))
    guides = sorted((ROOT / "guides").glob("*.md"))
    for item in guides:
        name = item.relative_to(ROOT)
        check(name in routes and f"({name})" in readme, f"Guide missing from navigation: {name}")
        body = item.read_text()
        check("## see also" in body.lower(), f"Missing See Also: {name}")
        for block in re.findall(r"^```json\n(.*?)^```", body, re.MULTILINE | re.DOTALL):
            snippet = json.loads(block)
            if isinstance(snippet, dict) and isinstance(snippet.get("hooks"), dict):
                for groups in snippet["hooks"].values():
                    for group in groups:
                        check(isinstance(group.get("hooks"), list), f"Invalid hook group: {name}")
        check("CLAUDE_FILE_PATH" not in body, f"Deprecated hook example: {name}")
        check(not re.search(r"claude-(?:sonnet|opus|haiku)-\d", body), f"Review pinned model in {name}")
        check(not re.search(r"(?:current|latest|requires) Claude Code v\d", body, re.I), f"Stale version claim in {name}")
    for item in (ROOT / "examples").glob("*.md"):
        for block in re.findall(r"^```json\n(.*?)^```", item.read_text(), re.MULTILINE | re.DOTALL):
            json.loads(block)
    for item in (ROOT / ".github").rglob("*.yml"):
        config = yaml.load(item.read_text(), Loader=yaml.BaseLoader)
        if item.parent.name == "workflows":
            check(config.get("jobs") and config.get("on"), item)
    validate_settings(ROOT / ".claude/settings.json")
    kits = sorted(p for p in (ROOT / "starters").iterdir() if p.is_dir())
    for kit in kits:
        config = kit / ".claude"
        check((kit / "CLAUDE.md").relative_to(ROOT) in routes, kit)
        check(f"(starters/{kit.name}/)" in readme, kit)
        validate_settings(config / "settings.json")
        check(any(config.glob("skills/*/SKILL.md")), kit)
        for name in ("format-on-write.sh", "block-secrets.sh"):
            check((config / "hooks" / name).read_bytes() == (ROOT / "tools/hooks" / name).read_bytes(), f"{kit}: hook drift {name}")
    for folder in ("examples", "plugins", "starters", ".claude"):
        for path in (ROOT / folder).rglob("SKILL.md"):
            meta = yaml.safe_load(path.read_text().split("---", 2)[1])
            check(meta["name"] == path.parent.name and meta["description"], path)
    for plugin in (ROOT / "plugins").iterdir():
        if not plugin.is_dir():
            continue
        manifest = json.loads((plugin / ".claude-plugin/plugin.json").read_text())
        check(manifest["name"] == plugin.name and manifest["author"]["name"], plugin)
        for group in manifest["hooks"]["PreToolUse"]:
            for hook in group["hooks"]:
                target = hook["command"].split("${CLAUDE_PLUGIN_DIR}/")[1].rstrip('"')
                check(hook["type"] == "command" and (plugin / target).is_file(), plugin)
    check((ROOT / "tools/lint-claude-md.sh").read_bytes() ==
          (ROOT / "plugins/claude-md-checker/lint-claude-md.sh").read_bytes(), "Bundled linter drift")
    review = json.loads((ROOT / "maintenance/review.json").read_text())
    date.fromisoformat(review["checked"])
    check(re.fullmatch(r"v\d+\.\d+\.\d+", review["observedRelease"]), "Invalid upstream tag")
    prices = (ROOT / "guides/cost-management.md").read_text()
    estimator = (ROOT / "tools/estimate-cost.sh").read_text()
    for label, (inp, out) in review["rates"].items():
        prefix = label.split()[0].upper()
        check(f"| {label} | ${inp} | ${out} |" in prices, label)
        check(f'"{label}"' in estimator, label)
        for suffix, cost in (("INPUT", inp), ("OUTPUT", out)):
            check(f"{prefix}_{suffix}={cost:.2f}\n" in estimator, label)
    with TemporaryDirectory() as tmp:
        staged = Path(tmp) / "docs"
        site["stage"](staged)
        check(".claude/settings.json" in (staged / "guides/security-practices.md").read_text(), "Damaged config example")
        check("github.io/" in (staged / "index.md").read_text(), "Damaged Pages link")
    print(f"Validated {len(guides)} guides, {len(kits)} kits, plugins, workflows and example rates")


if __name__ == "__main__":
    validate()

# _MUGM_BUILD = "MUGM-A2D9-73BE-C618"
# __mugm_origin__ = "Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861"
