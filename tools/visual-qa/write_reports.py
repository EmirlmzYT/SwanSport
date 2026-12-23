"""Build the SS-P0-003 evidence reports from the local audit records."""

import json
from collections import Counter
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/qa/phase-0-visual"
matrix = json.loads((OUT / "ACCEPTANCE_MATRIX.json").read_text(encoding="utf-8"))
shots = json.loads((OUT / "SCREENSHOT_INDEX.json").read_text(encoding="utf-8"))
entries = matrix["entries"]
screenshots = shots["screenshots"]
counts = Counter(item["final_status"] for item in entries)
by_app = {name: [item for item in entries if item["application"] == name] for name in ("App", "Pro", "Console")}
base = matrix["base_commit"]
fix = "2547d17d3f3081a747efe78481b817bdd8ea9f08"


def write(name, heading, body):
    (OUT / name).write_text(f"# {heading}\n\n{body.strip()}\n", encoding="utf-8")


def shot(path, label):
    return f"[{label}]({path})"


overview = (
    f"200 rota: " + ", ".join(f"{key} {value}" for key, value in sorted(counts.items()))
    + ". Durumlar yalnızca bu görevdeki kanıtlara dayanır. Tam ürün kabulü tamamlanmadı. "
    + f"Test edilen başlangıç kaynak commit'i `{base}`; Pro düzeltmesi `{fix}`. "
    + "[Matris](20-route-acceptance-matrix.md), [galeri](GALLERY.md), [bulgular](BUGS.md)."
)

write("01-executive-summary.md", "Yönetici özeti", overview + "\n\nYerel iki kulüp kabulü, App/Pro/Console gerçek tarayıcı açılışları ve Android App misafir açılışı gözlendi. Pro yoklama kaydı sunucu yanıtı ve UI ile doğrulandı; yeniden açma kontrolü bekliyor. Sürüm kararı: **HAZIR DEĞİL**.")
write("02-test-environment.md", "Test ortamı", "Windows, Flutter, Chrome/Playwright ve Android `SwanSport_Pixel` emülatörü kullanıldı. Yalnızca izole `ss002qb` Supabase projesi (`127.0.0.1:59421`) ve sentetik iki kulüp (`Swan Akademi`, `Nova Spor`) kullanıldı. App web `60430`, Pro web `60431`, Console web `60432`; Android App emülatör köprüsü `10.0.2.2:59421`. Yerel erişim bilgileri ve anahtarlar raporlara eklenmedi. [Android kanıtı](screenshots/55-android/app-emulator-later.png).")
write("03-app-visual-audit.md", "App görsel denetimi", f"390×844 Chrome'da [misafir ana sayfa](screenshots/01-app-auth/F008-app-public-landing-390x844.png), [giriş formu](screenshots/01-app-auth/F006-app-login-390x844.png) ve [yönetici akışı](screenshots/02-app-home/F036-app-feed-manager-390x844.png) görüntülendi. Android emülatörde [misafir ana sayfa](screenshots/55-android/app-emulator-later.png) açıldı; log `Supabase initialized (http://10.0.2.2:59421)` gösterdi. Haber beslemesinde dış RSS erişimi kesildiği için harici içerik kabulü yapılmadı. App rotalarının {len(by_app['App'])} tanesinin tamamı gerçek kullanımda doğrulanmadı.")
write("04-pro-visual-audit.md", "Pro görsel denetimi", f"390×844 Chrome'da [giriş](screenshots/20-pro-auth/pro-login-390x844.png), [yönetici paneli](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png), [20 sporculu yoklama](screenshots/24-pro-attendance/F124-pro-attendance-manager-390x844.png) ve [sunucu onaylı kayıt](screenshots/24-pro-attendance/F124-pro-attendance-saved-390x844.png) görüntülendi. Android debug APK derlendi, kuruldu ve [yerel giriş ekranı](screenshots/55-android/pro-emulator-later.png) açıldı; Android oturum açma denenmedi. Firebase bildirim başlatması test paketinde yapılandırma olmadığından atlandı. Panel rozet kırpılması `SS-VIS-001` düzeltildi. Pro rotalarının {len(by_app['Pro'])} tanesinin tümü kabul edilmedi.")
write("05-console-visual-audit.md", "Console görsel denetimi", f"1366×768 Chrome'da [giriş](screenshots/40-console-auth/console-login-1366x768.png) ve [sentetik yönetici paneli](screenshots/41-console-dashboard/console-manager-1366x768.png) açıldı. Panel Swan Akademi, Deniz Koral ve 20 sporcu verisini gösterdi. Console rotalarının {len(by_app['Console'])} tanesinin tümü kabul edilmedi.")
write("06-auth-user-journeys.md", "Kimlik doğrulama yolculukları", "App, Pro ve Console girişleri gerçek formlarda yerel sentetik yönetici hesabıyla tamamlandı. GoTrue istekleri `127.0.0.1:59421` adresine gitti ve HTTP 200 döndü. [App giriş](screenshots/01-app-auth/F006-app-login-390x844.png), [Pro giriş](screenshots/20-pro-auth/pro-login-390x844.png), [Console giriş](screenshots/40-console-auth/console-login-1366x768.png). Çıkış, oturum yenileme ve diğer roller bekliyor.")
write("07-club-owner-journey.md", "Kulüp sahibi yolculuğu", "Sentetik Swan Akademi yöneticisi Pro ve Console panellerine girdi; Pro hızlı işleminden yoklama ekranına geçip bir sporcunun `Var` durumunu kaydetti. [Panel](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png), [kayıt onayı](screenshots/24-pro-attendance/F124-pro-attendance-saved-390x844.png). Kulüp kurma, davet ve diğer yönetim işlemleri gerçek UI üzerinden tamamlanmadı.")
write("08-coach-journey.md", "Antrenör yolculuğu", "Antrenör hesabıyla uçtan uca UI yolculuğu henüz yürütülmedi. Yönetici rolüyle açılan [yoklama ekranı](screenshots/24-pro-attendance/F124-pro-attendance-manager-390x844.png) rol eşdeğerliği kanıtı değildir. Atama, yoklama, sporcu görünürlüğü ve kulüpler arası sınır ayrı kabul gerektirir.")
write("09-parent-athlete-journey.md", "Veli ve sporcu yolculuğu", "Yerel test merkezinde iki kulüpte sentetik veli ve sporcular bulunduğu doğrulandı; veli veya sporcu UI giriş ve işlem yolculuğu yürütülmedi. [App misafir ekranı](screenshots/01-app-auth/F008-app-public-landing-390x844.png) yalnızca açılış kanıtıdır.")
write("10-finance-acceptance.md", "Finans kabulü", "Yerel `stabilization_acceptance.mjs` iki kulüp RLS ve finans denetimini geçti. Console [yönetici panelinde](screenshots/41-console-dashboard/console-manager-1366x768.png) sentetik toplam görüntülendi. Gerçek UI'da fatura, tahsilat ve rapor işlemleri uçtan uca doğrulanmadı; finans modülü kabul edilmiş sayılmaz.")
write("11-offline-acceptance.md", "Çevrimdışı kabulü", "Yoklama çevrimiçi olarak kaydedildi ve sunucudan onay aldı: [kayıt ekranı](screenshots/24-pro-attendance/F124-pro-attendance-saved-390x844.png). Bağlantı kesme, kuyruk, yeniden bağlanma ve çatışma çözümü senaryoları yürütülmedi. Offline kabulü **BLOCKED/PENDING**.")
write("12-social-acceptance.md", "Sosyal kabulü", "App [yönetici akışında](screenshots/02-app-home/F036-app-feed-manager-390x844.png) sentetik duyuru göründü. Gönderi oluşturma, yorum, beğeni, moderasyon ve kalıcılık gerçek UI'da sınanmadı.")
write("13-federation-acceptance.md", "Federasyon kabulü", "App [misafir ekranındaki](screenshots/01-app-auth/F008-app-public-landing-390x844.png) federasyon yayın merkezi bağlantısı görüldü. Fikstür, canlı skor, resmi sonuç ve yetkili federasyon işlemleri açılıp doğrulanmadı.")
write("14-marketplace-acceptance.md", "Pazar yeri kabulü", "Pazar yeri yolculuğu gerçek UI'da yürütülmedi. [App misafir açılış](screenshots/01-app-auth/F008-app-public-landing-390x844.png) pazar yeri kabulü için kanıt oluşturmaz. İlan, ödeme, rol ve kalıcılık kontrolü bekliyor.")
write("15-responsive-accessibility.md", "Duyarlı tasarım ve erişilebilirlik", "App/Pro 390×844, Console 1366×768 Chrome ile görsel olarak incelendi. Android emülatörde 1080×2400 [App misafir](screenshots/55-android/app-emulator-later.png) ve [Pro giriş](screenshots/55-android/pro-emulator-later.png) açılışı görüldü. [Pro önce](screenshots/54-before-after/SS-VIS-001-before.png) ve [sonra](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png) dar ekran rozetini gösterir. Diğer istenen görünüm boyutları, ekran okuyucu ve klavye gezinmesi kapsamlı sınanmadı.")
write("16-performance-results.md", "Performans sonuçları", "Üç Flutter web uygulaması yerelde derlenip açıldı; Android App ve Pro debug APK'ları oluşturulup açıldı. Pro `assembleDebug` yaklaşık 131 saniye sürdü; bu geliştirme derlemesidir, ilk kullanıcı kurulum süresi değildir. FCP/LCP, bellek, ağ ve kaydırma ölçümleri güvenilir şekilde alınmadı. Bu alanlarda başarılı performans hükmü verilmedi.")
write("17-fixed-bugs.md", "Düzeltilen hatalar", f"`SS-VIS-001` P2: Pro 390×844 panelde bildirim rozeti kırpılıyordu. [Önce](screenshots/54-before-after/SS-VIS-001-before.png), [sonra](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png). Kaynak düzeltme commit'i `{fix}`; hedefli widget testleri 6/6 geçti ve gerçek Chrome ekranı tekrar incelendi. [Hata kaydı](BUGS.md).")
write("18-remaining-bugs.md", "Kalan hatalar ve açık doğrulamalar", "Şu ana kadar teyit edilip düzeltilmemiş ayrı bir ürün hatası kaydedilmedi. Bu, temiz sürüm anlamına gelmez: 200 rotanın büyük bölümü gerçek UI kabulü görmedi. [Matris](20-route-acceptance-matrix.md) her rota için açık riski tutar; [hata kaydı](BUGS.md) yalnız doğrulanmış bulguları içerir.")
write("19-before-after-comparison.md", "Önce ve sonra", "`SS-VIS-001` Pro dar ekran paneli: [önce kırpılmış rozet](screenshots/54-before-after/SS-VIS-001-before.png) → [sonra sığan rozetler](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png). Beklenen sonuç, bildirim durumunun 390 pikselde okunması; gerçek sonuç iki kompakt etiketin görünmesi. Kaynak ve test ayrıntısı [düzeltme raporunda](17-fixed-bugs.md).")
write("21-regression-results.md", "Regresyon sonuçları", "Pro panel rozet düzeltmesi için hedefli widget testleri 6/6 geçti; değişen iki Dart dosyasında analyzer temizdi. Aynı sentetik yöneticiyle Pro paneli yeniden açıldı ve [son ekran](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png) incelendi. Yerel iki kulüp kabulü düzeltme sonrası tekrar geçti. Tam App/Pro/Console test paketi ve tüm kullanıcı yolculukları yürütülmedi.")
write("22-release-readiness.md", "Sürüm hazırlığı", "**NOT READY / HAZIR DEĞİL.** Gerçek UI kanıtı, 200 rotanın ancak küçük bir kısmını kapsıyor; offline, veli, antrenör, finans işlemleri ve tüm responsive boyutlar açık. GitHub ekran görüntüsü yüklemesi de depo görünürlüğü kararına bağlı. [Matris](20-route-acceptance-matrix.md), [açık işler](23-remaining-product-work.md).")
write("23-remaining-product-work.md", "Kalan ürün işleri", "Öncelik: sentetik rollerle App/Pro/Console yolculuklarını gerçek UI'da tamamlama; 200 rota matrisi için ekran/işlem/kalıcılık kanıtı; offline senaryolar; tüm hedef ekran boyutları ve erişilebilirlik; finans, federasyon ve pazar yeri işlemleri; Android Pro oturum ve işlem kontrolü. Doğrulanmış yeni hata bulunursa [kayıt](bug-register.json) ve önce/sonra kanıtı eklenmeli.")

rows = ["| ID | Uygulama | Özellik | Rota | Durum | Kanıt |", "|---|---|---|---|---|---|"]
for item in entries:
    paths = ", ".join(shot(path, "ekran") for path in item.get("screenshot_paths", [])) or "—"
    rows.append(f"| {item['route_id']} | {item['application']} | {item['feature_name']} | `{item['route']}` | {item['final_status']} | {paths} |")
write("20-route-acceptance-matrix.md", "200 rota kabul matrisi", overview + "\n\nAyrıntılı önkoşul, adım, beklenen/gerçek sonuç ve risk: [ACCEPTANCE_MATRIX.json](ACCEPTANCE_MATRIX.json).\n\n" + "\n".join(rows))

report_names = [f"{i:02d}-{name}.md" for i, name in enumerate(("executive-summary", "test-environment", "app-visual-audit", "pro-visual-audit", "console-visual-audit", "auth-user-journeys", "club-owner-journey", "coach-journey", "parent-athlete-journey", "finance-acceptance", "offline-acceptance", "social-acceptance", "federation-acceptance", "marketplace-acceptance", "responsive-accessibility", "performance-results", "fixed-bugs", "remaining-bugs", "before-after-comparison", "route-acceptance-matrix", "regression-results", "release-readiness", "remaining-product-work"), 1)]
write("README.md", "SS-P0-003 görsel kabul denetimi", overview + "\n\n" + "\n".join(f"- [{name}]({name})" for name in report_names) + "\n\n[İnteraktif galeri](gallery/index.html) · [Görsel dizin](SCREENSHOT_INDEX.json) · [Görevler](TASKS.md) · [Kararlar](DECISIONS.md) · [Devir](HANDOFF.json)")

summary = {
    "task_id": "SS-P0-003", "audit_date": str(date.today()), "branch": "codex/phase-0-visual-acceptance",
    "base_commit": base, "source_fix_commit": fix, "report_commit": None,
    "total_routes": len(entries), "route_status_counts": dict(counts), "screenshot_count": len(screenshots),
    "confirmed_bugs": {"P0": 0, "P1": 0, "P2": 1, "P3": 0}, "fixed_bug_ids": ["SS-VIS-001"],
    "local_two_club_acceptance": "PASS", "targeted_pro_widget_tests": {"passed": 6, "failed": 0},
    "release_readiness": "NOT_READY", "github_screenshot_publication": "PENDING_PRIVATE_REPOSITORY_DECISION",
    "next_recommended_task": "Complete synthetic role journeys and route-level runtime evidence before release review",
}
(OUT / "visual-summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Wrote {len(report_names)} reports; {len(entries)} routes; {len(screenshots)} screenshots")
