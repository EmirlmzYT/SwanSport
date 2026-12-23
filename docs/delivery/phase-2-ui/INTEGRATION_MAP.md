# Entegrasyon Haritası (Faz 2A → Codex Faz 1 Üretim)

Tüm yeni sunum bileşenleri `DemoController` veya Supabase bağımlılığı olmadan constructor parametreleri ve callback'ler ile üretime bağlanabilecek şekilde tasarlanmıştır.

| Yeni Tasarım Laboratuvarı Ekranı | Mevcut Üretim Uygulaması | Önerilen Veri / Callback Bağlantısı |
| --- | --- | --- |
| `lib/products/app/app_home_screens.dart` | `apps/swansport_app/lib/features/home/` & `athlete_workspace/` | Aktif sporcu/çocuk listesi, sıradaki oturum, aidat özeti sağlayıcıları (`swansport_data`) |
| `lib/products/app/app_auth_screens.dart` | `apps/swansport_app/lib/features/auth/` | Mevcut `AuthRepository` giriş/kayıt/misafir akışı |
| `lib/products/app/app_secondary_screens.dart` | `apps/swansport_app/lib/features/calendar/`, `attendance/`, `financial_management/` | Mevcut takvim, yoklama geçmişi ve finans sağlayıcıları |
| `lib/products/pro/pro_attendance_screen.dart` | `apps/swansport_pro/lib/features/operations/` | Mevcut yoklama yazma + çevrimdışı kuyruk servisi (Faz 1) |
| `lib/products/pro/pro_screens.dart` | `apps/swansport_pro/lib/features/dashboard/` & `operations/` | Takım listesi, sporcu listesi, kısmi ödeme kayıt servisi |
| `lib/products/console/console_screens.dart` | `apps/swansport_console/lib/app/console_dashboard.dart` & `features/athletes/`, `finance/` | Konsol KPI, sporcu tablosu, yoklama matrisi, finans ve CSV import servisleri |
| `lib/design_system/*` | `packages/swansport_design_system/` | Faz 1 kabulü sonrası semantik token ve bileşenlerin paket seviyesine taşınması |

## Kritik Not

Üretim entegrasyonu bu görev kapsamında **yapılmamıştır**. Mevcut hiçbir üretim dosyasına dokunulmamıştır.
