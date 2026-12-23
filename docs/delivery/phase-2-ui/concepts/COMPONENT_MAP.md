# Bileşen Haritası (`COMPONENT_MAP.md`)

Tüm konsept ekranları `DemoController` veya Supabase bağımlılığı olmadan `ConceptViewData` ile beslenir.

- `lib/concepts/shared/concept_tokens.dart` — Orijinal SwanSport renk/yarıçap/tipografi DNA'sı (`SwanDna`)
- `lib/concepts/shared/concept_models.dart` — Bağımsız sunum veri modelleri (`ConceptViewData`)
- `lib/concepts/shared/concept_charts.dart` — `SwanPerformanceArc`, `SwanTrendLineChart`, `SwanConceptBarChart`, `SwanPill`, `SwanConceptAvatar`, `SwanSurfaceBox`
- `lib/concepts/chrome/mobile_headers.dart` — `HEADER-A`, `HEADER-B`, `HEADER-C`
- `lib/concepts/chrome/mobile_navs.dart` — `NAV-A`, `NAV-B`, `NAV-C`
- `lib/concepts/chrome/console_sidebars.dart` — `SIDEBAR-A`, `SIDEBAR-B`, `SIDEBAR-C`
- `lib/concepts/chrome/console_toolbars.dart` — `TOOLBAR-A`, `TOOLBAR-B`, `TOOLBAR-C`
- `lib/concepts/classic/concept_a_screens.dart` — `A1`, `A2`, `A3`
- `lib/concepts/glass/concept_b_screens.dart` — `B1`, `B2`, `B3`
- `lib/concepts/athletic/concept_c_screens.dart` — `C1`, `C2`, `C3`
- `lib/concepts/studio/concept_renderer.dart` — Modüler birleştirici
- `lib/concepts/studio/comparison_studio.dart` — Etkileşimli Mix-and-Match Karşılaştırma Stüdyosu
