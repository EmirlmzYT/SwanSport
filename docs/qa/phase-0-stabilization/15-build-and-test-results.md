# Derleme ve test sonuçları

Komutlar ayrı `ss002` worktree'de çalıştırıldı. Kaynak son test commit'i `ae9227286f54067ed0254f97ae7efa4a455ec8b8`; başlangıç `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5`. Aynı testin tekrarı toplam sayıya ikinci kez eklenmez.

| Kontrol | Komut | Sonuç |
|---|---|---|
| Flutter testleri | Her 10 workspace paketinde `flutter test --no-pub` | App 712, Pro 214, Console 108, data 541 (son koşu), branch engine 199, pro features 146, core 27, design system 7, models 1, product UI 2 = **1.957/1.957** |
| Node | `npm test --prefix tools` | **345/345**, skipped 0 |
| Python | `python -m unittest discover -s tools -p '*_test.py'` | **45/45** |
| Flutter analiz | Her 10 pakette `flutter analyze --no-pub --no-fatal-infos` | 10/10 exit 0, hata/uyarı yok |
| Biçim kontrolü | `dart format --output=none --set-exit-if-changed` (seçili 729 dosya) | Exit 1; 105 dosyada mevcut biçim borcu. Değiştirilen 18 Dart dosyasında 0 fark. |
| Sözleşmeler | `check_migrations.py`, `check_faq.py`, `check_push_routes.py`, `check_mobile_ui_tokens.py`, `mobile_release_acceptance.py`, `ios_push_config_test.py` | Hepsi exit 0 |
| Yerel backend | İki temiz izole Supabase kurulumu ve `run_phase2_acceptance.mjs` | Her birinde 151 migration, 5 Auth, 6/6 kabul |
| İki kulüp | `stabilization_fixture.mjs` ve `stabilization_acceptance.mjs` | İki kulüp, 40 sporcu, 40 veli; RLS, toplamlar, yoklama, tekrar ve çatışma geçti |
| Gider SQL | `expense_update_acceptance.sql` | Audit satırı ve kapalı dönem reddi geçti; rollback |
| App web | `flutter build web --no-pub --release -t lib/main_development.dart` | Başarılı; tarayıcı runtime kabulü değil |
| Pro web | `flutter build web --no-pub --release --no-wasm-dry-run -t lib/main_development.dart` | Başarılı; tarayıcı runtime kabulü değil |
| Console web | Aynı komut, Console dizininde | Başarılı; tarayıcı runtime kabulü değil |
| Android debug | `flutter build apk --debug --no-pub -t lib/main_development.dart` | Temiz worktree'de gizli `google-services.json` yokken başarısız; git dışı geçersiz sentetik yerel dosyayla başarılı. Gerçek Firebase/cihaz kabulü değil. |
| Android release | `flutter build apk --release --no-pub -t lib/main_development.dart` | Geçersiz sentetik Firebase dosyasıyla başarılı; `android/app/build.gradle.kts:49` gereği gerçek keystore yoksa debug imzası kullanır. Mağaza paketi değildir. |
| iOS | Windows ortamında build | Çalıştırılamadı; macOS gerekir. |

Toplam benzersiz suite testi: **2.347**, başarılı **2.347**, başarısız **0**; Node skipped **0**, Flutter/Python atlanan test sayısı ayrıca raporlanmadı. Kaynak diff'inde **12 yeni test deklarasyonu** var; bu sayı suite farkı olarak hesaplanmaz. Testlerin geçmesi 200 rotanın ürün kabulü değildir.

GitHub Actions doğrulama koşusu: [51318595533](https://github.com/EmirlmzYT/SwanSport/actions/runs/51318595533), kaynak `ae92272`; **15/15 iş başarılı**. Workflow yalnız doğrulama işleridir. Bazı paketlerde format adımı `continue-on-error` nedeniyle uyarı verdi; bu, yukarıdaki açık biçim borcuyla tutarlıdır. CI web işleri production entrypoint'lerini derledi; yerel web işleri development entrypoint'lerini derledi.
