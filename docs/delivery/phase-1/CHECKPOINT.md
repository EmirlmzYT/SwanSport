# Faz 1 çalışma kontrol noktası

## SS-P1-005 yürütme kontrol listesi

Başlangıç: `c631bce079bfd4a0e21f6c3230adbacd6174883a`, mevcut `codex/swansport-faz-1` branch'i. Önceki kabul sonuçları bu görevin yeni kabulü sayılmaz.

| Paket | Durum | Kabul hedefi |
|---|---|---|
| WP-A1 Kurulum | IN_PROGRESS | Chrome'da adım 1 → 2 ve yenileme sonrası devam doğrulandı. Dokuz adımın tam kabulü açık. |
| WP-A2 Üyelik yaşam döngüsü | IN_PROGRESS | Arşiv ve geri alma SQL smoke testi geçti. Chrome kabulü ve diğer yaşam döngüsü işlemleri açık. |
| WP-A3 Toplu veli daveti | IN_PROGRESS | Chrome'da 20 farklı sporcuya davet oluşturuldu. İptal, yenileme ve veli kabulü açık. |
| WP-A4 Bekleyen işlemler | IN_PROGRESS | SQL smoke testinde tekrar kayıt tek niyet bıraktı ve takım üyeliği oluşmadı. Merkez görünümü açık. |
| WP-A5 Toplu takım | IN_PROGRESS | Branş kaydı, ekleme/çıkarma/taşıma, 10+10 |
| WP-A6 Personel | IN_PROGRESS | İki gerçek Pro antrenörü ve takım sınırı |
| WP-A7 Çoklu çocuk | IN_PROGRESS | Çocuk seçimi ve iptal sonrası erişim |
| WP-A8 İki kulüp kabulü | PENDING | 18 senaryo, gerçek UI ve veri karşılaştırması |
| WP-A9 Regresyon | PENDING | App/Pro/Console/paket testleri ve build |

İzin verilen durumlar: PENDING, IN_PROGRESS, IMPLEMENTED, TESTED, VERIFIED, BLOCKED.

SS-P1-005 Chrome kabulü izole SS003 akademisinde çalıştırıldı. App kurulum adımı 1'den 2'ye geçti ve tarayıcı yenilemesinden sonra ayarlardan yeniden açıldığında 2. adım göründü. Console üzerinden 20 sentetik sporcuya toplu davet oluşturuldu ve SQL sayımı 20 farklı sporcu için 20 bekleyen davet gösterdi. Veli kabulü bu turda çalıştırılmadı. App ve Console web release derlemeleri yerel çalışma ağacında geçti. Console toplu atama regresyon testi 1/1 geçti.

SS-P1-005 devam aşaması 1: Console toplu davet penceresi seçili sporcuları gerçek ad soyad, kulüp CSV referansı, mevki ve veli bağlantı sayısıyla gösteriyor. Aynı adı taşıyan iki `Ada Yalın` referanslarıyla ayrılıyor; UUID görünmüyor. İzole SS003 yöneticisiyle gerçek Chrome 1366×768 oturumu açıldı, 20 seçim ve pencere gözle doğrulandı: [ekran kanıtı](screenshots/console-ss005-bulk-athlete-labels-1366x768.png). Hedefli `flutter analyze --no-pub lib/features/athletes/bulk_club_operations_dialog.dart` temiz; Console web release build geçti. Veli kabulü ve kalan kabul aşamaları bu kontrol noktasına dahil değildir.

SS-P1-005 devam aşaması 2: İzole yerel veritabanındaki 20 bekleyen sentetik davet, doğrulanmış sentetik veli hesabıyla App `/#/veli-bagla` gerçek Chrome arayüzünde kabul edildi. İki deneme ve kalan 18 işlemde RPC yanıtlarının tamamı HTTP 204. Veritabanında `SS003 Test Akademisi` için `SSP1002-A-%` referanslı **20/20** benzersiz sporcu en az bir hesaplı veli bağına sahip. Önceki Aras bağı nedeniyle toplam hesaplı veli bağı 21'dir. [Kod içermeyen App kanıtı](screenshots/app-ss005-guardian-bulk-accepted-390x844.png). Davet kodları yalnız Git tarafından yok sayılan `build/phase-1/guardian-invites-ss005.json` dosyasında kullanıldı; repoya alınmadı. Bu aşamada tek doğrulanmış sentetik veli hesabı kullanıldı; ayrı hesaplarla dağıtım henüz doğrulanmadı.

SS-P1-005 devam aşaması 3: Console gerçek Chrome arayüzünde SS003'ün 20 seçili sporcusuna futbol akademi branş kaydı uygulandı; 20/20 HTTP 200 veya 201. İlk on sporcu ayrı seçildi, UI sayacı **10 seçili** gösterdi; aynı kişiler için basketbol kaydı 10/10 HTTP 200 veya 201. İzole DB sayımı `club_training_registrations` içinde futbol **20**, basketbol **10** benzersiz sporcu ve `athlete_sport_registrations` resmî lisans kaydı **0**. [Basketbol kayıt sonucu](screenshots/console-ss005-basketball-registrations-1366x768.png). Takım kadrosu dağıtımı bu aşamanın sonucu değildir.

SS-P1-005 devam aşaması 4: Console gerçek Chrome oturumlarında ilk 10 sporcu basketbol takımına (10/10 RPC HTTP 200), kalan 10 futbol takımına (10/10 RPC HTTP 200) alındı. Önceden iki takımda olan Aras'ın futbol üyeliği aynı arayüzden kaldırıldı (HTTP 200). İzole DB sayımı: `SS003 U15 Basketbol` **10**, `SS003 U15 Futbol` **10**, toplam **20 farklı sporcu / 20 üyelik**. Her takım üyesinin o branşta kulüp içi kaydı ve hesaplı veli bağı bulunduğu ayrıca sayıldı (her iki takım için 10/10). [Basketbol takım sonucu](screenshots/console-ss005-basketball-team-1366x768.png) · [Aras çıkarma sonucu](screenshots/console-ss005-aras-football-removal-1366x768.png). Uygulama kapatılıp yeniden açıldıktan sonraki görünür kadro kabulü sıradaki aşamadır.

SS-P1-005 devam aşaması 5: Önceki Chrome oturumu kapatıldı; yeni App Chrome 390×844 oturumunda sentetik kulüp sahibi yeniden giriş yaptı. `/teams` üzerinden her takımın `Kadroyu İncele` akışı açıldı. İki `team_memberships` okuması HTTP 200; App futbol ekranında **10 sporcu**, basketbol ekranında **10 sporcu** gösterdi. [Futbol kadrosu](screenshots/app-ss005-football-reopened-390x844.png) · [basketbol kadrosu](screenshots/app-ss005-basketball-reopened-390x844.png). Bu test sadece aynı sentetik kulüpteki iki takımı doğrular.

SS-P1-005 devam aşaması 6 ara kanıtı: Kurulumun `Kulüp bilgileri` adımı için mevcut kulüp editörüne eksik ilçe alanı bağlandı. Sentetik sahibi gerçek App editöründe İstanbul, Kadıköy, sentetik telefon, e-posta ve açıklama kaydetti; `clubs` PATCH HTTP 204, kurulum özeti ilk adımı `Sunucuda kayıt var` gösterdi. [Kurulum adımı 1](screenshots/app-ss005-setup-details-saved-390x844.png). Dokuz adımın tamamı henüz kabul edilmedi; kimlik, personel, antrenman ve aidat kanıtı halen eksik.

SS-P1-005 devam aşaması 6 ek kanıtı: Aynı sahibiyle kurulumun `Kulüp kimliği` editörü açıldı; mevcut repo SwanSport uygulama ikon PNG'si sentetik SS003 kabul fikstürüne App'in galeri ve önizleme akışından seçildi. Storage yüklemesi sonrası `set_club_media` HTTP 204; kurulum özeti ikinci adımı `Sunucuda kayıt var` gösterdi. [Kimlik adımı](screenshots/app-ss005-setup-identity-saved-390x844.png). Bu, gerçek bir kulübün logosu veya dokuz adımın tam kabulü değildir.

SS-P1-005 devam aşaması 6 yönetim geçişi: Kurulum özeti 9/9 adımına kadar App'te kaydedilen navigasyonla açıldı; personel, ilk antrenman ve ilk aidat planı hâlâ `Eksik` olarak gösterildi. `Yönetim paneline geç` bağlantısı mevcut `/kulup-yonetim` rotasına düzeltildi. Yeni Chrome oturumunda panelin ilk açılışı, `club_memberships` ile `profiles` arasında iki FK yüzünden PGRST201 verdi; iki üye sorgusu açık `club_memberships_profile_id_fkey` ilişkisine bağlandı. Son gerçek App denemesinde panel **2 takım, 20 sporcu, 0 antrenör** ile açıldı: [yönetim ekranı](screenshots/app-ss005-management-from-setup-390x844.png). Mevcut marka varlığı `official_swan_logo.jpg` isteği yerel sunucudan 404 döndü; panel verisi ve gezinmesi çalıştı. Dokuz adımlı işlevsel kabul tamamlanmadı.

SS-P1-005 devam aşaması 6 takvim ve aidat kanıtı: Mevcut App `Birleşik Takvim` ekranından `SS005 ilk antrenman kabulü` oluşturuldu; etkinlik POST doğrulandı, ekranda bir etkinlik gösterildi ve izole veritabanında aynı başlıktan **1** satır bulundu. Mevcut `Plan Ekle` ekranında sentetik adı ve 1 TL ile pasif aidat planı kaydedildi (HTTP 201); DB'de SS003 için **1 plan**, **1 pasif plan**. Yeniden açılan kurulum özeti `İlk antrenman` ve `İlk aidat planı` adımlarını **Sunucuda kayıt var** gösterdi; yalnız personel eksik kaldı. [9/9 kurulum özeti](screenshots/app-ss005-setup-events-fees-summary-390x844.png). Tekrarlama/mükerrer önleme, atama, gerçek veli plan bildirimi veya gerçek personel kabulü bu sentetik adım kanıtına dahil değildir.

Başlangıç: `codex/swansport-faz-1` @ `0e032868d1755d7bd3a3249cfe41e32fa01980dd`.

Durumlar yalnız SS-P1-002 kapsamında yapılan işleme göre tutulur. Önceki iki satırlık CSV kabulü yeni 20 sporcu kabulü sayılmaz.

| İş paketi | Durum | Sonraki somut kabul |
|---|---|---|
| WP-01 Kulüp kurulumu | IN_PROGRESS | Rol rehberi ilerlemesi kalıcı; dokuz adımlı boş kulüp kabulü açık |
| WP-02 Sporcu ve takım | IN_PROGRESS | İki kulüpte 20 satır CSV geçti; arşiv/takım kabulü açık |
| WP-03 Personel ve yetki | PENDING | Antrenör hesabı ve takım sınırı |
| WP-04 Veli ve sporcu | PENDING | İki çocuk, bağlantı iptali |
| WP-05 Antrenman ve takvim | PENDING | Console → Pro → App tutarlılığı |
| WP-06 Yoklama | PENDING | Antrenör UI 18/2, yeniden açma |
| WP-07 Offline eşitleme | PENDING | Ağ kesme, kapat/aç, eşitleme |
| WP-08 Finans | PENDING | UI 20.000/15.500/4.500 ve ters kayıt |
| WP-09 Duyurular | PENDING | Takım hedeflemesi ve okundu bilgisi |
| WP-10 Dashboard | PENDING | Gerçek veri kaynakları |
| WP-11 Web ve build | IN_PROGRESS | Pages fallback ve Console build geçti; diğer derlemeler açık |
| WP-12 Kulüp simülasyonu | PENDING | İki kulüp tam kullanıcı yolculuğu |

Pilot kararı: **hazır değil**. Faz 2C entegrasyon kararı: **bekle**.

## Bu görevde doğrulananlar

- `92af7ed`: App rol rehberi, uygulama kapatıldıktan sonra kaydedilen adımdan devam ediyor. Hedefli testler 12/12, ilgili analiz temiz. Bu, kulübün dokuz adımlı kurulum kabulü değildir.
- `6fa59c5`: Console Cloudflare Pages yönlendirmesinde doğrudan rota, yenileme, geri/ileri, geçersiz rota ve sentetik yönetici girişi kontrol edildi. Node testleri 3/3, Console web release derlemesi geçti.
- WP-11: `flutter build web --release -t lib/main_production.dart` App için, `flutter build web --release --no-pub -t lib/main_production.dart` Pro için geçti. `flutter build apk --release --no-pub --split-per-abi -t lib/main_production.dart` Pro için üç ABI çıktısıyla geçti. Aynı App Android komutu `:app:processReleaseGoogleServices` aşamasında **başarısız**: yerel çalışma alanında `google-services.json` yok. Üretim ayarı veya imzalama dosyası eklenmedi; bu sürüm için App Android release kabulü engelli.
- WP-02: Chrome 1366×768 ile gerçek Console arayüzünden Swan Akademi'ye 20 satır aktarıldı: **20 eklendi, 0 mevcut, 0 hata**. Aynı dosya yeniden aktarıldı: **0 eklendi, 20 mevcut, 0 hata**. Nova Spor'a aynı referans kodlarıyla 20 satır aktarıldı: **20 eklendi, 0 mevcut, 0 hata**. Yerel izole veritabanında bu referanslar için 2 kulüpte 20'şer, toplam 40 kayıt görüldü. Hatalı CSV önizlemesi mükerrer referansı ve eksik soyadını gösterdi; aktarım onayı kapalıydı. `flutter test --no-pub test/athlete_csv_parser_test.dart test/add_athlete_dialog_test.dart --reporter expanded`: **6/6**; hedefli analyze temiz.
- Console sporcu detayına mevcut takım servislerini kullanan **Takımlar** sekmesi eklendi. Yönetici ekleme/çıkarma kontrollerini görüyor; ekran aktif kulübün takımlarını ve sunucu kadrosunu gösteriyor. Widget testinde ekleme/çıkarma **1/1** geçti, hata mesajı testi **1/1** geçti; ilgili `flutter analyze --no-pub` temiz. Gerçek Console oturumunda sekme açıldı ve iki takım listelendi. CSV ile eklenen hesapsız sporcuyu takıma ekleme isteği HTTP **400 / P0001** ile reddedildi: `Hesapsız sporcu için branş lisans kaydı gerekli`. `supabase/migrations/0100_identity_membership_gate.sql` içindeki `_c1_require_athlete` kuralı geçerli branş lisansı ve küçükler için doğrulanmış veli bağı istiyor. Bu koruma aşılmadı. Gerçek üyelik, takım değiştirme ve yeniden açma kabulü **BLOCKED**; lisans/veli kayıt akışı gerekir. [Hata ekranı](screenshots/console-team-license-blocked-1366x768.png).

Kanıt: [20 satır ilk aktarım](screenshots/console-csv20-result-1366x768.png), [tekrar](screenshots/console-csv20-repeat-1366x768.png), [ikinci kulüp](screenshots/console-nova-csv20-result-1366x768.png), [hatalı CSV](screenshots/console-csv-invalid-1366x768.png). Sentetik CSV üretimi ve UI sürücüsü: `tools/visual-qa/phase1_console_csv20_acceptance.mjs`.

## Regresyon

Bu görevde güncel branch üzerinde `flutter test --no-pub test` çalıştırıldı: App **718/718**, Pro **215/215**, Console **117/117**, `swansport_data` **541/541**. Toplam **1591/1591**; başarısız test **0**. Bu sayılar servis/widget testleridir, WP-01–WP-12 gerçek kullanıcı kabulünü tamamlanmış göstermez.

## SS-P1-003 · kulüp içi üyelik kontrol noktası

Durum: **IN_PROGRESS**. `athlete_sport_registrations` federasyon lisans numarası ve bitiş tarihi taşır; `federation_register_license` yalnız yetkili federasyon görevlisine açıktır. `20261225090000_club_training_registration.sql` ileri yönlü migration'ı `club_training_registrations` ekler: deneme ve akademi kaydı kulüp içi antrenman üyeliğidir, resmî lisans oluşturmaz. Takım üyeliği kuralı geçerli resmî lisansı **veya** aktif kulüp içi branş kaydını kabul eder; küçük/yaşı bilinmeyen sporcu için doğrulanmış veli bağı yine zorunludur. Federasyonun resmî kadro sorgularındaki `athlete_sport_registrations` denetimi değiştirilmedi.

İzole `ss002qb` veritabanında migration uygulandı. `tools/club_training_registration_smoke.sql` rollback içinde lisanssız yetişkin akademi sporcusunun takıma alınabildiğini, veli bağı olmayan çocuğun ve bitmiş deneme kaydının reddedildiğini, kulüp dışı kayıt denemesinin reddedildiğini ve resmî lisans satırı oluşturulmadığını doğruladı. Yerel Console release build geçti. Hedefli veri testleri **2/2**, takım widget testleri **2/2**, ilgili analiz temiz.

Gerçek UI: Swan Akademi yöneticisi Console'da CSV ile eklenen sentetik sporcuya futbol akademi kaydı oluşturdu (HTTP 201). Sentetik veliye Console UI'dan davet üretildi (HTTP 200); veli App'teki Veli Bağla ekranında kabul etti (HTTP 204). Yönetici sporcuyu futbol takımına ekledi (HTTP 201); detay yeniden açılınca üyelik korundu. Aynı sporcu basketbol akademi kaydı ve ikinci takım üyeliği aldı (iki HTTP 201). [Branş kaydı](screenshots/console-club-registration-dialog-1366x768.png) · [veli adımı](screenshots/console-club-registration-saved-1366x768.png) · [yeniden açılış](screenshots/console-academy-team-reopen-1366x768.png) · [iki takım](screenshots/console-academy-two-teams-1366x768.png).

Bu kabul tek sentetik sporcu ve Swan Akademi içindir. 20 sporcunun üyeliği, Nova Spor, kurulum sihirbazı, antrenör ve iki çocuklu veli akışları henüz tamamlanmadı. Pilot ve Faz 1B kararı: **bekle**.

SS-P1-003 etkilenen paket regresyonu: `flutter test --no-pub test` App **718/718**, Console **117/117**, `swansport_data` **543/543**; toplam **1378/1378**. Pro bu görev diliminde yeniden koşulmadı. Bu sayı SQL smoke ve gerçek UI kabulünden ayrıdır.

## SS-P1-004 · akademi kulübü oluşturma aşaması

Durum: **IN_PROGRESS**. `20261225100000_academy_club_creation.sql` mevcut kulüp modeline `academy` türünü ve aynı sahip/isim için tekil oluşturma RPC'sini ekler. Doğrulanmış sahip akademi kulübünde aktif yönetici olabilir; resmî kulüp başvurusu, antrenör belgesi ve federasyon kaydı kuralları korunur. Migration yalnız izole yerel `ss002qb` veritabanında uygulandı; üretime uygulanmadı. `tools/academy_club_smoke.sql` aynı isimle tekrar oluşturmanın aynı kulübü döndürdüğünü, sahip üyeliğini ve resmî kayıt oluşmadığını rollback içinde doğruladı.

Gerçek App üretim web arayüzünde sentetik doğrulanmış hesap `SS003 Test Akademisi` kulübünü oluşturdu; RPC HTTP 200, veritabanında **1** aktif akademi kulübü, **1** aktif yönetici, **0** resmî federasyon kaydı görüldü. Aynı adla gerçek UI'dan ikinci gönderim HTTP 200 döndü; ikinci gönderim sonrasında `docker exec supabase_db_ss002qb psql ...` sayımı aynı ad/türde **1** kulüp gösterdi. [Oluşturma formu](screenshots/app-academy-create-form-390x844.png) · [oluşturma sonucu](screenshots/app-academy-created-390x844.png).

Hedefli App analizi temiz; veri modeli testi **1/1**, App regresyonu **718/718** geçti. App web release derlemesi geçti. Dokuz adımlı gerçek kurulum, iki branş/takım, 20 sporcunun yeni kulübe aktarımı, toplu atama, arşiv/geri alma ve 20 adımlık kullanıcı kabulü henüz tamamlanmadı. Pilot kararı: **hazır değil**.

### SS-P1-004 · toplu takım atama aşaması

Console sporcu tablosuna filtreye uyan tüm sayfaları seçme ve seçili sporcuları takıma atama eklendi. Her sporcu için mevcut `club_athlete_training_status` uygunluğu sorgulanır; doğrulanmış veli veya geçerli branş kaydı eksikse yazma yapılmaz. Mevcut takım üyeliği tekrar oluşturulmaz; sonuçlar satır bazında gösterilir ve bekleyenler yeniden denenebilir. İlgili Console analizi temiz, yeni davranış testi **1/1**, Console regresyonu **118/118**, web release derlemesi geçti.

Gerçek Chrome 1366×768, izole `ss002qb`, sentetik Swan Akademi yöneticisi: **43** sporcu filtre üzerinden seçildi. Futbol takımına işlem sonucu **0 yeni eklendi, 21 zaten takımda, 22 veli doğrulaması bekliyor**; takım üyeliği POST isteği gözlenmedi. [Seçim](screenshots/console-bulk-selected-1366x768.png) · [hedef takım](screenshots/console-bulk-team-dialog-1366x768.png) · [satır sonuçları](screenshots/console-bulk-team-results-1366x768.png). Bu, 20 sporcunun yeni kulübe başarılı dağıtımı veya veli doğrulama akışının tamamlandığı anlamına gelmez.

Mevcut Console `Pasife al / Aktif yap` akışı bir sentetik sporcu için gerçek Chrome'da çalıştırıldı: iki PATCH yanıtı ayrı ayrı HTTP **204**. Pasif durumdayken izole veritabanında sporcu durumu `inactive`, takım üyeliği **1**, yoklama kaydı **1**, fatura **1**; yeniden aktifleştirme sonrası durum `active`, aynı geçmiş sayıları **1/1/1**. [Pasif](screenshots/console-athlete-inactive-1366x768.png) · [yeniden aktif](screenshots/console-athlete-reactivated-1366x768.png). Bu mevcut pasif/aktif yaşam döngüsünün geçmişi silmediğini kanıtlar; ayrı arşiv kavramı, takım taşıma ve uygulama yeniden açma kabulü açık kalır.

### SS-P1-004 · branşlı takım oluşturma aşaması

App takım oluşturma formu mevcut `activeClubSportsProvider` listesinden branş seçtirir ve seçilen `sport_code` değerini mevcut `ClubDataService.addTeam` yoluna gönderir. Kulüpte branş yoksa önce Kulüp Ayarları üzerinden branş eklenmesi istenir. Mevcut `showQuickForm` bileşeni seçenek alanıyla genişletildi; ayrı bir görsel tasarım eklenmedi. Hedefli takım widget testleri **3/3**, App regresyonu **719/719**, veri paketi regresyonu **544/544** geçti; ilgili analizde hata/uyarı yok (eski bilgi düzeyi lintler sürüyor). App web release derlemesi geçti.

Gerçek App 390×844, sentetik akademi sahibi, izole `ss002qb`: Kulüp Ayarları ekranından **basketbol** ve **futbol** kaydedildi (`set_club_training_sports` HTTP 200). Takım formundan `SS003 U15 Futbol` ve `SS003 U15 Basketbol` oluşturuldu (iki `teams` HTTP 201); veritabanında her takımın doğru `sport_code` ve `U15` yaşı görüldü. Yeni girişle `/teams` ekranında iki takım tekrar göründü. [Branş seçimi](screenshots/app-academy-sports-390x844.png) · [futbol formu](screenshots/app-academy-team-1-form-390x844.png) · [basketbol formu](screenshots/app-academy-team-2-form-390x844.png) · [iki takım](screenshots/app-academy-two-teams-390x844.png) · [yeniden giriş](screenshots/app-academy-two-teams-relogin-390x844.png). Bu, dokuz adımlı sihirbazın tamamlandığı anlamına gelmez.

### SS-P1-004 · yeni kulüpte 20 sporcu CSV kabulü

Aynı sentetik sahip hesabı gerçek Console 1366×768 oturumunda `SS003 Test Akademisi` çalışma alanında açıldı. Mevcut CSV aktarım arayüzünden **20 geçerli satır** onaylandı: **20 eklendi, 0 mevcut, 0 hata**. Aynı dosyanın ikinci UI aktarımında **0 eklendi, 20 mevcut, 0 hata**. İzole veritabanında aynı `SSP1002-A-*` referansları yeni akademi, Swan Akademi ve Nova Spor'da ayrı ayrı **20** kayıt; kulüpler arası karışma gözlenmedi. [Önizleme](screenshots/console-ss003-csv20-preview-1366x768.png) · [ilk sonuç](screenshots/console-ss003-csv20-result-1366x768.png) · [tekrar](screenshots/console-ss003-csv20-repeat-1366x768.png).

Yeni akademinin 20 sporcusu Console'da filtre üzerinden seçilip `SS003 U15 Futbol` takımına toplu atamaya gönderildi: **0 eklendi, 0 mevcut, 20 doğrulanmış veli bağı bekliyor**; takım üyeliği POST isteği gönderilmedi. Yaşı bilinmeyen CSV sporcularına sahte doğum tarihi veya otomatik veli onayı eklenmedi. [20 seçim](screenshots/console-ss003-bulk-selected-1366x768.png) · [hedef takım](screenshots/console-ss003-bulk-team-dialog-1366x768.png) · [20 satır uyarısı](screenshots/console-ss003-bulk-team-results-1366x768.png). Branş kayıtları, gerçek veli bağlantıları, başarılı takım dağıtımı ve dokuz adımlı sihirbaz hâlâ açık.

### SS-P1-004 · bir sporcuda gerçek üyelik ve iki takım

Yeni akademinin `Aras Yüce` adlı sentetik CSV sporcusuna Console UI'dan futbol akademi branş kaydı açıldı (HTTP **201**). Yönetici gerçek Console akışından veli daveti üretti (HTTP **200**); ayrı sentetik hesap App `/veli-bagla` ekranından kabul etti (HTTP **204**). Futbol takım üyeliği HTTP **201** ve detay yeniden açılınca kalıcıydı. Aynı sporcunun basketbol akademi kaydı ve ikinci takım üyeliği de Console UI'dan iki HTTP **201** ile oluşturuldu. İzole veritabanında **2** takım üyeliği, **2** kulüp içi branş kaydı, **1** veli bağı ve **0** resmî branş lisansı var. [Branş kaydı](screenshots/console-ss003-registration-dialog-1366x768.png) · [veli App](screenshots/app-ss003-guardian-redeem-form-390x844.png) · [takım yeniden açma](screenshots/console-ss003-team-reopen-1366x768.png) · [iki takım](screenshots/console-ss003-athlete-two-teams-1366x768.png).

Sonraki toplu futbol ataması gerçek UI'da **20 seçili, 0 yeni eklendi, 1 mevcut, 19 veli doğrulaması bekliyor** gösterdi. [Güncel toplu sonuç](screenshots/console-ss003-bulk-team-results-1366x768.png). Bu yalnız bir sporcunun üyeliğini kanıtlar; 19 kişi için doğrulanmış veli ve ilgili branş kaydı tamamlanmadan toplu dağıtım yapılamaz.
