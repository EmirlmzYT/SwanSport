# Faz 1 işlevsel arayüz sözleşmesi

SS-P1-002 kontrol noktası. Faz 2C entegrasyonu için **hazır değil**. Buradaki bağlantılar mevcut üretim arayüzü ve servis sınırlarını anlatır; alternatif tasarım entegrasyonu yapılmadı.

| Akış | Mevcut ekran / giriş | Veri ve komut | Yenileme / yetki |
|---|---|---|---|
| Sporcu listesi | Console `/sporcular`, `AthletesScreen` | `athletePageProvider`, `athleteCountProvider`, `AthleteService` | `activeClubProvider` kapsamı; ekleme ve CSV sonrası sayfa/sayı geçersizleştirilir. Yazma yalnız `club_admin`. |
| CSV aktarımı | Console `AthleteImportDialog` | `AthleteService.importAthlete`, kulüp + `import_reference` benzersizliği | Satır önizlemesi ve açık onay; aynı referans tekrarında atlama; oturum/kulüp değişiminde komut kesilir. |
| Sporcu takımları | Console sporcu detayındaki `Takımlar` sekmesi | `teamsProvider`, `teamRosterProvider`, `teamRosterAddCommandProvider`, `teamRosterRemoveCommandProvider` | Aktif kulübün takımları; yazma düğmeleri `club_admin` için. Yazmadan önce rol yeniden kontrol edilir. Başarı sonrası ilgili takım kadrosu yenilenir. |
| Toplu takım atama | Console `/sporcular` seçim çubuğu | `BulkTeamAssignment` → `club_athlete_training_status` ve mevcut takım komutu | Her sporcu için veli/branş denetimi, mevcut üyeyi atlama, satır bazlı sonuç/yeniden deneme; oturum ve kulüp tekrar kontrol edilir. |
| Branşlı takım oluşturma | App `/teams` mevcut hızlı formu | `activeClubSportsProvider` → `teamCreateCommandProvider` → `teams.sport_code` | Kulüp branşı yoksa kayıt formu açılmaz; seçilen kod mevcut takım servisine gönderilir. İki branş ve iki takım gerçek UI ile, yeniden giriş dahil doğrulandı. |
| App rol rehberi | App onboarding | Yerel kaydedilen rehber adımı | Uygulama yeniden açıldığında rehber devam eder; dokuz adımlı gerçek kulüp kurulumu henüz tamamlanmadı. |
| App akademi kulübü oluşturma | App `/kulupler` → mevcut kulüp oluşturma formu | `AthleteService.createAcademyClub` → `create_academy_club`; `ClubRef.kind` | Doğrulanmış kimlik gerekir; sahip/isim bazında idempotent; kulüp listesi geçersizleştirilir. Dokuz adımlı kurulum ayrıca geliştirilecek. |
| Console web yolu | Cloudflare Pages `/konsol/` | `_redirects`, SPA shell | Doğrudan URL ve yenileme test edildi; yetki uygulama yönlendiricisi ve backend tarafından denetlenir. |

## Takım üyeliği ön koşulu

`supabase/migrations/0100_identity_membership_gate.sql` içindeki `_c1_require_athlete`, hesapsız sporcu için geçerli branş lisansı, küçükler için doğrulanmış veli bağı ister. Gerçek UI denemesinde CSV sporcusu bu koşuldan HTTP 400 / `P0001` aldı. Ekran artık lisans gereksinimini açıklıyor. Lisans/veli kayıt yolu tamamlanmadan takım atama kabulü verilemez.

SS-P1-003 güncellemesi: Bu paragraf SS-P1-002 anlık durumudur. Yeni `club_training_registrations` kulüp içi **deneme** veya **akademi** branş kaydı taşır. `club_athlete_training_status(athlete, team)` resmî lisans durumunu, kulüp kaydını ve veli ön koşulunu ayrı alanlarla döndürür. Console `AthleteTeamsTab` → `ClubTrainingRegistrationService` üzerinden kayıt açar; `GuardianLinkManagementService.createInvite` mevcut App `/veli-bagla` kod kullanımına bağlanır. `teamRosterAddCommandProvider` aynı kalır. Resmî müsabaka kadrosu federasyon lisans tablosunu denetlemeye devam eder.

**Geri dönüş planı:** Üretime uygulama yapılmadı. İleride bu migration geri alınacaksa önce yeni kayıt oluşturma UI'sı kapatılır, `team_memberships` üzerindeki `c1_team_member_guard` eski `_c1_team_guard` işlevine döndürülür. Mevcut kulüp içi kayıtlar ve bunlara bağlı takım üyelikleri dışa aktarılıp gözden geçirilmeden tablo silinmez; üyelik/geçmiş verileri sessizce kaldırılmaz. Federasyon lisans tablosu ve resmî kadro kuralları migration tarafından değiştirilmedi.

## Açık entegrasyon sınırları

Antrenör takım yetkisi, veli çocuk seçimi ve önbellek temizliği, etkinlik kimliğiyle yoklama, offline kuyruk, finansal ters kayıt, duyuru hedeflemesi ve dashboard veri kaynakları WP-03–WP-10 gerçek kullanıcı kabullerini bekliyor. Bu modüller için sunum katmanına yeni başarı sözleşmesi tanımlanmadı. [Durum listesi](CHECKPOINT.md) ve [kalan işler](REMAINING_ISSUES.md).
