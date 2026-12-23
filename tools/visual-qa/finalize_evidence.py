"""Attach verified Android evidence and refresh the handoff state."""

import json
from pathlib import Path

root = Path(__file__).resolve().parents[2] / "docs/qa/phase-0-visual"
index_path = root / "SCREENSHOT_INDEX.json"
index = json.loads(index_path.read_text(encoding="utf-8"))
android_path = "screenshots/55-android/app-emulator-later.png"
if not any(s["file_path"] == android_path for s in index["screenshots"]):
    index["screenshots"].append({
        "screenshot_id": "SS003-S011", "route_id": "F8", "application": "App", "role": "guest",
        "screen_name": "PublicLandingScreen", "route": "/landing", "viewport": "1080x2400",
        "platform": "Android emulator", "theme": "light", "state": "guest loaded after native launch",
        "source_commit": "2547d17d3f3081a747efe78481b817bdd8ea9f08",
        "file_path": android_path, "related_bug_id": None, "verification_result": "VISUALLY_REVIEWED",
    })
pro_path = "screenshots/55-android/pro-emulator-later.png"
if (root / pro_path).is_file() and not any(s["file_path"] == pro_path for s in index["screenshots"]):
    index["screenshots"].append({
        "screenshot_id": "SS003-S012", "route_id": None, "application": "Pro", "role": "unauthenticated",
        "screen_name": "Pro login gate", "route": "native launch", "viewport": "1080x2400",
        "platform": "Android emulator", "theme": "light", "state": "login form loaded; auth untested",
        "source_commit": "2547d17d3f3081a747efe78481b817bdd8ea9f08",
        "file_path": pro_path, "related_bug_id": None, "verification_result": "VISUALLY_REVIEWED",
    })
index_path.write_text(json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

matrix_path = root / "ACCEPTANCE_MATRIX.json"
matrix = json.loads(matrix_path.read_text(encoding="utf-8"))
for entry in matrix["entries"]:
    if entry["route_id"] == "F8":
        if android_path not in entry["screenshot_paths"]:
            entry["screenshot_paths"].append(android_path)
        entry["visual_test_status"] = "PASS_390x844_WEB_AND_1080x2400_ANDROID"
        entry["runtime_test_status"] = "OPENED_WEB_AND_ANDROID"
        entry["actual_result"] = "Misafir ana sayfa Chrome web ve Android emülatörde açıldı; Android logu yerel 10.0.2.2:59421 Supabase bağlantısını gösterdi. Alt sayfaların işlemleri sınanmadı."
        entry["tested_commit"] = "2547d17d3f3081a747efe78481b817bdd8ea9f08"
matrix_path.write_text(json.dumps(matrix, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

handoff = {
    "task_id": "SS-P0-003", "branch": "codex/phase-0-visual-acceptance",
    "base_commit": "02b2ebf84fbeac1687a1ddb22b658488f4e5e978",
    "source_fix_commit": "2547d17d3f3081a747efe78481b817bdd8ea9f08",
    "status": "IN_PROGRESS", "current_stage": "report_validation_and_delivery",
    "completed": ["Isolated backend and synthetic fixture", "Three web runtime logins", "Android App and Pro native launch", "Pro attendance server save", "200 route matrix", "23 reports", "Screenshot gallery", "SS-VIS-001 fixed and retested"],
    "next_action": "Validate links and publish only after screenshot repository privacy is resolved",
    "blockers": ["GitHub repository currently public; user requested private screenshot storage"],
}
(root / "HANDOFF.json").write_text(json.dumps(handoff, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
