# SS-P0-003 bulgular

| ID | Önem | Durum | Tekrar üretme, kök neden ve kanıt |
|---|---|---|---|
| SS-VIS-001 | P2 | RETESTED | 390×844 Chrome'da sentetik Swan Akademi yöneticisiyle Pro `/panel` açıldığında “1 okunmamış bildirim” rozeti yatay kaydırma alanının sağında kesiliyordu. [_WorkspaceHeader](../../../apps/swansport_pro/lib/features/dashboard/pro_dashboard_screen.dart) üç uzun etiketi tek satıra koyuyordu. Dar ekranda iki kısa görsel etiket, tam Semantics metni ve kulüp seçicisinden zaten görülen kapsam kullanıldı. [Önce](screenshots/54-before-after/SS-VIS-001-before.png), [sonra](screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png). Commit `2547d17d3f3081a747efe78481b817bdd8ea9f08`; 6/6 hedefli widget testi ve aynı yerel GoTrue yöneticisiyle yeniden giriş geçti. Diğer boyutlar ve tüm panel işlemleri açık. |
