# Auth, roller ve izinler

İzole yerel Supabase üzerinde [sentetik fixture](../../../tools/local-test-center/stabilization_fixture.mjs) iki kulüp, yönetici, muhasebeci, iki antrenör ve kulüp başına 20 veli hesabı kurdu. [Kabul betiği](../../../tools/local-test-center/stabilization_acceptance.mjs) gerçek GoTrue oturumlarıyla yönetici, muhasebeci ve veli rolleri için kulüp sınırlarını ve yabancı kulüp RLS reddini denetledi. Her iki temiz backend kurulumu 151 migration ve önceki 6/6 kabulü geçti.

Beklenen: bir kullanıcının kendi kulübü dışındaki veli, sporcu ve finans verisini okuyamaması. Gerçekleşen: betikteki kulüpler arası sorgular reddedildi; kendi kulübü verisi okundu. Bu, yalnız betikte kapsanan tablolar için kanıttır. Şifre sıfırlama, logout, oturum yenileme, hesap silme ve tüm ekranlardaki izin görünürlüğü henüz uçtan uca çalıştırılmadı. Durum: **PARTIAL**.

Pro girişindeki ham hata gösterimi `545f055`; Console çalışma alanı yükleme/erişim ayrımı `cb969f1` commit'lerinde düzeltildi. Hedefli Pro 17/17 ve Console 5/5 widget testi geçti.
