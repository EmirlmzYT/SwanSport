# Rol envanteri

DemoRole 11 görünüm rolü tanımlar. Muhasebecilik eklendiğinde hedef envanter 12 rol türü ve 15 hesaptan oluşur. SwanAccess gerçek profili, onaylı belgeleri, kulüp üyeliklerini, veli ilişkilerini ve ayrı yetki eksenlerini kullanır.

| Rol | Yetki kaynağı |
| --- | --- |
| Platform yöneticisi | Profilde platform yöneticisi |
| Kulüp yöneticisi | Aktif club_admin üyeliği |
| Antrenör 1–5 | Onaylı branş belgesi ve aktif coach üyeliği |
| Lisanslı / ferdi sporcu | İlgili onaylı sporcu belgesi ve sporcu kaydı |
| Veli | guardians ilişkisi |
| Üye | Auth ve profil |
| Muhasebeci | Aktif club_accountants ilişkisi |

Ek eksenlerde official üyeliği, hakem profili, federasyon görevleri, kulüp personeli ve saha işletme yetkileri bulunur. Federasyon görevleri başkan, yönetim üyesi, genel sekreter, il temsilcisi, hakem kurulu ve disiplin kurulunu kapsar. Kulüp personeli başkan, sportif direktör, doktor, fizyoterapist, malzeme ve medya görevlerini kapsar. Bu ek roller için ayrı hazır hesap oluşturulmadı.

Kaynaklar `demo_role.dart`, `access.dart` ve `sports_roles_models.dart`. Ekran görünürlüğü tek başına backend yetkisi sağlamaz.
