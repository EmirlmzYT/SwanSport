"""Check that SS-P0-004 evidence and report links match actual files."""

import json
import re
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[2] / "docs/qa/phase-0-full-acceptance"
matrix = json.loads((root / "ACCEPTANCE_MATRIX.json").read_text(encoding="utf-8"))
index = json.loads((root / "SCREENSHOT_INDEX.json").read_text(encoding="utf-8"))
summary = json.loads((root / "SUMMARY.json").read_text(encoding="utf-8"))

entries = matrix["entries"]
shots = index["screenshots"]
assert len(entries) == 200
assert len({e["route_id"] for e in entries}) == 200
assert len(shots) == len({s["screenshot_id"] for s in shots})
assert summary["screenshots"] == len(shots)
counts = Counter(e["final_status"] for e in entries)
assert counts["PARTIAL"] == summary["route_counts"]["partial"]
assert counts["NOT_TESTED"] == summary["route_counts"]["not_tested"]
assert sum(summary["route_counts"][key] for key in ("fully_verified", "partial", "blocked", "not_tested")) == 200

missing = []
for shot in shots:
    if shot["route_id"] not in {e["route_id"] for e in entries}:
        missing.append(("route", shot["route_id"]))
    if not (root / shot["file_path"]).is_file():
        missing.append(("image", shot["file_path"]))
for entry in entries:
    for path in entry["screenshot_paths"]:
        if not (root / path).is_file():
            missing.append(("matrix image", path))
for document in root.glob("*.md"):
    content = document.read_text(encoding="utf-8")
    for target in re.findall(r"\[[^\]]+\]\(([^)]+)\)", content):
        if target.startswith(("http://", "https://", "#")):
            continue
        if not (document.parent / target.split("#", 1)[0]).exists():
            missing.append((document.name, target))
assert not missing, missing
print(f"Validated {len(entries)} routes, {len(shots)} images, {len(list(root.glob('*.md')))} Markdown files; no missing links")
