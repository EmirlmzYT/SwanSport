# SS-P1-006 engeller

## WP-A6 — sentetik antrenör credential incelemesi

- **Hata:** doğrudan sentetik `profile_credentials` satırını `status='approved'` ekleme denemesi `İnceleme yalnız yetkili RPC ile yapılır` mesajıyla reddedildi.
- **Kök neden:** `0100_identity_membership_gate.sql` içindeki `_c1_credential_guard` yeni credential'ın yalnız `pending` olarak açılmasına izin verir. Onay, `review_credential` security-definer RPC'sinde `is_platform_admin()` kontrolüyle yapılır. `ss002qb` içinde platform yöneticisi profili yok.
- **Denenen çözüm:** iki sentetik Auth hesabının yerel signup/login akışı kontrol edildi; ikisi de giriş yaptı. Yetkisiz doğrudan onay fixture'ı reddedildi. Üretim/RLS kuralları değiştirilmedi.
- **Eksik bağımlılık:** yalnız izole yerel DB için onaylı test inceleyen kimliği veya mevcut yetkili credential-review test harness'i.
- **Gerekli kullanıcı müdahalesi:** bu checkout'taki bilgilerle yok; test harness'in yerel fixture oluşturma yetkisini sağlayan, secret içermeyen repo yönergesi/komutu bulunmalı. Hosted/production anahtarı kullanılmamalı.
- **Devam edebilen işler:** WP-A1, A2, A3, A4, A7, A8 ve A9 bağımsız olarak devam edebilir.
