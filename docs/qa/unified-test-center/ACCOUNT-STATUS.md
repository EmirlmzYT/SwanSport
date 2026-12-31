# Hesap durumu

15 hedef hesabın bağımsız Auth girişi doğrulandı. Hazır durum, gerekli temel rol kayıtlarının varlığını ifade eder. Her iş akışının ayrıca sınanması gerekir.

| Hesap | Durum | Açıklama |
| --- | --- | --- |
| ADMIN-01 | Hazır | Mevcut platform yöneticisi |
| CLUB-01, CLUB-02 | Hazır | Aktif kulüp yöneticisi üyeliği |
| COACH-02 | Eksik | Üyelik aktif, belge süresi 25 Aralık 2026 tarihinde dolmuş |
| ACCOUNTANT-01 | Hazır | Aktif muhasebeci ilişkisi |
| MEMBER-01 | Hazır | Auth ve profil |
| COACH-01, 03, 04, 05 | Eksik | İlgili kademe için onaylı belge ve aktif üyelik eksik |
| ATHLETE-01, 02 | Eksik | İlgili onaylı belge ve sporcu kaydı eksik |
| PARENT-01, 02, 03 | Eksik | Gerekli çocuk bağlantıları eksik |

Mevcut kullanıcıların şifreleri veya yetkileri değiştirilmedi. Eksik roller için yetkili belge ve davet akışları gerekir. Başvurular otomatik onaylanmadı.
