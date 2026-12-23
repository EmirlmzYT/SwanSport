"""Write the SS-P0-004 checkpoint from current, explicitly bounded evidence."""

import json
from collections import Counter
from datetime import datetime
from pathlib import Path

root = Path(__file__).resolve().parents[2]
out = root / "docs/qa/phase-0-full-acceptance"
prior = root / "docs/qa/phase-0-visual"
out.mkdir(parents=True, exist_ok=True)
source = "98874f6c8c552171dad27b3f90f00f4ed9cc6388"
console_fix = "eaa25dc38863b2900068b15d89a0bcfc09834f48"
baseline = "cb16d1963261475a90a750bb0eae65500d261a56"
now = datetime.now().astimezone().isoformat(timespec="seconds")


def save_json(name, data):
    (out / name).write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def write(name, title, content):
    (out / name).write_text(f"# {title}\n\n{content.strip()}\n", encoding="utf-8")


def record(sid, route, app, role, screen, viewport, state, path, bug=None, result="RETESTED", commit=source):
    return dict(screenshot_id=sid, route_id=route, application=app, role=role,
                screen_name=screen, route={"F6": "/auth", "F118": "/panel", "F124": "/operasyon/yoklama", "F176": "/sporcular", "F178": "/takvim", "F179": "/yoklama", "F180": "/tesisler"}[route],
                viewport=viewport, platform="Chrome web", theme="light", state=state,
                source_commit=commit, file_path=path, related_bug_id=bug, verification_result=result)


shots = [
    record("SS004-S001", "F118", "Pro", "club_admin", "ProDashboardScreen", "390x844", "Gelen Kutusu kırpılmış", "screenshots/pro/SS-VIS-003-before-390x844.png", "SS-VIS-003", "ISSUE_FOUND", baseline),
    record("SS004-S002", "F118", "Pro", "club_admin", "ProDashboardScreen", "390x844", "Gelen Kutusu iki satır tam", "screenshots/pro/SS-VIS-003-after-390x844.png", "SS-VIS-003"),
    record("SS004-S003", "F124", "Pro", "club_admin", "SharedLiveAttendanceScreen", "390x844", "seçili Var koyu yazılı", "screenshots/pro/SS-VIS-002-before-390x844.png", "SS-VIS-002", "ISSUE_FOUND", baseline),
    record("SS004-S004", "F124", "Pro", "club_admin", "SharedLiveAttendanceScreen", "390x844", "seçili Var beyaz yazı ve ikonlu", "screenshots/pro/SS-VIS-002-after-390x844.png", "SS-VIS-002"),
    record("SS004-S005", "F124", "Pro", "club_admin", "SharedLiveAttendanceScreen", "320x568", "20 kişilik liste dar ekranda", "screenshots/pro/F124-attendance-320x568.png", None, "VISUALLY_REVIEWED"),
    record("SS004-S006", "F6", "App", "guest", "AuthScreen", "390x844", "geliştirmede test hesapları görünür", "screenshots/app/SS-VIS-005-before-development-390x844.png", "SS-VIS-005", "ISSUE_FOUND", baseline),
    record("SS004-S007", "F6", "App", "guest", "AuthScreen", "390x844", "release derlemesinde test ve demo seçenekleri gizli", "screenshots/app/SS-VIS-005-production-login-390x844.png", "SS-VIS-005"),
    record("SS004-S008", "F176", "Console", "club_admin", "AthletesScreen", "1366x768", "sentetik 20 sporcu listesi açık", "screenshots/console/F176-athletes-1366x768.png", None, "VISUALLY_REVIEWED", console_fix),
    record("SS004-S009", "F178", "Console", "club_admin", "ScheduleScreen", "1366x768", "U15 antrenmanı takvimde", "screenshots/console/F178-calendar-1366x768.png", None, "VISUALLY_REVIEWED", console_fix),
    record("SS004-S010", "F179", "Console", "club_admin", "AttendanceScreen", "1366x768", "etkinlik başlığı 16 piksel taşmış", "screenshots/console/F179-attendance-1366x768.png", "SS-VIS-006", "ISSUE_FOUND", source),
    record("SS004-S011", "F179", "Console", "club_admin", "AttendanceScreen", "1366x768", "etkinlik başlığı tam", "screenshots/console/F179-attendance-after-1366x768.png", "SS-VIS-006", "RETESTED", console_fix),
    record("SS004-S012", "F180", "Console", "club_admin", "FacilitiesScreen", "1366x768", "kayıtlı tesis yok boş durumu", "screenshots/console/F180-facilities-1366x768.png", None, "VISUALLY_REVIEWED", console_fix),
]
save_json("SCREENSHOT_INDEX.json", {"task_id": "SS-P0-004", "screenshots": shots})

matrix = json.loads((prior / "ACCEPTANCE_MATRIX.json").read_text(encoding="utf-8"))
matrix["task_id"] = "SS-P0-004"
matrix["base_commit"] = baseline
matrix["status_note"] = "SS-P0-003 outcomes are baseline context only; only current task runtime attempts count."
attempts = {
    "F6": ("Release web uygulaması Chrome'da açıldı; onboarding geçilip /auth gösterildi. Test/demoya giriş seçenekleri yok, parola sıfırlama var. Üretim hesabıyla oturum açma yapılmadı.", [shots[5], shots[6]], "SS-VIS-005"),
    "F118": ("Yerel sentetik yönetici Pro giriş formuyla HTTP 200 aldı. Panel açıldı ve Gelen Kutusu etiketi iki satırda tam görüldü; buradan yoklamaya geçildi. Tüm panel işlemleri ve yeniden açma denenmedi.", [shots[0], shots[1]], "SS-VIS-003"),
    "F124": ("Aynı yönetici 20 sporculu yoklama ekranını açtı. Önceden kaydedilmiş ilk sporcunun Var seçimi beyaz yazı ve ikonla görüldü; 320x568 görünümü incelendi. Bu turda 18/2 UI kaydı veya offline senaryo yapılmadı.", [shots[2], shots[3], shots[4]], "SS-VIS-002"),
    "F176": ("Yerel sentetik yönetici Console sol menüsünden sporcu listesini açtı; 20 aktif kayıt ve Ada Yalın görüldü. Ekleme/düzenleme işlemi denenmedi.", [shots[7]], None),
    "F178": ("Console sol menüsünden haftalık takvim açıldı; U15 Futbol Antrenmanı görüldü. Etkinlik oluşturma/düzenleme denenmedi.", [shots[8]], None),
    "F179": ("Console yoklama ızgarası açıldı; sentetik kayıtlar göründü. Etkinlik başlığındaki 16 piksel taşma düzeltildi ve gerçek Chrome'da tekrar görüldü. Bu turda işaretleme/kaydetme yapılmadı.", [shots[9], shots[10]], "SS-VIS-006"),
    "F180": ("Console tesisler ekranı açıldı; kulüpte tesis yok boş durumu görüldü. Tesis oluşturma/rezervasyon denenmedi.", [shots[11]], None),
}
for entry in matrix["entries"]:
    prior_status = entry.get("final_status")
    entry["prior_task_status"] = prior_status
    entry["prior_task_screenshot_paths"] = entry.get("screenshot_paths", [])
    entry["actual_result"] = "SS-P0-004 kapsamında gerçek UI açılışı/işlemi henüz yürütülmedi. Önceki görev kanıtı bu göreve aktarılmadı."
    entry["runtime_test_status"] = "NOT_RUN_THIS_TASK"
    entry["automated_test_status"] = "NOT_RUN_THIS_TASK"
    entry["visual_test_status"] = "NOT_RUN_THIS_TASK"
    entry["persistence_test_status"] = "NOT_RUN_THIS_TASK"
    entry["responsive_test_status"] = "NOT_RUN_THIS_TASK"
    entry["screenshot_paths"] = []
    entry["bug_ids"] = []
    entry["fix_commits"] = []
    entry["tested_commit"] = None
    entry["current_task_attempted"] = False
    entry["final_status"] = "NOT_TESTED"
    if entry["route_id"] in attempts:
        actual, related, bug = attempts[entry["route_id"]]
        entry.update(actual_result=actual, runtime_test_status="OPENED_IN_REAL_BROWSER",
                     visual_test_status="RETESTED", screenshot_paths=[s["file_path"] for s in related],
                     bug_ids=[bug] if bug else [], fix_commits=[console_fix if bug == "SS-VIS-006" else source] if bug else [], tested_commit=console_fix if entry["application"] == "Console" else source,
                     current_task_attempted=True, final_status="PARTIAL")
        if entry["route_id"] == "F6":
            entry["automated_test_status"] = "PRODUCTION_WIDGET_TEST_PASSED"
        if entry["route_id"] == "F124":
            entry["responsive_test_status"] = "390x844_AND_320x568_REVIEWED"
            entry["automated_test_status"] = "ATTENDANCE_WIDGET_TEST_PASSED"
matrix["current_task_counts"] = dict(Counter(e["final_status"] for e in matrix["entries"]))
save_json("ACCEPTANCE_MATRIX.json", matrix)

bugs = [
    dict(id="SS-VIS-002", severity="P2", status="RETESTED", route_id="F124", finding="Seçili Var koyu zemin üzerinde koyu yazı ve ikon gösteriyordu.", before=shots[2]["file_path"], after=shots[3]["file_path"], fix_commit=source, regression="attendance_operations_test.dart 8/8"),
    dict(id="SS-VIS-003", severity="P2", status="RETESTED", route_id="F118", finding="Alt menü Gelen Kutusu metni kırpılıyordu.", before=shots[0]["file_path"], after=shots[1]["file_path"], fix_commit=source, regression="Pro device/accessibility/shell tests 56/56"),
    dict(id="SS-VIS-005", severity="P2", status="RETESTED", route_id="F6", finding="Test hesabı bağlantısı üretim giriş ekranında koşulsuz gösterilebiliyordu.", before=shots[5]["file_path"], after=shots[6]["file_path"], fix_commit=source, regression="App demo cleanup tests 7/7; release web build + Chrome"),
    dict(id="SS-VIS-006", severity="P2", status="RETESTED", route_id="F179", finding="Console yoklama etkinlik başlığı 1366x768'de 16 piksel taşıyordu.", before=shots[9]["file_path"], after=shots[10]["file_path"], fix_commit=console_fix, regression="attendance_header_layout_test.dart 1/1; real Chrome retest"),
]
save_json("BUG_REGISTER.json", {"task_id": "SS-P0-004", "bugs": bugs, "evidence_discrepancies": [{"id": "SS-VIS-004", "classification": "NOT_PRODUCT_BUG", "reason": "İzole sentetik etkinliğin 53570000-0000-4000-8000-000000001104 kimliği değişmeden başlığı test verisi betiğiyle güncellendi; önceki/sonraki görüntü başlıkları bu yüzden farklı."}]})

common = "[Matris](ACCEPTANCE_MATRIX.json) · [Görseller](GALLERY.md) · [Bulgular](BUG_REGISTER.json)."
write("EXECUTIVE_SUMMARY.md", "Yönetici özeti", f"200 rotadan 7'si bu görevde gerçek tarayıcıda kısmen denendi; 193'ü henüz denenmedi. 4 P2 görsel/ortam hatası düzeltildi ve hedefli testlerden geçti. İki kulüp servis kabulü ve mevcut App/Pro/Console/paket testleri geçti; bunlar UI kabulünün yerini tutmaz. Pilot ve üretim kararı: **HAZIR DEĞİL**. {common}")
write("APPLICATION_SCORECARD.md", "Uygulama puan kartı", "| Uygulama | Toplam rota | Bu tur kısmi | Bu tur test edilmedi |\n|---|---:|---:|---:|\n| App | 117 | 1 | 116 |\n| Pro | 49 | 2 | 47 |\n| Console | 34 | 4 | 30 |\n\nÖnceki 12 ekran görüntüsü başlangıç bağlamıdır; güncel kabul puanına eklenmedi.")
write("APP_ACCEPTANCE.md", "App kabulü", "`main_production.dart` release web derlemesi yerel Supabase yapılandırmasıyla üretildi (87 saniye), Chrome'da onboarding geçilip [giriş ekranı](screenshots/app/SS-VIS-005-production-login-390x844.png) açıldı. Hızlı test hesabı ve demo bağlantısı görünmedi; parola sıfırlama duruyor. Üretim hesabıyla oturum açma ve diğer 116 App rotası bu turda denenmedi.")
write("PRO_ACCEPTANCE.md", "Pro kabulü", "Sentetik Swan Akademi yöneticisi gerçek Pro formuyla yerel GoTrue HTTP 200 aldı. [Panel](screenshots/pro/SS-VIS-003-after-390x844.png) ve [20 sporculu yoklama](screenshots/pro/SS-VIS-002-after-390x844.png) açıldı; [320x568](screenshots/pro/F124-attendance-320x568.png) görünümü incelendi. 18/2 yoklaması bu turda UI üzerinden yapılmadı; diğer 47 Pro rotası açık.")
write("CONSOLE_ACCEPTANCE.md", "Console kabulü", "Sentetik yönetici yerel GoTrue ile HTTP 200 giriş yaptı. Gerçek sol menüden [20 sporculu liste](screenshots/console/F176-athletes-1366x768.png), [U15 takvimi](screenshots/console/F178-calendar-1366x768.png), [yoklama](screenshots/console/F179-attendance-after-1366x768.png) ve [boş tesis durumu](screenshots/console/F180-facilities-1366x768.png) açıldı. F179 başlık taşması düzeltildi. Dört rota kısmi; diğer 30 Console rotası denenmedi. Ana oluşturma/değiştirme işlemleri açık.")
write("ROLE_JOURNEYS.md", "Rol yolculukları", "Bu turda kulüp yöneticisiyle Pro giriş/panel/yoklama ve Console giriş/sporcular/takvim/yoklama/tesis açılışı yürütüldü. Sahip, antrenör, veli, sporcu, finans, tesis, federasyon, hakem ve platform rollerinin uçtan uca UI işlemleri yapılmadı. İki kulüplü sentetik servis testi rol izolasyonunu geçse de UI yolculuğu değildir.")
write("FINANCE_ACCEPTANCE.md", "Finans kabulü", "`node tools/local-test-center/stabilization_acceptance.mjs` komutu izole `ss002qb` ortamında iki kulüpte 20000/15500/4500 finans toplamı ve yönetici/veli/muhasebeci ayrımını geçti. Borç, tahsilat, iptal, rapor ve mükerrerlik gerçek UI'da bu turda denenmedi. Ödeme alınmadı.")
write("OFFLINE_ACCEPTANCE.md", "Çevrimdışı kabulü", "Yerel servis kabul betiği 20 kişi için 18 var/2 yok, idempotent replay ve iki antrenör çakışmasını geçti. İnternet kesme, UI yoklaması, uygulamayı kapatıp açma ve senkronizasyon bu turda çalıştırılmadı. **NOT_TESTED**.")
write("VISUAL_AUDIT.md", "Görsel denetim", "[SS-VIS-002 önce](screenshots/pro/SS-VIS-002-before-390x844.png) / [sonra](screenshots/pro/SS-VIS-002-after-390x844.png): seçili Var metin ve ikonu okunur. [SS-VIS-003 önce](screenshots/pro/SS-VIS-003-before-390x844.png) / [sonra](screenshots/pro/SS-VIS-003-after-390x844.png): Gelen Kutusu tam. [SS-VIS-005 geliştirme](screenshots/app/SS-VIS-005-before-development-390x844.png) / [release](screenshots/app/SS-VIS-005-production-login-390x844.png): test girişi gizli. [SS-VIS-006 önce](screenshots/console/F179-attendance-1366x768.png) / [sonra](screenshots/console/F179-attendance-after-1366x768.png): Console başlık taşmıyor. SS-VIS-004 aynı sentetik etkinliğin başlık güncellemesi, ürün hatası değil.")
write("RESPONSIVE_AUDIT.md", "Duyarlı görünüm", "Pro paneli 390x844, yoklama 390x844 ve 320x568 gerçek Chrome ekranlarında incelendi. Pro widget cihaz matrisi 320, 360, 390, 430, 768 ve masaüstü varyantları dahil 56/56 geçti. App release girişi 390x844, Console dört modülü 1366x768 incelendi. İstenen diğer gerçek tarayıcı boyutları açık.")
write("PERFORMANCE.md", "Performans", "Release web derlemeleri App 87,0 sn, Pro 82,1 sn, Console 70,0 sn sürdü. Android debug APK derlemeleri App 172,9 sn, Pro 84,0 sn sürdü. Bu süreler kullanıcı açılış veya kurulum süresi değildir. Ekran geçiş, kaydırma, bellek ve ağ isteklerinin nicel performans ölçümleri alınmadı.")
write("BUGS_FIXED.md", "Düzeltilen hatalar", "SS-VIS-002, SS-VIS-003 ve SS-VIS-005 P2 düzeltmeleri `98874f6c8c552171dad27b3f90f00f4ed9cc6388`; SS-VIS-006 Console başlık düzeltmesi `eaa25dc38863b2900068b15d89a0bcfc09834f48` commit'inde. Her bulgunun önce/sonra görüntüsü ve regresyon kanıtı [hata kaydında](BUG_REGISTER.json) bulunur.")
write("BUGS_REMAINING.md", "Kalan hatalar", "Bu turda doğrulanıp açık bırakılmış ayrı P0/P1/P2/P3 ürün hatası yok. 193 rotanın henüz test edilmemiş olması hata yokluğu kanıtı değildir. SS-VIS-004 kanıt tutarlılığı notudur.")
write("REGRESSION_RESULTS.md", "Regresyon sonuçları", "Doğru uygulama dizinlerinde `flutter test --no-pub test`: App 712/712, Pro 215/215, Console 109/109 geçti. Yedi paylaşılan paket: branch_engine 199, core 27, data 541, design_system 7, models 1, pro_features 146, product_ui 2; tümü geçti. Toplam 1959/1959 test geçti. `flutter analyze --no-pub --no-fatal-infos` tüm depoda exit 0, 5443 info/lint bildirdi; hata veya warning görülmedi. Varsayılan `flutter analyze --no-pub` beş değişen dosyada 40 info nedeniyle exit 1 vermişti. App/Pro/Console release web ve App/Pro Android debug APK derlemeleri geçti. Entegrasyon testleri çalıştırılmadı.")
write("PRODUCT_BACKLOG.md", "Ürün ve kabul iş listesi", "Öncelik: 193 rotanın gerçek UI açılış/ana işlem/kalıcılık kabulü; sahip, antrenör, veli, sporcu ve finans yolculukları; 18/2 UI yoklaması ve yeniden açma; offline kapat/aç/senkron; tüm hedef ekran boyutları; entegrasyon, analyze ve Android build sonuçları. Henüz geliştirilmemiş özellikler sıfırdan eklenmedi.")
write("PILOT_READINESS.md", "Pilot hazırlığı", "**HAZIR DEĞİL.** Ana rollerin gerçek UI yolculukları ve 193 rota bu turda açık. İki kulüplü servis kabulü ve dört P2 düzeltmesi pilot kararına tek başına yetmez.")
write("RELEASE_READINESS.md", "Üretim hazırlığı", "**HAZIR DEĞİL.** 200 rotanın tamamı ve entegrasyon/Android kabulü henüz yok. Release App girişi test araçlarını gizliyor, fakat bu üretim kabulünün yalnız bir parçası.")

names = ["EXECUTIVE_SUMMARY", "APPLICATION_SCORECARD", "APP_ACCEPTANCE", "PRO_ACCEPTANCE", "CONSOLE_ACCEPTANCE", "ROLE_JOURNEYS", "FINANCE_ACCEPTANCE", "OFFLINE_ACCEPTANCE", "VISUAL_AUDIT", "RESPONSIVE_AUDIT", "PERFORMANCE", "BUGS_FIXED", "BUGS_REMAINING", "REGRESSION_RESULTS", "PRODUCT_BACKLOG", "PILOT_READINESS", "RELEASE_READINESS"]
write("README.md", "SS-P0-004 tam kabul kontrol noktası", "**IN_PROGRESS — tamamlanmış kabul değil.** 200 rotadan 7 kısmi, 193 test edilmedi.\n\n" + "\n".join(f"- [{n}]({n}.md)" for n in names) + "\n\n[Galeri](GALLERY.md) · [Matris](ACCEPTANCE_MATRIX.json) · [Görsel dizin](SCREENSHOT_INDEX.json) · [İlerleme](PROGRESS.md) · [Devir](HANDOFF.json)")
write("PROGRESS.md", "SS-P0-004 ilerleme", "Kaynak başlangıç `cb16d19`; düzeltmeler `98874f6` ve `eaa25dc`. İzole ss004 worktree ve ss002qb backend kullanıldı. 4 P2 düzeltildi, hedefli testler ve gerçek tarayıcı kanıtı alındı. App 712, Pro 215, Console 109 ve 7 paket testi geçti (toplam 1959). 200 rotadan 193'ü güncel UI kabulünde açılmadı. Diğer roller, offline ve entegrasyon testleri bekliyor. GitHub teslimi bu kontrol noktasından sonra doğrulanacak.")
save_json("SUMMARY.json", {"task_id": "SS-P0-004", "audit_time": now, "base_commit": baseline, "tested_source_commits": [source, console_fix], "branch": "codex/phase-0-full-acceptance", "status": "IN_PROGRESS", "route_counts": {"total": 200, "fully_verified": 0, "partial": 7, "blocked": 0, "not_tested": 193}, "screenshots": len(shots), "test_results": {"app": 712, "pro": 215, "console": 109, "shared_packages": 923, "total_passed": 1959, "failed": 0}, "build_results": {"app_web_release": "PASS", "pro_web_release": "PASS", "console_web_release": "PASS", "app_android_debug": "PASS", "pro_android_debug": "PASS"}, "analyze": {"exit_code": 0, "info_count": 5443, "command": "flutter analyze --no-pub --no-fatal-infos"}, "confirmed_bugs": 4, "fixed_bugs": 4, "remaining_bugs": {"P0": 0, "P1": 0, "P2": 0, "P3": 0}, "pilot_readiness": "NOT_READY", "release_readiness": "NOT_READY", "limitations": ["Most route and role UI acceptance pending", "Integration and offline UI pending"]})
save_json("HANDOFF.json", {"task_id": "SS-P0-004", "status": "IN_PROGRESS", "worktree": str(root), "branch": "codex/phase-0-full-acceptance", "base_commit": baseline, "source_fix_commits": [source, console_fix], "completed": ["Isolated two-club service acceptance", "SS-VIS-002/003/005/006 source fixes and targeted regression", "App release web build and real Chrome production login check", "Pro manager UI login and 390/320 visual retest", "Console manager UI login and four module openings", "App/Pro/Console and seven package test suites", "Three release web and two Android debug APK builds", "Whole-repository analyze without fatal infos"], "next_action": "Complete role UI journeys and active route attempts, then offline and integration acceptance; update reports and push verification", "open_routes": 193})
print("Wrote 200-route checkpoint and 17 reports; status IN_PROGRESS")
