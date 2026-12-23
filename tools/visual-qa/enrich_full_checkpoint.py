"""Add reviewed Console route sweep and Android device evidence to SS-P0-004."""

import json
import shutil
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[2]
out = root / "docs/qa/phase-0-full-acceptance"
sweep = json.loads((root / "build/visual-qa/console-sweep/results.json").read_text(encoding="utf-8"))["results"]
matrix_path = out / "ACCEPTANCE_MATRIX.json"
index_path = out / "SCREENSHOT_INDEX.json"
summary_path = out / "SUMMARY.json"
matrix = json.loads(matrix_path.read_text(encoding="utf-8"))
index = json.loads(index_path.read_text(encoding="utf-8"))
summary = json.loads(summary_path.read_text(encoding="utf-8"))
by_route = {entry["route_id"]: entry for entry in matrix["entries"]}
existing = {shot["route_id"] for shot in index["screenshots"]}
gated = set(range(170, 176)) | set(range(190, 201))
assert len(sweep) == 34 and len(gated) == 17

for result in sweep:
    number = int(result["route_id"][1:])
    entry = by_route[result["route_id"]]
    assert result["http_status"] == 200 and result["final_url"].endswith(entry["route"])
    assert entry["application"] == "Console"
    is_gated = number in gated
    if number not in (176, 178, 179, 180):
        relative = f"screenshots/console/F{number}-route-sweep-1366x768.png"
        target = out / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(result["screenshot"], target)
        index["screenshots"].append({
            "screenshot_id": f"SS004-S{len(index['screenshots']) + 1:03}",
            "route_id": result["route_id"],
            "application": "Console", "role": "club_admin",
            "screen_name": entry["feature_name"], "route": entry["route"],
            "viewport": "1366x768", "platform": "Chrome web", "theme": "light",
            "state": "yönetici rolü için yetki engeli" if is_gated else "rota içeriği veya boş durum",
            "source_commit": "eaa25dc38863b2900068b15d89a0bcfc09834f48",
            "file_path": relative, "related_bug_id": None,
            "verification_result": "ROLE_GATE_OBSERVED" if is_gated else "OPENED_VISUALLY_REVIEWED",
        })
        entry["screenshot_paths"] = [relative]
    entry["current_task_attempted"] = True
    entry["tested_commit"] = "eaa25dc38863b2900068b15d89a0bcfc09834f48"
    entry["runtime_test_status"] = "ROLE_GATE_IN_REAL_BROWSER" if is_gated else "OPENED_IN_REAL_BROWSER"
    entry["visual_test_status"] = "ROLE_GATE_REVIEWED" if is_gated else "OPENED_VISUALLY_REVIEWED"
    entry["persistence_test_status"] = "NOT_RUN_THIS_TASK"
    entry["final_status"] = "BLOCKED" if is_gated else "PARTIAL"
    if is_gated:
        entry["actual_result"] = ("Yerel sentetik kulüp yöneticisi oturumuyla gerçek Chrome'da rota HTTP 200 ve beklenen URL ile açıldı; "
                                  "ekran 'sana kapalı' yetki engeli gösterdi. Bu role erişim beklenmeyebilir; hedef rol hesabıyla ana işlem denenmedi.")
    elif number not in (176, 178, 179, 180):
        entry["actual_result"] = ("Yerel sentetik kulüp yöneticisi oturumuyla gerçek Chrome'da rota HTTP 200 ve beklenen URL ile açıldı; "
                                  "ekran görüntüsünde içerik veya açıklanmış boş durum görüldü. Ana işlem, kalıcılık ve yenileme denenmedi.")

for route_id, filename, screen, state in [
    ("F8", "F008-app-android-production-1080x2400.png", "AppProductionGuest", "Android emülatörde üretim konuk açılışı"),
    ("F118", "F118-pro-android-login-gate-1080x2400.png", "ProLoginGate", "Android emülatörde Pro giriş kapısı"),
]:
    relative = f"screenshots/{'app' if route_id == 'F8' else 'pro'}/{filename}"
    assert (out / relative).is_file(), relative
    entry = by_route[route_id]
    index["screenshots"].append({
        "screenshot_id": f"SS004-S{len(index['screenshots']) + 1:03}",
        "route_id": route_id, "application": entry["application"], "role": "guest",
        "screen_name": screen, "route": entry["route"], "viewport": "1080x2400",
        "platform": "Android emulator-5554", "theme": "light", "state": state,
        "source_commit": "eaa25dc38863b2900068b15d89a0bcfc09834f48",
        "file_path": relative, "related_bug_id": None, "verification_result": "LAUNCH_ONLY",
    })
    entry["screenshot_paths"].append(relative)
    if route_id == "F8":
        entry.update(current_task_attempted=True, final_status="PARTIAL", runtime_test_status="ANDROID_GUEST_LAUNCH",
                     visual_test_status="ANDROID_SCREEN_REVIEWED", tested_commit="eaa25dc38863b2900068b15d89a0bcfc09834f48",
                     actual_result="Üretim App debug APK Android emulator-5554 üzerinde yüklendi ve konuk ekranı açıldı. Ana rota işlemi ve oturum açma denenmedi.")
    else:
        entry["actual_result"] += " Pro debug APK Android emulator-5554 üzerinde giriş kapısına kadar açıldı; native oturum açma denenmedi."

counts = Counter(e["final_status"] for e in matrix["entries"])
assert counts == {"PARTIAL": 21, "BLOCKED": 17, "NOT_TESTED": 162}, counts
matrix["current_task_counts"] = dict(counts)
summary["route_counts"].update(partial=21, blocked=17, not_tested=162)
summary["screenshots"] = len(index["screenshots"])
summary["console_manager_sweep"] = {"routes_opened": 34, "content_or_empty_state": 17, "role_gated": 17,
                                    "main_operations_verified": 0, "command": "node tools/visual-qa/sweep_console_routes.mjs"}
summary["android_runtime"] = {"app_guest_launch": "PASS", "pro_login_gate_launch": "PASS",
                              "native_login_or_workflow": "NOT_TESTED"}

for path, value in [(matrix_path, matrix), (index_path, index), (summary_path, summary)]:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

changes = {
    "EXECUTIVE_SUMMARY.md": [("7'si bu görevde gerçek tarayıcıda kısmen denendi; 193'ü henüz denenmedi", "21'i kısmi, 17'si yönetici rolünde yetki engelli; 162'si henüz denenmedi")],
    "APPLICATION_SCORECARD.md": [("| Uygulama | Toplam rota | Bu tur kısmi | Bu tur test edilmedi |", "| Uygulama | Toplam rota | Bu tur kısmi | Yetki engeli | Bu tur test edilmedi |"),
                                 ("|---|---:|---:|---:|", "|---|---:|---:|---:|---:|"),
                                 ("| App | 117 | 1 | 116 |", "| App | 117 | 2 | 0 | 115 |"),
                                 ("| Pro | 49 | 2 | 47 |", "| Pro | 49 | 2 | 0 | 47 |"),
                                 ("| Console | 34 | 4 | 30 |", "| Console | 34 | 17 | 17 | 0 |")],
    "APP_ACCEPTANCE.md": [("Üretim hesabıyla oturum açma ve diğer 116 App rotası bu turda denenmedi.", "Android debug APK emulator-5554 üzerinde [konuk ekranına](screenshots/app/F008-app-android-production-1080x2400.png) kadar açıldı. Üretim hesabıyla oturum açma ve diğer 115 App rotası bu turda denenmedi.")],
    "PRO_ACCEPTANCE.md": [("18/2 yoklaması", "Android debug APK emulator-5554 üzerinde [giriş kapısına](screenshots/pro/F118-pro-android-login-gate-1080x2400.png) kadar açıldı; native oturum açma denenmedi. 18/2 yoklaması")],
    "CONSOLE_ACCEPTANCE.md": [("Dört rota kısmi; diğer 30 Console rotası denenmedi. Ana oluşturma/değiştirme işlemleri açık.", "Ayrıca 34/34 Console rotası gerçek Chrome oturumunda doğrudan açıldı: 17 rota içerik veya açıklanmış boş durum, 17 rota yönetici hesabında açık yetki engeli gösterdi. [Rota kanıtları](GALLERY.md) ve [matris](ACCEPTANCE_MATRIX.json) her ID için ayrı tutuldu. Hiçbir rotanın ana oluşturma/değiştirme işlemi bu taramayla kabul edilmiş sayılmadı.")],
    "ROLE_JOURNEYS.md": [("Sahip, antrenör", "Console yönetici hesabında 17 yetki engeli görüldü; hedef rollerle tekrar denenmesi gerekir. Sahip, antrenör")],
    "RESPONSIVE_AUDIT.md": [("Console dört modülü 1366x768 incelendi.", "Console 34 rota 1366x768 Chrome'da tarandı; 17'si yetki engeli gösterdi. App ve Pro Android emülatörde 1080x2400 açılış görüntüleri alındı.")],
    "BUGS_REMAINING.md": [("193 rotanın", "162 rotanın")],
    "PRODUCT_BACKLOG.md": [("193 rotanın", "162 açılmamış rotanın ve 17 yetki engelli rotanın hedef rolle")],
    "PILOT_READINESS.md": [("193 rota bu turda açık", "162 rota açılmamış ve 17 rota yalnız yönetici hesabında yetki engelli")],
    "PROGRESS.md": [("200 rotadan 193'ü güncel UI kabulünde açılmadı.", "Console 34/34 rota doğrudan açıldı; 17'si yönetici hesabında içerik/boş durum, 17'si yetki engeli gösterdi. Toplam 21 kısmi, 17 engelli, 162 test edilmemiş rota var. App ve Pro Android APK'ları emülatörde açıldı.")],
    "README.md": [("200 rotadan 7 kısmi, 193 test edilmedi.", "200 rotadan 21 kısmi, 17 yönetici rolünde yetki engelli, 162 test edilmedi.")],
    "RELEASE_READINESS.md": [("200 rotanın tamamı ve entegrasyon/Android kabulü henüz yok.", "200 rotanın tam kabulü, entegrasyon ve Android iş akışı kabulü henüz yok.")],
}
for filename, replacements in changes.items():
    path = out / filename
    content = path.read_text(encoding="utf-8")
    for before, after in replacements:
        assert before in content, (filename, before)
        content = content.replace(before, after)
    path.write_text(content, encoding="utf-8")

handoff = out / "HANDOFF.json"
data = json.loads(handoff.read_text(encoding="utf-8"))
data["completed"].extend(["Console 34-route real browser opening sweep with role gate classification",
                          "App and Pro APK launch on Android emulator-5554"])
data["open_routes"] = 162
data["role_gated_routes"] = 17
data["next_action"] = "Run correct-role UI journeys for 17 gated routes and main operations for 21 partial routes; complete 162 untouched routes, offline and integration acceptance"
handoff.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Enriched checkpoint: {dict(counts)}, {len(index['screenshots'])} screenshots")
