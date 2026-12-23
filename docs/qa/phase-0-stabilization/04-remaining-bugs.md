# Açık sorunlar ve kabul boşlukları

Kayıtlı başlangıç 12 hata ve bu turda bulunan 2 hata için [BUGS.md](BUGS.md) ve [bug-register.json](bug-register.json) esas alınır. SS-BUG-010: repository genelinde Dart biçim borcu devam eder. Seçili 729 dosyanın 105'i `dart format --output=none --set-exit-if-changed` ile farklı biçim istedi; format adımı exit 1 verdi. Değişiklik yapılmadı. Bu bakım borcu P3 ve pilot işlevini doğrudan kanıtlayan bir arıza değildir.

Kritik kabul boşlukları ayrı birer kanıt eksikliğidir, otomatik olarak düzeltilmiş hata değildir:

| Alan | Beklenen | Bu turdaki kanıt | Açık iş |
|---|---|---|---|
| 200 rota/modül | Her rol ve kritik eylem uçtan uca kabul | Envanter ve kısmi otomasyon | Cihazda ve gerçek arayüzde rota bazlı kabul |
| Offline yoklama | Cihaz kapanıp açıldıktan sonra tekil senkronizasyon | Yerel iki oturum çatışma/idempotency kabulü | Fiziksel veya emüle cihaz yaşam döngüsü |
| Auth yaşam döngüsü | Şifre sıfırlama, çıkış, oturum yenileme ve silme | Gerçek GoTrue rol/RLS oturumları | Bu akışların uçtan uca kabulü |
| Finans | Ekrandan tahsilat/iade/çift istek güvenliği | Sentetik borç/ödeme toplamları ve gider audit | Tüm UI ve eşzamanlı tahsilat kabulü |
| iOS | Uygun ortamda derleme ve cihaz kontrolü | Windows ortamı | macOS/iOS ortamında doğrulama |

Bu alanlar kapatılmadan pilot readiness “hazır” olamaz.
