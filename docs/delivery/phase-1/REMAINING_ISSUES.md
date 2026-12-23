# SS-P1-001 kalan işler

1. Boş kulüp için dokuz adımlı kurulum ve tekrar girişte kalıcılık.
2. CSV aktarımını 20 kişilik takım ve iki kulüp üzerinde gerçek UI'da sınamak; takım üyeliği, arşivleme ve geri alma.
3. Gerçek antrenör hesabıyla takım yetkisi, 18 var/2 yok UI kaydı, yeniden açma ve Console ile aynı etkinlik kimliğinde karşılaştırma.
4. Offline kuyruk, uygulama kapat/aç, yeniden bağlanma, idempotent tekrar gönderim ve iki cihaz çakışması.
5. Gerçek UI'dan aidat tahakkuku ve tahsilatı: 20.000 TL tahakkuk, 15.500 TL tahsilat, 4.500 TL açık borç; 500 TL ters kayıt sonrası 5.000 TL açık borç.
6. Veli, sporcu, finans ve ikinci kulüp hesaplarıyla erişim ayrımı ve gerçek yolculuklar.
7. Antrenman, duyuru, dashboard verileri, App/Pro web ve Android derlemeleri ile uçtan uca simülasyon.
8. Üretim web sunucusunun Flutter path URL'leri için SPA fallback ayarı ve doğrudan rota yenileme testi.

Bu maddeler test edilmeden pilot kullanımı ve Faz 2 geçişi onaylanmamalı.

## SS-P1-002 güncellemesi

- **WP-02:** 20 satırlı CSV iki kulüpte gerçek UI ile geçti; tekrar aktarımı Swan Akademi'de yeni kayıt üretmedi. Takım sekmesi eklendi, ancak gerçek takım atama `0100_identity_membership_gate.sql` kuralında `Hesapsız sporcu için branş lisans kaydı gerekli` hatasıyla engellendi. Geçerli branş lisansı ve küçük sporcu için doğrulanmış veli bağı akışı tamamlanmalı. Sporcu arşivleme/geri alma ve takım değiştirme kalıcılığı açık.
- **WP-01:** Rol rehberi ilerlemesi kaydediliyor; dokuz adımlı boş kulüp kurulumu ve gerçek kullanıcı kabulü açık.
- **WP-11:** Pages SPA fallback ve üç web release derlemesi geçti; Pro Android release geçti. App Android release yerel `google-services.json` eksikliğinde durdu. Gerekli Android yapılandırması güvenli yerel/CI kaynağından sağlanıp yeniden derlenmeli.
- **WP-03–WP-10 ve WP-12:** Gerçek antrenör/veli/finans hesaplarıyla yetki ve uçtan uca akışlar henüz doğrulanmadı. Önceki servis testleri bu kabullerin yerine geçmez.
