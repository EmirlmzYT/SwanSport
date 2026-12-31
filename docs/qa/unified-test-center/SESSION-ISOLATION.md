# Oturum izolasyonu

Altı bağımsız Chrome profili gerçek yerel Auth ile açıldı. Bir hesap kapatıldıktan sonra diğer beşinin kullanıcı kimliği korundu.

`session-check.mjs` iki kulüp yöneticisinin oturumunu 20 kez dönüşümlü yeniler ve diğer kulübün sporcu kayıtlarına RLS erişimini kontrol eder. Bu kontrol API katmanındadır.

Mobil depolama testi eski kullanıcının geç gelen yazmalarını engellemeyi, kayıtlı oturumun geri okunmasını ve origin ayrımını doğrular. Mobil tarayıcıda hesap ekleme ve kayıtlı hesaba dönüş çalıştı. Fiziksel cihazda yeniden açılış ayrıca doğrulanmalı.
