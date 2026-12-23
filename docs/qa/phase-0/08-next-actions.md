# SS-P0-001 · 23 Aralık 2026

Dal `codex/app-pro-spawnpoint-20261124` · `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5` · Windows 11 x64, Flutter 3.47.9, Dart 3.13.7. Deneyler ayrı yerel kopyalarda. [Ortam ve engeller](02-environment-report.md) · [Test kanıtları](03-test-results.md) · [Takip sırası](08-next-actions.md).

## SS-P0-001 kapanış önerileri

[01](01-baseline-report.md) yerel teknik testlere izin veren sonucu, [03](03-test-results.md) otomasyon sınırlarını, [04](04-build-results.md) gerçek tarayıcı deneyini, [05](05-feature-inventory.md) 200 hedefi ve [06](06-bug-register.md) kusurları tanımlar. Bu sıralama öneridir. Sonraki görev başlatılmadı.

1. Önce tekrar üretilebilir denetim kur. Windows npx çağrısını, güvenli CLI hata kaydını ve izole proje/port seçimini ele al (006, 008). Kabul koşulu temiz yerelde 151 migration, beş hesap, altı senaryo, mevcut Docker kaynaklarında değişiklik olmaması. Aynı SHA'da CI ve iOS ön adımlarını ayrı doğrula.
2. Tekrarlanabilir Flutter başarısızlığını çöz (005). Pro geçişi, uygulama kurulu/kurulu değil, geri tuşu ve ortak ekran sözleşmesini aynı testlerle yeşile getir. product_ui için bağımsız doğrulama ekle (009).
3. Kullanıcıya yanlış başarı ve hak vaadi veren antrenör kartı, paket ve telafi akışlarını birlikte ele al (001–003). Kabul koşulu sunucudan gelen alıcı kimliği, kalıcı sepet veya açık kullanılamıyor durumu, hak kazanımı/iptal/tüketim için doğrulanabilir sonuç. Ürün kapsamı netleşmeden tahsilat açma.
4. Sıfır sayaç ve erişim hatalarını ayır (004, 011, 012). İlk yükleme, gerçekten boş, önbellekli, çevrimdışı, yetkisiz ve yeniden bağlanma durumlarını her rol için sınayıp yetkili oturumda gerçek verinin döndüğünü göster. public_live_matches için parametre ve SQL hata kodunu kişisel veri olmadan yakala.
5. Kritik veri işlemlerinde iki kulüp ve aynı anda iki istemciyle rol değişimi, veli bağının iptali, hesap silme, aidat/çift tahsilat, kapanmış dönem ve düzeltme işlemlerini sınamadan pilot açma. 007 için çağırıcı gereksinimi ve SQL sözleşmesini uzlaştır. Hiçbir salt kaynak kontrolünü bakiye güvenliği kanıtı sayma.
6. Üç uygulamada hesap kapatma, hesap değiştirince önbellek temizliği, tarayıcı yeniden açma, bağlantı kopması ve geri dönüşleri tamamla. Cihazda QR kimlik ve yoklamayı ayrı test et. NFC adaptörünü kapalı olarak göster. Fiziksel Android/iOS üzerinde bildirim teslimi, medya yükleme, derin bağlantı, imzalı kurulum ve yükseltme kanıtı al. Canlı veri kullanma.
7. 010 için önce Future ve eksik test bağımlılıklarını düzelt. Sürüm ve biçim değişikliklerini ayrı tut. Her sürümde gerçek commit, imza, hash, migration farkı ve rol kabul kaydını güncelle. Teknik, operasyonel ve mağaza onaylarını ayrı raporla.
