# Tasarım Koruma Kararı ve Doğrulaması (SwanSport)

Ürün sahibinin kararı doğrultusunda önceki yeniden tasarım yönü iptal edilmiş ve **orijinal SwanSport tasarımı** (`4b61bf31bbf6387d422d1c17575b1dbc9c084ee9`) tek görsel referans olarak esas alınmıştır.

## Referans Alınan Orijinal Kaynaklar (Salt Okunur)

- `packages/swansport_product_ui/lib/src/swan_product_colors.dart`
- `packages/swansport_product_ui/lib/src/swan_product_shape.dart`
- `packages/swansport_product_ui/lib/src/swan_product_type.dart`
- `packages/swansport_design_system/lib/foundations/colors/swan_colors.dart`
- `packages/swansport_design_system/lib/themes/swan_theme.dart`
- `apps/swansport_console/lib/app/theme/console_theme.dart`
- `docs/qa/phase-0-full-acceptance/screenshots/` (mevcut onaylı ekran görüntüleri)

## Korunan Tasarım Özellikleri

| Özellik | Orijinal Değer / Kaynak | Durum |
| --- | --- | --- |
| Logo | `assets/branding/official_swan_logo.jpg` | Birebir korundu |
| Açık zemin / yüzey | `#F4F7FA` / `#FFFFFF` / `#F1F5F8` | Birebir korundu |
| Açık kenarlık / metin | `#EAEEF3` / `#111827` / `#636B77` | Birebir korundu |
| Marka teal / dolgu | `#008C95` / `#00767E` / `#D7F4F3` | Birebir korundu |
| Koyu zemin / yüzey | `#0A111E` / `#1B273A` / `#1A2537` | Birebir korundu |
| Koyu kenarlık / vurgu | `#233149` / `#2FBFB6` | Birebir korundu |
| Köşe yarıçapları | `sm: 10`, `md: 14`, `lg: 22` (`SwanProductRadius`) | Birebir korundu |
| Yazı tipleri | `Sora` (başlık) + `PlusJakartaSans` (gövde) | Birebir korundu |
| Pro seçili `Var` stili | `#111827` zemin, `#FFFFFF` metin/ikon | Birebir korundu |
| Mobil hero kart dili | Koyu lacivert banner yerine orijinal açık kenarlıklı kart + teal etiket | Hizalandı |

## Koruma Sınırı

- Yeni bir tasarım sistemi, yeni renk paleti, yeni font veya yeni navigasyon yapısı üretilmemiştir.
- `apps/*`, `packages/*`, `supabase/` ve kök `pubspec.yaml` dosyalarında **0 değişiklik** yapılmıştır.
- Önceki çalışma Git geçmişinde korunmuş, hizalama yeni commit'lerle yapılmıştır.
