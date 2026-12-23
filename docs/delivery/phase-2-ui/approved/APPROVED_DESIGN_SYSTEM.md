# Onaylı Tasarım Sistemi (`APPROVED_DESIGN_SYSTEM.md`)

- **Renkler (`ApprovedTokens`):** Açık zemin `#F4F7FA`, yüzey `#FFFFFF`, kenarlık `#EAEEF3`, metin `#111827` / `#636B77`, birincil `#008C95`, aksiyon `#00767E`, yumuşak teal `#D7F4F3`. Koyu zemin `#0A111E`, yüzey `#1B273A`, kenarlık `#233149`, vurgu `#2FBFB6`.
- **Yazı Tipleri:** `Sora` (display / tabular sayılar), `PlusJakartaSans` (gövde / etiket).
- **Yarıçap:** `10 / 14 / 22`, yüzen navigasyon ve kapsüllerde `999`.
- **Swan Glass Materyalleri:** `SwanGlassSurface`, `SwanGlassNavigationBar`, `SwanGlassHeader`, `SwanGlassToolbar`, `SwanGlassSidebar`, `SwanGlassButton`, `SwanGlassSegmentedControl`. Opak erişilebilirlik/performans yedeği (`opaqueFallback` / `disableAnimations`) yerleşiktir.
- **Bağımsızlık:** Hiçbir yeniden kullanılabilir bileşen `DemoController`, `DemoDataset` veya `SupabaseClient` bağımlılığı taşımaz.
