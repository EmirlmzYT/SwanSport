# Yayın ve pilot kararı

**Kontrollü pilot: hazır değil. Genel yayın: hazır değil.**

Kanıtlanan dar kapsam: başlangıçtaki başarısız ortak kabuk testi geçti; 10 paket Flutter testi, Node/Python regresyonu ve analiz başarılı; iki izole backend kurulumu ile iki sentetik kulüpte rol/RLS, borç/ödeme ve yoklama senaryoları geçti. Üç web hedefinin development entrypoint ile release derlemesi başarılı. Android debug/release sentetik yapılandırmayla derlendi; release APK gerçek keystore olmadan debug imzası taşır. Bunlar tüm kullanıcı yolculuklarının başarı kanıtı değildir.

Pilot kapıları:

1. [200 girişlik matriste](05-feature-acceptance-matrix.md) öncelikli App/Pro/Console yollarını gerçek UI, farklı roller ve kalıcı veriyle kabul et.
2. Auth yaşam döngüsü, çevrimdışı yoklama toparlanması, çift tahsilat/iade ve kulüp sınırlarını cihaz ve servis seviyesinde doğrula.
3. Android derlemesini gerçek, gizli yapılandırmayla güvenli CI ortamında ve cihazda sınama; iOS için macOS cihaz/derleme ortamı sağlama.
4. Biçim borcunu ayrı, gözden geçirilebilir bakım görevi olarak giderme; CI format sonucunu gizlememe.

RLS zayıflatılmadı, production migration veya deploy yapılmadı. Bu rapordaki “TESTED” durumları yalnız belirtilen dar senaryoyu kapsar. Bağımsız QA incelemesi sonrası öncelik kararı verilmelidir.
