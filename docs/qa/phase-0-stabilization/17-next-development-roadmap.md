# Sonraki geliştirme sırası

1. **SS-P0-003: pilot kritik akış kabulü.** Ayrı test hesaplarıyla App giriş/çıkış/yenileme, kulüp-sporcu-veli, Pro yoklama ve Console finans akışını gerçek UI üzerinden izle. Her adım için beklenen/gerçek, ekran kanıtı ve veritabanı toplamı kaydet.
2. **Çevrimdışı ve eşzamanlılık.** Cihazı ağdan ayır, yoklama yaz, uygulamayı kapat/aç, senkronize et; iki cihaz çatışmasını ve çift finans isteğini tekil kayıt/tahsilat koşuluyla doğrula.
3. **200 rota matrisi.** Öncelik P0/P1 girişlerini rol, hata, boş durum ve geri navigasyonla tek tek çalıştır; yalnız başarılı kabul alanları VERIFIED yap. Müşteri işlemi olmayan ekranları açıkça sınıflandır.
4. **Android/iOS ve erişilebilirlik.** Gizli gerçek yapılandırmayı güvenli CI/cihaz ortamında kullan; Android debug/release ve iOS build, cihaz yaşam döngüsü, küçük ekran, metin ölçeği ve klavye erişimini doğrula.
5. **Performans ve bakım.** Ölçümlü açılış/frame/ağ/bellek temel çizgisi çıkar; SS-BUG-010 biçim borcunu ayrı commit ile gider. Ölçüm olmadan performans iddiası kurma.

Bu sıra bağımsız QA incelemesinden sonra güncellenebilir. Öncelikli sonraki görev **SS-P0-003** olarak önerilir; bu dal pilot veya genel yayın için doğrudan onay değildir.
