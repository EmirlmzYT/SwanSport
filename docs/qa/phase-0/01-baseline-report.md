# SS-P0-001 · 23 Aralık 2026

Dal `codex/app-pro-spawnpoint-20261124` · `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5` · Windows 11 x64, Flutter 3.47.9, Dart 3.13.7. Deneyler ayrı yerel kopyalarda. [Ortam ve engeller](02-environment-report.md) · [Test kanıtları](03-test-results.md) · [Takip sırası](08-next-actions.md).

## Karar ve sınır

**Teknik testlere hazır.** Beş sentetik hesap ve altı yerel kabul senaryosu çalıştı. Uygulama testinde tekrar eden tek hata, promosyondaki sahte başarı, yükleme/hata durumunda 0 olabilen kulüp sayıları ve cihaz kabulü açığı nedeniyle pilot onayı verilmedi. [Hatalar](06-bug-register.md) ve [derleme kanıtları](04-build-results.md).

## Git ve doküman karşılaştırması

SporT/SwanSpor V1.0.5 içinde git status -sb temizdi. Kullanıcıya ait bekleyen özellik değişikliği yoktu. origin https://github.com/EmirlmzYT/SwanSport.git. git ls-remote --heads origin ve uzak uçların git show -s --format=%ct sırası ile en yeni geliştirme ucu 25 Kasım, ardından 24 Kasım codex/pro-phases-0-5 (25708c7). main 50a08ba5b2e6f07052b2006d744aa3ddfeecaa27. git rev-list --left-right --count origin/main...HEAD → 0 / 9. git diff --shortstat origin/main HEAD → 68 dosya, +4410 −1669. Son işler Pro antrenman, takım, devam ve ayrım sözleşmeleri. Çalışma kopyaları ss001 ve ss001db HEAD detached. Flutter'ın Windows kayıt dosyalarında satır sonu farkı yalnız geçici kopyada görüldü.

README iki uygulama anlatıyor, pubspec üç uygulama içeriyor. AGENTS başındaki 151 Dart / 32 SQL sayımı ve Ekim envanteri güncel değil. .planning/STATE.md görsel kabulü bekliyor, HANDOFF.json 25 Kasım Pro yenilemelerine işaret ediyor. docs/release-status.md içindeki 139 migration ve 1.0.5+62 satırı tarihsel. mobile_release_acceptance.py güncel 1.1.0+89 sözleşmesini geçti. docs/reliability-foundation-verification.md ve docs/local-test-center.md yerel kanıttır. README'deki FCM yok ifadesiyle firebase_messaging ve push.js varlığı farklı dönemlerden. Cihaza teslim ve mağaza imzası yeniden doğrulanmadı. docs/demo-action-audit.md ile çelişkiler [07](07-incomplete-features.md).

## Mimari sayım

git ls-files ile 853 Dart dosyası, 283 adet *_test.dart ve 151 supabase/migrations SQL. lib içinde class adı Screen ve Service ile biten bildirimler, solda Provider son ekiyle sağda Provider kurucusu bulunan atamalar sayıldı. Bunlar ekran örnekleri veya eksiksiz çalışma zamanı listeleri değildir.

Paket|lib|Test dosyası|Screen|Provider|Service|İşlev
---|---:|---:|---:|---:|---:|---
swansport_app|297|128|121|49|1|Sosyal ağ ve saha kullanımı
swansport_console|75|19|34|38|0|Web yönetim ve denetim
swansport_pro|34|31|13|9|0|Rol bazlı operasyon
swansport_branch_engine|19|13|0|0|0|Branş kuralları, skor, antrenman
swansport_core|8|3|0|0|0|Yapılandırma ve temel tipler
swansport_data|73|64|0|357|54|Supabase erişimi, SwanAccess, Riverpod
swansport_design_system|12|2|0|0|0|Görsel temel ve bileşenler
swansport_models|4|1|0|0|0|Değer nesneleri
swansport_pro_features|42|22|41|8|0|Ortak operasyon ekranları
swansport_product_ui|4|0|0|0|0|App ve Pro marka bileşenleri

Toplam 209 Screen, 461 sağlayıcı adayı ve 55 Service. 200 giriş için [05](05-feature-inventory.md). İndeks SQL ve belgeleri eksik kapsadığı için sayımlar doğrudan dosyalardan alındı. feature_flags.dart içinde 53 static const, check_faq 53/53. Bayraklar kullanıcının gerçekten görebildiği özellik sayısını vermez.

## Veri ve çalışma sınırları

Migration metninde CREATE [OR REPLACE] FUNCTION kalıbıyla 579 ayrı isim adayı. Yerel pg_proc public şemasında 610 farklı fonksiyon adı, authenticated EXECUTE izni olan 464 ayrı ad. Aşırı yüklemeler tek ad, eklenti ve yardımcı fonksiyonlar dahil. PostgREST üzerinden kullanılabilen iş RPC sayısı ayrıca belirlenmedi. pg_class public r türünde 176 tablonun 176'sında RLS açık, iki test merkezi tablosu dahil. pg_policies 236, storage.buckets 5. Politika doğruluğu yalnız altı senaryoda örneklendi. Sabit Dart rpc adları ile migration kalıbı karşılaştırmasında update_expense_with_audit eşleşmedi, pg_proc da 0. Parametreler tüm yöntemler için karşılaştırılmadı.

Supabase Auth ve PostgREST, gerçek uygulama katmanında swansport_data ile kullanılıyor. Yerel seed full_roles_test_seed.sql dosyasından beş hesap ile sınırlandı. Cloudflare Pages functions/api altında rss, rss-image, rss-icon, push, waitlist, konsol derin bağlantısı functions/konsol altında. Supabase Edge Runtime izole koşuda kapalı. Flutter push yaşam döngüsü, Firebase ve web teslim kodu ayrı doğrulama gerektirir. Paylaşılan tercihler ve offline_attendance.dart kuyruğu cihazda hesap değişimiyle sınanmalı. Android Gradle ve iOS Runner girişleri, Pro özel URL şeması ve web yönlendirme kayıtları kaynakta mevcut. CI web derlemesi dağıtım yapmıyor.

## Bağımlılıklar

flutter pub get --enforce-lockfile geçti. 123 paketin kısıt dışında daha yeni sürümü var. Bildirilmiş iç bağımlılıklarda döngü görülmedi. On alt pubspec workspace listesiyle örtüşüyor. lib import/export taramasında doğrudan eksik paket bulunmadı. Testlerde dört bildirim açığı [03](03-test-results.md). Aşağıdaki son sütun yalnız doğrudan kullanım aramasıdır. Test araçları, platform eklentileri ve dolaylı kullanımlar nedeniyle kaldırma önerisi değildir. Basit assets/ yollarında kayıp saptanmadı, font uyarısı [04](04-build-results.md).

Paket|İç bağımlılıklar|lib içinde doğrudan görülmeyen aday
---|---|---
swansport_app|swansport_branch_engine,swansport_core,swansport_data,swansport_design_system,swansport_product_ui,swansport_models|swansport_branch_engine,nfc_manager
swansport_console|swansport_core,swansport_data,swansport_design_system|
swansport_pro|swansport_core,swansport_data,swansport_design_system,swansport_product_ui,swansport_pro_features|
swansport_branch_engine||lints,test
swansport_core||lints,test
swansport_data|swansport_branch_engine,swansport_core,swansport_models|swansport_models
swansport_design_system||
swansport_models||lints,test
swansport_pro_features|swansport_branch_engine,swansport_core,swansport_data,swansport_models|qr_flutter,swansport_branch_engine,swansport_core,swansport_models
swansport_product_ui||
