# Finans doğrulaması

Her sentetik kulüp için 20 sporcunun 1.000 birimlik borcu 20.000 toplam tahakkuk oluşturdu. 15 tam ve 1 kısmi ödeme sonucunda 15.500 tahsilat, 4.500 kalan borç görüldü. Fixture tekrarında tutarlar değişmedi. Bunlar gerçek yerel Supabase sorgu sonuçlarıdır; production finans verisi kullanılmadı.

`tools/local-test-center/expense_update_acceptance.sql` izolasyon içinde `BEGIN/ROLLBACK` ile gider güncellemesinin audit kaydı oluşturduğunu ve kapalı mali dönemde reddedildiğini doğruladı. [ExpenseService](../../../packages/swansport_data/lib/src/expense_service.dart) gideri `club_id` ile sınırlar ve sıfır satır dönerse hata verir. [Dart regresyonu](../../../packages/swansport_data/test/expense_update_contract_test.dart) sıfır satır ve başarılı güncelleme durumlarını denedi; 1/1 geçti. Kod commit'leri `1ee867f`, `601d7af`, `ae92272`.

Beklenen tam kabul: ekranlardan tahakkuk, kısmi ödeme, aynı ödeme isteğinin iki kez gelmesi, iade, mutabakat ve rapor toplamlarının tutması. Bu senaryoların tamamı doğrulanmadı. Durum: **PARTIAL**.
