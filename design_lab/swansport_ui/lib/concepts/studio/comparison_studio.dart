import 'package:flutter/material.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';
import 'concept_renderer.dart';

/// SS-P2-002 Etkileşimli Mix-and-Match Karşılaştırma Stüdyosu.
/// Üst kontrol çubuğu gizlenerek tüm 9 konsept temiz önizleme modunda incelenebilir.
class ConceptComparisonStudio extends StatefulWidget {
  const ConceptComparisonStudio({
    super.key,
    this.initialProduct = ConceptProduct.app,
    this.initialStyle = ConceptStyle.classic,
    this.initialThemeMode = ThemeMode.light,
    this.cleanPreview = false,
  });

  final ConceptProduct initialProduct;
  final ConceptStyle initialStyle;
  final ThemeMode initialThemeMode;
  final bool cleanPreview;

  @override
  State<ConceptComparisonStudio> createState() => _ConceptComparisonStudioState();
}

class _ConceptComparisonStudioState extends State<ConceptComparisonStudio> {
  late ConceptProduct _product = widget.initialProduct;
  late ConceptStyle _style = widget.initialStyle;
  late ThemeMode _themeMode = widget.initialThemeMode;
  late bool _clean = widget.cleanPreview;
  late HeaderVariant _header = _defaultHeader(widget.initialStyle);
  late NavVariant _nav = _defaultNav(widget.initialStyle);
  late SidebarVariant _sidebar = _defaultSidebar(widget.initialStyle);
  late ToolbarVariant _toolbar = _defaultToolbar(widget.initialStyle);
  ConceptDataState _dataState = ConceptDataState.normal;
  ConceptRole _role = ConceptRole.coach;
  String _clubName = 'Swan Akademi';

  HeaderVariant _defaultHeader(ConceptStyle s) => switch (s) {
        ConceptStyle.classic => HeaderVariant.headerA,
        ConceptStyle.glass => HeaderVariant.headerB,
        ConceptStyle.athletic => HeaderVariant.headerC,
      };

  NavVariant _defaultNav(ConceptStyle s) => switch (s) {
        ConceptStyle.classic => NavVariant.navA,
        ConceptStyle.glass => NavVariant.navB,
        ConceptStyle.athletic => NavVariant.navC,
      };

  SidebarVariant _defaultSidebar(ConceptStyle s) => switch (s) {
        ConceptStyle.classic => SidebarVariant.sidebarA,
        ConceptStyle.glass => SidebarVariant.sidebarB,
        ConceptStyle.athletic => SidebarVariant.sidebarC,
      };

  ToolbarVariant _defaultToolbar(ConceptStyle s) => switch (s) {
        ConceptStyle.classic => ToolbarVariant.toolbarA,
        ConceptStyle.glass => ToolbarVariant.toolbarB,
        ConceptStyle.athletic => ToolbarVariant.toolbarC,
      };

  void _applyStyleDefaults(ConceptStyle next) {
    setState(() {
      _style = next;
      _header = _defaultHeader(next);
      _nav = _defaultNav(next);
      _sidebar = _defaultSidebar(next);
      _toolbar = _defaultToolbar(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ConceptViewData.synthetic(clubName: _clubName, role: _role);
    final surface = Theme(
      data: _themeMode == ThemeMode.dark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true),
      child: ConceptSurfaceRenderer(
        product: _product,
        style: _style,
        data: data,
        headerVariant: _header,
        navVariant: _nav,
        sidebarVariant: _sidebar,
        toolbarVariant: _toolbar,
        dataState: _dataState,
      ),
    );

    if (_clean) return surface;

    return Column(
      children: [
        Material(
          color: const Color(0xFF0A111E),
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  const Text('SS-P2-002 Stüdyo', style: TextStyle(color: Colors.white, fontFamily: SwanDna.displayFont, fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  for (final p in ConceptProduct.values) ...[
                    _chip(p.label.replaceFirst('SwanSport ', ''), _product == p, () => setState(() => _product = p)),
                    const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 6),
                  for (final s in ConceptStyle.values) ...[
                    _chip('${s.code} ${s.label}', _style == s, () => _applyStyleDefaults(s)),
                    const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 6),
                  if (_product != ConceptProduct.console) ...[
                    _chip(_header.label.split(' ').first, false, () => setState(() => _header = HeaderVariant.values[(_header.index + 1) % HeaderVariant.values.length])),
                    const SizedBox(width: 4),
                    _chip(_nav.label.split(' ').first, false, () => setState(() => _nav = NavVariant.values[(_nav.index + 1) % NavVariant.values.length])),
                  ] else ...[
                    _chip(_sidebar.label.split(' ').first, false, () => setState(() => _sidebar = SidebarVariant.values[(_sidebar.index + 1) % SidebarVariant.values.length])),
                    const SizedBox(width: 4),
                    _chip(_toolbar.label.split(' ').first, false, () => setState(() => _toolbar = ToolbarVariant.values[(_toolbar.index + 1) % ToolbarVariant.values.length])),
                  ],
                  const SizedBox(width: 6),
                  _chip(_themeMode == ThemeMode.dark ? 'Koyu' : 'Açık', _themeMode == ThemeMode.dark, () => setState(() => _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark)),
                  const SizedBox(width: 4),
                  _chip(_clubName, false, () => setState(() => _clubName = _clubName == 'Swan Akademi' ? 'Nova Spor' : 'Swan Akademi')),
                  const SizedBox(width: 4),
                  _chip(_role.label, false, () => setState(() => _role = ConceptRole.values[(_role.index + 1) % ConceptRole.values.length])),
                  const SizedBox(width: 4),
                  _chip(_dataState.name, _dataState != ConceptDataState.normal, () => setState(() => _dataState = ConceptDataState.values[(_dataState.index + 1) % ConceptDataState.values.length])),
                  const SizedBox(width: 4),
                  _chip('Temiz Mod', false, () => setState(() => _clean = true)),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: surface),
      ],
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? SwanDna.primary : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
