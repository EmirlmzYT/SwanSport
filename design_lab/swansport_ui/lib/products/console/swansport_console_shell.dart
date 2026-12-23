import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../demo_data/demo_dataset.dart';
import '../../design_system/components/swan_design_system.dart';
import 'console_screens.dart';

/// SwanSport Console (Masaüstü SaaS) ana kabuğu — daraltılabilir sol menü & duyarlı üst çubuk.
class SwanSportConsoleShell extends StatefulWidget {
  const SwanSportConsoleShell({super.key, required this.controller});

  final DemoController controller;

  @override
  State<SwanSportConsoleShell> createState() => _SwanSportConsoleShellState();
}

class _SwanSportConsoleShellState extends State<SwanSportConsoleShell> {
  bool _collapsed = false;

  static const _items = [
    (icon: Icons.dashboard_outlined, label: 'Genel Bakış'),
    (icon: Icons.groups_outlined, label: 'Sporcular'),
    (icon: Icons.grid_on_outlined, label: 'Yoklama Matrisi'),
    (icon: Icons.payments_outlined, label: 'Finans & Aidat'),
    (icon: Icons.upload_file_outlined, label: 'CSV İçe Aktar'),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final c = context.swanColors;
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    final body = switch (ctrl.visualState) {
      PreviewVisualState.loading => ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            SwanSkeleton(height: 90, radius: 12),
            SizedBox(height: 14),
            SwanSkeleton(height: 220, radius: 12),
          ],
        ),
      PreviewVisualState.empty => SwanStateView.empty(
          actionLabel: 'Normale dön',
          onAction: () => ctrl.setVisualState(PreviewVisualState.normal),
        ),
      PreviewVisualState.error => SwanStateView.error(
          onAction: () => ctrl.setVisualState(PreviewVisualState.normal),
        ),
      PreviewVisualState.normal => switch (ctrl.consoleNavIndex) {
          0 => ConsoleDashboardScreen(controller: ctrl, onNavigate: ctrl.setConsoleNav),
          1 => ConsoleAthletesScreen(controller: ctrl, onOpenCsv: () => ctrl.setConsoleNav(4)),
          2 => ConsoleAttendanceMatrixScreen(controller: ctrl),
          3 => ConsoleFinanceScreen(controller: ctrl),
          _ => const ConsoleCsvImportWizard(),
        },
    };

    final sidebar = Container(
      width: _collapsed ? 72 : 228,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.border)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Row(
              children: [
                if (_collapsed)
                  const Expanded(child: Center(child: SwanBrandMark(size: 30, showLabel: false)))
                else
                  const Expanded(
                    child: SwanBrandMark(size: 30, showLabel: true, subtitle: 'Yönetim Konsolu'),
                  ),
                if (isWide)
                  IconButton(
                    tooltip: _collapsed ? 'Menüyü genişlet' : 'Menüyü daralt',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(_collapsed ? Icons.chevron_right : Icons.chevron_left, size: 18),
                    onPressed: () => setState(() => _collapsed = !_collapsed),
                  ),
              ],
            ),
          ),
          Divider(color: c.border, height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (var i = 0; i < _items.length; i++)
                  _SidebarTile(
                    icon: _items[i].icon,
                    label: _items[i].label,
                    selected: ctrl.consoleNavIndex == i,
                    collapsed: _collapsed,
                    onTap: () {
                      ctrl.setConsoleNav(i);
                      if (!isWide) Navigator.of(context).maybePop();
                    },
                  ),
              ],
            ),
          ),
          Divider(color: c.border, height: 1),
          if (!_collapsed)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SwanStatusBadge(
                label: 'Sentetik Önizleme',
                tone: SwanTone.brand,
                icon: Icons.science_outlined,
                compact: true,
              ),
            ),
        ],
      ),
    );

    return Scaffold(
      drawer: isWide ? null : Drawer(child: SafeArea(child: sidebar)),
      appBar: AppBar(
        automaticallyImplyLeading: !isWide,
        title: Row(
          children: [
            Flexible(
              child: Text(
                _items[ctrl.consoleNavIndex].label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            if (isWide)
              SwanClubSelector(
                compact: true,
                selectedId: ctrl.activeClub.code,
                clubs: [
                  for (final club in DemoDataset.clubs) (id: club.code, name: club.name, branch: club.branch),
                ],
                onChanged: (code) => ctrl.switchClub(
                  code == 'swan' ? DemoClubId.swanAkademi : DemoClubId.novaSpor,
                ),
              ),
          ],
        ),
        actions: [
          if (isWide)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SizedBox(
                width: 220,
                child: SwanSearchField(
                  hint: 'Hızlı ara...',
                  onChanged: (_) {},
                ),
              ),
            ),
          const SizedBox(width: 6),
          SwanIconButton(
            icon: Icons.notifications_outlined,
            tooltip: 'Bildirimler',
            badgeCount: 3,
            onPressed: () => showSwanToast(context, '3 yönetim bildirimi var (simülasyon).'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isWide) sidebar,
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? c.selectedBg : Colors.transparent,
        borderRadius: SwanRadiusTokens.control,
        child: InkWell(
          onTap: onTap,
          borderRadius: SwanRadiusTokens.control,
          child: Container(
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
            alignment: collapsed ? Alignment.center : Alignment.centerLeft,
            child: Row(
              mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(icon, size: 19, color: selected ? c.brandPrimary : c.textSecondary),
                if (!collapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? c.selectedText : c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
