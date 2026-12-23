# Ortam ve CI

Kaynak commit `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5`, ayrı worktree `C:\Users\Nisa\Desktop\SporT\ss002`. Windows PowerShell, yerelde Flutter 3.47.9 (CI sabiti 3.47.7), yerel Docker ve Supabase CLI 2.121.0 kullanıldı. Yerel kabul için `ss002qa` ve `ss002qb` izole proje/portlarla açıldı, her birine 151 migration uygulandı; ikisi de durduruldu. Var olan kullanıcı Docker konteynerleri veya production verisi değiştirilmedi.

`.github/workflows/ci.yml` on push için yalnız `main` dalını, ayrıca PR ve `workflow_dispatch` olaylarını dinler. `validate` işi 10 Flutter paketinde format/analiz/test, `backend-contracts` Node/Python sözleşmeleri, `phase2-acceptance` geçici Supabase çalıştırır. Format adımı mevcut borç nedeniyle `continue-on-error: true` içerir; bu rapor format başarısızlığını gizlemez. Bu workflow doğrulama amaçlıdır; yayın/deploy işi tetiklenmemelidir.

[Kaynak commit CI koşusu](https://github.com/EmirlmzYT/SwanSport/actions/runs/51318595533) 15/15 işte başarılıdır. Format kontrolü bazı işlerde uyarı olarak kaldı; başarılı workflow sonucu biçim borcunun giderildiği anlamına gelmez.

Windows komut çalıştırıcısı [tools/local_command.mjs](../../../tools/local_command.mjs) içinde `npx.cmd` ve `.bat` çağrılarını platforma göre işler; testler [tools/local_test_center_test.mjs](../../../tools/local_test_center_test.mjs) içindedir. Ham stderr sır içerme ihtimali nedeniyle rapora alınmaz. Yerel test ortamının erişim anahtarları ve sentetik parola değerleri raporlarda yer almaz.
