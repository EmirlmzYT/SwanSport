# Antrenman ve yoklama

[Yerel kabul betiği](../../../tools/local-test-center/stabilization_acceptance.mjs) 20 sporculu takımın yoklamasını 18 mevcut, 2 devamsız olarak yazdı ve okudu. Aynı isteğin tekrarı ikinci yoklama üretmedi. İki ayrı antrenör oturumundan bir güncelleme başarılı, eşzamanlı çakışma ise reddedildi. Bu test gerçek GoTrue/PostgREST üzerinden geçmiştir; önceki 2341 testin tekrarı olarak sayılmaz.

Beklenen ek davranış: cihaz çevrimdışı olduğunda yerel kuyruk, uygulama kapanıp açıldığında doğru toparlanma ve sunucuya tekil senkronizasyon. Bu cihaz yaşam döngüsü çalıştırılmadı; mevcut birim testleri tek başına kanıt oluşturmaz. Antrenman planlama, bildirim ve veli görünümü de rota bazında açık. Durum: **PARTIAL**.
