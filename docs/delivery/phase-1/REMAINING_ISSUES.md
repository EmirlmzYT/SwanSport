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

## SS-P1-003 güncellemesi

Branş lisansı engeli, resmî müsabaka lisansından ayrı kulüp içi deneme/akademi kaydıyla çözüldü. Swan Akademi'de bir CSV sporcusunun veli bağlantısı ve iki takım üyeliği UI üzerinden doğrulandı. Aşağıdakiler hâlâ açık:

1. Boş kulüp için dokuz adımın tamamı ve kapat/aç devam kabulü.
2. 20 CSV sporcusuna gerekli üyelik/veli bilgilerini tamamlama, Nova Spor takım kadroları, deneme/lisanslı/süresi bitmiş örnekleri.
3. Takım taşıma, toplu atama, arşivleme/geri alma ve geçmiş koruma.
4. Gerçek antrenör daveti, Pro hesabıyla takım sınırı ve atama kaldırma.
5. Sentetik velinin iki çocuğu, çocuk değiştirme ve bağlantı iptali sonrası önbellek temizliği.
6. İki kulüpte aynı isim ve rol/kulüp geçişi izolasyon kabulü.

`tools/club_training_registration_smoke.sql` yalnızca sentetik izole veritabanına yöneliktir. Migration üretim ortamına uygulanmadı.

## SS-P1-004 açık kabul işleri

Akademi kulübü gerçek App arayüzünden oluşturuldu ve aynı adla ikinci UI gönderimi sonrasında veritabanında tek kulüp kaldı. Dokuz adımlı kurulum ve kaldığı yerden devam akışı henüz yok. İki branş ve takım, 20 sporcunun CSV aktarımı, ayrı üyelik/veli kontrolleriyle toplu takım ataması, takım taşıma, arşiv/geri alma ve uygulamayı yeniden açma kabulü tamamlanmalı.

Toplu takım atama Console'da gerçek UI ile denendi: 43 seçili, 21 mevcut takım üyesi, 22 doğrulanmış veli bağı bekliyor, 0 yeni ekleme. Bekleyenlerin gerçek veli akışıyla doğrulanması ve sonrasında yeniden denemeyle takım üyeliklerinin oluşması açık. Toplu çıkarma/taşıma ile arşiv geçmişi kabulü de açık.

Bir sporcunun mevcut pasif/aktif geçişinde takım, yoklama ve fatura geçmişi korunarak doğrulandı (1/1/1). Ürün düzeyinde ayrı arşiv akışı ve tüm 20 sporcu için yaşam döngüsü kabulü hâlâ açık.

Yeni akademi kulübünde iki branş ve iki takım gerçek App UI üzerinden oluşturuldu ve yeniden girişte görüldü. Bunlar henüz tek bir dokuz adımlı kurulum sihirbazına bağlanmadı; ilerleme duraklatma/sürdürme, antrenör, sporcu, antrenman, aidat ve özet adımları açık.

Yeni kulübe 20 sentetik sporcu gerçek Console CSV akışından aktarıldı ve aynı dosya tekrarında 20 kayıt atlandı. Toplu takım ataması 20/20 için doğrulanmış veli bağlantısı bekledi ve güvenli biçimde 0 yeni üyelik oluşturdu. Gerçek davet/kabul akışıyla veli bağları ve branş kayıtları tamamlanıp 20 sporcunun iki takıma dağıtılması açık.

Yeni akademide bir sporcu gerçek veli daveti/kabulü, iki kulüp içi branş kaydı ve iki takım üyeliğiyle tamamlandı. Güncel toplu atamada 1 mevcut üye, 19 veli bağlantısı bekleyen var. Kalan 19 kişinin doğrulanmış veli bağlantısı ve branş kayıtları gerçek akıştan tamamlanmalı; sahte yaş veya otomatik kabul kullanılmamalı.
