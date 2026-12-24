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

## SS-P1-002 devam kontrol noktası

Bu bölüm yukarıdaki **SS-P1-001** testlerini yeniden yapılmış saymaz. Güncel görev durumu [CHECKPOINT.md](CHECKPOINT.md), makine okunur kabul [ACCEPTANCE.json](ACCEPTANCE.json), işlevsel arayüz sınırları [UI_INTEGRATION_CONTRACT.md](UI_INTEGRATION_CONTRACT.md) ve [ekran galerisi](gallery/index.html) içinde.

- App rol rehberinin kaldığı adım kaydediliyor (`92af7ed`, hedefli 12/12 test). Dokuz adımlı boş kulüp kurulumu açık.
- Console Cloudflare Pages SPA yönlendirmesi doğrulandı (`6fa59c5`, Node 3/3, gerçek tarayıcı rotaları). Canlı dağıtım yapılmadı.
- Chrome gerçek Console UI’da Swan Akademi’ye 20 sentetik sporcu aktarıldı; aynı dosya tekrarında 20 kayıt atlandı. Nova Spor’a aynı 20 referans koduyla ayrıca 20 sporcu aktarıldı. Yerel veritabanında kulüp başına 20 kayıt bulundu. Hatalı CSV önizlemesi onayı engelledi. Hedefli Console CSV/form testleri 6/6.
- Sporcu detayına mevcut servislerle takım sekmesi eklendi; widget testleri 2/2. Gerçek arayüzde iki takım görüldü, fakat hesapsız CSV sporcusunun takım üyeliği geçerli branş lisansı olmadığı için backend tarafından HTTP 400 / P0001 ile reddedildi. Lisans ve küçükler için veli ön koşulu aşılmadı. Takım kabulü açık.
- App, Pro ve Console web release derlemeleri geçti. Pro Android release üç ABI için geçti. App Android release `google-services.json` eksikliği nedeniyle `:app:processReleaseGoogleServices` aşamasında durdu; başarılı olarak raporlanmadı.
- Güncel branch'te bu görev için yeniden çalıştırılan regresyon: App **718/718**, Pro **215/215**, Console **117/117**, veri paketi **541/541**; toplam **1591/1591**. Bu otomatik sonuçlar açık gerçek kullanıcı kabullerinin yerine geçmez.

**Pilot: hazır değil. Faz 2C entegrasyonu: bekle.** WP-01–WP-12 açık kapsam ve engeller [kontrol noktasında](CHECKPOINT.md) tutuluyor.

## SS-P1-004 güncel durum

Sentetik akademi kulübü gerçek App arayüzünden oluşturuldu; iki branş ve iki takım kaydedilip yeniden girişte görüldü. Console toplu takım atama 43 seçili sporcuda 21 mevcut takım üyesini atladı, 22 veli doğrulaması eksikliğini gösterdi, yeni üyelik oluşturmadı. Mevcut pasif/aktif sporcu geçişinde takım, yoklama ve fatura geçmişi korundu. Dokuz adımlı kurulum ile 20 sporcunun yeni kulüpte başarılı dağıtımı henüz tamamlanmadı. [Ayrıntılar](CHECKPOINT.md) · [ekran galerisi](gallery/index.html) · [makine okunur kabul](ACCEPTANCE.json).

Yeni akademiye 20 sentetik sporcu Console UI üzerinden aktarıldı; tekrar aktarımda 20 kayıt mevcut olarak atlandı. 20 kişiyle toplu takım denemesi doğrulanmış veli bağı eksikliği nedeniyle 0 yeni üyelik üretti. [Kanıt ve sonraki işler](CHECKPOINT.md).

Bu 20 kişiden biri gerçek Console branş kaydı ve veli daveti, App veli kabulü ile iki takıma alındı. Güncel toplu sonuç 1 mevcut üye ve 19 veli bağlantısı bekleyen sporcu gösteriyor; başarıyla dağıtılmış 20 kişi olarak raporlanmıyor.

## SS-P1-003 devamı

Kulüp içi deneme/akademi branş kaydı, federasyon lisansından ayrı bir veri yoluna alındı. [Migration ve geri dönüş notu](UI_INTEGRATION_CONTRACT.md), [gerçek UI kanıtı](gallery/index.html), [senaryo durumları](ACCEPTANCE.json) ve [açık işler](CHECKPOINT.md). Swan Akademi'de bir sentetik akademi sporcusu, doğrulanmış sentetik veli bağlantısından sonra iki takıma gerçek UI üzerinden eklendi; resmî lisans verilmedi. Bu tekil kabul yedi senaryonun tamamlandığı anlamına gelmez. **Faz 1B'ye geçiş beklemede.**
