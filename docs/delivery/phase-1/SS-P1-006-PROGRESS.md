# SS-P1-006 ilerleme kaydı

Başlangıç commit'i: `a3c59bc35e768b1c3485caadd6f5b9d5fc798a72`  
Branch: `codex/swansport-faz-1`  
Test ortamı: yerel `ss002qb` Supabase; production kullanılmadı.

| İş paketi | Durum | Bu devam turundaki kanıt |
|---|---|---|
| WP-A1 Kulüp kurulumu | IN_PROGRESS | Önceki gerçek UI kanıtlarında detay, logo, branş, takım, sporcu, etkinlik, aidat ve özet mevcut. Personel adımı eksik. |
| WP-A2 Sporcu yaşam döngüsü | IN_PROGRESS | SS003 yirmi sporcu ve takım dağılımı salt okunur başlangıçta doğrulandı; geçici sporcu tam yaşam döngüsü bu turda çalıştırılmadı. |
| WP-A3 Veli davetleri | IN_PROGRESS | Önceki 20 kabulü korundu; bu turda değişiklik yapılmadı. |
| WP-A4 Bekleyen işlemler | IN_PROGRESS | Bu turda merkez UI kabulü çalıştırılmadı. |
| WP-A5 Takım regresyonu | VERIFIED | Başlangıç envanteri `SSP1002-A-01…10` basketbol, `A-11…20` futbol eşleşmesini gösterdi; SS003 değişmedi. |
| WP-A6 Personel/antrenör | BLOCKED | Önceki fixture’ın kesin hatası: `İnceleme yalnız yetkili RPC ile yapılır`. Doğrudan `approved` credential insert’i `_c1_credential_guard` reddediyor. Mevcut veritabanında platform inceleyen hesabı yok (`is_platform_admin=true` satır sayısı 0). İki SS005 test hesabı Auth’ta giriş yapabiliyor; koç credential’ı yok. Yetkili `review_credential` RPC için test ortamında güvenli inceleyen kimliği bulunması gerekiyor. |
| WP-A7 Çoklu çocuk/erişim iptali | IN_PROGRESS | Kullanıcı taslağı `notification_service.dart` korundu; bu turda test edilmedi. |
| WP-A8 İki kulüp/18 senaryo | IN_PROGRESS | Bu turda tamamlanmadı; mevcut SS003 kadro başlangıç durumu korundu. |
| WP-A9 Regresyon/build | IN_PROGRESS | App web release build, resmi logo asset düzeltmesinden sonra PASS. Tam paket regresyonu bu turda yapılmadı. |

Bu dosya ara ilerleme kaydıdır; SS-P1-006 final raporu değildir. Açık ayrıntılar [BLOCKERS.md](BLOCKERS.md) içindedir.
