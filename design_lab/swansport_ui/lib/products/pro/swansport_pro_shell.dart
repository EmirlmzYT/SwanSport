import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../design_system/components/swan_design_system.dart';
import 'pro_attendance_screen.dart';
import 'pro_screens.dart';

/// SwanSport Pro (Saha Operasyonları) ana kabuğu — alt etiketler asla kırpılmaz.
class SwanSportProShell extends StatelessWidget {
  const SwanSportProShell({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (controller.visualState == PreviewVisualState.loading) {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SwanSkeleton(height: 140, radius: 12),
          SizedBox(height: 12),
          SwanSkeleton(height: 90, radius: 12),
          SizedBox(height: 12),
          SwanSkeleton(height: 160, radius: 12),
        ],
      );
    } else if (controller.visualState == PreviewVisualState.empty) {
      body = SwanStateView.empty(actionLabel: 'Normale dön', onAction: () => controller.setVisualState(PreviewVisualState.normal));
    } else if (controller.visualState == PreviewVisualState.error) {
      body = SwanStateView.error(onAction: () => controller.setVisualState(PreviewVisualState.normal));
    } else {
      body = switch (controller.proNavIndex) {
        0 => ProDashboardScreen(
            controller: controller,
            onOpenAttendance: () => controller.setProNav(1),
            onOpenFinance: () => controller.setProNav(3),
            onOpenAthletes: () => controller.setProNav(2),
          ),
        1 => ProLiveAttendanceScreen(controller: controller),
        2 => ProAthletesAndDuesScreen(controller: controller),
        3 => ProAthletesAndDuesScreen(controller: controller, financeOnly: true),
        _ => const ProInboxScreen(),
      };
    }

    final title = switch (controller.proNavIndex) {
      0 => '${controller.activeClub.name} Pro',
      1 => 'Canlı Yoklama',
      2 => 'Sporcular',
      3 => 'Aidatlar',
      _ => 'Gelen Kutusu',
    };

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Center(child: SwanBrandMark(size: 30, showLabel: false)),
        ),
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: controller.isOffline ? 'Çevrimdışı' : 'Çevrimiçi',
            icon: Icon(
              controller.isOffline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
              size: 20,
              color: controller.isOffline ? context.swanColors.warning : context.swanColors.success,
            ),
            onPressed: () {
              controller.setOffline(!controller.isOffline);
              showSwanToast(
                context,
                controller.isOffline ? 'Çevrimdışı mod simülasyonu açıldı.' : 'Bağlantı simülasyonu geri geldi.',
              );
            },
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.proNavIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: controller.setProNav,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Panel'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), selectedIcon: Icon(Icons.fact_check), label: 'Yoklama'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Sporcu'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments), label: 'Aidat'),
          NavigationDestination(icon: Icon(Icons.inbox_outlined), selectedIcon: Icon(Icons.inbox), label: 'Gelen'),
        ],
      ),
    );
  }
}
