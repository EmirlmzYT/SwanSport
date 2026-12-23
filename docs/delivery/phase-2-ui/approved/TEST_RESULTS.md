# Test Sonuçları (`TEST_RESULTS.md`)

- `flutter test --update-goldens test/approved_capture_test.dart --reporter expanded`: **6 / 6 geçti (0 istisna, 0 RenderFlex taşması)**
  - `76` ekran envanteri doğrulaması (`23 App + 25 Pro + 28 Console`)
  - Düzeltilmiş kısmi ödeme sınıflandırması (`1.000 TL` borç, `500 TL` ödeme → `Kısmi ödeme`, kalan `500,00 TL`)
  - Sentetik veri tutarlılığı (`20 sporcu`, `18 Var / 2 Yok`, `%90`, `20.000 / 15.500 / 4.500 TL`)
  - WCAG 2.2 AA kontrast doğrulaması
  - `9` ekran boyutunda (`320×568` → `1920×1080`) sıfır taşma
  - `14` temiz mod gerçek Flutter ekran görüntüsü (`Light & Dark`)
- Gerçek backend/Supabase ve Android emülatör testleri bu görev kapsamında değildir.
