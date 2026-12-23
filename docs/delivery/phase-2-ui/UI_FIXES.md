# Yapılan Somut Arayüz İyileştirmeleri (`UI_FIXES.md`)

Her değişiklik belirli bir kullanıcı deneyimi veya taşma/kontrast sorununu çözer.

| # | Ekran / Bileşen | Somut Problem | Yapılan Düzeltme | Korunan Özellik |
| --- | --- | --- | --- | --- |
| 1 | `SwanCard` | `ListTile` içinde mürekkep sıçraması (ink splash) assertion hatası | `Container` yerine `Material(shape: RoundedRectangleBorder(...))` kullanıldı | `#FFFFFF` yüzey, `#EAEEF3` ince kenarlık ve `14px` köşe yarıçapı |
| 2 | Console sol menü başlığı (1366×768) | `Row` içinde `53px` `RenderFlex` taşması | `SwanBrandMark` `Expanded` içine alındı, daraltma ikonu sabitlendi | Orijinal sol menü düzeni ve marka logosu |
| 3 | Pro hero kartı (320×568) | Dar ekranda `49px` `RenderFlex` taşması | `SwanStatusBadge` `Flexible` içine alındı, koyu banner yerine orijinal açık kart stiline dönüldü | Orijinal `CANLI OPERASYON` teal etiket ve beyaz kart dili |
| 4 | Pro Canlı Yoklama alt çubuğu (320×568) | Kaydet butonunda `8px` taşma | Buton `Flexible` + `compact: true` yapıldı | Yapışkan kaydet alanı ve metin hiyerarşisi |
| 5 | App hero kartı (360×800) | `20px` `RenderFlex` taşması | `SwanStatusBadge` `Flexible` içine alındı, orijinal açık kart diline dönüldü | `#F4F7FA` zemin, `#00767E` aksiyon butonu |
| 6 | Pro yoklama `Var` seçimi | Alternatif yeşil dolgu orijinal dilden sapıyordu | Orijinal `#111827` yüksek kontrastlı seçili durum + beyaz metin/ikon geri getirildi | `SS-VIS-002-after` görsel dili ve renkten bağımsız ikon+metin |
| 7 | Renk / yarıçap belirteçleri | Önceki taslak palet orijinalden hafif farklıydı | `SwanProductColors` ve `SwanProductRadius` (`10 / 14 / 22`) değerleriyle birebir eşlendi | Orijinal SwanSport marka kimliği |
