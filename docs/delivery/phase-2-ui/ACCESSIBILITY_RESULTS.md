# Erişilebilirlik Sonuçları (WCAG 2.2 AA)

## Otomatik Kontrast Ölçümleri (`SwanAccessibility.contrastRatio`)

| Çift | Hedef | Durum |
| --- | --- | --- |
| Açık tema `textPrimary` (`#101828`) / `surface` (`#FFFFFF`) | >= 4.5:1 | GEÇTİ (birim test ile doğrulandı) |
| Açık tema `onBrandPrimary` (`#FFFFFF`) / `brandPrimary` (`#007F83`) | >= 4.5:1 | GEÇTİ (birim test ile doğrulandı) |
| Koyu tema `textPrimary` (`#F2F5F9`) / `surface` (`#111A29`) | >= 4.5:1 | GEÇTİ (birim test ile doğrulandı) |

## Renkten Bağımsız Durum Gösterimi

- Yoklama seçici (`Var` / `Yok` / `İzinli` / `Geç`) her durumda **ikon + metin etiketi + yüksek kontrastlı dolgu** ile ayrılır.
- `SwanStatusBadge` bileşeni durum rozetlerinde ikon ve metin birlikte kullanır.

## Ölçeklenebilir Metin ve Reduced Motion

- Önizleme çubuğunda `%100`, `%130` ve `%200` metin ölçekleme anahtarı vardır.
- `SwanMotion.resolve()` fonksiyonu `MediaQuery.disableAnimations` açıkken tüm geçiş sürelerini `Duration.zero` yapar.
- Klavye odak halkası (`focusColor`) ve `Semantics` etiketleri yoklama seçeneklerinde tanımlıdır.
