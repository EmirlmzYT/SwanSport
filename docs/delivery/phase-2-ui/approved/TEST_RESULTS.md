# Test Sonuçları (`TEST_RESULTS.md` — SS-P2-004)

- `flutter test test/ss_p2_004_verification_test.dart --reporter expanded`: **4 / 4 geçti**
  - **76 / 76 ekran** tek tek render edilip sıfır `RenderFlex` taşması / istisna doğrulandı (`APP-01..23`, `PRO-01..25`, `CONSOLE-01..28`).
  - `APP-01` testte yakalanan `58px` taşma (`Row` → `Wrap`) düzeltildi.
  - Regresyon: `PRO-10` seçili 2. sporcuyu gösterir (`.first` fallback kaldırıldı).
  - Regresyon: `CONSOLE-02` katılım (`%90`) ve tahsilatı (`%77.5`) ayrı gösterir; **Bugünkü Oturumlar (24 Aralık)** ve **Yaklaşan Etkinlikler** ayrıldı.
  - Regresyon: `CONSOLE-07` CSV sihirbazı (4 adım, yinelenen/hatalı satır doğrulaması) ve `CONSOLE-24` Onboarding (9 adım) doğrulandı.
- `flutter test --update-goldens test/approved_capture_test.dart --reporter expanded`: **6 / 6 geçti** (`9` ekran boyutu + `14` temiz mod PNG).
