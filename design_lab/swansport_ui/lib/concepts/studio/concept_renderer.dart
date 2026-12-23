import 'package:flutter/material.dart';
import '../athletic/concept_c_screens.dart';
import '../chrome/console_sidebars.dart';
import '../chrome/console_toolbars.dart';
import '../chrome/mobile_headers.dart';
import '../chrome/mobile_navs.dart';
import '../classic/concept_a_screens.dart';
import '../glass/concept_b_screens.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// Product + Concept + Header/Nav veya Sidebar/Toolbar modüler birleştiricisi.
class ConceptSurfaceRenderer extends StatefulWidget {
  const ConceptSurfaceRenderer({
    super.key,
    required this.product,
    required this.style,
    required this.data,
    required this.headerVariant,
    required this.navVariant,
    required this.sidebarVariant,
    required this.toolbarVariant,
    this.dataState = ConceptDataState.normal,
    this.initialNavIndex = 0,
  });

  final ConceptProduct product;
  final ConceptStyle style;
  final ConceptViewData data;
  final HeaderVariant headerVariant;
  final NavVariant navVariant;
  final SidebarVariant sidebarVariant;
  final ToolbarVariant toolbarVariant;
  final ConceptDataState dataState;
  final int initialNavIndex;

  @override
  State<ConceptSurfaceRenderer> createState() => _ConceptSurfaceRendererState();
}

class _ConceptSurfaceRendererState extends State<ConceptSurfaceRenderer> {
  late int _navIndex = widget.initialNavIndex;

  static const _appNav = [
    ConceptNavItem(label: 'Ana Sayfa', icon: Icons.home_outlined, selectedIcon: Icons.home),
    ConceptNavItem(label: 'Akış', icon: Icons.dynamic_feed_outlined, selectedIcon: Icons.dynamic_feed),
    ConceptNavItem(label: 'Takvim', icon: Icons.calendar_month_outlined, selectedIcon: Icons.calendar_month),
    ConceptNavItem(label: 'Profil', icon: Icons.person_outline, selectedIcon: Icons.person),
  ];

  static const _proNav = [
    ConceptNavItem(label: 'Panel', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard),
    ConceptNavItem(label: 'Yoklama', icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check),
    ConceptNavItem(label: 'Sporcu', icon: Icons.groups_outlined, selectedIcon: Icons.groups),
    ConceptNavItem(label: 'Aidat', icon: Icons.payments_outlined, selectedIcon: Icons.payments),
    ConceptNavItem(label: 'Gelen', icon: Icons.inbox_outlined, selectedIcon: Icons.inbox),
  ];

  static const _consoleNav = [
    ConceptNavItem(label: 'Genel Bakış', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard),
    ConceptNavItem(label: 'Sporcular', icon: Icons.groups_outlined, selectedIcon: Icons.groups),
    ConceptNavItem(label: 'Yoklama', icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check),
    ConceptNavItem(label: 'Takvim', icon: Icons.calendar_month_outlined, selectedIcon: Icons.calendar_month),
    ConceptNavItem(label: 'Finans', icon: Icons.payments_outlined, selectedIcon: Icons.payments),
    ConceptNavItem(label: 'Raporlar', icon: Icons.bar_chart_outlined, selectedIcon: Icons.bar_chart),
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.product == ConceptProduct.console) {
      return _buildConsole(context);
    }
    return _buildMobile(context);
  }

  Widget _buildStateOverlay(BuildContext context, Widget normalChild) {
    if (widget.dataState == ConceptDataState.loading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final h in const [110.0, 84.0, 140.0]) ...[
            Container(
              height: h,
              decoration: BoxDecoration(
                color: SwanDna.surfaceAlt(context),
                borderRadius: BorderRadius.circular(SwanDna.rMd),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );
    }
    if (widget.dataState == ConceptDataState.empty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_outlined, size: 42, color: SwanDna.inkMuted(context)),
              const SizedBox(height: 10),
              Text('Henüz kayıt yok', style: SwanDna.display(context, size: 17)),
              const SizedBox(height: 4),
              Text('Bu görünümde gösterilecek örnek veri bulunmuyor.', textAlign: TextAlign.center, style: SwanDna.caption(context, size: 12.5)),
            ],
          ),
        ),
      );
    }
    return normalChild;
  }

  Widget _buildMobile(BuildContext context) {
    final isPro = widget.product == ConceptProduct.pro;
    final items = isPro ? _proNav : _appNav;
    final content = switch ((widget.product, widget.style)) {
      (ConceptProduct.app, ConceptStyle.classic) => ConceptAAppBody(data: widget.data),
      (ConceptProduct.app, ConceptStyle.glass) => ConceptBAppBody(data: widget.data),
      (ConceptProduct.app, ConceptStyle.athletic) => ConceptCAppBody(data: widget.data),
      (ConceptProduct.pro, ConceptStyle.classic) => ConceptAProBody(data: widget.data),
      (ConceptProduct.pro, ConceptStyle.glass) => ConceptBProBody(data: widget.data),
      (ConceptProduct.pro, ConceptStyle.athletic) => ConceptCProBody(data: widget.data),
      _ => ConceptAAppBody(data: widget.data),
    };

    final isFloatingNav = widget.navVariant == NavVariant.navB;
    final header = SwanMobileHeader(
      variant: widget.headerVariant,
      title: isPro ? widget.data.teamName : widget.data.clubName,
      subtitle: '${widget.data.clubName} • ${widget.data.branch}',
      userName: widget.data.userName,
      notificationCount: isPro ? 3 : 2,
      isPro: isPro,
    );
    final nav = SwanMobileNav(
      variant: widget.navVariant,
      items: items,
      selectedIndex: _navIndex.clamp(0, items.length - 1),
      onSelect: (idx) => setState(() => _navIndex = idx),
      showCreateAction: isFloatingNav && !isPro,
    );

    if (isFloatingNav) {
      return Scaffold(
        backgroundColor: SwanDna.bg(context),
        body: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(top: 66),
                child: _buildStateOverlay(context, content),
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: header),
            Positioned(bottom: 0, left: 0, right: 0, child: nav),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: SwanDna.bg(context),
      body: Column(
        children: [
          header,
          Expanded(child: _buildStateOverlay(context, content)),
          nav,
        ],
      ),
    );
  }

  Widget _buildConsole(BuildContext context) {
    final content = switch (widget.style) {
      ConceptStyle.classic => ConceptAConsoleBody(data: widget.data),
      ConceptStyle.glass => ConceptBConsoleBody(data: widget.data),
      ConceptStyle.athletic => ConceptCConsoleBody(data: widget.data),
    };
    final safeIdx = _navIndex.clamp(0, _consoleNav.length - 1);

    return Scaffold(
      backgroundColor: SwanDna.bg(context),
      body: Row(
        children: [
          SwanConsoleSidebar(
            variant: widget.sidebarVariant,
            items: _consoleNav,
            selectedIndex: safeIdx,
            onSelect: (idx) => setState(() => _navIndex = idx),
            clubName: widget.data.clubName,
            userName: widget.data.userName,
            userRole: widget.data.userRoleLabel,
          ),
          Expanded(
            child: Column(
              children: [
                SwanConsoleToolbar(
                  variant: widget.toolbarVariant,
                  sectionTitle: _consoleNav[safeIdx].label,
                  clubName: widget.data.clubName,
                  dateLabel: '24 Aralık 2026',
                  attendanceRate: widget.data.attendanceRate,
                ),
                Expanded(child: _buildStateOverlay(context, content)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
