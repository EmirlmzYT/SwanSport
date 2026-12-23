# Kulüp, takım ve sporcu

Sentetik fixture her biri 20 sporculu iki bağımsız kulüp, 20 ayrı veli bağlantısı ve ikişer takım oluşturdu. Fixture ikinci kez koşulduğunda sporcu ve finans sayıları artmadı; bu yerel seed idempotency kanıtıdır. Kulüp paneli sıfır/hata/yükleme durumlarını artık ayırır ve başvuru sayısını “Veli” diye göstermez (`fc0de8b`). Hedefli kulüp testleri 11/11 geçti.

Beklenen tam kabul: yönetici ile sporcu ekleme/düzenleme, veli ilişkilendirme, takım atama, antrenör transferi, kulüp değiştirme ve ekranlar arası anlık tutarlılık. Bu işlemlerin tamamı UI üzerinden çalıştırılmadı. İki kulüplü veri ve RLS kabulü yalnız test betiğinin sorgularını kapsar. Durum: **PARTIAL**.
