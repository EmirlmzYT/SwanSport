# Kalan İşler ve Sınırlamalar (`REMAINING_ISSUES.md` — SS-P2-004)

## Kapanan Bulgular

- Console'daki `20` adet `_genericStructuredScreen` placeholder tamamen kaldırıldı; her biri kendi özel etkileşimli ekranına taşındı (`console_roster_screens.dart`, `console_ops_screens.dart`, `console_finance_screens.dart`, `console_wizards.dart`).
- `PRO-10` ve `CONSOLE-04 / 06 / 09 / 22` üzerindeki `.first` fallback kaldırıldı; açık seçili kimlik (`_selectedAthleteId`, `_selectedTeamId`, `_selectedTransactionId`) eklendi.
- `CONSOLE-24` 9 adımlı gerçek form sihirbazına, `CONSOLE-07` 4 adımlı 20 satırlık CSV doğrulama sihirbazına dönüştürüldü.
- `CONSOLE-02` katılım (`%90`) ve tahsilat (`%77.5`) metrikleri ile bugünkü / yaklaşan oturumlar ayrıldı.
- `PRO-02` / `PRO-03` paneline atanan takımlar, bekleyen görevler ve duyuru hatırlatmaları geri eklendi.
- `INTEGRATION_MAP.json` 3 gruplu kayıttan **76 ayrı ekran kaydına** genişletildi.

## Bilinen Sınırlamalar

- Gerçek backend/Supabase bağlantısı ve Android emülatör testi bu görev kapsamında değildir.
- Galeri şu an `14` temiz ana ekran görüntüsünü içerir; `76` ekranın tamamı için ayrı PNG üretimi sonraki görsel arşiv adımında genişletilebilir.
