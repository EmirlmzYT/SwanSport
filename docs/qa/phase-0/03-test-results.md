# SS-P0-001 · 23 Aralık 2026

Dal `codex/app-pro-spawnpoint-20261124` · `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5` · Windows 11 x64, Flutter 3.47.9, Dart 3.13.7. Deneyler ayrı yerel kopyalarda. [Ortam ve engeller](02-environment-report.md) · [Test kanıtları](03-test-results.md) · [Takip sırası](08-next-actions.md).

## Flutter ölçümleri

Paket dizinlerinde flutter test --no-pub --reporter expanded, flutter analyze --no-pub --no-fatal-infos ve dart format --output=none --set-exit-if-changed lib test (test yoksa yalnız lib). Süre duvar saati saniye, paralel yürütme ve bellek baskısı dahil. Her satırda atlanan 0. Test dizini olmayan pakete sayısal geçiş verilmedi.

Hedef|Geçti|Kaldı|Test sn|Bilgi|Analiz sn|Biçim farkı
---|---:|---:|---:|---:|---:|---:
app|706|1|797|4513|326|3
pro|213|0|629|0|299|0
console|107|0|132|36|197|47
data|540|0|238|883|94|55
pro_features|146|0|117|0|43|0
branch_engine|199|0|86|8|9|7
design_system|7|0|83|0|35|1
models|1|0|72|0|9|0
core|27|0|58|6|23|3
product_ui|—|—|—|0|20|0

1.947 test, 1.946 geçti. mobile_glass_chrome_test.dart:99 “all feature scaffolds opt into the shared shell” beklenen false, gerçekleşen true. App'te flutter test --no-pub test/mobile_glass_chrome_test.dart --plain-name "all feature scaffolds opt into the shared shell" tekrarı 0/1. Doğrudan Scaffold kullanımı nedeniyle kaynak-sözleşme uyuşmazlığı, kararsızlık kanıtı yok. Uygulama çökmesi değil. [SS-BUG-005](06-bug-register.md).

## Backend

npm ci --prefix tools --ignore-scripts --no-audit --no-fund geçti. Python venv içinde python -m pip install -r tools/requirements-test.txt geçti. tools altındaki check_migrations.py 151 dosyada 0 sorun, check_faq.py 53/53, check_push_routes.py 42 eşleşme kayıpsız, check_mobile_ui_tokens.py 24/24, mobile_release_acceptance.py 1.1.0+89 geçti. ios_push_config_test.py 8/8 ve python -m unittest discover -s tools -p '*_test.py' 45/45. İlk 8 tekrar sayılmadı. release_matrix.py --output build/release-matrix.json üretildi. Geçici kopya üretim kaydı değildir.

`npm test --prefix tools -- --test-reporter=dot` izole yerel test merkeziyle tamamlandı: **343 test, 343 geçti, 0 kaldı, 0 atlandı**, çıkış kodu 0, Node ölçümü 316.771 saniye. Komutun `tools/package.json` içindeki test betiği gerçek Postgres/Auth senaryolarını da çalıştırır. Bu 343, aşağıdaki altı ayrı kabul komutundan ve Python 45'ten ayrı sayıldı. Böylece sayılan tüm test komutlarında **2.341 test, 2.340 geçti, 1 kaldı, 0 engellendi**. Derleme ve statik kontroller bu toplamın dışında.

node tools/start_local_test_center.mjs --backend-only [02 ayarlarıyla](02-environment-report.md) 151/151 ve beş Auth oturumu. node tools/run_phase2_acceptance.mjs özgün hali npx failed, spawnSync('npx') ENOENT. Geçici kopyada yalnız status komutu cmd.exe /d /c npx.cmd üzerinden çağrıldı. 6/6 gerçek yerel GoTrue/PostgREST kabulü geçti. Hesap izolasyonu, bağlı sporcunun takımı ve tekilliği, iki oturumun çakışması ve tekrarlı yazma, mesaj/okunma/bildirim ayrımı, muhasebeciye sporcu adının kapatılması, veli daveti ve bağ kaldırılınca erişimin kesilmesi. Bunlar tarayıcıdan kullanıcı kabulü değildir.

## Geçmiş CI

GitHub CLI ile gh run view ve başarısız adım logu incelendi. [Ana CI](https://github.com/EmirlmzYT/SwanSport/actions/runs/43917438609) main 50a08ba başarılı, phase2-acceptance dahil. [Pro önizleme](https://github.com/EmirlmzYT/SwanSport/actions/runs/45513270771) 2e3857d başarılı, iOS imzasız. [iOS](https://github.com/EmirlmzYT/SwanSport/actions/runs/43917446575) 50a08ba verify / phase2-acceptance, Disposable local Supabase and real Auth fixtures adımı 16 Kasım 17:23:51 UTC npx hatası. start_local_test_center.mjs stderr ayrıntısını yalnız Docker psql için aktarıyor. Aynı SHA üzerinde başarılı ayrı koşu var. İmaj indirme, port veya sağlık kontrolü ayrıştırılamıyor. Windows ENOENT farklı aşamada. iOS derleyicisi kaynaklı olduğuna kanıt yok.

## Tanılar

Tüm analizler kod 0. Hata, uyarı, eksik import ve kopuk referans tanısı görülmedi. Bilgi seviyesinde 4749 virgül, 413 import sırası, 143 blok parantezi, 79 const kurucu, 24 eski API, 6 beklenmeyen Future, 6 gereksiz import, 4 dinamik çağrı, 4 bildirilmeyen test bağımlılığı ve 18 başka stil tanısı. P3 biçim ve import farkları okunabilirliği etkiler, küçük gruplarda formatter ve import düzenlemesi uygula. P2 Future ve dynamic satırları için hata aktarımı ve tipleri kontrol et, eski API'yi yükseltmeden önce önerilen eşdeğerle test et. Test bağımlılıklarını ilgili dev_dependencies içine al. Konumlar paket kısa adı / özgün araç mesajı / dosya / kural / satır.sütun şeklinde gruplanmıştır. Biçim kontrolü dosya düzeyindedir. Raporun sonundaki İngilizce metinler araç çıktısıdır.

### Biçim kontrolü

```text
fmt-app Changed lib\features\social\presentation\post_composer_sheet.dart
fmt-app Changed test\post_composer_permission_test.dart
fmt-app Changed test\post_composer_reliability_test.dart
fmt-branch_engine Changed lib\definitions\branch_training_profile.dart
fmt-branch_engine Changed lib\protocols\drill_metric_payload.dart
fmt-branch_engine Changed lib\protocols\training_protocol_config.dart
fmt-branch_engine Changed test\branch_training_profile_test.dart
fmt-branch_engine Changed test\official_match_protocol_test.dart
fmt-branch_engine Changed test\pilot_training_tools_test.dart
fmt-branch_engine Changed test\training_archetypes_test.dart
fmt-console Changed lib\app\console_kpi_status.dart
fmt-console Changed lib\app\media\image_picker.dart
fmt-console Changed lib\app\media\image_picker_stub.dart
fmt-console Changed lib\app\media\image_picker_web.dart
fmt-console Changed lib\app\modules\console_module.dart
fmt-console Changed lib\app\modules\module_registry.dart
fmt-console Changed lib\app\widgets\console_table.dart
fmt-console Changed lib\app\widgets\csv_export.dart
fmt-console Changed lib\features\athletes\eligibility_screen.dart
fmt-console Changed lib\features\auth\console_login_screen.dart
fmt-console Changed lib\features\club_staff\club_staff_operations_screen.dart
fmt-console Changed lib\features\federation\disciplinary_board_screen.dart
fmt-console Changed lib\features\federation\federation_command_center_view.dart
fmt-console Changed lib\features\federation\league_standings_panel.dart
fmt-console Changed lib\features\finance\accountants_dialog.dart
fmt-console Changed lib\features\finance\accounts_screen.dart
fmt-console Changed lib\features\finance\budget_screen.dart
fmt-console Changed lib\features\finance\collections_screen.dart
fmt-console Changed lib\features\finance\commitments_screen.dart
fmt-console Changed lib\features\finance\finance_charts.dart
fmt-console Changed lib\features\finance\ledger_providers.dart
fmt-console Changed lib\features\finance\period_close_screen.dart
fmt-console Changed lib\features\finance\reconciliation_screen.dart
fmt-console Changed lib\features\finance\report_screen.dart
fmt-console Changed lib\features\finance\work_queue.dart
fmt-console Changed lib\features\platform\approvals_screen.dart
fmt-console Changed lib\features\platform\courts_screen.dart
fmt-console Changed lib\features\platform\diagnostics_screen.dart
fmt-console Changed lib\features\platform\faq_screen.dart
fmt-console Changed lib\features\platform\feature_flags_screen.dart
fmt-console Changed lib\features\platform\marketplace_admin_screen.dart
fmt-console Changed lib\features\platform\mission_control_screen.dart
fmt-console Changed lib\features\platform\platform_screens.dart
fmt-console Changed lib\features\platform\turf_fields_screen.dart
fmt-console Changed lib\features\referee\referee_cockpit_screen.dart
fmt-console Changed lib\features\schedule\facilities_screen.dart
fmt-console Changed lib\features\schedule\schedule_screen.dart
fmt-console Changed lib\features\schedule\series_dialog.dart
fmt-console Changed test\club_staff_operations_test.dart
fmt-console Changed test\console_table_test.dart
fmt-console Changed test\csv_export_test.dart
fmt-console Changed test\federation_console_test.dart
fmt-console Changed test\league_standings_test.dart
fmt-console Changed test\mission_control_test.dart
fmt-console Changed test\module_visibility_test.dart
fmt-console Changed test\preferences\console_account_scope_test.dart
fmt-console Changed test\support_fix_panel_test.dart
fmt-core Changed lib\color\contrast.dart
fmt-core Changed lib\text\tr_text.dart
fmt-core Changed test\contrast_test.dart
fmt-data Changed lib\src\admin_service.dart
fmt-data Changed lib\src\club_dashboard.dart
fmt-data Changed lib\src\club_profile_service.dart
fmt-data Changed lib\src\club_staff_operations.dart
fmt-data Changed lib\src\community_service.dart
fmt-data Changed lib\src\diagnostics.dart
fmt-data Changed lib\src\equipment_service.dart
fmt-data Changed lib\src\federation_bulletin_models.dart
fmt-data Changed lib\src\finance_service.dart
fmt-data Changed lib\src\league_standings_models.dart
fmt-data Changed lib\src\league_standings_service.dart
fmt-data Changed lib\src\live_match_models.dart
fmt-data Changed lib\src\local_test_accounts.dart
fmt-data Changed lib\src\marketplace_service.dart
fmt-data Changed lib\src\match_following_models.dart
fmt-data Changed lib\src\match_following_service.dart
fmt-data Changed lib\src\money.dart
fmt-data Changed lib\src\network_service.dart
fmt-data Changed lib\src\news_service.dart
fmt-data Changed lib\src\nutrition_service.dart
fmt-data Changed lib\src\performance_service.dart
fmt-data Changed lib\src\platform_mission_control.dart
fmt-data Changed lib\src\referee_cockpit.dart
fmt-data Changed lib\src\social_service.dart
fmt-data Changed lib\src\sport_context_service.dart
fmt-data Changed lib\src\sports_roles_models.dart
fmt-data Changed lib\src\sports_roles_service.dart
fmt-data Changed lib\src\supabase_athletes.dart
fmt-data Changed lib\src\supabase_scope.dart
fmt-data Changed lib\src\training_cockpit.dart
fmt-data Changed lib\src\verification_service.dart
fmt-data Changed test\club_dashboard_test.dart
fmt-data Changed test\club_staff_operations_test.dart
fmt-data Changed test\club_training_sports_test.dart
fmt-data Changed test\court_test.dart
fmt-data Changed test\diagnostic_fix_test.dart
fmt-data Changed test\faq_management_test.dart
fmt-data Changed test\findings_regression_test.dart
fmt-data Changed test\league_standings_test.dart
fmt-data Changed test\live_match_test.dart
fmt-data Changed test\local_test_accounts_test.dart
fmt-data Changed test\marketplace_test.dart
fmt-data Changed test\match_following_test.dart
fmt-data Changed test\mernis_verification_test.dart
fmt-data Changed test\offline_attendance_web_test.dart
fmt-data Changed test\platform_config_polling_test.dart
fmt-data Changed test\platform_mission_control_test.dart
fmt-data Changed test\public_program_service_test.dart
fmt-data Changed test\referee_cockpit_test.dart
fmt-data Changed test\sport_context_test.dart
fmt-data Changed test\sports_roles_service_test.dart
fmt-data Changed test\sports_roles_test.dart
fmt-data Changed test\support_test.dart
fmt-data Changed test\swan_experience_test.dart
fmt-data Changed test\training_archetypes_test.dart
fmt-design_system Changed test\swan_network_logo_test.dart
```

### Analyzer kayıtları

```text
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\bootstrap\bootstrap.dart directives_ordering 11.1,15.1,16.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\bootstrap\bootstrap.dart require_trailing_commas 44.77,62.62,70.62,90.79,91.10,104.68,106.6,116.79
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\bootstrap\startup_failure_app.dart require_trailing_commas 57.46,88.70,93.72,113.70
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\push\push_service.dart require_trailing_commas 91.32,114.8,421.50
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\push\push_service.dart curly_braces_in_flow_control_structures 338.11
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\push\push_token_gate.dart require_trailing_commas 6.22
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\push\push_web.dart require_trailing_commas 55.57
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\router.dart curly_braces_in_flow_control_structures 14.45,18.27,41.51
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\router.dart require_trailing_commas 17.31,44.79
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\swansport_app.dart directives_ordering 4.1,5.1,7.1,15.1,29.1,116.1,122.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\app\swansport_app.dart directives_ordering 8.1,9.1,10.1,11.1,12.1,13.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\swansport_app.dart require_trailing_commas 339.57,339.58,774.76
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\theme\theme_mode_controller.dart require_trailing_commas 67.35
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\update\update_checker.dart require_trailing_commas 42.5,42.6
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\update\update_downloader.dart require_trailing_commas 51.57,72.73
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\app\update\update_downloader.dart prefer_const_constructors 83.11
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\update\update_gate.dart require_trailing_commas 64.68,76.6,154.55,174.43,175.8
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\action_gate.dart require_trailing_commas 45.63,70.42,80.51,84.70,89.47,93.56,119.48
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\create_sheet.dart require_trailing_commas 60.54,110.56,148.60,169.55,203.61
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\app\widgets\create_sheet.dart prefer_const_constructors 62.22
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\identity_header.dart directives_ordering 7.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\identity_header.dart require_trailing_commas 92.73,166.69,185.62,198.42,235.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\inbox_actions.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\inbox_actions.dart require_trailing_commas 94.48,94.49,96.77,114.43
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\pending_work.dart require_trailing_commas 36.61,83.63,96.68,99.12
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\quick_form.dart directives_ordering 5.1
app/The type name 'FormField_' isn't an UpperCamelCase identifier. Try changing the name to follow the UpperCamelCase style - lib\app\widgets\quick_form.dart camel_case_types 8.7
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\quick_form.dart require_trailing_commas 117.72,125.68,132.30,132.31,147.58,150.77,163.76,167.43,167.44,188.77,197.43,197.44
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\widgets\scroll_chrome.dart curly_braces_in_flow_control_structures 40.67,48.43
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\scroll_chrome.dart require_trailing_commas 57.16,66.61,91.71,93.21,106.65,107.29,113.67,116.12,116.13,144.12,144.13,145.8,145.9,145.10,147.6
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\shared_content_card.dart require_trailing_commas 63.10,64.8,86.70,91.57,95.12,95.13,108.45,110.8,208.72,218.56,219.14,224.69,233.56,254.55,257.66,263.48,271.71,306.66,306.67,309.79,312.14,314.10
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\stitch_components.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\stitch_components.dart require_trailing_commas 636.78,651.22,666.47,666.48,669.16
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\summary_section.dart require_trailing_commas 58.73,62.77,64.52,65.22,110.59,135.70,141.58
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\swan_bottom_nav.dart directives_ordering 11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_bottom_nav.dart require_trailing_commas 173.77,208.24,210.20,221.25,275.29,319.61,326.61,344.16,390.62,390.63,392.62,394.16
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\widgets\swan_bottom_nav.dart curly_braces_in_flow_control_structures 223.69
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_city_picker.dart require_trailing_commas 250.58,253.66,300.60,400.46
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_floating_header.dart require_trailing_commas 22.63,28.40,28.41,37.16,59.54,59.55,59.56,59.57,60.14,67.77,80.60,86.55,87.25,87.26,88.37,88.38,88.39,91.78,94.78,95.12
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\swan_module_app_bar.dart directives_ordering 3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_module_app_bar.dart require_trailing_commas 32.38,40.46,44.56,45.16
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\swan_scaffold.dart directives_ordering 2.1,5.1,7.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_scaffold.dart require_trailing_commas 43.25,110.72,127.26,169.64,175.79,177.40,177.41,178.24,189.72,191.18,201.77,201.78,227.8,255.53,261.14,296.14,296.15,308.16,326.65,338.29
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\widgets\swan_scaffold.dart curly_braces_in_flow_control_structures 246.7
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_skeleton.dart require_trailing_commas 104.59,126.16,146.12,149.73,155.57,156.10,179.50,179.51,179.52,187.50,187.51,187.52,188.16,190.10
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\app\widgets\swan_skeleton.dart prefer_const_constructors 139.41,141.16
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\swan_surface.dart require_trailing_commas 17.59,19.74,19.75,29.16,43.46,55.79,56.61,63.78,66.68,67.26,67.27,69.20,69.21,69.22,70.10,82.16,99.19,105.70,109.47,110.24,110.25,115.18,115.19,115.20,115.21
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\tag_composer.dart require_trailing_commas 55.30,168.75,174.62,230.52,235.51,252.10
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\app\widgets\unavailable_feature_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\app\widgets\unavailable_feature_screen.dart directives_ordering 4.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\app\widgets\unavailable_feature_screen.dart require_trailing_commas 35.78,41.12
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\announcements\domain\models\communication_center.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\announcements\presentation\screens\announcements_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\announcements\presentation\screens\announcements_screen.dart require_trailing_commas 52.64,71.39,71.40,71.41,77.77,81.76,82.18,87.55,97.60,104.61,108.21,108.22,111.16,113.8,113.9,138.76,174.54
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\announcements\presentation\screens\announcements_screen.dart curly_braces_in_flow_control_structures 100.23
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\announcements\presentation\screens\communication_detail_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\athlete_workspace\presentation\screens\athlete_detail_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\athlete_workspace\presentation\screens\athlete_home_screen.dart directives_ordering 2.1,11.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\screens\athlete_home_screen.dart require_trailing_commas 80.51,158.76,161.73,400.63,573.66,593.79,597.158,607.14,617.73,629.73
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\athlete_workspace\presentation\screens\athlete_workspace_screen.dart directives_ordering 2.1,4.1,7.1,12.1,18.1
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\athlete_workspace\presentation\screens\athlete_workspace_screen.dart directives_ordering 3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\screens\athlete_workspace_screen.dart require_trailing_commas 61.71,62.8,90.62,97.44,135.59,158.59,162.41,447.20,481.56,495.16,515.66,604.77,607.52,646.77,649.52,669.54,700.54,727.64,731.31,745.76,763.76,787.71,792.69,900.53,910.31,916.53
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\athlete_workspace\presentation\screens\athlete_workspace_screen.dart curly_braces_in_flow_control_structures 119.29,125.33
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\athlete_workspace\presentation\screens\athlete_workspace_screen.dart prefer_const_constructors 894.25
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\athlete_workspace\presentation\screens\nutrition_tracker_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\widgets\add_athlete_sheet.dart require_trailing_commas 86.71,97.14,112.70,138.52,148.14,150.10,166.65,174.67
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\athlete_workspace\presentation\widgets\athlete_profile_section.dart directives_ordering 8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\widgets\athlete_profile_section.dart require_trailing_commas 50.71,51.16,53.10,70.71,71.16,73.10,83.64,131.38,139.70,141.72,149.51,150.12,161.66,182.37,182.38,204.54,211.62,212.8,217.36,251.27,261.66,275.68,281.70,295.58,297.8,315.5,321.62,323.62,328.68,331.69,336.71,339.50,361.60,364.67
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\athlete_workspace\presentation\widgets\athlete_profile_section.dart prefer_const_constructors 203.9,294.20
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\widgets\getting_started_card.dart require_trailing_commas 68.34,73.41,77.34,78.10,79.8
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\widgets\link_athletes_sheet.dart require_trailing_commas 90.70,123.22,125.14,130.62,137.70,143.10,153.60,161.62,177.48,189.60,197.62,218.79
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\athlete_workspace\presentation\widgets\official_athlete_cv.dart require_trailing_commas 12.68,29.55,38.55,42.19,42.20,50.53,56.62,56.63,57.15,57.16,60.6,76.75,86.46,92.68,112.48,115.73,116.54,117.16,119.14,137.80,138.11,138.12,144.46,149.46,155.50,158.51,163.45,163.46,164.10,177.5
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\attendance\presentation\screens\attendance_history_screen.dart directives_ordering 2.1,3.1,9.1
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\attendance\presentation\screens\attendance_history_screen.dart prefer_const_constructors 38.19
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\attendance\presentation\screens\attendance_history_screen.dart require_trailing_commas 40.61,40.62,41.8,63.55,109.10,144.14,151.68,154.69,157.69,160.14,168.52,176.57,199.67
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\attendance\presentation\screens\attendance_workspace.dart directives_ordering 3.1,4.1,5.1,6.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\attendance\presentation\screens\attendance_workspace.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\attendance\presentation\screens\attendance_workspace.dart require_trailing_commas 201.53,204.53,208.53,280.53,283.53,287.53
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\auth\presentation\screens\auth_gate.dart directives_ordering 2.1,7.1,10.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\auth\presentation\screens\auth_gate.dart require_trailing_commas 46.12,46.13,73.79
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\auth\presentation\screens\auth_screen.dart directives_ordering 2.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\auth\presentation\screens\auth_screen.dart require_trailing_commas 106.53,159.60,174.60,257.63,269.67,292.68,296.59,310.53,326.53,329.57,337.73,351.62,355.57,365.62,369.57,522.48,550.76,552.62
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\calendar\presentation\screens\event_roster_detail_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\calendar\presentation\screens\event_roster_detail_screen.dart require_trailing_commas 14.56,45.62,62.49,62.50,71.63,75.58,75.59,80.62,80.63,85.69,86.71,87.27,87.28,92.71,102.161,105.89,110.46,110.47,110.48,122.75,128.76,130.76,132.71,138.75,138.76,140.72,143.39,143.40,146.24,152.8,152.9,172.40,185.57,185.58,188.78,192.78,193.12,198.42,201.42,214.31,223.39,238.63,239.10,248.68
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\calendar\presentation\screens\event_roster_detail_screen.dart curly_braces_in_flow_control_structures 56.21
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\calendar\presentation\screens\guardian_official_result_screen.dart directives_ordering 3.1,8.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\calendar\presentation\screens\guardian_official_result_screen.dart directives_ordering 4.1,5.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\calendar\presentation\screens\guardian_official_result_screen.dart require_trailing_commas 25.59,31.71,42.57,42.58,53.61,53.62,56.73,59.48,60.10,60.11,69.12,83.53,88.61,90.10,95.102
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\calendar\presentation\screens\race_event_detail_screen.dart require_trailing_commas 6.56
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\calendar\presentation\screens\schedule_calendar_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\calendar\presentation\screens\schedule_calendar_screen.dart require_trailing_commas 158.61,362.46,365.56,377.77,583.64
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\calendar\presentation\screens\schedule_calendar_screen.dart prefer_const_constructors 662.9,1118.33
app/Local variables should be final. Try making the variable final - lib\features\calendar\presentation\screens\schedule_calendar_screen.dart prefer_final_locals 817.5
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\calendar\presentation\widgets\unified_calendar_widgets.dart require_trailing_commas 81.78
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\club_staff\club_staff_operations_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\club_staff\club_staff_operations_screen.dart require_trailing_commas 36.36,62.48,65.63,65.64,66.20,66.21,66.22,75.73,80.68,89.67,89.68,98.67,98.68,99.26,103.59,109.64,109.65,110.29,115.57,121.68,124.77,127.74,135.43,141.70,150.65,150.66,150.67,151.41,151.42,152.37,152.38,152.39,156.67,159.68,160.28,160.29,161.22,161.23,166.75,173.65,191.51,194.76,194.77,209.57,213.78,213.79,214.38,222.77,227.77,227.78,228.34,228.35,229.26,229.27,234.75,241.56,241.57,244.60,244.61,247.58,247.59,251.62,253.61,253.62,256.63,258.67,258.68,261.65,262.26,262.27,263.10,264.8,272.73,272.74,272.75,280.61,281.19,286.53,286.54,286.55,288.58,295.58,302.102,306.50,309.50,310.17,310.18,310.19,316.78,326.102,330.50,333.51,334.17,334.18,334.19,350.17,354.17,354.18,361.77,366.71,401.74,409.42,423.47,432.53,433.23,442.74,446.72,446.73,447.29,452.67,463.72,463.73,464.29,468.69,469.23,480.28,483.22,483.23,483.24,487.46,491.75,491.76,492.13,492.14,492.15,512.19,520.19,520.20
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\club_staff\club_staff_operations_screen.dart curly_braces_in_flow_control_structures 315.7,339.7,400.7,524.7
app/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\club_staff\club_staff_operations_screen.dart deprecated_member_use 436.29,454.29
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\clubs\presentation\club_applications_screen.dart directives_ordering 2.1,11.1,12.1,13.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\club_applications_screen.dart require_trailing_commas 67.42,81.62,84.77,104.76,123.77,142.41,146.66,156.70,158.72,163.54,170.53,171.12,184.69,199.66,207.77,228.58,230.61,240.70,242.72,246.12,257.69,274.45,274.46,291.79,295.12,326.66,328.68,333.8,340.64,358.61,363.77,363.78,374.56,374.57,381.66,391.35,391.36,402.56,402.57
app/Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' - lib\features\clubs\presentation\club_applications_screen.dart unawaited_futures 369.11,397.11
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\clubs\presentation\club_apply_button.dart directives_ordering 2.1,3.1,4.1,5.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\clubs\presentation\club_apply_button.dart directives_ordering 8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\club_apply_button.dart require_trailing_commas 60.59,69.75,74.37,77.8,84.18,112.45,172.10,188.74,188.75,220.70,227.64,236.37,236.38,241.68,245.14,250.37,250.38,265.54,268.73,287.66,308.37,308.38
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\clubs\presentation\club_apply_button.dart curly_braces_in_flow_control_structures 125.27,160.19
app/Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' - lib\features\clubs\presentation\club_apply_button.dart unawaited_futures 179.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\club_create_sheet.dart require_trailing_commas 52.38,130.38,220.58,249.43,253.55,442.51
app/Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' - lib\features\clubs\presentation\club_create_sheet.dart unawaited_futures 111.9
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\clubs\presentation\club_detail_sections.dart directives_ordering 10.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\club_detail_sections.dart require_trailing_commas 47.71,49.12,66.16,85.37,93.37,99.70,101.14,116.39,116.40,124.29,137.58,138.10,146.66,146.67,150.6,217.41,225.77,232.68,241.76,245.51,245.52,250.64,251.18,291.71,293.12,297.66,320.69,328.79,337.79,344.49,344.50,345.20,373.61,382.42,385.39
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\club_edit_sheet.dart require_trailing_commas 113.79,173.67,177.70,181.53,219.66,252.65,268.78,271.10,288.10,298.57,349.70,353.40,362.36,382.69,386.40,391.44,407.72,408.10,415.66,425.79,428.49,429.8,430.6,434.75,446.72,480.48,510.12,517.70,539.60,540.20,546.6,553.30
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\clubs\presentation\club_edit_sheet.dart curly_braces_in_flow_control_structures 123.9
app/Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' - lib\features\clubs\presentation\club_edit_sheet.dart unawaited_futures 189.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\club_profile_detail_screen.dart require_trailing_commas 6.55
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\clubs\presentation\coach_accept_sheet.dart directives_ordering 5.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\coach_accept_sheet.dart require_trailing_commas 58.72,65.66,72.70,94.51,94.52,104.39,104.40,112.68,121.79,127.45,127.46,148.73,154.78,157.79,158.24,180.79,189.43,189.44
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\clubs\presentation\invite_to_club_button.dart directives_ordering 7.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\clubs\presentation\invite_to_club_button.dart require_trailing_commas 54.66,63.22,120.70,120.71,132.74,132.75,164.70,171.64,175.37,175.38,180.68,184.14,189.37,189.38,204.54,207.73,221.75,227.66,248.37,248.38
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\communities\presentation\community_chat_screen.dart curly_braces_in_flow_control_structures 64.21
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\communities\presentation\community_chat_screen.dart require_trailing_commas 84.77,101.42,104.47,166.72,196.47,197.26,204.14,215.62,223.30,227.65,236.68,238.56,239.16,239.17,247.13,249.10,259.47,260.8,260.9,266.70,272.29,293.77,293.78,315.79,320.70,321.54,327.43,327.44,328.22,330.14,330.15,340.77,370.57,373.56,375.22,399.20,407.52
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\communities\presentation\federation_admin_screen.dart directives_ordering 2.1,9.1,10.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\communities\presentation\federation_admin_screen.dart require_trailing_commas 45.76,63.35,63.36,69.54,69.55,104.58,106.47,111.18,119.47,119.48,133.64,139.78,146.59,146.60,155.47,155.48,169.64,176.49,176.50,191.41,199.61,199.62,205.69,205.70,213.64,216.67,221.59,221.60,224.28,229.14
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\communities\presentation\federation_channel_screen.dart directives_ordering 3.1,4.1,5.1,6.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\communities\presentation\federation_channel_screen.dart directives_ordering 10.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\communities\presentation\federation_channel_screen.dart require_trailing_commas 88.60,90.49,101.54,104.53,104.54,108.20,115.78,118.38,161.75,198.71,201.45,201.46,218.33,221.71,222.16,224.12,237.62,242.43,242.44,245.62,246.16,274.68,295.60,299.41,299.42,309.53,322.79,325.49,326.22,330.14,342.77,345.12,347.8,362.71,362.72,368.54,368.55,397.68,406.70,412.14,414.10,471.54,471.55,495.68,510.65,522.45,522.46,552.61,552.62,557.59,557.60,558.32,562.62,592.56,595.75,613.62,616.52,619.10,620.8
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\communities\presentation\federation_channel_screen.dart prefer_const_constructors 236.17,294.15
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\communities\presentation\federation_channel_screen.dart curly_braces_in_flow_control_structures 457.7
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\configuration\presentation\configuration_screen.dart directives_ordering 2.1,10.1,13.1,14.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\configuration\presentation\configuration_screen.dart require_trailing_commas 80.74,87.73,94.78,130.48,138.70,145.72,153.47,154.12,166.69,198.68,213.77,226.77,235.55,235.56,240.68,241.22,244.14,268.63,275.37,275.38,284.69,301.77,313.60,316.41,316.42,323.10,350.25,363.42,366.41,375.23,390.10,399.68,413.41,423.61,431.59,431.60,435.67,435.68,442.55,442.56,443.26,446.18,467.25,485.63,495.66,505.41,511.58,514.39,514.40,520.33,523.10,533.79,537.25,563.56,564.10,580.54,580.55
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\configuration\presentation\season_setup_screen.dart directives_ordering 3.1,4.1,10.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\configuration\presentation\season_setup_screen.dart directives_ordering 5.1,6.1,7.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\configuration\presentation\season_setup_screen.dart require_trailing_commas 219.65,234.64,240.66,249.77
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\courts\presentation\court_detail_screen.dart directives_ordering 5.1,10.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\courts\presentation\court_detail_screen.dart directives_ordering 6.1,7.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\courts\presentation\court_detail_screen.dart require_trailing_commas 51.61,70.34,268.10,326.62,330.61,336.10,467.80
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\courts\presentation\court_detail_screen.dart curly_braces_in_flow_control_structures 352.19,378.19,399.19,495.19,511.19
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\courts\presentation\join_requests_sheet.dart directives_ordering 8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\courts\presentation\join_requests_sheet.dart require_trailing_commas 35.65,41.66,56.43,56.44,66.8,71.20,98.39,98.40,116.62,121.8
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\courts\presentation\venue_overview.dart require_trailing_commas 15.16,29.78,42.64,42.65,42.66,43.14,48.48,58.55,61.59,66.73,66.74,69.14,71.6
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\courts\presentation\venue_overview.dart curly_braces_in_flow_control_structures 62.21,65.21
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\courts\presentation\venues_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\courts\presentation\venues_screen.dart require_trailing_commas 90.31,94.61,94.62,95.8,106.75,118.14,162.46,191.59,193.12,215.8,217.6,258.65,309.65,350.53,357.58,372.72,414.62,414.63,428.70,433.47,433.48,441.47,441.48,446.45,446.46,455.43,455.44,460.43,460.44,462.57,463.16,464.14,465.12,465.13,481.66,481.67,495.70,501.45,501.46,505.45,505.46,514.43,514.44,519.43,519.44,521.57,522.16,523.14,524.12,524.13
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\dashboard\presentation\screens\coach_dashboard_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\dashboard\presentation\screens\coach_dashboard_screen.dart require_trailing_commas 81.51,87.76,89.19,89.20,103.72,103.73,113.69,119.67,125.211,129.56,129.57,130.26,131.24,136.54,152.77,153.18,153.19,154.8,154.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\demo\demo_role.dart require_trailing_commas 314.51
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\demo\demo_role.dart curly_braces_in_flow_control_structures 321.5
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\demo\demo_role_screen.dart directives_ordering 2.1,8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\demo\demo_role_screen.dart require_trailing_commas 45.78,49.18,61.58,70.78,79.49,79.50,86.66,90.77,92.20,98.43,100.39,102.76,104.42,106.79,108.41,118.58,127.79,136.49,147.50,156.72,182.68,185.70,193.58,194.10,247.55,254.67,263.46,267.8,280.44
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\demo\demo_role_screen.dart prefer_const_constructors 192.13,213.62,216.62
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\documents\presentation\screens\document_detail_screen.dart directives_ordering 4.1,5.1,6.1,7.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\documents\presentation\screens\document_detail_screen.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\documents\presentation\screens\document_detail_screen.dart require_trailing_commas 28.53,28.54,40.59,40.60,47.54,55.69,57.69,59.69,60.30,60.31,66.62,68.24,79.47
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\documents\presentation\screens\document_detail_screen.dart curly_braces_in_flow_control_structures 38.21,84.9
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\documents\presentation\screens\document_vault_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\documents\presentation\screens\document_vault_screen.dart require_trailing_commas 54.28,55.8,70.68,70.69
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\equipment\presentation\equipment_tuning_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\equipment\presentation\equipment_tuning_screen.dart require_trailing_commas 107.60,931.80
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\facilities\presentation\facility_management_screen.dart directives_ordering 2.1,11.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\facilities\presentation\facility_management_screen.dart require_trailing_commas 68.72,94.62,103.59,103.60,108.65,108.66,189.72,192.76,206.14,225.41,225.42,226.14,233.62,242.45,242.46,245.62,246.16,290.37,290.38,304.51,304.52,335.63,335.64,342.69,342.70,346.30,351.14,370.45,370.46,391.77,395.12,404.39,404.40,406.10,427.25,445.63,457.74,461.10,471.27,484.42,487.39,495.23,509.54,509.55
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\facilities\presentation\facility_management_screen.dart prefer_const_constructors 232.17
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\facilities\presentation\facility_reservation_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\facilities\presentation\facility_reservation_screen.dart require_trailing_commas 435.80,453.77,458.72,464.70,670.73,675.66,682.25,682.26,695.52,700.18
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\facilities\presentation\facility_reservation_screen.dart curly_braces_in_flow_control_structures 441.23
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\federation\presentation\federation_center_screen.dart require_trailing_commas 1127.60,1187.60,1207.54,1207.55,1218.59,1223.64,1228.59,1263.60,1269.68,1274.69,1286.63,1286.64,1293.63,1297.78,1303.77,1320.62,1325.76,1327.70,1332.74,1335.63,1347.67,1350.57,1352.77,1359.72,1359.73,1462.8,1466.8,1490.63,1508.48,1542.61,1544.36,1571.79,1583.73,1591.74,1591.75,1603.73,1619.28,1651.79,1659.70,1659.71,1670.79,1687.71,1708.67,1735.77,1748.69,1774.75
app/Use interpolation to compose strings and values. Try using string interpolation to build the composite string - lib\features\federation\presentation\federation_center_screen.dart prefer_interpolation_to_compose_strings 1330.51
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\financial_management\presentation\campaigns_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\financial_management\presentation\campaigns_screen.dart require_trailing_commas 89.76,95.57,111.66,124.65,135.68,156.65,194.62,197.72,202.77,212.74,217.71,217.72,244.62,249.55,254.77,264.76,269.71,269.72,285.62,287.72,294.72,297.73,300.78,309.59,312.74,340.66,345.61,479.57,482.64,487.53,494.77,517.59,523.56,527.51,527.52,554.58,581.49,584.77,616.76,639.52,674.77,677.52,714.75,722.60,751.82,761.60,805.53,823.69,823.70,829.75,834.73,842.61
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\financial_management\presentation\finance_screen.dart directives_ordering 2.1,9.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\financial_management\presentation\finance_screen.dart directives_ordering 5.1,6.1,7.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\financial_management\presentation\finance_screen.dart require_trailing_commas 65.45,66.33,70.45,71.70,72.8,84.79,85.59,94.55,97.70,111.28,154.58,154.59,164.51,165.10,166.8,219.49,220.26,333.16,403.9,403.10,404.8,555.14,590.20,604.45,608.16,675.47,772.14,779.14,866.12,989.57,989.58,1088.14,1115.22,1171.30,1358.72
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\financial_management\presentation\finance_tasks_screen.dart directives_ordering 2.1
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\financial_management\presentation\finance_tasks_screen.dart curly_braces_in_flow_control_structures 97.31
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\financial_management\presentation\my_fees_screen.dart directives_ordering 2.1,3.1,13.1,14.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\financial_management\presentation\my_fees_screen.dart require_trailing_commas 60.14,122.41,122.42,126.79,129.68,138.65,139.8,163.23,174.70,183.72,199.14,200.12,216.47,216.48,235.79,239.14,265.63,272.66,284.77,284.78,296.72,300.45,300.46,301.18,309.66,311.10,321.37,321.38,324.10,351.68,364.39,395.49,395.50,399.14,438.56,447.47,447.48,463.77,466.12,468.8,484.35,484.36,490.54,490.55
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\financial_management\presentation\quick_expense_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\home\presentation\screens\guardian_home_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\home\presentation\screens\guardian_home_screen.dart require_trailing_commas 59.51
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\home\presentation\screens\home_command_center_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\home\presentation\screens\home_command_center_screen.dart require_trailing_commas 67.55,84.46,102.54,104.22,117.78,117.79,118.40,149.45,153.48,157.43,161.43,165.56,166.20,185.39,185.40,186.12,196.79,216.42,223.54,237.8,250.69,250.70,257.54,259.57,264.62,267.54,268.8
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\home\presentation\screens\home_command_center_screen.dart prefer_const_constructors 266.9
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\home\presentation\screens\member_home_screen.dart directives_ordering 2.1,10.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\home\presentation\screens\member_home_screen.dart require_trailing_commas 57.49,65.41,72.78,78.53,78.54,83.20,88.46,110.69,112.66,114.61,119.50,122.41,123.20,145.22,159.78,160.40,193.39,193.40,199.58,199.59,216.56,218.39,226.68,229.70,234.56,235.10,244.79,279.50,286.48,287.14,292.76,341.72,345.69,346.18,352.10,367.42,374.54,388.8,414.46,421.58,429.67,431.12,445.75,452.79,470.42,483.66,485.12,490.64
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\home\presentation\screens\member_home_screen.dart prefer_const_constructors 233.11
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\home\presentation\screens\public_landing_screen.dart directives_ordering 2.1,9.1,10.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\home\presentation\screens\public_landing_screen.dart require_trailing_commas 63.18,67.44,82.85,84.66,89.54,91.66,93.65,103.60,116.53,128.53,142.53,145.78,157.72
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\live_match\presentation\league_standings_view.dart require_trailing_commas 13.16,28.43,35.40,40.50,43.54,46.46,51.51,54.67,59.57,59.58,80.25,82.23,90.46,104.66,104.67,106.39,110.78,110.79,116.64,116.65,117.38,117.39,117.40,125.33,128.61,128.62,128.63,133.64,142.65,152.74,152.75,161.75,161.76,161.77,161.78,161.79,162.33,162.34,162.35,163.32,164.23,165.22,167.6,184.61,187.49,198.21,198.22,199.15,199.16,199.17,219.43,224.64,231.49,233.42,250.62,250.63,251.21,252.63,256.56,258.67,259.16,260.10
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\live_match\presentation\league_standings_view.dart curly_braces_in_flow_control_structures 27.7,178.7,218.7,230.13
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\live_match\presentation\live_match_detail_screen.dart directives_ordering 2.1,9.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\live_match\presentation\live_match_detail_screen.dart require_trailing_commas 39.53,39.54,46.75,47.75,47.76,52.63,52.64,65.75,67.72,69.76,72.45,72.46,75.42,80.77,87.79,88.79,91.58,96.60,99.71,102.72,107.71,118.73,124.55,124.56,127.77,131.65,131.66,133.78,133.79,143.65,143.66,148.47,152.49,156.77,162.72,169.76,174.74,174.75,174.76,176.75,178.44,182.71,185.60,186.29,186.30,186.31,188.18,192.51,230.56,242.53,242.54,244.50,248.53,270.74,280.59,280.60,286.59,286.60,289.70,333.56,337.52,338.16,338.17,339.10,339.11
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\live_match\presentation\live_match_detail_screen.dart curly_braces_in_flow_control_structures 50.23
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\live_match\presentation\live_match_hub_screen.dart directives_ordering 2.1,9.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\live_match\presentation\live_match_hub_screen.dart require_trailing_commas 42.53,42.54,46.79,53.25,55.66,55.67,68.27,75.71,81.67,81.68,82.26,82.27,82.28,86.58,91.77,92.79,95.69,101.76,101.77,101.78,111.72,123.61,131.67,131.68,132.47,136.47,136.48,136.49,138.30,139.16,139.17
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\live_match\presentation\live_match_widgets.dart require_trailing_commas 66.63,70.58,70.59,74.63,74.64,74.65,79.63,86.58,86.59,89.130,89.131,93.70,95.30,105.64,111.76,111.77,112.32,112.33,119.70,119.71,124.66,127.66,128.24,128.25,129.14,129.15,138.24,208.60,212.73,212.74,218.42,219.10,225.8,233.43,233.44,233.45,239.80,245.38,249.50,255.48,258.48,259.12,262.5,262.6,285.53,286.10,286.11
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\live_match\presentation\live_match_widgets.dart curly_braces_in_flow_control_structures 163.7,180.7,271.7
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\live_match\presentation\match_follow_button.dart curly_braces_in_flow_control_structures 33.7,107.9,109.72,115.72,123.9,139.9,154.7
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\live_match\presentation\match_follow_button.dart prefer_const_constructors 49.15,68.21
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\live_match\presentation\match_follow_button.dart require_trailing_commas 52.71,57.56,71.63,76.62,83.48,83.49,88.68,91.52,94.50,97.59,98.10,98.11,126.58,126.59,126.60,135.105,135.106,135.107,159.52,159.53
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\marketplace\presentation\create_listing_screen.dart directives_ordering 3.1,4.1,5.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\marketplace\presentation\create_listing_screen.dart directives_ordering 7.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\marketplace\presentation\create_listing_screen.dart require_trailing_commas 59.5,83.77,93.22,98.22,104.33,111.55,118.76,125.33,147.14,167.65,178.70,180.10,204.8,205.6,246.50,263.65,266.54,269.68,276.67,291.71,302.75,302.76,338.68
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\marketplace\presentation\create_listing_screen.dart curly_braces_in_flow_control_structures 298.7
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\marketplace\presentation\listing_detail_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\marketplace\presentation\listing_detail_screen.dart directives_ordering 3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\marketplace\presentation\listing_detail_screen.dart require_trailing_commas 116.43,179.79,182.66,222.55,229.39,243.45,244.6,249.42,296.77,308.77
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\marketplace\presentation\marketplace_screen.dart directives_ordering 2.1,3.1,9.1,11.1
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\marketplace\presentation\marketplace_screen.dart prefer_const_constructors 46.19
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\marketplace\presentation\marketplace_screen.dart require_trailing_commas 48.79,49.8,64.79,74.75,75.31,167.63,173.55,174.10,183.63,189.55,190.10,216.18,225.18,235.18,246.18,255.18,287.79,299.14,367.53,380.57,388.51,389.28,466.47,467.24,476.65,516.72,519.58
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\marketplace\presentation\store_application_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\marketplace\presentation\store_application_screen.dart require_trailing_commas 84.29,97.79,129.64,130.10,137.8,143.25,159.65,162.54,165.68,175.36,175.37,192.42,192.43,197.69
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\medical_center\domain\medical_center.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\medical_center\presentation\medical_center_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\medical_center\presentation\medical_center_screen.dart require_trailing_commas 33.62,43.89,48.60,50.67,59.77,59.78,61.23,61.24,66.8,66.9
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\coach_discovery_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\coach_discovery_screen.dart require_trailing_commas 68.45,69.74,70.8,100.51
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\discover_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\discover_screen.dart require_trailing_commas 56.8,82.72,93.60,121.76,275.78,368.72,374.18,384.43,384.44,392.58,393.10
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\network\presentation\discover_screen.dart prefer_const_constructors 120.31
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\equipment_listing_sheet.dart directives_ordering 10.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\equipment_listing_sheet.dart require_trailing_commas 77.75,162.68,169.68,178.78,211.47,211.48,217.12,240.68,244.49,244.50,245.22,247.64,254.39,254.40,273.71,275.79,278.10
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\explore_screen.dart require_trailing_commas 34.57,37.58,40.54,43.63,71.78,84.63,125.62,127.56,129.49,131.62,134.55,137.47,184.72,187.59,192.14,222.68,225.12,284.70,360.46,362.61,392.5,431.14,439.64,453.10,456.8,505.76,511.20,517.60,523.12,567.62,570.10,599.72,602.59,607.14,626.62,691.75,721.62,726.47,727.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\guest_explore_screen.dart directives_ordering 3.1,7.1,13.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\network\presentation\guest_explore_screen.dart directives_ordering 4.1,5.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\guest_explore_screen.dart require_trailing_commas 34.49,82.59,85.23,85.24,98.56
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\listings_screen.dart directives_ordering 2.1,9.1,12.1,14.1,15.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\listings_screen.dart require_trailing_commas 58.8,116.14,141.52,145.39,145.40,161.76,161.77,170.66,170.67,170.68,215.68,221.70,224.14,226.10,282.73,285.47,285.48,298.14,303.70,303.71,309.71,311.14,316.41,316.42,322.63,330.43,330.44,331.16,348.66,369.72,374.78,379.78,394.55,415.63,424.69,429.43,429.44,434.70,440.71,443.71,450.43,450.44,466.77,470.47,470.48,489.78,515.71,515.72,528.54,528.55,553.37,553.38,565.51,565.52,565.53,571.14,573.10,588.23,600.70,605.49,612.43,612.44,618.41,621.40,623.8,634.68,648.54,648.55,687.63,700.31,702.66,706.72,709.10,726.71,726.72,735.32,777.69,777.70
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\organizations_screen.dart directives_ordering 2.1,3.1,10.1,12.1,13.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\organizations_screen.dart require_trailing_commas 52.35,53.12,115.14,146.59,156.68,168.43,168.44,171.70,179.41,182.58,183.10,213.39,213.40,232.49,232.50,236.14,260.49,260.50,281.49,281.50,285.16,287.12,289.8,303.43,303.44,303.45,314.49,314.50,316.18,327.51,327.52,333.77,347.53,347.54,353.79,355.22,357.16,359.6,375.43,375.44,375.45,388.53,388.54,391.26,398.57,410.78,415.60,432.55,432.56,439.78,441.26,444.20,448.6,503.72,503.73,509.54,509.55
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\network\presentation\organizations_screen.dart prefer_const_constructors 176.13
app/The import of 'dart:ui' is unnecessary because all of the used elements are also provided by the import of 'package:flutter/material.dart'. Try removing the import directive - lib\features\network\presentation\swan_card_sheet.dart unnecessary_import 1.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\network\presentation\swan_card_sheet.dart directives_ordering 12.1,13.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\network\presentation\swan_card_sheet.dart require_trailing_commas 89.75,89.76,92.43,92.44,93.16,103.35,106.8,122.65,154.57,161.49,161.50,165.14,197.39,197.40,198.12,204.62,212.77,212.78,222.73,225.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\onboarding\presentation\onboarding_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\onboarding\presentation\onboarding_screen.dart require_trailing_commas 142.79,172.66,185.78,224.69,227.76
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\onboarding\presentation\setup_wizard_screen.dart directives_ordering 2.1
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\onboarding\presentation\setup_wizard_screen.dart curly_braces_in_flow_control_structures 80.7
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\onboarding\presentation\setup_wizard_screen.dart require_trailing_commas 846.44,1035.51
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\performance_analytics\domain\performance_analytics.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\performance_analytics\presentation\athlete_performance_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\performance_analytics\presentation\performance_analytics_screen.dart directives_ordering 2.1,5.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\performance_analytics\presentation\performance_workflow_editors.dart directives_ordering 3.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\performance_analytics\presentation\performance_workflow_editors.dart directives_ordering 6.1,7.1,8.1
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\performance_analytics\presentation\performance_workflow_editors.dart prefer_const_constructors 154.15,154.29,164.18,178.18
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\performance_analytics\presentation\performance_workflow_screens.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\performance_analytics\presentation\readiness_rpe_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\performance_analytics\presentation\readiness_rpe_screen.dart require_trailing_commas 135.60,397.75,594.79
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\referee\referee_duty_list_screen.dart require_trailing_commas 33.61,39.65,39.66,43.54,49.54,50.21,50.22,50.23,50.24,64.25,84.56,88.72,96.78,107.63,107.64,128.66,130.75,133.76,136.71,139.77,154.70,159.71,160.43,160.44,165.71,170.74,170.75,174.78,175.36,175.37,176.30,176.31,177.20,177.21,178.9,178.10,178.11
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\referee\referee_duty_list_screen.dart curly_braces_in_flow_control_structures 47.31,105.23
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\referee\referee_lineup_approval_screen.dart require_trailing_commas 31.98,40.9,55.46,60.54,85.60,94.59,94.60,100.74,102.71,103.22,108.69,108.70,117.78,117.79,121.79,150.72,154.79,157.63,162.72,162.73,169.64,171.72,175.66,175.67,175.68,176.47,176.48,176.49,184.76,188.76,192.77,195.73,196.47,203.61,203.62,204.42,204.43,205.36,205.37,214.78,214.79,223.56,226.66,227.26,228.24,228.25,229.13,229.14,229.15,229.16
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\referee\referee_lineup_approval_screen.dart curly_braces_in_flow_control_structures 59.9
app/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\referee\referee_lineup_approval_screen.dart deprecated_member_use 178.47
app/'of' is deprecated and shouldn't be used. Use TickerMode.valuesOf to get both enabled and forceFrames. This feature was deprecated after v3.35.0-0.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\referee\referee_live_cockpit_screen.dart deprecated_member_use 24.33
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\referee\referee_live_cockpit_screen.dart require_trailing_commas 38.19,54.5,58.65,81.63,91.74,93.74,94.29,99.35,105.77,111.72,111.73,112.29,113.70,119.60,125.74,125.75,126.31,127.73,135.78,137.78,140.63,143.63,144.31,145.74,146.24,146.25,150.56,156.73,157.23,157.24,157.25,158.14,158.15,164.43,188.79,192.57,208.56,211.61,215.67,218.63,223.66,224.26,224.27,238.61,239.52,243.53,243.54,244.32,255.78,262.78,274.62,274.63,281.78,288.77,295.69,301.76,303.63,314.75,314.76,315.30,318.64,322.65,332.72,332.73,332.74,332.75,333.24,334.18,334.19,334.20
app/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\referee\referee_live_cockpit_screen.dart deprecated_member_use 86.29,101.29,116.31,130.31
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\referee\referee_live_cockpit_screen.dart curly_braces_in_flow_control_structures 160.7,191.21,236.35,242.35
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\referee\referee_match_report_screen.dart require_trailing_commas 33.5,39.66,39.67,41.53,60.79,64.57,76.60,79.70,82.70,85.64,86.30,86.31,92.60,105.77,106.64,119.61,120.52,125.53,125.54,126.32,133.74,133.75,144.51,147.64,148.24,149.18,149.19,149.20
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\referee\referee_match_report_screen.dart curly_braces_in_flow_control_structures 63.21,124.35
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\referee\referee_widgets.dart directives_ordering 2.1,10.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\referee\referee_widgets.dart require_trailing_commas 20.49,20.50,34.72,34.73,34.74,40.61,64.61,65.19,73.39,84.65,84.66,87.70,95.40,108.55,108.56,109.9,109.10,113.79,114.7,114.8,114.9,160.69,182.51,186.62,194.74,194.75,195.9,195.10,195.11,195.12
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\referee\referee_widgets.dart curly_braces_in_flow_control_structures 46.7,50.9,169.7
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\reports\presentation\screens\development_report_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\reports\presentation\screens\report_detail_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\reports\presentation\screens\report_detail_screen.dart require_trailing_commas 34.69
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\reports\presentation\screens\reports_screen.dart directives_ordering 2.1,10.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\reports\presentation\screens\reports_screen.dart require_trailing_commas 90.63,90.64,107.79,127.78,131.43,131.44,135.8,159.43,159.44,172.10,180.48,181.10,182.8,193.39,193.40,197.39,197.40,225.43,225.44,233.37,233.38,234.10,253.71,255.72,268.69,276.39,276.40,277.12,279.6
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\saha_operations\presentation\saha_operations_screen.dart directives_ordering 3.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\saha_operations\presentation\saha_operations_screen.dart directives_ordering 4.1,5.1,6.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\saha_operations\presentation\saha_operations_screen.dart directives_ordering 7.1
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\saha_operations\presentation\saha_operations_screen.dart curly_braces_in_flow_control_structures 66.19
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\settings\presentation\screens\admin_user_detail_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\settings\presentation\screens\admin_user_detail_screen.dart require_trailing_commas 26.59,30.61,40.67,81.8
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\settings\presentation\screens\club_settings_screen.dart directives_ordering 4.1,5.1,6.1,7.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\settings\presentation\screens\club_settings_screen.dart directives_ordering 9.1,12.1,16.1,18.1,20.1,21.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\settings\presentation\screens\club_settings_screen.dart require_trailing_commas 84.78,86.78,106.43,140.26,142.19,158.19,168.49,174.58,176.78,182.74,186.36,243.8,243.9,247.55
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\settings\presentation\screens\club_settings_screen.dart curly_braces_in_flow_control_structures 145.23,161.23,272.9,275.9
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\settings\presentation\screens\club_settings_screen.dart prefer_const_constructors 349.38,357.38
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\settings\presentation\screens\club_training_sports_sheet.dart require_trailing_commas 41.72,44.65,44.66,67.69,72.52,78.59,79.50,86.78,86.79,95.65,107.35,108.17,108.18,110.14,121.64,122.12,123.10,123.11
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\comments_sheet.dart directives_ordering 9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\comments_sheet.dart require_trailing_commas 232.57,240.16,326.24,332.56,334.22,354.77,357.56,382.18,383.16,535.60,542.56,549.20,575.60,579.55,579.56
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\social\presentation\connections_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\connections_screen.dart directives_ordering 4.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\connections_screen.dart require_trailing_commas 100.71,135.60,158.77,171.56,175.53,175.54,211.66,236.74,320.50,365.54
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\edit_profile_sheet.dart require_trailing_commas 141.78
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\social\presentation\feed_screen.dart directives_ordering 3.1,4.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\social\presentation\feed_screen.dart directives_ordering 5.1,6.1,7.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\feed_screen.dart directives_ordering 9.1,16.1,17.1,18.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\feed_screen.dart require_trailing_commas 57.10,72.64,80.13,80.15,81.41,88.67,90.7,90.8,134.59,272.10,284.8
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\social\presentation\messages_screen.dart directives_ordering 3.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\social\presentation\messages_screen.dart directives_ordering 4.1,5.1,6.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\messages_screen.dart directives_ordering 8.1,14.1,16.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\messages_screen.dart require_trailing_commas 116.7,307.74,325.10,326.8,362.8,379.51,398.46,423.48,429.73,486.53,528.24,554.62,556.61,820.64,881.43,907.16,909.12,914.46,960.8,960.9,1010.71,1027.47,1028.24,1049.63
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\notifications_screen.dart require_trailing_commas 110.38,114.34,115.8,157.65,171.60,177.70,188.29,195.75,210.61,213.63,213.64,244.70,244.71,248.73,248.74,255.65,262.51,262.52,268.65,271.67,275.70,276.12,278.8,367.12,392.10,455.63,505.61,557.51,587.79,589.68,638.74,648.69,654.67,663.10,675.49,675.50,680.51,680.52,692.10,694.8,698.52,698.53,735.73,735.74,736.14,745.27,761.76,777.47,777.48,784.8,792.57,798.54,798.55,805.41,805.42,805.43,806.10
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\social\presentation\notifications_screen.dart curly_braces_in_flow_control_structures 247.9
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\social\presentation\notifications_screen.dart prefer_const_constructors 674.22,679.22,776.20
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\post_composer_sheet.dart directives_ordering 9.1
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\social\presentation\privacy_screen.dart directives_ordering 3.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\social\presentation\privacy_screen.dart directives_ordering 5.1,6.1,7.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\privacy_screen.dart directives_ordering 9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\privacy_screen.dart require_trailing_commas 39.74,46.65,55.73,65.86,68.73,72.70,75.92,75.93,75.94,79.68,79.69,79.70,80.37,80.38,80.39,85.53,90.77,95.52,96.26,96.27,96.28,96.29,97.51,127.77,178.79,184.39,184.40,207.74,276.7,276.8,307.54
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\social\presentation\privacy_screen.dart curly_braces_in_flow_control_structures 71.55,273.7
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\rss_admin_screen.dart directives_ordering 2.1,10.1,11.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\rss_admin_screen.dart require_trailing_commas 56.60,58.49,72.20,91.51,99.77,101.24,119.42,156.76,166.66,170.68,187.56,189.8,196.72,226.61,232.39,232.40,238.39,238.40
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\social\presentation\rss_admin_screen.dart prefer_const_constructors 186.18
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\saved_posts_screen.dart directives_ordering 2.1,5.1
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\social\presentation\saved_posts_screen.dart directives_ordering 3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\saved_posts_screen.dart require_trailing_commas 54.65,63.69,85.72,112.71,123.55,127.62,133.76,151.66,164.55,173.60,178.55,206.58,267.66,292.74,337.78,337.79,393.57,461.54,486.46,578.72,578.73,626.74,631.50,643.69,648.50,657.69,664.60,664.61,666.66
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\social\presentation\search_screen.dart directives_ordering 5.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\social\presentation\search_screen.dart directives_ordering 7.1,8.1,9.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\search_screen.dart directives_ordering 11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\search_screen.dart require_trailing_commas 163.51,192.71,225.61,316.47,317.24,322.57,335.51,366.67,404.55,478.56,509.65,522.75,522.76,538.45,630.47
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\social\presentation\search_screen.dart prefer_const_constructors 184.41
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\athletic_highlights.dart require_trailing_commas 21.27,28.33,35.68,35.69,39.37,44.33,63.54,76.23,76.24,91.39,95.74,95.75,96.16,98.10,101.48,102.8
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\social\presentation\widgets\athletic_highlights.dart curly_braces_in_flow_control_structures 29.26
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\feed_entry.dart require_trailing_commas 147.65,150.67,153.56,157.78,157.79,158.14,213.73,216.75,219.77,323.78,549.53
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\follow_suggestions.dart directives_ordering 8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\follow_suggestions.dart require_trailing_commas 46.64,56.64,57.28,58.20,61.8,81.46,108.64,117.72,157.64,218.32,224.51,229.66,233.65,234.14,242.61,244.16,245.10,280.72,284.18,289.72,309.41,309.42,312.10
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\platform_notice.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\platform_notice.dart require_trailing_commas 35.67,44.74,47.56,48.20,48.21,52.69,53.14,53.15,53.16,59.63,75.66,79.54,83.54,88.63,88.64,89.22,89.23,89.24,89.25,89.26
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\post_card.dart directives_ordering 9.1,10.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\post_card.dart require_trailing_commas 126.67,161.63,168.10,174.25,180.61,193.63,199.73,199.74,206.39,206.40,212.77,226.49,226.50,232.49,232.50,265.63,280.39,280.40,286.77,303.49,303.50,309.49,309.50,324.63,328.73,328.74,335.39,335.40,341.77,356.49,356.50,362.49,362.50,423.77,429.26,437.44,446.73,453.47,453.48,471.16,485.70,487.77,497.70,517.80,521.57,521.58,526.77,540.58,544.58,562.73,710.14,710.15
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\social\presentation\widgets\post_card.dart prefer_const_constructors 225.22,244.27,244.45,302.22,355.22
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\profile_sections.dart directives_ordering 8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\profile_sections.dart require_trailing_commas 61.71,65.52,76.74,83.76,96.75,98.16,104.46,107.51,113.79,118.53,118.54,119.24,121.20,156.37,156.38,157.10,176.55,182.72,192.75,194.18,196.14,199.64
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\report_sheet.dart directives_ordering 7.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\report_sheet.dart require_trailing_commas 56.35,56.36,65.74,65.75,98.72,107.66,129.69,132.72,133.20,151.56,154.75,168.77,176.43,176.44
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\social_widgets.dart directives_ordering 5.1,6.1
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\social\presentation\widgets\social_widgets.dart prefer_const_constructors 174.23,194.53,195.32
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\social_widgets.dart require_trailing_commas 175.68,179.49,179.50,196.70
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\social\presentation\widgets\stitch_feed_widgets.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\social\presentation\widgets\stitch_feed_widgets.dart require_trailing_commas 20.47,49.58,49.59,49.60,54.60,54.61,58.49,60.10,60.11,72.42,76.48,79.78,86.70
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\support\presentation\help_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\support\presentation\help_screen.dart require_trailing_commas 87.14,141.68,163.49,163.50,167.16,211.70,219.36,220.14,226.60,231.77,239.77,242.52,243.22,249.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\support\presentation\support_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\support\presentation\support_screen.dart require_trailing_commas 36.69,37.8,272.51
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\swan_identity\presentation\swan_identity_screens.dart require_trailing_commas 30.60,44.113,49.71,57.72,57.73,61.76,64.52,64.53,67.59,72.73,87.54,87.55,93.16,95.8,112.17,112.18,116.49,117.17,118.16,136.63,137.52,143.74,144.11,144.12,155.77,155.78,156.11,156.12,160.55,161.11,164.54,165.10,165.11,184.67,186.69,187.11,192.12,213.55,218.25,218.38,218.39,219.17,219.18,219.19,231.108,239.135,243.73,243.74,243.75,244.17,244.18,244.19,263.37,264.55,265.17,265.18,265.19,283.55,287.61,290.71,290.72,290.73,291.17,291.18,291.19,311.77,311.78,318.61,321.63,323.72,329.21,329.22,329.23,330.12,330.13,363.93,395.77,395.78,396.71,403.71,406.85,410.73,414.77,415.29,415.30,424.70,426.72,433.76,435.74,439.78,441.75,442.40,443.33,443.34,443.35,444.29,444.30,444.31,445.13,445.14,445.15,445.16,454.71,491.154,495.77,497.79,502.61,502.62,507.58,508.15,508.16,509.14,509.15,522.50,523.66,532.79
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\swan_identity\presentation\swan_identity_screens.dart prefer_const_constructors 43.19
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\swan_identity\presentation\swan_identity_screens.dart curly_braces_in_flow_control_structures 121.9,304.15,306.15,309.15,352.7,479.7
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\teams\presentation\screens\team_roster_directory_screen.dart directives_ordering 2.1,3.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\teams\presentation\screens\team_roster_directory_screen.dart require_trailing_commas 43.60,44.8,74.74
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\teams\presentation\screens\team_roster_screen.dart directives_ordering 2.1,5.1,10.1,17.1,18.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\teams\presentation\screens\team_roster_screen.dart require_trailing_commas 137.59,146.17,146.18,146.19,147.12,147.13,199.20,217.44,227.52,227.53,228.8,228.9,244.61,303.54,320.66,366.25,373.48,373.49,379.56,382.75,396.74,398.22,400.12,413.46,430.59,487.78,506.78,521.72,601.78,603.64,614.43,615.20,637.77,666.70,668.56,680.70,684.56
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\teams\presentation\screens\team_roster_screen.dart curly_braces_in_flow_control_structures 395.27
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\teams\presentation\widgets\official_team_rosters.dart curly_braces_in_flow_control_structures 15.7,111.37,126.39,139.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\teams\presentation\widgets\official_team_rosters.dart require_trailing_commas 21.76,29.67,33.61,37.64,42.65,43.12,48.69,76.39,78.73,90.39,96.62,96.63,99.22,99.23,103.54,120.75,122.76,133.77,133.78,135.20,135.21,140.70,140.71
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\test_center\local_test_center_root.dart directives_ordering 7.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\test_center\local_test_center_root.dart require_trailing_commas 15.66
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\test_center\local_test_center_root.dart curly_braces_in_flow_control_structures 35.9
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\test_center\test_center_screen.dart directives_ordering 2.1
app/Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' - lib\features\test_center\test_center_screen.dart prefer_const_declarations 83.7
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\test_center\test_center_screen.dart curly_braces_in_flow_control_structures 90.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\test_center\test_center_screen.dart require_trailing_commas 107.46,107.47,107.48,121.47,124.42,128.67,144.47,144.48,147.24,147.25,154.48,155.8,163.60,179.59,179.60,181.77,182.20,182.21,182.22,182.23,184.6
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\training\presentation\my_training_screen.dart directives_ordering 2.1,8.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\training\presentation\my_training_screen.dart directives_ordering 4.1,5.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\my_training_screen.dart require_trailing_commas 46.66,73.58,73.59,79.63,83.62,83.63,85.28,111.49,118.42,123.10,143.8,173.12,177.44,191.46,219.69,237.60,238.20,245.56,249.12,262.34,275.43,301.20,307.12
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\training\presentation\my_training_screen.dart curly_braces_in_flow_control_structures 151.27,182.35
app/Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited' - lib\features\training\presentation\my_training_screen.dart unawaited_futures 155.5
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\training\presentation\protocol_list_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\training\presentation\protocol_list_screen.dart directives_ordering 3.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\protocol_list_screen.dart require_trailing_commas 108.57,114.52,266.45,271.62,297.76,335.78,393.58
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\training\presentation\protocol_list_screen.dart curly_braces_in_flow_control_structures 114.55,117.25
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\training\presentation\session_result_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\session_result_screen.dart require_trailing_commas 53.64,62.68,73.61,91.71,94.74,97.27,110.69,122.52,128.41,130.12,138.14,164.10,177.44,180.44,186.29,190.8,215.12,226.12,250.60,258.14,267.10,274.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\training\presentation\session_screen.dart directives_ordering 2.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\session_screen.dart require_trailing_commas 45.98,45.99,64.44,65.12,97.58,148.56,177.64,181.53,184.18,225.79,226.10,249.79,253.29,255.10,268.66,268.67,284.65,284.66,289.10,290.8,314.48,319.10,337.70,341.77,343.10,347.33,360.10,363.79,390.10,393.79,428.56,431.66,466.54,504.53,527.51,529.10,564.10,603.45,617.48,628.10,638.10,676.8,682.72,703.46,705.10,707.6
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\archery_target.dart require_trailing_commas 48.59,53.45,90.45,116.53,173.72,185.72,197.72,209.72,234.53,236.53
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\branch_drill_pad.dart require_trailing_commas 41.6,354.40,431.52,455.37,456.19,480.77,481.55,515.58
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\drill_result_card.dart require_trailing_commas 56.9,61.9,66.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\phase_timer.dart require_trailing_commas 114.71,115.12,117.50,118.10,149.72,149.73,159.8
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\training\presentation\widgets\phase_timer.dart curly_braces_in_flow_control_structures 148.27
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\score_pad.dart require_trailing_commas 91.51,105.51,148.14,154.52,156.10,201.8,240.77,247.71
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\smart_sport_scope_bar.dart require_trailing_commas 21.49,27.50,28.12,35.78,45.73,51.42,54.67,56.20,57.12,69.50,70.7,75.49,85.65,86.49,87.8
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\widgets\structured_metric_pad.dart require_trailing_commas 16.16,25.16,34.16,44.16,66.11,72.11,78.11,96.5,100.51,130.64,135.46,140.58,180.42,190.31,191.13,191.14,201.48,213.29,217.69,219.10
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\training\presentation\widgets\structured_metric_pad.dart curly_braces_in_flow_control_structures 152.9
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\training\presentation\workout_builder_screen.dart directives_ordering 4.1,5.1,6.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\training\presentation\workout_builder_screen.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\training\presentation\workout_builder_screen.dart require_trailing_commas 87.76,107.58,110.41,117.71,117.72,123.69,134.75,136.76,140.66,141.35,161.64,165.71,166.33,172.43,176.62,180.75,181.31,184.70,189.59,193.63,196.67,199.64,203.71,219.73,234.34,242.34,253.53,253.54,254.26,254.27,256.18,257.12
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\training\presentation\workout_builder_screen.dart curly_braces_in_flow_control_structures 147.47
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\turf\presentation\turf_field_detail_screen.dart directives_ordering 3.1,5.1,10.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\turf\presentation\turf_field_detail_screen.dart directives_ordering 6.1,7.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\turf\presentation\turf_field_detail_screen.dart require_trailing_commas 50.75,83.36,91.78,95.59,109.59,115.59,119.22,144.22,260.62,264.61,271.10,314.67,334.12
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\turf\presentation\turf_field_detail_screen.dart curly_braces_in_flow_control_structures 343.19
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\admin_review_screen.dart directives_ordering 2.1,12.1,13.1,14.1
app/The import of 'package:flutter/services.dart' is unnecessary because all of the used elements are also provided by the import of 'package:flutter/material.dart'. Try removing the import directive - lib\features\verification\presentation\admin_review_screen.dart unnecessary_import 3.8
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\verification\presentation\admin_review_screen.dart require_trailing_commas 96.14,142.43,161.49,161.50,257.72,263.39,436.79,549.68,676.59,687.59,696.69,767.61,767.62,771.65,792.57,971.53,1011.78,1034.78,1183.67,1227.75,1231.70,1234.72
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\verification\presentation\admin_review_screen.dart prefer_const_constructors 843.15
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\admin_review_widgets.dart directives_ordering 8.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\verification\presentation\admin_review_widgets.dart require_trailing_commas 19.66,42.58,50.68,52.70,56.10,66.47,71.73,74.43,74.44,82.48,87.73,89.69,97.47,103.60,105.78,109.10,116.49,126.51,127.33,127.34,133.52,133.53
app/Use interpolation to compose strings and values. Try using string interpolation to build the composite string - lib\features\verification\presentation\admin_review_widgets.dart prefer_interpolation_to_compose_strings 49.22,51.22
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\club_pending_screen.dart directives_ordering 2.1,12.1,13.1
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - lib\features\verification\presentation\club_pending_screen.dart prefer_const_constructors 66.34
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\verification\presentation\club_pending_screen.dart require_trailing_commas 79.54,84.73,112.60,120.39,123.56,134.72,136.49,141.72,170.58,174.51,174.52,194.55,200.73,204.53,204.54,218.55,223.47,223.48,250.73,275.51,287.72,293.10,310.59,333.27,347.38
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\credential_screen.dart directives_ordering 3.1,5.1,6.1,14.1
app/Place 'package:' imports before relative imports. Try sorting the directives - lib\features\verification\presentation\credential_screen.dart directives_ordering 7.1,8.1,9.1,10.1,11.1,12.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\verification\presentation\credential_screen.dart require_trailing_commas 162.43,192.73,202.50,262.76,299.39,303.58,368.53,464.87,464.88,464.89,484.67,486.67,572.35,671.41
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\verification\presentation\credential_screen.dart curly_braces_in_flow_control_structures 453.7,677.7
app/Place 'dart:' imports before other imports. Try sorting the directives - lib\features\verification\presentation\guardian_link_screen.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\guardian_link_screen.dart directives_ordering 4.1
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\verification\presentation\mernis_verification_section.dart curly_braces_in_flow_control_structures 50.43,72.11,79.9
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\verification\presentation\mernis_verification_section.dart require_trailing_commas 73.78,80.75,100.61,103.38,108.44,112.49,119.55,135.60,145.60,147.79,159.46,176.22,182.58,183.16,183.17,197.49,198.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\parent_consent_center_screen.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - lib\features\verification\presentation\phone_verification_section.dart require_trailing_commas 96.79,130.76,130.77,131.14,136.49,145.74,156.69,169.53,169.54,172.54,198.39,198.40,200.8
app/Sort directive sections alphabetically. Try sorting the directives - lib\features\verification\presentation\role_select_screen.dart directives_ordering 2.1,7.1,8.1
app/Dependencies not sorted alphabetically. Try sorting the dependencies alphabetically (A to Z) - pubspec.yaml sort_pub_dependencies 16.3,45.3
app/Place 'dart:' imports before other imports. Try sorting the directives - test\administration_screen_test.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - test\administration_screen_test.dart directives_ordering 4.1
app/Missing a required trailing comma. Try adding a trailing comma - test\administration_screen_test.dart require_trailing_commas 61.28,61.29,62.5,62.35,62.36
app/Sort directive sections alphabetically. Try sorting the directives - test\athlete_detail_navigation_test.dart directives_ordering 10.1
app/Missing a required trailing comma. Try adding a trailing comma - test\athlete_detail_navigation_test.dart require_trailing_commas 20.32,20.33,22.78
app/Sort directive sections alphabetically. Try sorting the directives - test\athlete_detail_screen_test.dart directives_ordering 7.1
app/Missing a required trailing comma. Try adding a trailing comma - test\athlete_detail_screen_test.dart require_trailing_commas 19.78
app/Missing a required trailing comma. Try adding a trailing comma - test\athletic_highlights_test.dart require_trailing_commas 10.27,12.25,14.39,18.78,20.27,25.37,27.37,35.5,47.5,66.83,67.12,67.13
app/Missing a required trailing comma. Try adding a trailing comma - test\back_button_and_deep_link_test.dart require_trailing_commas 46.65
app/Missing a required trailing comma. Try adding a trailing comma - test\chat_order_test.dart require_trailing_commas 40.32,40.33,45.67,45.68,45.69,57.60,59.74,59.75,63.73,63.74
app/Missing a required trailing comma. Try adding a trailing comma - test\club_cockpit_test.dart require_trailing_commas 11.23,16.22,21.22,69.42,69.43,69.44,75.48,99.55,147.37,148.6,153.79,165.51
app/Missing a required trailing comma. Try adding a trailing comma - test\club_discovery_flow_test.dart require_trailing_commas 73.75,76.76,124.78,177.71,225.61
app/Missing a required trailing comma. Try adding a trailing comma - test\club_staff_operations_test.dart require_trailing_commas 17.9,21.46,21.47,21.48,21.49,41.34,42.9,42.10,57.34,58.15,58.16,63.76,63.77,63.78
app/Sort directive sections alphabetically. Try sorting the directives - test\coach_dashboard_screen_test.dart directives_ordering 5.1
app/Missing a required trailing comma. Try adding a trailing comma - test\coach_dashboard_screen_test.dart require_trailing_commas 17.9
app/Sort directive sections alphabetically. Try sorting the directives - test\coach_guardian_results_test.dart directives_ordering 5.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - test\coach_guardian_results_test.dart require_trailing_commas 20.7,41.7,42.5,47.9,55.57,55.58,56.14,56.15,56.16,78.40,79.17,79.18,79.19,87.19,88.17,88.18,93.76,93.77,93.78,97.53,99.52,109.9,112.74,112.75,112.76,126.63,126.64,136.9,139.74,139.75,139.76,157.7,158.5,165.67,166.10,166.11
app/The import of 'package:swansport_branch_engine/swansport_branch_engine.dart' is unnecessary because all of the used elements are also provided by the import of 'package:swansport_data/swansport_data.dart'. Try removing the import directive - test\coach_training_flow_test.dart unnecessary_import 5.8
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\coach_training_flow_test.dart prefer_const_constructors 11.22
app/Missing a required trailing comma. Try adding a trailing comma - test\comments_sheet_visual_test.dart require_trailing_commas 119.61,297.10,323.6
app/Place 'dart:' imports before other imports. Try sorting the directives - test\communication_detail_navigation_test.dart directives_ordering 2.1
app/Sort directive sections alphabetically. Try sorting the directives - test\communication_detail_navigation_test.dart directives_ordering 4.1
app/Missing a required trailing comma. Try adding a trailing comma - test\communication_detail_navigation_test.dart require_trailing_commas 23.28,23.29,24.5,24.35,24.36
app/Missing a required trailing comma. Try adding a trailing comma - test\community_chat_order_test.dart require_trailing_commas 56.6
app/Sort directive sections alphabetically. Try sorting the directives - test\demo_cleanup_regression_test.dart directives_ordering 7.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - test\demo_cleanup_regression_test.dart require_trailing_commas 20.22,36.16,40.60,40.61,40.62,40.63,66.28,67.12,68.54,68.55,82.63,82.64,106.55,106.56,115.55,115.56,128.28,128.29,131.35,131.36,159.79,163.77,163.78,163.79,178.15,200.26
app/Missing a required trailing comma. Try adding a trailing comma - test\development_report_test.dart require_trailing_commas 209.77
app/Missing a required trailing comma. Try adding a trailing comma - test\facility_reservation_lifecycle_test.dart require_trailing_commas 66.28,217.79
app/Missing a required trailing comma. Try adding a trailing comma - test\federation_center_test.dart require_trailing_commas 203.73,479.79,592.91,602.82,606.17,677.92,729.83,738.17,740.77,747.98,754.17
app/Use 'const' for final variables initialized to a constant value. Try replacing 'final' with 'const' - test\federation_center_test.dart prefer_const_declarations 464.7,520.7,562.7
app/Missing a required trailing comma. Try adding a trailing comma - test\fee_plan_status_switch_test.dart require_trailing_commas 27.24,29.33,37.66,37.67,37.68,64.78
app/Sort directive sections alphabetically. Try sorting the directives - test\feed_modernization_test.dart directives_ordering 6.1
app/Missing a required trailing comma. Try adding a trailing comma - test\feed_modernization_test.dart require_trailing_commas 17.5,26.80,47.5,58.3,65.23,67.75,67.76,72.17,74.69,106.25
app/Sort directive sections alphabetically. Try sorting the directives - test\feed_session_startup_test.dart directives_ordering 9.1
app/Missing a required trailing comma. Try adding a trailing comma - test\feed_session_startup_test.dart require_trailing_commas 29.52,29.53,39.44,40.6,50.16
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\feed_session_startup_test.dart prefer_const_constructors 34.13
app/Missing a required trailing comma. Try adding a trailing comma - test\feed_visual_review_test.dart require_trailing_commas 39.77,228.10,241.10
app/Missing a required trailing comma. Try adding a trailing comma - test\find_partner_visual_review_test.dart require_trailing_commas 40.79
app/'anonKey' is deprecated and shouldn't be used. Use publishableKey instead. anonKey will be removed in a future major version. Try replacing the use of the deprecated member with the replacement - test\flutter_test_config.dart deprecated_member_use 18.7
app/Missing a required trailing comma. Try adding a trailing comma - test\general_revision_ui_test.dart require_trailing_commas 23.75,23.76,23.77,23.78,24.46,24.47,24.48,24.49,24.50,44.63,50.55,50.56,50.57,50.58,50.59,50.60,50.61,65.13,69.72,84.76,84.77,85.58,85.59,85.60,85.61,85.62,85.63,96.15
app/Sort directive sections alphabetically. Try sorting the directives - test\guest_identity_gate_test.dart directives_ordering 14.1
app/Missing a required trailing comma. Try adding a trailing comma - test\guest_identity_gate_test.dart require_trailing_commas 18.77,24.30,41.10,65.50,65.51,74.46,74.47,74.48,96.24,98.6,98.7,103.23,118.48,119.16,119.17,119.18,127.67,128.25,141.24,141.25,147.91,148.23,159.25,159.26,173.75,180.10,180.11,180.12,180.13,186.64,200.35,200.36,211.5,219.25
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\guest_identity_gate_test.dart prefer_const_constructors 69.15
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - test\guest_identity_gate_test.dart curly_braces_in_flow_control_structures 116.25
app/Missing a required trailing comma. Try adding a trailing comma - test\identity_customization_test.dart require_trailing_commas 41.50
app/Missing a required trailing comma. Try adding a trailing comma - test\inbox_actions_test.dart require_trailing_commas 32.8,32.9,42.8,42.9,53.8,53.9,67.8,67.9
app/Sort directive sections alphabetically. Try sorting the directives - test\league_standings_test.dart directives_ordering 7.1,9.1
app/Missing a required trailing comma. Try adding a trailing comma - test\league_standings_test.dart require_trailing_commas 24.26,30.66,30.67,30.68,58.65,58.66,58.67,58.68,58.69,58.70,58.71,79.60,79.61,97.77,97.78,97.79,112.6,119.76,119.77,119.78,119.79,146.73,146.74,146.75,148.75,148.76
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\league_standings_test.dart prefer_const_constructors 28.29,29.16,30.19,30.34,51.16,52.19,54.24,55.27,56.32,79.15,95.16,116.16,148.15
app/Sort directive sections alphabetically. Try sorting the directives - test\live_match_test.dart directives_ordering 6.1,7.1,9.1
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\live_match_test.dart prefer_const_constructors 17.9,17.30,27.15,39.15
app/Missing a required trailing comma. Try adding a trailing comma - test\live_match_test.dart require_trailing_commas 17.76,27.60,27.61,39.75,39.76,55.21,64.9,64.56,64.57,64.58,89.50,97.68,97.69,97.70,97.71,97.72,97.73,110.18,112.15,114.79
app/Sort directive sections alphabetically. Try sorting the directives - test\match_following_test.dart directives_ordering 8.1
app/Missing a required trailing comma. Try adding a trailing comma - test\match_following_test.dart require_trailing_commas 12.77,21.42,21.43,48.75,53.59,53.60,53.61,53.62,64.5,64.6,64.7,64.8,64.9,64.10,72.70,72.71,87.70,87.71,106.70,106.71,125.70,125.71
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\match_following_test.dart prefer_const_constructors 16.11,50.16,58.29,59.16
app/Sort directive sections alphabetically. Try sorting the directives - test\mernis_verification_test.dart directives_ordering 8.1
app/Parameter 'client' could be a super parameter. Trying converting 'client' to a super parameter - test\mernis_verification_test.dart use_super_parameters 11.3
app/Missing a required trailing comma. Try adding a trailing comma - test\mernis_verification_test.dart require_trailing_commas 18.33,29.67,34.63,34.64,34.65,34.66,42.23,71.23,78.70,78.71,94.11,95.9,107.61,107.62,107.63,107.64,107.65
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\mernis_verification_test.dart prefer_const_constructors 31.18,32.21,33.25,104.16,105.19,106.23
app/Missing a required trailing comma. Try adding a trailing comma - test\messaging_reliability_test.dart require_trailing_commas 134.10,187.14,215.10,239.10
app/Missing a required trailing comma. Try adding a trailing comma - test\messaging_visual_review_test.dart require_trailing_commas 265.10,280.10
app/Sort directive sections alphabetically. Try sorting the directives - test\mobile_glass_chrome_test.dart directives_ordering 16.1
app/Missing a required trailing comma. Try adding a trailing comma - test\mobile_glass_chrome_test.dart require_trailing_commas 28.29,44.59,45.28,57.52,57.53,62.44,66.44,67.22,75.64,78.10,82.66,100.25,138.9,141.59,148.71,181.6,181.7,184.45,215.16,226.65,227.15,230.34,243.10,278.34,288.6,288.7,301.8,305.61,306.6,306.7,310.68,317.67,337.74,338.28,345.16,346.57,347.10,347.11,351.37,383.59,392.74,392.75,394.78,394.79,402.21,402.22,406.20,407.14,408.12,408.13,416.71
app/Sort directive sections alphabetically. Try sorting the directives - test\mobile_ui_cleanup_test.dart directives_ordering 9.1,16.1
app/Missing a required trailing comma. Try adding a trailing comma - test\mobile_ui_cleanup_test.dart require_trailing_commas 32.43,50.30,51.25,51.26,51.27,89.28,104.29,105.13,105.14,108.8,111.25,123.32,124.13,124.14,125.8,158.43,158.44,159.10,161.55,163.55,186.27,187.13,187.14,188.8,207.32,207.33,208.8,223.44,224.13,224.14,226.8,229.52,247.38,247.39,250.8,252.77
app/Missing a required trailing comma. Try adding a trailing comma - test\module_app_bar_test.dart require_trailing_commas 60.77,63.104,85.53,86.22,93.59,93.60,93.61,93.62,94.60,95.20,95.21,95.22
app/The import of 'package:swansport_branch_engine/swansport_branch_engine.dart' is unnecessary because all of the used elements are also provided by the import of 'package:swansport_data/swansport_data.dart'. Try removing the import directive - test\my_training_context_test.dart unnecessary_import 5.8
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\my_training_context_test.dart prefer_const_constructors 8.41
app/Missing a required trailing comma. Try adding a trailing comma - test\navigation_test.dart require_trailing_commas 28.78,127.77,137.79,142.17,146.17,165.17,169.17
app/Missing a required trailing comma. Try adding a trailing comma - test\notifications_routing_test.dart require_trailing_commas 22.77,27.27,35.8,43.8
app/Missing a required trailing comma. Try adding a trailing comma - test\notifications_visual_review_test.dart require_trailing_commas 46.79
app/Sort directive sections alphabetically. Try sorting the directives - test\official_athlete_cv_test.dart directives_ordering 5.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - test\official_athlete_cv_test.dart require_trailing_commas 18.16,32.41,33.17,33.18,42.65,42.66,49.66,49.67,49.68,49.69,49.70,77.78,87.68,87.69,97.71,97.72,97.73,97.74,97.75,104.74,105.21,107.21
app/Missing a required trailing comma. Try adding a trailing comma - test\open_chat_test.dart require_trailing_commas 23.52,59.45
app/The import of 'package:swansport_branch_engine/swansport_branch_engine.dart' is unnecessary because all of the used elements are also provided by the import of 'package:swansport_data/swansport_data.dart'. Try removing the import directive - test\personal_training_flow_test.dart unnecessary_import 6.8
app/Sort directive sections alphabetically. Try sorting the directives - test\platform_notice_test.dart directives_ordering 5.1,6.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - test\platform_notice_test.dart require_trailing_commas 20.9,20.10,20.11,20.12,36.11,36.13,40.52,40.53,56.66,56.67,56.68,56.69,68.28,68.29,71.11,71.13,75.52,75.53,94.21,95.19,95.21,99.70,99.71,99.72,99.73,105.39,117.21,117.23,121.51,121.52,121.53,121.54
app/Sort directive sections alphabetically. Try sorting the directives - test\post_composer_visual_review_test.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - test\post_composer_visual_review_test.dart require_trailing_commas 69.69
app/Missing a required trailing comma. Try adding a trailing comma - test\product_quality_resilience_test.dart require_trailing_commas 109.58
app/Sort directive sections alphabetically. Try sorting the directives - test\production_entrypoint_test.dart directives_ordering 3.1
app/Missing a required trailing comma. Try adding a trailing comma - test\production_entrypoint_test.dart require_trailing_commas 12.47
app/Sort directive sections alphabetically. Try sorting the directives - test\push_ios_test.dart directives_ordering 5.1
app/Missing a required trailing comma. Try adding a trailing comma - test\push_ios_test.dart require_trailing_commas 18.41,18.43,44.42,57.20,61.39
app/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - test\push_ios_test.dart curly_braces_in_flow_control_structures 25.7
app/Sort directive sections alphabetically. Try sorting the directives - test\referee_cockpit_test.dart directives_ordering 6.1,8.1
app/Missing a required trailing comma. Try adding a trailing comma - test\referee_cockpit_test.dart require_trailing_commas 26.23,26.24,32.43,38.7,38.41,42.79,44.15,46.79,51.74,59.68,70.71,70.72,70.73,70.74,89.37,90.11,90.12,91.5,91.6,91.7,115.40,116.11,116.12,117.5,117.6,117.7,125.61,127.15,132.74,132.75,142.5,147.7,147.8,147.9
app/Statements in a for should be enclosed in a block. Try wrapping the statement in a block - test\referee_cockpit_test.dart curly_braces_in_flow_control_structures 41.7
app/Sort directive sections alphabetically. Try sorting the directives - test\reference_header_test.dart directives_ordering 8.1,11.1
app/Missing a required trailing comma. Try adding a trailing comma - test\reference_header_test.dart require_trailing_commas 18.35,31.26,35.73,39.12,56.70,56.71,62.58,65.59,67.59,78.67,78.68,112.68,113.14,113.15,113.16,113.17
app/Missing a required trailing comma. Try adding a trailing comma - test\report_problem_test.dart require_trailing_commas 16.21,28.26,67.77,69.30,69.31,69.32,69.33,69.34,79.69,81.79,91.13,107.14
app/Missing a required trailing comma. Try adding a trailing comma - test\schedule_calendar_screen_test.dart require_trailing_commas 34.23
app/Sort directive sections alphabetically. Try sorting the directives - test\scroll_chrome_test.dart directives_ordering 5.1
app/Missing a required trailing comma. Try adding a trailing comma - test\scroll_chrome_test.dart require_trailing_commas 46.75,46.76,46.77,46.78,46.79,76.28,81.68,81.69,89.28,91.62,91.63
app/Sort directive sections alphabetically. Try sorting the directives - test\season_setup_test.dart directives_ordering 7.1
app/Missing a required trailing comma. Try adding a trailing comma - test\season_setup_test.dart require_trailing_commas 16.35,26.66,34.22,39.54,53.33,53.34,56.15,56.16,61.10,61.11,61.12,72.67,111.15,128.18,157.67,159.15,162.66,162.67,174.23,184.66,192.67,195.69,198.23
app/Missing a required trailing comma. Try adding a trailing comma - test\setup_wizard_regression_test.dart require_trailing_commas 55.69,58.8,87.46,87.47,91.50,91.51,111.57,113.10,113.11,119.10,128.10,130.50,142.69,142.70,142.71,145.56,147.36
app/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\setup_wizard_regression_test.dart prefer_const_constructors 82.15
app/Missing a required trailing comma. Try adding a trailing comma - test\smart_sport_scope_test.dart require_trailing_commas 13.76,13.77,31.56,47.56
app/Sort directive sections alphabetically. Try sorting the directives - test\startup_placeholder_test.dart directives_ordering 2.1,6.1
app/Missing a required trailing comma. Try adding a trailing comma - test\startup_placeholder_test.dart require_trailing_commas 69.58
app/Sort directive sections alphabetically. Try sorting the directives - test\swan_back_navigation_test.dart directives_ordering 8.1
app/Sort directive sections alphabetically. Try sorting the directives - test\swan_bottom_nav_scrub_test.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - test\swan_bottom_nav_scrub_test.dart require_trailing_commas 24.36,25.32,26.9,117.23
app/Missing a required trailing comma. Try adding a trailing comma - test\swan_contrast_test.dart require_trailing_commas 48.55,80.18,82.33
app/Missing a required trailing comma. Try adding a trailing comma - test\swan_destination_test.dart require_trailing_commas 22.34,24.35,26.34,33.77,36.17,38.79,40.17,45.78,47.78,49.78,51.17,53.78
app/Missing a required trailing comma. Try adding a trailing comma - test\swan_skeleton_test.dart require_trailing_commas 22.72,23.10,24.8,39.6,61.75
app/Sort directive sections alphabetically. Try sorting the directives - test\tag_composer_test.dart directives_ordering 4.1
app/Missing a required trailing comma. Try adding a trailing comma - test\test_center_test.dart require_trailing_commas 16.5,21.9,27.12,29.70,43.58,43.59,57.58,57.59
app/Missing a required trailing comma. Try adding a trailing comma - test\training_cockpit_test.dart require_trailing_commas 184.28,339.64,358.64
app/Missing a required trailing comma. Try adding a trailing comma - test\unified_calendar_screen_test.dart require_trailing_commas 40.3,49.38,49.39,54.78,55.52,55.53,58.77,58.78,76.23,78.23,122.23,160.38,160.39,162.67,164.71,167.67,167.68,172.55,172.56,172.57
app/Sort directive sections alphabetically. Try sorting the directives - test\venue_guest_gate_test.dart directives_ordering 2.1
app/Missing a required trailing comma. Try adding a trailing comma - test\venue_guest_gate_test.dart require_trailing_commas 21.16,27.22,34.27,58.28,69.59,96.37,108.32,109.15,109.16,111.71,113.74,120.36,121.15,121.16,127.78,132.10,153.23,162.37,162.38,168.25,176.70,181.25,193.74,199.25,209.48,209.49,218.77,234.35,234.36,246.17,264.26,268.47,268.48,268.49,268.50,281.20,281.21,281.22,281.23
app/Missing a required trailing comma. Try adding a trailing comma - test\widgets\inbox_actions_test.dart require_trailing_commas 27.8,27.9,37.8,37.9,48.8,48.9,62.8,62.9,76.8,76.9
branch_engine/Missing a required trailing comma. Try adding a trailing comma - lib\definitions\branch_training_profile.dart require_trailing_commas 8.81,456.94
branch_engine/Missing a required trailing comma. Try adding a trailing comma - lib\protocols\drill_metric_payload.dart require_trailing_commas 119.55,143.59,165.61
branch_engine/Sort directive sections alphabetically. Try sorting the directives - test\branch_training_profile_test.dart directives_ordering 3.1
branch_engine/Missing a required trailing comma. Try adding a trailing comma - test\training_archetypes_test.dart require_trailing_commas 46.70,46.92
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\modules\console_module.dart curly_braces_in_flow_control_structures 106.100
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\today\console_today_referee.dart curly_braces_in_flow_control_structures 39.15
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\app\widgets\console_table.dart curly_braces_in_flow_control_structures 580.9
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\auth\console_login_screen.dart curly_braces_in_flow_control_structures 38.20
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\club_staff\club_staff_operations_screen.dart curly_braces_in_flow_control_structures 51.19
console/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\club_staff\club_staff_operations_screen.dart deprecated_member_use 103.71,136.60,137.41
console/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\federation\disciplinary_board_screen.dart deprecated_member_use 88.41,92.41,95.89
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\federation\federation_results_screen.dart curly_braces_in_flow_control_structures 289.9,318.9,346.9,707.5
console/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\federation\league_standings_panel.dart deprecated_member_use 47.106,52.124
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\federation\provincial_leagues_screen.dart curly_braces_in_flow_control_structures 23.7,25.7
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\federation\referee_assignments_screen.dart curly_braces_in_flow_control_structures 69.7,79.7,318.7,480.73,485.9
console/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\federation\referee_assignments_screen.dart deprecated_member_use 149.25,393.29,410.29,432.29
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\finance\expense_dialog.dart curly_braces_in_flow_control_structures 222.35
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\finance\ledger_providers.dart curly_braces_in_flow_control_structures 54.31
console/The import of 'dart:ui' is unnecessary because all of the used elements are also provided by the import of 'package:flutter/material.dart'. Try removing the import directive - lib\features\finance\work_queue.dart unnecessary_import 1.8
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\platform\mission_control_screen.dart curly_braces_in_flow_control_structures 33.24
console/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\platform\mission_control_screen.dart deprecated_member_use 273.62,422.41
console/'value' is deprecated and shouldn't be used. Use initialValue instead. This will set the initial value for the form field. This feature was deprecated after v3.33.0-1.0.pre. Try replacing the use of the deprecated member with the replacement - lib\features\referee\referee_cockpit_screen.dart deprecated_member_use 615.31
console/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\features\schedule\series_dialog.dart curly_braces_in_flow_control_structures 113.41
core/Missing a required trailing comma. Try adding a trailing comma - test\contrast_test.dart require_trailing_commas 33.53,35.53,55.58,76.75
core/The imported package 'flutter_test' isn't a dependency of the importing package. Try adding a dependency for 'flutter_test' in the 'pubspec.yaml' file - test\tr_text_test.dart depend_on_referenced_packages 1.8
core/Missing a required trailing comma. Try adding a trailing comma - test\tr_text_test.dart require_trailing_commas 50.50
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\access.dart curly_braces_in_flow_control_structures 110.52
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\access.dart require_trailing_commas 242.61,249.43,253.77,257.78,312.68
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\admin_service.dart require_trailing_commas 182.61,195.76,201.64
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\athlete_profile_service.dart require_trailing_commas 250.6
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\club_application_service.dart directives_ordering 5.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_application_service.dart require_trailing_commas 65.48,71.6,76.48,83.6,103.6
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\club_config_service.dart directives_ordering 7.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_config_service.dart require_trailing_commas 211.167,280.8,318.23,361.44
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_dashboard.dart require_trailing_commas 55.71
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_data.dart require_trailing_commas 67.30,92.18,160.23,307.60,369.43,397.41,416.41,428.6,431.77,436.42,486.20,497.52,509.40,520.25,562.8,567.6,581.6,617.22,639.51,645.6,675.14,811.70,818.69,821.62,847.64,855.65,858.61
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_lifecycle_service.dart require_trailing_commas 160.79,455.41,462.35,477.74,486.30,492.8,501.67,504.24,510.8,515.37,518.77,535.6,542.35,545.18,565.8,584.6,603.91,639.57,645.61,653.80
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\club_ops_service.dart directives_ordering 5.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_ops_service.dart require_trailing_commas 279.65,290.38,315.20,348.47,374.20,376.59,410.6,427.6,459.6,466.6,470.24,521.6,526.21,528.51
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_profile_service.dart require_trailing_commas 215.6,219.45
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\club_staff_operations.dart require_trailing_commas 12.218,16.84,22.164,26.78,34.145,48.156,56.175,66.152,78.78
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\coach_guardian_results.dart require_trailing_commas 29.70,30.63,84.35,89.65,97.6,103.51,108.37,110.59,119.9,119.10,136.25,157.69
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\coach_guardian_results.dart curly_braces_in_flow_control_structures 91.7,139.39,177.5,184.48,192.5,214.48
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\community_service.dart require_trailing_commas 247.14,258.16,360.45,406.24,435.8,482.24
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\court_service.dart require_trailing_commas 106.29,337.30,362.36,392.7,412.67,426.8,434.65,445.5,445.6,463.8,502.14,524.46,545.7,545.8,563.63,573.76,582.52
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\court_service.dart curly_braces_in_flow_control_structures 635.5,645.5,653.5
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\development_report.dart require_trailing_commas 204.80,212.53
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\expense_service.dart require_trailing_commas 511.33,520.25,520.26,532.25,541.16,550.22,559.20,567.20,576.18,584.22,593.21,602.18,610.18,619.18,838.6,851.35,854.52,1061.6,1076.6,1111.51,1126.6,1153.6
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\federation_console.dart directives_ordering 6.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\federation_console.dart require_trailing_commas 20.20,29.46,38.25,47.56,64.54,89.79,98.23,106.45,111.78,117.46,129.22,143.61,158.48,185.24,203.21,216.56,245.69,273.47,275.29,285.6,285.14,295.62,295.63,296.41,298.63,303.5,303.6,307.57,312.5,312.6,318.24,324.6,324.14,329.22,338.40,348.15,365.35,365.36,381.35,381.36,395.35,395.36
data/Place 'package:' imports before relative imports. Try sorting the directives - lib\src\federation_records.dart directives_ordering 5.1
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\federation_records.dart directives_ordering 6.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\federation_records.dart require_trailing_commas 133.6,137.5,144.43,152.5,156.27,158.49,166.29,175.6,210.43,227.5,242.20,259.46,272.29,299.9
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\federation_records.dart curly_braces_in_flow_control_structures 169.7,213.5,358.5,364.5
data/Place 'dart:' imports before other imports. Try sorting the directives - lib\src\finance_ops_service.dart directives_ordering 2.1
data/Place 'package:' imports before relative imports. Try sorting the directives - lib\src\finance_ops_service.dart directives_ordering 4.1,5.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\finance_ops_service.dart require_trailing_commas 1292.16
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\finance_service.dart directives_ordering 7.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\finance_service.dart require_trailing_commas 273.23,303.32,312.20,338.6,354.6,369.6,414.53,434.6,438.20,443.6,448.58,454.6,460.55,543.6,548.57,553.20,567.50
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\league_standings_models.dart require_trailing_commas 5.100,19.44,24.43,33.89,42.56,47.50,52.112
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\league_standings_service.dart require_trailing_commas 36.67
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\live_match_models.dart require_trailing_commas 4.69,14.46,41.78,41.79,46.70,53.60,58.57,67.68,70.64,70.65,80.82,87.131
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\live_match_service.dart require_trailing_commas 30.35,32.51,36.5,42.40,56.21,60.42,64.52,65.7,77.69,131.29
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\live_match_service.dart curly_braces_in_flow_control_structures 83.5,102.5,119.5,141.5
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\marketplace_service.dart require_trailing_commas 359.6,441.6,457.68,491.20
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\match_following_models.dart require_trailing_commas 4.40,10.103
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\match_following_service.dart require_trailing_commas 26.66
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\moderation_service.dart require_trailing_commas 105.71,111.6
data/Unnecessary braces in a string interpolation. Try removing the braces - lib\src\network_service.dart unnecessary_brace_in_string_interps 224.37
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\network_service.dart require_trailing_commas 410.6,463.6,515.6,547.8,551.60,577.49,582.6,631.6,635.56,641.8,647.6,652.71
data/Local variables should be final. Try making the variable final - lib\src\news_service.dart prefer_final_locals 121.7
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\notification_service.dart directives_ordering 7.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\notification_service.dart require_trailing_commas 322.14,364.51,407.65,412.66,489.93,538.72,540.22,580.25,597.95,603.95
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\performance_service.dart directives_ordering 5.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\performance_service.dart require_trailing_commas 251.68
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\platform_mission_control.dart curly_braces_in_flow_control_structures 10.21
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\platform_mission_control.dart require_trailing_commas 11.73,61.55,85.77,97.51,113.93,195.65,199.97,212.94,223.6,249.73
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\public_program_service.dart require_trailing_commas 13.27,23.41,33.27,44.40,55.76,64.76,70.69
data/Sort directive sections alphabetically. Try sorting the directives - lib\src\referee_cockpit.dart directives_ordering 8.1
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\referee_cockpit.dart require_trailing_commas 29.85,46.40,51.73,66.133,73.82,75.78,105.42,107.118,116.75,119.117,128.105
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\social_share_service.dart require_trailing_commas 233.47,257.8,262.53,270.55,288.43,293.8,297.21,299.53,302.80,309.21,311.53,314.74,334.8,371.29,371.30,386.28,386.29
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\sport_context_service.dart require_trailing_commas 27.58
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\sports_roles_models.dart require_trailing_commas 38.77,47.19,73.46,80.51,93.37,100.67,115.87,124.15,144.67,150.74,160.40,170.50,194.98,204.74
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\sports_roles_service.dart require_trailing_commas 9.49,60.74,60.75,66.27,71.57,71.58,85.59,90.76,135.4
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\supabase_athletes.dart require_trailing_commas 115.74,138.8,154.6,289.35,311.6,321.67,326.35,525.86
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\supabase_scope.dart require_trailing_commas 61.66
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\swan_experience.dart require_trailing_commas 23.54,35.21,49.31,64.21,70.29,82.31,92.19,104.29,117.16,134.33,142.30,149.64,168.19,177.43,191.11,191.12,193.79,196.70,211.5,223.22,235.5,235.6,235.7,238.71,246.58,249.58,254.47,254.48,258.30,264.11,264.12,267.78,267.79,272.28,279.7,279.8,289.7,289.8,292.39,292.40,292.41,300.43,305.7,305.8,305.9,309.48,314.7,314.8,318.70,320.63,323.67,326.74,329.78,331.62,334.76,337.71
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\training_session_service.dart require_trailing_commas 50.71,565.6,582.6,602.6,614.6,625.6,643.72,666.71,680.8,687.8,708.8,791.70,797.8,808.8,847.8,851.41,860.41,869.6,887.8,892.37,902.35,1109.76
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\turf_service.dart require_trailing_commas 84.29,156.7,199.72
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\unified_calendar.dart require_trailing_commas 362.7,378.79,383.7
data/Missing a required trailing comma. Try adding a trailing comma - lib\src\verification_service.dart require_trailing_commas 147.40,161.52,162.52,182.62,259.88,405.41,515.4
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - lib\src\verification_service.dart curly_braces_in_flow_control_structures 186.9
data/Sort directive sections alphabetically. Try sorting the directives - lib\swansport_data.dart directives_ordering 12.1,14.1,15.1,16.1,25.1,32.1,57.1,58.1,66.1,69.1,71.1,72.1,76.1,78.1,81.1,85.1
data/Place 'package:' exports before relative exports. Try sorting the directives - lib\swansport_data.dart directives_ordering 23.1
data/Dependencies not sorted alphabetically. Try sorting the dependencies alphabetically (A to Z) - pubspec.yaml sort_pub_dependencies 20.3
data/Missing a required trailing comma. Try adding a trailing comma - test\access_test.dart require_trailing_commas 17.5,22.28,24.78
data/The imported package 'test' isn't a dependency of the importing package. Try adding a dependency for 'test' in the 'pubspec.yaml' file - test\attendance_audit_test.dart depend_on_referenced_packages 2.8
data/Missing a required trailing comma. Try adding a trailing comma - test\club_dashboard_test.dart require_trailing_commas 20.50,25.26,25.27,33.80,33.81,39.39,41.68,50.6,66.6,82.6
data/Missing a required trailing comma. Try adding a trailing comma - test\club_staff_operations_test.dart require_trailing_commas 20.78,34.149,54.7
data/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\club_staff_operations_test.dart prefer_const_constructors 33.13
data/Missing a required trailing comma. Try adding a trailing comma - test\club_training_sports_test.dart require_trailing_commas 12.38,19.31
data/Missing a required trailing comma. Try adding a trailing comma - test\coach_guardian_results_test.dart require_trailing_commas 13.25,26.30,27.7,39.7,51.15,59.78,66.34,68.14,70.13,84.70,86.68,87.7,96.5,104.5,111.34,113.51,115.70,126.26,128.49,133.30,141.13,142.30,151.6,156.28,158.16,170.40,170.41,185.13,186.11,186.12,195.15,196.13,197.11,197.12,198.6,208.34,215.35
data/Statements in an if should be enclosed in a block. Try wrapping the statement in a block - test\coach_guardian_results_test.dart curly_braces_in_flow_control_structures 83.9
data/Missing a required trailing comma. Try adding a trailing comma - test\court_test.dart require_trailing_commas 13.28,39.24,41.27,161.18
data/Missing a required trailing comma. Try adding a trailing comma - test\development_report_test.dart require_trailing_commas 191.10,210.6
data/Missing a required trailing comma. Try adding a trailing comma - test\diagnostics_test.dart require_trailing_commas 56.11,58.9,58.10,67.5,80.70,81.27,94.5,94.6,181.49,184.88,186.28,201.39,203.76,205.74,205.75,217.39,220.74,220.75,231.32,254.39,257.76,257.77,258.25,272.5
data/Missing a required trailing comma. Try adding a trailing comma - test\dm_test.dart require_trailing_commas 87.63,164.63
data/Missing a required trailing comma. Try adding a trailing comma - test\facility_reservations_test.dart require_trailing_commas 31.5
data/Missing a required trailing comma. Try adding a trailing comma - test\federation_console_test.dart require_trailing_commas 23.9,25.5,42.7,45.7,54.9,56.5,70.21,75.21,79.69,81.72,81.73,84.58,122.74,123.7,131.22,131.23,150.57,159.75,161.52,163.58,168.5,171.63,173.79,175.75,179.35,181.57,186.5
data/Missing a required trailing comma. Try adding a trailing comma - test\finance_ops_test.dart require_trailing_commas 87.69,158.55,212.68
data/Missing a required trailing comma. Try adding a trailing comma - test\league_standings_test.dart require_trailing_commas 13.45,39.127,40.7,58.141,58.142,71.141,71.142,80.141,80.142
data/The imported package 'test' isn't a dependency of the importing package. Try adding a dependency for 'test' in the 'pubspec.yaml' file - test\ledger_page_test.dart depend_on_referenced_packages 2.8
data/Missing a required trailing comma. Try adding a trailing comma - test\live_match_test.dart require_trailing_commas 12.56,26.100,52.62,53.7,72.132,72.133
data/Parameter 'client' could be a super parameter. Trying converting 'client' to a super parameter - test\live_match_test.dart use_super_parameters 14.3
data/Missing a required trailing comma. Try adding a trailing comma - test\match_following_test.dart require_trailing_commas 11.92,11.93,35.7,44.64,44.65,52.118,52.119,65.63,65.64
data/Missing a required trailing comma. Try adding a trailing comma - test\mernis_verification_test.dart require_trailing_commas 16.46,17.79,17.80,17.81,34.80
data/The imported package 'test' isn't a dependency of the importing package. Try adding a dependency for 'test' in the 'pubspec.yaml' file - test\message_id_test.dart depend_on_referenced_packages 1.8
data/Sort directive sections alphabetically. Try sorting the directives - test\message_id_test.dart directives_ordering 2.1
data/Missing a required trailing comma. Try adding a trailing comma - test\official_result_cv_test.dart require_trailing_commas 9.73,16.7,17.5,32.68,33.7,38.63,39.19,45.24,46.26,49.59,50.30,63.9,66.5,80.5,83.23,87.14,95.5,117.15,121.23,133.11,136.21,137.7,141.13,148.5
data/Missing a required trailing comma. Try adding a trailing comma - test\platform_config_polling_test.dart require_trailing_commas 20.6
data/Missing a required trailing comma. Try adding a trailing comma - test\platform_mission_control_test.dart require_trailing_commas 53.43,62.6,72.65,72.66,74.6,84.72,85.7,95.72,95.73,95.74,98.99,111.72,112.7,121.40,121.41
data/Missing a required trailing comma. Try adding a trailing comma - test\public_program_service_test.dart require_trailing_commas 14.45,20.26,22.44,47.68,47.69,48.6,73.15,76.23,88.13,91.21,92.7,100.5,112.21,113.7
data/Sort directive sections alphabetically. Try sorting the directives - test\referee_cockpit_test.dart directives_ordering 2.1
data/Parameter 'client' could be a super parameter. Trying converting 'client' to a super parameter - test\referee_cockpit_test.dart use_super_parameters 10.3
data/Parameters ''service' and 'refresh'' could be super parameters. Trying converting ''service' and 'refresh'' to super parameters - test\referee_cockpit_test.dart use_super_parameters 21.3
data/Statements in a for should be enclosed in a block. Try wrapping the statement in a block - test\referee_cockpit_test.dart curly_braces_in_flow_control_structures 29.31
data/Missing a required trailing comma. Try adding a trailing comma - test\referee_cockpit_test.dart require_trailing_commas 37.128,85.7,96.158
data/Sort directive sections alphabetically. Try sorting the directives - test\season_setup_test.dart directives_ordering 6.1
data/Missing a required trailing comma. Try adding a trailing comma - test\season_setup_test.dart require_trailing_commas 15.21,27.20,45.11,48.27,49.7,61.7,66.28,84.11,88.18,95.79,105.5,118.5
data/Missing a required trailing comma. Try adding a trailing comma - test\social_and_lifecycle_test.dart require_trailing_commas 237.9,248.7,298.9,305.9,322.9,332.70,340.69,363.70
data/Missing a required trailing comma. Try adding a trailing comma - test\sport_context_test.dart require_trailing_commas 9.58,18.6,33.74,33.75,35.6,49.115,49.116,54.86,54.87,57.6
data/Use 'const' with the constructor to improve performance. Try adding the 'const' keyword to the constructor invocation - test\sport_context_test.dart prefer_const_constructors 48.80
data/Missing a required trailing comma. Try adding a trailing comma - test\sports_roles_access_test.dart require_trailing_commas 12.25,21.29,30.45,41.41,43.76,57.20,58.16,73.5,80.69,101.30,102.15,110.5,127.5,127.6,153.36,153.37,155.16,164.71,170.71,171.6
data/Missing a required trailing comma. Try adding a trailing comma - test\sports_roles_service_test.dart require_trailing_commas 15.39,16.1,18.85,25.7,56.84,63.60,63.61,65.76,76.77,76.81,106.76,106.80,125.52,125.56,151.6,165.100
data/Missing a required trailing comma. Try adding a trailing comma - test\sports_roles_test.dart require_trailing_commas 8.74,16.41,23.63,34.77,45.84,53.72,57.70
data/Missing a required trailing comma. Try adding a trailing comma - test\support_test.dart require_trailing_commas 25.75,51.53,58.67,147.75
data/Missing a required trailing comma. Try adding a trailing comma - test\training_session_test.dart require_trailing_commas 42.80,88.78,354.77
data/Missing a required trailing comma. Try adding a trailing comma - test\unified_calendar_test.dart require_trailing_commas 30.34,39.5,45.22,63.32,75.5,88.15,91.16,103.5,107.19,120.5,132.68,133.7,142.6,145.78,152.5,164.68,165.7,170.5,170.6,178.6,178.14,187.74,190.5,190.6,210.74,214.11,214.12,215.5,215.6,224.10,230.6,230.14,235.74,239.11,239.12,240.5,245.10,261.7,261.8
data/Statements in a for should be enclosed in a block. Try wrapping the statement in a block - test\unified_calendar_test.dart curly_braces_in_flow_control_structures 83.7
data/Method invocation or property access on a 'dynamic' target. Try giving the target a type - test\unified_calendar_test.dart avoid_dynamic_calls 160.14,161.14,162.14
data/Missing a required trailing comma. Try adding a trailing comma - test\venue_guest_gate_test.dart require_trailing_commas 14.27,23.5,25.45,28.79,30.45,37.35,39.44,47.5,60.5,60.6,67.77,81.13,85.27,86.7,98.5,104.5,108.15,120.27,121.7,130.77,140.7,145.76,148.25,161.5,168.5,185.27,186.7,189.61,193.69,195.28,230.13,233.27,234.7,242.73
data/Method invocation or property access on a 'dynamic' target. Try giving the target a type - test\venue_guest_gate_test.dart avoid_dynamic_calls 199.12
```
