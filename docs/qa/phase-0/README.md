# SS-P0-001 · Faz 0 denetimi

**Denetim tarihi:** 23 Aralık 2026
**Test edilen dal:** `codex/app-pro-spawnpoint-20261124`
**Test edilen kaynak commit:** `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5`
**Sonuç:** Teknik testlere hazır; pilot ve sürüm onayı verilmedi.

Bu sayfadaki kaynak bağlantıları [test edilen commit'e](https://github.com/EmirlmzYT/SwanSport/tree/2e3857dffd0b621ee0329ef2b00c7a520b8c54f5) gider. Raporların bulunduğu commit ayrıdır. Kullanıcının geliştirme dalı ve kaynak kodu değiştirilmedi; deneyler ayrı yerel kopyalarda ve sentetik hesaplarla yürütüldü.

## Kritik bulgular

- App Flutter testlerinde 1 tekrar edilebilir hata var: doğrudan `Scaffold` kullanımı ortak ekran sözleşmesini bozuyor ([SS-BUG-005](06-bug-register.md)).
- Antrenör keşfi, sepet ve telafi metinlerinde doğrulanmamış işlem veya hak vaatleri var ([SS-BUG-001–003](06-bug-register.md)).
- Kulüp sayacı hata ve yükleme sırasında sıfır görünebiliyor ([SS-BUG-004](06-bug-register.md)).
- Windows'ta standart kabul başlatıcısı `npx` için `ENOENT` ile duruyor; ayrı başlatmayla 6 senaryo geçti ([SS-BUG-006](06-bug-register.md)).
- Fiziksel cihaz, imzalı dağıtım ve canlı teslim doğrulanmadı. Android release derlemeleri debug anahtarla üretildi; iOS Windows ortamında engelli.

## Raporlar

| Rapor | İçerik |
|---|---|
| [01 · Başlangıç durumu](01-baseline-report.md) | Kaynak, mimari, bağımlılıklar ve karar |
| [02 · Ortam](02-environment-report.md) | Araçlar, yerel servisler ve engeller |
| [03 · Test sonuçları](03-test-results.md) | Komutlar, sayımlar, başarısızlık ve statik analiz |
| [04 · Derlemeler](04-build-results.md) | Web, Android, iOS ve tarayıcı gözlemleri |
| [05 · Özellik envanteri](05-feature-inventory.md) | 200 girişin durum ve kanıtları |
| [06 · Hata kaydı](06-bug-register.md) | 12 önem dereceli bulgu |
| [07 · Eksik özellikler](07-incomplete-features.md) | Açık ürün ve cihaz doğrulamaları |
| [08 · Sonraki adımlar](08-next-actions.md) | Önerilen görev sırası ve kabul koşulları |
| [Makine özeti](audit-summary.json) | Yapılandırılmış denetim sonucu |

**Özet:** Sayılan test komutlarında toplam 2.341 test: 2.340 geçti, 1 kaldı, 0 engellendi. Flutter 1.947 testte 1 hata; Node 343/343, Python 45/45, yerel kabul 6/6. 10 Flutter analiz komutu hata kodu 0 ile bitti, 5.446 bilgi düzeyi uyarı verdi. Üç web, iki Android debug ve iki Android release derlemesi tamamlandı. Hata sayısı P0 0, P1 4, P2 6, P3 2. Sonraki öneri, [08](08-next-actions.md) içindeki tekrar üretilebilir denetim altyapısıdır; geliştirme görevi başlatılmadı.
