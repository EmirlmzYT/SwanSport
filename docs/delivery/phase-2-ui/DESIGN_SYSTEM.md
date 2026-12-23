# SwanSport Faz 2A Tasarım Sistemi

## Marka Kimliği ve Renkler

Mevcut resmi SwanSport logosu (`official_swan_logo.jpg`) korunmuş ve tasarım laboratuvarı içine kopyalanarak bağımsız kullanılmıştır.

| Belirteç | Açık Tema | Koyu Tema | Kullanım |
| --- | --- | --- | --- |
| `brandPrimary` | `#007F83` | `#28C2BD` | Birincil eylem ve aktif odak |
| `brandPrimaryDark` | `#005F63` | `#149E99` | Vurgu / basılı durum |
| `brandNavy` | `#0B1526` | `#0B1526` | Hero kartlar ve önizleme çubuğu |
| `accentMint` | `#20C9AE` | `#20C9AE` | Spor teknolojisi ikincil vurgu |
| `background` | `#F5F7FA` | `#0A101B` | Sayfa zemini |
| `surface` | `#FFFFFF` | `#111A29` | Kart ve panel yüzeyi |
| `surfaceSubtle` | `#EEF2F6` | `#182336` | İkincil yüzey ve tablo başlığı |
| `textPrimary` | `#101828` | `#F2F5F9` | Ana başlık ve içerik |
| `textSecondary` | `#475467` | `#B8C4D4` | Yardımcı açıklama |
| `success` | `#16855B` | `#34C48B` | Var / Ödendi / Başarı |
| `warning` | `#B45309` | `#F5A524` | Geç / Kısmi / Çevrimdışı |
| `error` | `#C93636` | `#F06A6A` | Yok / Borç / Hata |

## Tipografi

- **Başlık ve Sayılar:** `Sora` (tabular figures desteği ile finansal okunabilirlik)
- **Gövde ve Etiketler:** `PlusJakartaSans`
- Mevcut projedeki lisanslı `.ttf` dosyaları `design_lab/swansport_ui/assets/fonts/` altına kopyalanarak harici ağ bağımlılığı olmadan kullanılmıştır.

## Boşluk, Köşe Yarıçapı ve Hareket

- **Boşluk:** 8 noktalı sistem (`4, 8, 12, 16, 20, 24, 32, 40, 48`)
- **Köşe yarıçapı:** `6 / 8 / 12 / 16 / 20 / pill`
- **Hareket süreleri:** Mikro `140ms`, hızlı `180ms`, normal `240ms`, ekran `260ms`. `MediaQuery.disableAnimations` (reduced motion) tercihine otomatik uyar.
