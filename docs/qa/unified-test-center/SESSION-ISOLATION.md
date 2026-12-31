# Oturum izolasyonu

Altı bağımsız Chrome profili gerçek yerel Auth ile açıldı. Bir hesap kapatıldıktan sonra diğer beşinin kullanıcı kimliği korundu.

`session-check.mjs` iki kulüp yöneticisinin oturumunu 20 kez dönüşümlü yeniler ve diğer kulübün sporcu kayıtlarına RLS erişimini kontrol eder. Bu kontrol API katmanındadır.

Mobil depolama testi eski kullanıcının geç gelen yazmalarını engellemeyi ve origin ayrımını doğrular. Mobil tarayıcı testi hesap ekleme ve yeniden yükleme sonrası geçişi sınar. Fiziksel cihaz testi ayrıca gereklidir.
