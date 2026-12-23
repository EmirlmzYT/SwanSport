# Codex Faz 1 Entegrasyon Haritası (`INTEGRATION_MAP.md`)

| Ürün | Onaylı Dosya | Mevcut Üretim Karşılığı | Gerekli Girdi / Callback |
| --- | --- | --- | --- |
| SwanSport App (23) | `lib/approved/products/app/approved_app_shell.dart` | `apps/swansport_app/lib/features/*` | `ApprovedViewState`, `onToggleLike`, `onSelectChild`, `onSwitchClub` |
| SwanSport Pro (25) | `lib/approved/products/pro/approved_pro_shell.dart` | `apps/swansport_pro/lib/features/*` | `ApprovedViewState`, `onSetAttendance`, `onMarkAllPresent`, `onSaveAttendance`, `onRecordPayment`, `onSelectTeam`, `onSwitchClub` |
| SwanSport Console (28) | `lib/approved/products/console/approved_console_shell.dart` | `apps/swansport_console/lib/features/*` & `app/console_dashboard.dart` | `ApprovedViewState`, `onRecordPayment`, `onSwitchClub` |

## Teknik Düzeltmeler

- **Kısmi ödeme sınıflandırması:** `PaymentOutcome.compute(1000, 500)` → `Kısmi ödeme`, kalan `500,00 TL`.
- **`DemoController` bağımsızlığı:** Tüm `lib/approved/components/` ve `lib/approved/products/` dosyaları saf sunum katmanıdır.
- **Console alan verimliliği:** 4 satırlı 12 sütunlu duyarlı Executive Dashboard ile boşluklar dengelenmiştir.
