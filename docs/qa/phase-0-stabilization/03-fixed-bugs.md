# Düzeltilen hatalar

Kaynak bağlantıları ilgili geliştirme commit'ine sabitlenmiştir. Hata bazlı durum ve kalan riskler [bug-register.json](bug-register.json) içindedir.

| Hata | Önceki davranış ve kök neden | Değişiklik / kaynak commit | Test sonucu / kalan risk |
|---|---|---|---|
| 001–003 P1 | Sabit antrenör kimliği, doğrulanmamış fiyat, paket/telafi/iade vaadi; keşif örnek içeriği gerçek işlem gibi görünüyordu. | [keşif](https://github.com/EmirlmzYT/SwanSport/blob/e364db1/apps/swansport_app/lib/features/network/presentation/coach_discovery_screen.dart), [sepet](https://github.com/EmirlmzYT/SwanSport/blob/e364db1/apps/swansport_app/lib/features/marketplace/presentation/cart_checkout_screen.dart), `e364db1` | 2 widget testi geçti. Gerçek satın alma/rezervasyon akışı uygulanmış sayılmaz. |
| 004 P1, 013 P2 | Yüklenemeyen sayaç sıfır görünüyordu; “Veli” sayacı gerçekte başvuruydu. | [kulüp paneli](https://github.com/EmirlmzYT/SwanSport/blob/fc0de8b/apps/swansport_app/lib/features/clubs/presentation/club_cockpit_screen.dart), `fc0de8b` | Hedefli kulüp testleri 11/11. Canlı ekran kabulü açık. |
| 005 P2 | Pro handoff ortak shell sözleşmesini bozuyordu. | [App handoff](https://github.com/EmirlmzYT/SwanSport/commit/979ebb0), `979ebb0` | Önce başarısız ortak kabuk testi 1/1; handoff 6/6 geçti. |
| 006, 008 P2 | Windows `npx` çözümlenemiyor, hata tanısı aşama/port belirtmiyordu. | [komut çalıştırıcısı](https://github.com/EmirlmzYT/SwanSport/blob/3a90e40/tools/local_command.mjs), `3a90e40` | Node hedefli 16/16; iki ayrı temiz yerel backend kabulü geçti. |
| 007, 014 P2 | Var olmayan gider RPC'si ve eşleşmeyen güncellemeyi başarı kabul etme riski. | [gider servisi](https://github.com/EmirlmzYT/SwanSport/blob/1ee867f/packages/swansport_data/lib/src/expense_service.dart), [Console çağırıcısı](https://github.com/EmirlmzYT/SwanSport/blob/1ee867f/apps/swansport_console/lib/features/finance/expense_dialog.dart), `1ee867f`, test `601d7af`, `ae92272` | Audit ve kapalı dönem SQL rollback kabulü; sıfır satır Dart testi geçti. Ödeme/iadeler için ayrı idempotency kabulü açık. |
| 009 P3 | Ortak ürün UI paketi CI matrisinde yoktu. | [CI](https://github.com/EmirlmzYT/SwanSport/blob/497d5fc/.github/workflows/ci.yml), `497d5fc` | 2 tema testi ve analiz geçti. |
| 011–012 P2 | Pro ham auth hatasını gösteriyor; Console yükleme/erişim ayrımı zayıftı. | [Pro](https://github.com/EmirlmzYT/SwanSport/commit/545f055), [Console](https://github.com/EmirlmzYT/SwanSport/commit/cb969f1) | Hedefli Pro 17/17, Console 5/5; gerçek servis kesintisi manuel kabulü açık. |

Bu düzeltmelerin tamamı ilgili test kapsamı açısından **TESTED**; tam ürün akışı açısından otomatik olarak VERIFIED sayılmaz.
