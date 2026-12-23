# SS-P0-001 · 23 Aralık 2026

Dal `codex/app-pro-spawnpoint-20261124` · `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5` · Windows 11 x64, Flutter 3.47.9, Dart 3.13.7. Deneyler ayrı yerel kopyalarda. [Ortam ve engeller](02-environment-report.md) · [Test kanıtları](03-test-results.md) · [Takip sırası](08-next-actions.md).

## Altı gözlemin kararı

| Gözlem | Sonuç | Kaynak ve sınır |
|---|---|---|
| SS-OBS-001 | Doğrulandı | App swansport_app.dart:270 → cart_checkout_screen.dart:8 → MarketplaceScreen. marketplace_service.dart:421–544 ilan, favori, rapor ve mağaza üyeliği yazıyor. Sepet satırı, sipariş veya ödeme tamamlama zinciri saptanmadı. coach_discovery_screen.dart:466–472 yalnız başarı mesajı çıkarıyor. |
| SS-OBS-002 | Bilinçli tasarım kararı | /liderlik → leaderboard_screen.dart:8 → MyTrainingScreen. session_result_screen.dart:16 ve 0072_training_rpc.sql herkese açık sporcu sıralamasını bilinçli dışlıyor. Rota adının özellikle neden korunduğu belgelenmemiş. Lig puan durumu ayrı. |
| SS-OBS-003 | Doğrulandı | nfc_identity_sheet.dart:7,63 üretim adaptörü kapalı. nfc_manager bildirimi uygulama lib içinde doğrudan kullanılmıyor. swan_identity_screens.dart:49,111 süreli QR ve sınırlı doğrulama. swansport_app.dart:315 doğrulama bağlantısını açıyor. QR ile yoklama için migration ve istemci taramasında açık bir uçtan uca zincir bulunmadı, cihaz testi gerekli. |
| SS-OBS-004 | Kısmen doğrulandı | coach_discovery_screen.dart:143,952–956 telafi, 12 saat önce erteleme/iade sözü. Arama gerçek coachSearchProvider üzerinden, kartta hak kazanımı, bakiye, tüketim veya iade çağrısı saptanmadı. Finans düzeltme SQL'indeki telafi sözcüğü başka bağlamda. |
| SS-OBS-005 | Doğrulandı | club_cockpit_screen.dart:39–49 başvuru, sporcu ve bekleyen ödemelerde önceki veri yokken valueOrNull boş liste veya 0 oluyor. Yükleme ile ilk hata ayrışmıyor. Bu bir sunum riski, veritabanı bakiyesinin değiştiğine dair kanıt yok. Ağ kesintisiyle cihaz testi açık. |
| SS-OBS-006 | Doğrulandı | pubspec.yaml workspace üyesi product_ui, ci.yml:57–66 matrisinde yok. Dört lib dosyası, bağımsız test dizini yok. App swan_type.dart:2 ve Pro pro_login_screen.dart:4 içe aktarıyor. Konsol manifestinde doğrudan bağımlılık yok. |

## Diğer ayrımlar

App swansport_app.dart:211 demo rolünü debug ayarı sınırlıyor. 244–265 yapılandırma ve rapor arşivi, 344–359 iletişim, yönetici, yapılandırma, rapor ve performans detayları production veya bağlı Supabase ile kullanılamıyor. Bunları gerçek işlem olarak saymadım. /ters-islem ve /muhasebeci-defter için erişim kontrolü ayrı tutuldu. bootstrap.dart:83–104 geliştirmede bağlantı kurulamadığında fixture'a düşebiliyor. Konsol bağlantısız açılışta hata ekranı veriyor. Pro üretim ayarı eksikse pro_bootstrap.dart:67–80 hata gösteriyor.

WhatsApp açma hatasında kulüp ekranı:1625 panoya kopyalamayı deniyor. vault_service.dart:49,61 içindeki “yakında” süre sonu anlamında. Bu iki eşleşme hata listesine alınmadı. docs/demo-action-audit.md içindeki sahte başarı temizliği beyanı güncel sepet mesajıyla çelişiyor. /antrenor-bul satır 59 gerçek arama, 90–92 sabit promosyon ve antrenör, 728 sabit sohbet hedefi, gerçek kartta k.profileId. Sunucu cevabı ve yanlış alıcıya iletim doğrulanmadı.

## Tarama izi

Git izlemeli Dart, JS, MJS, SQL, HTML, Kotlin ve Swift metinlerinde görevdeki sözcükler, tek satırlı boş callback ve catch kalıpları tarandı. Satır başına ilk eşleşme kaydedildi. 259 aday satır var. Çok satırlı veya farklı isimli işlevler kaçabilir. Tüm formların kalıcılığı, sessiz hatalar ve rol kontrolleri ancak [envanter](05-feature-inventory.md) üzerinden akış testiyle kesinleşebilir. Aşağıda üretim lib adayları var, test ve araçlar ayrıldı. Bunlar bağımsız hata sayılmaz.

- apps/swansport_app/lib/app/media/image_picker_sheet.dart:187 — hazırlanıyor
- apps/swansport_app/lib/app/navigation/app_routes.dart:94 — demo
- apps/swansport_app/lib/app/navigation/legacy_navigation_bridge.dart:9 — temporary
- apps/swansport_app/lib/app/navigation/swan_back_navigation.dart:23 — demo
- apps/swansport_app/lib/app/navigation/swan_back_navigation.dart:183 — fallback
- apps/swansport_app/lib/app/navigation/swan_back_navigation.dart:184 — fallback
- apps/swansport_app/lib/app/navigation/swan_back_navigation.dart:186 — fallback
- apps/swansport_app/lib/app/navigation/swan_back_navigation.dart:188 — fallback
- apps/swansport_app/lib/app/navigation/swan_back_navigation.dart:190 — fallback
- apps/swansport_app/lib/app/navigation/swan_destination.dart:79 — Demo
- apps/swansport_app/lib/app/swansport_app.dart:42 — demo
- apps/swansport_app/lib/app/swansport_app.dart:211 — demo
- apps/swansport_app/lib/app/widgets/swan_scaffold.dart:229 — fallback
- apps/swansport_app/lib/app/widgets/swan_scaffold.dart:230 — fallback
- apps/swansport_app/lib/app/widgets/swan_scaffold.dart:237 — fallback
- apps/swansport_app/lib/features/athlete_workspace/presentation/screens/athlete_home_screen.dart:21 — Demo
- apps/swansport_app/lib/features/auth/presentation/screens/auth_screen.dart:8 — demo
- apps/swansport_app/lib/features/auth/presentation/screens/auth_screen.dart:321 — Demo
- apps/swansport_app/lib/features/auth/presentation/screens/auth_screen.dart:362 — demo
- apps/swansport_app/lib/features/auth/presentation/screens/auth_screen.dart:367 — Demo
- apps/swansport_app/lib/features/clubs/presentation/club_cockpit_screen.dart:125 — dummy
- apps/swansport_app/lib/features/communities/presentation/community_chat_screen.dart:43 — catch (_) {}
- apps/swansport_app/lib/features/configuration/presentation/season_setup_screen.dart:317 — Hazırlanıyor
- apps/swansport_app/lib/features/courts/presentation/venues_screen.dart:243 — Yakında
- apps/swansport_app/lib/features/courts/presentation/venues_screen.dart:297 — Yakında
- apps/swansport_app/lib/features/courts/presentation/venues_screen.dart:388 — fallback
- apps/swansport_app/lib/features/courts/presentation/venues_screen.dart:389 — fallback
- apps/swansport_app/lib/features/courts/presentation/venues_screen.dart:398 — fallback
- apps/swansport_app/lib/features/dashboard/presentation/screens/coach_dashboard_screen.dart:12 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:7 — DEMO
- apps/swansport_app/lib/features/demo/demo_role.dart:11 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:28 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:233 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:250 — Demo
- apps/swansport_app/lib/features/demo/demo_role.dart:252 — Demo
- apps/swansport_app/lib/features/demo/demo_role.dart:260 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:262 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:265 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:267 — Demo
- apps/swansport_app/lib/features/demo/demo_role.dart:269 — Demo
- apps/swansport_app/lib/features/demo/demo_role.dart:330 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:331 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:334 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:335 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:340 — Demo
- apps/swansport_app/lib/features/demo/demo_role.dart:342 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:344 — demo
- apps/swansport_app/lib/features/demo/demo_role.dart:348 — Demo
- apps/swansport_app/lib/features/demo/demo_role_screen.dart:11 — DEMO
- apps/swansport_app/lib/features/demo/demo_role_screen.dart:43 — Demo
- apps/swansport_app/lib/features/demo/demo_role_screen.dart:75 — Demo
- apps/swansport_app/lib/features/demo/demo_role_screen.dart:76 — demo
- apps/swansport_app/lib/features/demo/demo_role_screen.dart:231 — Demo
- apps/swansport_app/lib/features/demo/demo_role_screen.dart:253 — Demo
- apps/swansport_app/lib/features/home/presentation/screens/home_command_center_screen.dart:14 — demo
- apps/swansport_app/lib/features/home/presentation/widgets/role_context_switcher.dart:6 — demo
- apps/swansport_app/lib/features/performance_analytics/application/performance_controller.dart:440 — Demo
- apps/swansport_app/lib/features/performance_analytics/application/performance_controller.dart:450 — demo
- apps/swansport_app/lib/features/performance_analytics/application/performance_controller.dart:453 — Demo
- apps/swansport_app/lib/features/performance_analytics/domain/performance_analytics.dart:1306 — placeholder
- apps/swansport_app/lib/features/settings/presentation/screens/club_settings_screen.dart:17 — demo
- apps/swansport_app/lib/features/settings/presentation/screens/club_settings_screen.dart:182 — Demo
- apps/swansport_app/lib/features/social/presentation/messages_screen.dart:667 — catch (_) {}
- apps/swansport_app/lib/features/social/presentation/messages_screen.dart:943 — hazırlanıyor
- apps/swansport_app/lib/features/social/presentation/profile_screen.dart:1016 — catch (_) {}
- apps/swansport_app/lib/features/social/presentation/rss_admin_screen.dart:9 — demo
- apps/swansport_app/lib/features/social/presentation/widgets/feed_entry.dart:464 — catch (_) {}
- apps/swansport_app/lib/features/social/presentation/widgets/social_widgets.dart:159 — placeholder
- apps/swansport_app/lib/features/social/presentation/widgets/social_widgets.dart:168 — placeholder
- apps/swansport_app/lib/features/social/presentation/widgets/stitch_feed_widgets.dart:49 — fallback
- apps/swansport_app/lib/features/support/presentation/report_problem_sheet.dart:111 — hazırlanıyor
- apps/swansport_app/lib/features/verification/presentation/admin_review_screen.dart:10 — demo
- apps/swansport_app/lib/features/verification/presentation/club_pending_screen.dart:11 — demo
- apps/swansport_app/lib/features/verification/presentation/credential_screen.dart:413 — hazırlanıyor
- apps/swansport_app/lib/features/verification/presentation/nfc_identity_sheet.dart:56 — hazırlanıyor
- apps/swansport_console/lib/app/media/image_picker_web.dart:52 — Fallback
- apps/swansport_console/lib/app/modules/console_workspace.dart:42 — fallback
- apps/swansport_console/lib/app/preferences/console_preferences.dart:30 — fallback
- apps/swansport_console/lib/app/preferences/console_preferences.dart:43 — fallback
- apps/swansport_console/lib/app/preferences/console_preferences.dart:56 — catch (_) {}
- apps/swansport_console/lib/app/shell/console_shell.dart:15 — fallback
- apps/swansport_console/lib/app/shell/console_shell.dart:98 — fallback
- apps/swansport_console/lib/app/theme/console_theme.dart:7 — fallback
- apps/swansport_console/lib/app/widgets/console_table.dart:634 — Hazırlanıyor
- apps/swansport_console/lib/features/athletes/athletes_providers.dart:11 — fallback
- apps/swansport_console/lib/features/athletes/athletes_providers.dart:22 — fallback
- apps/swansport_console/lib/features/auth/console_login_screen.dart:137 — fallback
- apps/swansport_console/lib/features/federation/federation_command_center_view.dart:11 — Mock
- apps/swansport_console/lib/features/finance/ledger_providers.dart:41 — fallback
- apps/swansport_console/lib/features/finance/ledger_providers.dart:65 — fallback
- apps/swansport_console/lib/features/finance/ledger_providers.dart:74 — fallback
- apps/swansport_console/lib/features/platform/mission_control_screen.dart:306 — placeholder
- apps/swansport_console/lib/features/platform/mission_control_screen.dart:316 — placeholder
- apps/swansport_console/lib/features/platform/mission_control_screen.dart:318 — placeholder
- apps/swansport_console/lib/features/platform/mission_control_screen.dart:320 — placeholder
- apps/swansport_pro/lib/app/push/pro_notification_route_handler.dart:5 — Fallback
- apps/swansport_pro/lib/app/push/pro_notification_route_handler.dart:123 — fallback
- apps/swansport_pro/lib/app/push/pro_notification_route_handler.dart:126 — catch (_) {}
- apps/swansport_pro/lib/features/placeholders/pro_placeholder_screen.dart:46 — Yakında
- apps/swansport_pro/lib/workspaces/pro_workspace_controller.dart:61 — fallback
- packages/swansport_branch_engine/lib/protocols/official_match_protocol.dart:87 — fallback
- packages/swansport_branch_engine/lib/protocols/official_match_protocol.dart:88 — fallback
- packages/swansport_branch_engine/lib/protocols/training_protocol_config.dart:32 — fallback
- packages/swansport_branch_engine/lib/protocols/training_protocol_config.dart:34 — fallback
- packages/swansport_branch_engine/lib/protocols/training_protocol_config.dart:37 — fallback
- packages/swansport_branch_engine/lib/protocols/training_protocol_config.dart:39 — fallback
- packages/swansport_branch_engine/lib/session/session_phase.dart:138 — fallback
- packages/swansport_branch_engine/lib/session/session_phase.dart:140 — fallback
- packages/swansport_data/lib/src/diagnostics_catalog.dart:32 — demo
- packages/swansport_data/lib/src/diagnostics_catalog.dart:722 — demo
- packages/swansport_data/lib/src/diagnostics_catalog.dart:723 — demo
- packages/swansport_data/lib/src/finance_ops_service.dart:525 — Hazırlanıyor
- packages/swansport_data/lib/src/news_service.dart:113 — fallback
- packages/swansport_data/lib/src/news_service.dart:114 — fallback
- packages/swansport_data/lib/src/news_service.dart:115 — fallback
- packages/swansport_data/lib/src/notification_service.dart:742 — fallback
- packages/swansport_data/lib/src/notification_service.dart:743 — fallback
- packages/swansport_data/lib/src/notification_service.dart:747 — fallback
- packages/swansport_data/lib/src/swan_experience.dart:208 — catch (_) {}
- packages/swansport_data/lib/src/vault_service.dart:49 — yakında
- packages/swansport_data/lib/src/vault_service.dart:61 — yakında
- packages/swansport_design_system/lib/components/swan_network_logo.dart:11 — fallback
- packages/swansport_design_system/lib/components/swan_network_logo.dart:17 — fallback
- packages/swansport_design_system/lib/components/swan_network_logo.dart:28 — fallback
