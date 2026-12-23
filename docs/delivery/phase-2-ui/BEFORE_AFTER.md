# Önce ve Sonra Karşılaştırması (`BEFORE_AFTER.md`)

Orijinal referans ekran görüntüleri `docs/qa/phase-0-full-acceptance/screenshots/` dizininden kopyalanarak aynı çözünürlükte karşılaştırılmıştır.

## 1. SwanSport Pro — Canlı Yoklama (390×844)

| Orijinal (`4b61bf31` QA) | Uyarlanmış (`design_lab/swansport_ui`) |
| --- | --- |
| ![Orijinal Pro Yoklama](screenshots/before-after/original-pro-attendance-390x844.png) | ![Yeni Pro Yoklama](screenshots/pro/pro-attendance-390x844.png) |

- **Düzeltilen somut problem:** Dar ekran (320px) alt çubuk taşması, 20 sporcu için tek bakışta `Var/Yok/İzinli/Geç` özeti ve hızlı arama + `Tümü Var` aksiyonu.
- **Korunan tasarım özellikleri:** `#F4F7FA` zemin, `#FFFFFF` kenarlıklı kartlar, `#EAEEF3` çizgi, seçili `Var` için `#111827` zemin / beyaz metin-ikon yüksek kontrastı, `Sora` + `PlusJakartaSans` tipografi.

## 2. SwanSport Console — Yoklama Matrisi (1366×768)

| Orijinal (`4b61bf31` QA) | Uyarlanmış (`design_lab/swansport_ui`) |
| --- | --- |
| ![Orijinal Console Yoklama](screenshots/before-after/original-console-attendance-1366x768.png) | ![Yeni Console Yoklama](screenshots/console/console-attendance-matrix-1366x768.png) |

- **Düzeltilen somut problem:** Sol menü başlığında 53px `RenderFlex` taşması, çoklu tarih sütunları için yapışkan sporcu sütunu + yatay kaydırma.
- **Korunan tasarım özellikleri:** Sol sidebar yapısı, kulüp seçici, açık zemin hiyerarşisi ve teal vurgu rengi.

## 3. SwanSport App — Giriş ve Mobil Dil (390×844)

| Orijinal (`4b61bf31` QA) | Uyarlanmış (`design_lab/swansport_ui`) |
| --- | --- |
| ![Orijinal App Giriş](screenshots/before-after/original-app-login-390x844.png) | ![Uyarlanmış App Ana Sayfa](screenshots/app/app-home-390x844.png) |

- **Düzeltilen somut problem:** Alternatif koyu lacivert hero banner yerine orijinal açık kenarlıklı kart + teal etiket dili geri yüklendi; 360×800 ekran taşması giderildi.
- **Korunan tasarım özellikleri:** Orijinal SwanSport logosu, `#00767E` birincil buton, `#F4F7FA` zemin, `14px` köşe yarıçapı ve alt navigasyon yapısı.
