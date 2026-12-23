# SS-P0-001 · 23 Aralık 2026

Dal `codex/app-pro-spawnpoint-20261124` · `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5` · Windows 11 x64, Flutter 3.47.9, Dart 3.13.7. Deneyler ayrı yerel kopyalarda. [Ortam ve engeller](02-environment-report.md) · [Test kanıtları](03-test-results.md) · [Takip sırası](08-next-actions.md).

## Derleme matrisi

Uygulama dizinlerinde CI komutu `flutter build web --release --no-pub -t lib/main_production.dart --dart-define=APP_ENV=production --no-wasm-dry-run` kullanıldı. Üretim çıktıları çalıştırılmadı. Boyut web için klasör toplamı, Android için tek APK. Süre duvar saati, eşzamanlı test ve bellek yükü dahil.

Hedef|Sonuç|Saniye|Bayt|Çıktı
---|---|---:|---:|---
App Web|Geçti|453|48708165|build/web
Pro Web|Geçti|468|44661265|build/web
Konsol Web|Geçti|542|44269324|build/web
App Android debug temiz kopya|Kaldı|513|—|processDebugGoogleServices google-services.json eksik
App Android debug sentetik ayar|Geçti|434|175940757|build/app/outputs/flutter-apk/app-debug.apk
Pro Android debug|Geçti|988|167625938|build/app/outputs/flutter-apk/app-debug.apk
App Android release, debug imzası|Geçti|689|80633402|build/app/outputs/flutter-apk/app-release.apk
Pro Android release, debug imzası|Geçti|570|66360180|build/app/outputs/flutter-apk/app-release.apk
App ve Pro mağazaya uygun imzalı release|Engelli|—|—|İzole kopyada yayın anahtarı yok
App ve Pro iOS|Engelli|—|—|Windows, Xcode yok

Android debug komutu `flutter build apk --debug --no-pub -t lib/main_development.dart`. Release komutu `flutter build apk --release --no-pub -t lib/main_production.dart --dart-define=APP_ENV=production`. App android/app/build.gradle.kts:14 Google Services zorunlu, Pro:15 koşullu. Mevcut kullanıcı kopyasında yerel dosya var. İçeriği kullanılmadı. Yalnız ss001 içinde com.swansport.app için çevrimdışı demo Firebase yapılandırması üretildi. Bu APK gerçek push testi için uygun değil. Android Java 8 kaynak/hedef ve eski API uyarıları verdi. Release anahtarı olmadan Gradle debug imzasına düştü. İki release derlemesi geçti, mağaza imzası kanıtı değildir. Cihazda APK açılmadı. Üç web hedefinde MaterialIcons bulundu, packages/cupertino_icons/CupertinoIcons bulunamadı uyarısı çıktı. Görünür kırık simge doğrulanmadı.

## Geliştirme sürümünde tarayıcı deneyi

Flutter build web --debug --no-pub -t lib/main_development.dart --dart-define=APP_ENV=development --no-wasm-dry-run --no-web-resources-cdn --output=build/local komutuna yalnız yerel API ve geçici anonim istemci ayarı eklendi. Playwright Chromium headless 1260, 1280×850, temiz bağlam, service worker kapalı, yalnız loopback HTTP. Sunucu SPA yollarını index.html'e yönlendirdi. İlk Chrome 90 sn aşımı ve ilk basit sunucuda Konsol yenileme 404'ü tekrar koşusunda giderildi. Üç ilk ekran da görüntülendi, boş veya siyah ekran görülmedi. Giriş öncesi kanıtlar build/qa/phase-0/{app,pro,console}.png.

- App misafir görünümü → Giriş Yap → sentetik yönetici → akış. Yenilemede oturum korundu. Keşfet arama, Mesajlar boş kutu ve Profil başlığı görüldü. Profil ayrıntısı ve aktif kulüp ayrıca doğrulanmadı. Haber ve harici resim istekleri bilinçli engellendi. PostgREST logunda bir POST /rpc/public_live_matches 500, sonraki denemelerde aynı aşamada 200. Sebebi açık, tekrarlanabilir BROKEN sayılmadı. API engelinde bir denemede gezinme, diğerinde yükleniyor metni vardı.
- Pro giriş → iki yetkili kulüp → yeniden yüklemede panel → Görevler ve Aksiyon Kuyruğu. REST engellenince Tekrar Dene ile ham istemci hatası görüldü, SS-BUG-011. Kulüp değiştirme ve geri akışı açık.
- Konsol giriş → yönetim özeti → yenileme → Takvim → yerel test antrenmanı → tarayıcı geri → özet. İlk denemede gizli otomatik doldurma alanlarına gidildi, görünür alanlarla geçti. API engellenince alan yok mesajı, SS-BUG-012. İlk açılışta beş dış font isteği engellendi, beş genel Error olayı görüldü. Nedensellik kesinleştirilmedi, sayfa çalıştı.
- Üçünde tam çevrimdışı yeniden yükleme ERR_INTERNET_DISCONNECTED verdi. Bu düzenek ağ kesildiğinde açık oturumdaki tüm kayıtların ve kurulu PWA önbelleğinin davranışını ölçmez. Çıkış düğmesine güvenilir biçimde ulaşılamadı. Oturum kapatma, tarayıcıyı tamamen kapatıp açma ve fiziksel cihaz kabulü açık. [Tekrar sırası](08-next-actions.md).
