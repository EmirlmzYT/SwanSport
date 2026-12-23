# SS-P0-001 · 23 Aralık 2026

Dal `codex/app-pro-spawnpoint-20261124` · `2e3857dffd0b621ee0329ef2b00c7a520b8c54f5` · Windows 11 x64, Flutter 3.47.9, Dart 3.13.7. Deneyler ayrı yerel kopyalarda. [Ortam ve engeller](02-environment-report.md) · [Test kanıtları](03-test-results.md) · [Takip sırası](08-next-actions.md).

## Ortam ölçümü

| Bileşen | Beklenti | Yerelde ölçülen | Uyum, eksik ve etki |
|---|---|---|---|
| Windows | Flutter destekli x64 | 10.0.26300.10251 | Chrome ve Android mevcut. Visual Studio eksik, Windows masaüstü hedefi dışında |
| Flutter / Dart | CI 3.47.7, workspace Dart >=3.5 <4 | 3.47.9 stable / 3.13.7 | Kilit çözüldü, CI ile yama farkı var |
| Git | SHA erişimi | 2.56.0.windows.4 | origin ve GitHub Actions okunabildi |
| Node / npm | CI 22, tools >=22 | 26.13.1 / 11.20.0 | npm ci geçti, CI ile birebir değil |
| Python | CI 3.13 | 3.12.10 | py -0 yalnız 3.12. venv içinde pglast 8.7 kuruldu, Python kontrolleri geçti |
| JDK | Android Gradle uyumu | PATH Microsoft 21.0.13.1, doctor JBR 25.0.4 | Farklı Java seçimi, derleme sonucu [04](04-build-results.md) |
| Android | Lisanslı SDK ve cihaz | SDK 36.0.0, Emulator 37.1.11, SwanSport_Pixel | Lisanslar kabul edilmiş, adb devices boş. Mevcut kullanıcı emülatörü kullanılmadı |
| Docker | Yerel Linux motoru | Desktop desktop-linux, sunucu 29.9.3, Compose 5.7.1, WSL2 | Başta kapalıydı. docker desktop start sonrası docker info linux, npipe dockerDesktopLinuxEngine |
| Supabase CLI | 2.121.0 | npx --yes supabase@2.121.0 --version geçti | Global CLI gerekmedi. 54324 çakışması için izole ayar gerekti |
| Tarayıcılar | Web | Chrome 159.0.8154.59, Edge 159.0.4402.72 | flutter devices ikisini ve Windows'u gördü |
| iOS | macOS ve Xcode | yok | Yerel IPA ve simülatör engelli |

Kanıt komutları: flutter --version, flutter doctor -v, flutter devices, flutter emulators, dart --version, git --version, node --version, npm --version, python --version, java -version, adb devices, docker version/info/context show/context inspect/compose version, wsl -l -v. Sürüm karşılaştırması .github/workflows/ci.yml:35,76,103,109 ve build_pro_production_preview.yml:32. Yerel sürümler değiştirilmedi.

## Güvenli tekrar

Aynı SHA ile temiz bir worktree aç. Önce docker context inspect, docker ps -a ve docker volume ls ile sahipliği kontrol et. Bu makinedeki mevcut swansport-test-center kaynaklarını kullanma. İkinci geçici kopyada tools/start_local_test_center.mjs, tools/local-test-center/supabase/config.toml ve fixture.sql içindeki proje adı ss001qa, 55420–55423 aralığı 57420–57423, 55430 ise 57430 oldu. İlk CLI denemesinde inbucket için 54324 bind reddedildi. İkinci ayarda [inbucket] port=57424, [edge_runtime] enabled=false. Bu ayarlar yalnız deneye ait. Yeni koşuda boş bir proje adı ve portlar seç. Test betiği proje etiketini denetliyor, migration hash değiştiğinde duruyor, cron görevlerini devre dışı bırakıyor ve beş sentetik hesabı kuruyor. Tekrar çalıştırmak fixture verisini değiştirebilir. Eski veritabanı sıfırlanmadı. Test sonunda canlı ortama ilişkin sonuç çıkarılmamalı.
