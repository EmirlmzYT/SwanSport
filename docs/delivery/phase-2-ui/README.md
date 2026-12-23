# SwanSport Faz 2A — Tasarım Laboratuvarı ve UI Teslimi

Bu klasör, **SS-P2-001 (Faz 2A)** görevi kapsamında Codex'in Faz 1 çalışmasından tamamen izole olarak geliştirilen yeni nesil SwanSport tasarım sistemini, yeniden kullanılabilir Flutter bileşenlerini ve üç ürün yüzeyinin (App, Pro, Console) etkileşimli önizleme uygulamasını belgeler.

## Hızlı Başlatma

```bash
cd design_lab/swansport_ui
flutter pub get
flutter run -d chrome
```

## Önemli Sınırlar

- Yalnızca `design_lab/swansport_ui/` ve `docs/delivery/phase-2-ui/` dizinlerine yazılmıştır.
- Üretim uygulamaları (`apps/*`), paylaşılan paketler (`packages/*`), `supabase/`, `tools/` ve kök `pubspec.yaml` dosyalarında **0 değişiklik** yapılmıştır.
- Tüm veriler bellek içi sentetik demo verisidir (`Swan Akademi`, `Nova Spor`). Canlı Supabase bağlantısı veya gerçek hesap bilgisi içermez.
- Tüm kullanıcı arayüzleri ve raporlar Türkçe hazırlanmıştır.

## Belgeler

- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) — Renk, tipografi, boşluk, hareket ve erişilebilirlik sistemi
- [SCREEN_INVENTORY.md](SCREEN_INVENTORY.md) — Tamamlanan ve planlanan ekran envanteri
- [INTEGRATION_MAP.md](INTEGRATION_MAP.md) — Codex Faz 1 sonrası üretim entegrasyon haritası
- [RESPONSIVE_RESULTS.md](RESPONSIVE_RESULTS.md) — Çoklu ekran boyutu test sonuçları
- [ACCESSIBILITY_RESULTS.md](ACCESSIBILITY_RESULTS.md) — WCAG 2.2 AA kontrast ve erişilebilirlik sonuçları
- [TEST_RESULTS.md](TEST_RESULTS.md) — Birim, widget, analiz ve derleme sonuçları
- [GALLERY.md](GALLERY.md) / [HTML Galeri](gallery/index.html) — Gerçek Flutter ekran görüntüleri
- [REMAINING_ISSUES.md](REMAINING_ISSUES.md) — Kalan işler ve sonraki adımlar
- [SUMMARY.json](SUMMARY.json) — Makine tarafından okunabilir özet rapor
