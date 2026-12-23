# SS-P0-002 kararlar

| Tarih | Karar | Gerekçe |
|---|---|---|
| 2026-12-23 | Geliştirme için kaynak commit'ten ayrı worktree açıldı. | Kullanıcının geliştirme dalı ve önceki QA dalı korunur. |
| 2026-12-23 | Önceki QA sayıları başlangıç kabul edilir; yeni koşularla güncellenir. | Tekrar edilen testler yeni test sayılmaz. |
| 2026-12-23 | Yerel kabul için `ss002qa` ve `ss002qb` ayrı port ve proje etiketleriyle geçici worktree'de kuruldu, sonra durduruldu. | Kullanıcının `swansport-test-center` Docker kaynakları korunur. |
| 2026-12-23 | Antrenör araması yalnız `search_coaches` sonucu gösterir; satın alma ve telafi iddiası kaldırıldı. | Şemada ilk aşama yalnız talep/sohbet; doğrulanmamış fiyat ve hak gösterilemez. |
| 2026-12-23 | Gider düzenleme doğrudan `expenses` güncellemesi, audit ve mali dönem trigger'larıyla yapılır. | `update_expense_with_audit` şemada yok ve çağırıcısı yok. Yeni RPC eklenmedi. |
| 2026-12-23 | Matriste önceki QA durumları, kapsamı belirtilerek korunur; geniş ürün doğrulaması iddia edilmez. | 200 rota/modülün tamamı gerçek UI üzerinden çalıştırılmadı. |
| 2026-12-23 | Biçim borcu SS-BUG-010 olarak açık bırakılır. | 729 seçili dosyanın 105'i mevcut biçimden farklı; görevin küçük düzeltmelerini büyük biçim commit'ine dönüştürmek incelemeyi zorlaştırır. |
