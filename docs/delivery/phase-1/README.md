# SS-P1-001 geliştirme kontrol noktası

**Durum: IN_PROGRESS. Pilot ve Faz 2 geçişi için hazır değil.** Başlangıç kaynağı `4b61bf31bbf6387d422d1c17575b1dbc9c084ee9`; çalışma branch'i `codex/swansport-faz-1`.

## Mevcut çalışan parçalar

SS-P0-004'ten devralınan App, Pro ve Console giriş ekranları; sporcu listeleme, arama ve durum değiştirme; ortak `AthleteService.addAthlete`; 20 sporculu sentetik kulüp; yerel servis düzeyinde yoklama ve finans kabulü vardı. Önceki 1959/1959 test sonucu bu turun sonucu olarak sayılmadı.

## Bu turda geliştirilen ve düzeltilenler

- App parola sıfırlama ve şifre güncelleme, sunucu yapılandırması yokken yanlış başarı döndürmüyor. Kimlik doğrulama hata yolları ham servis ayrıntısı göstermiyor. Commit: `6f503c1`.
- Pro hesap değişiminde paylaşılan yetkilerle birlikte Pro özellik önbelleği de temizleniyor. Commit: `6f503c1`.
- Console sporcu listesinde kulüp yöneticisine, mevcut `AthleteService.addAthlete` üzerinden çalışan **Sporcu ekle** formu eklendi. Kayıt sonrası liste yenileniyor; oturum/kulüp değişimi sırasında kayıt durduruluyor. Commit: `fde9184`.
- Console sporcu listesine CSV şablonu, dosya seçimi, önizleme, satır doğrulaması, açık onay ve başarı/tekrar/hata özeti eklendi. Aynı ada sahip sporcular ayrı referans kodlarıyla korunuyor. Mevcut `AthleteService` genişletildi; ikinci bir sporcu veri sistemi kurulmadı. Commit: `759c8fc`.
- Migration: `20261224090000_athlete_import_reference.sql` mevcut `athletes` tablosuna `import_reference` ekler ve kulüp + referans kodunu benzersiz kılar. İzole `ss002qb` veritabanında uygulandı; üretime uygulanmadı.

## Doğrulama

- Hedefli App testi 2/2, Pro kimlik testi 17/17, Console form testi 2/2 geçti. İlgili dosyaların `flutter analyze --no-pub --no-fatal-infos` sonucu temiz.
- Uygulama regresyonları doğru dizinlerde `flutter test --no-pub test`: App **714/714**, Pro **215/215**, Console **115/115**. Etkilenen veri paketi **541/541**. Toplam **1585/1585**.
- Console `flutter build web --release -t lib/main_production.dart` yerel sentetik Supabase ayarıyla geçti.
- Gerçek Chrome 1366×768 oturumunda sentetik kulüp yöneticisi GoTrue HTTP 200 ile giriş yaptı; sporcu ekleme formunu açtı, *Pelin Işık* adlı sentetik sporcu oluşturdu, aramada buldu ve uygulamayı yeniden açtıktan sonra aynı kaydı gördü. [Galeri](gallery/index.html) ve [kabul kaydı](ACCEPTANCE.json).
- Aynı Console oturumunda iki satırlık UTF-8 CSV önizlendi ve onaylandı: **2 eklendi, 0 hata**. Dosya tekrar aktarıldığında **0 eklendi, 2 zaten vardı**; izole veritabanında bu iki referans için kayıt sayısı **2**. [İlk aktarım](screenshots/console-csv-first-import-1366x768.png) · [tekrar aktarım](screenshots/console-csv-result-1366x768.png).
- Yerel Python statik sunucu doğrudan `/sporcular` isteğine 404 verdi; uygulamanın menüsüyle rota açılışı ve kök URL üzerinden yeniden açılışı çalıştı. Bu barındırma yapılandırması üretim dağıtımı için ayrıca doğrulanmalı.

## Açık kapsam ve pilot engelleri

Kulüp ilk kurulumu, 20 kişilik takımın CSV ile oluşturulması, takım/antrenör/veli akışları, 18/2 yoklamanın UI kaydı ve offline geri dönüşü, 20.000/15.500/4.500 finans UI kabulü, duyurular ve iki kulüplü uçtan uca simülasyon tamamlanmadı. App/Pro web ve Android derlemeleri bu turda çalıştırılmadı. [Kalan işler](REMAINING_ISSUES.md). Bu kontrol noktası pilot onayı değildir.

**Faz 2 kararı:** Bekle. Önce Faz 1 işlevleri ve gerçek kullanıcı kabulü tamamlanmalı.
