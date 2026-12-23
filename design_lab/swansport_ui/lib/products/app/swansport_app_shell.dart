import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../design_system/components/swan_design_system.dart';
import 'app_auth_screens.dart';
import 'app_home_screens.dart';
import 'app_secondary_screens.dart';

/// SwanSport App (Mobil) ana kabuğu — APP-01..APP-15.
class SwanSportAppShell extends StatefulWidget {
  const SwanSportAppShell({super.key, required this.controller});

  final DemoController controller;

  @override
  State<SwanSportAppShell> createState() => _SwanSportAppShellState();
}

class _SwanSportAppShellState extends State<SwanSportAppShell> {
  String _subView = 'main'; // main, login, register, guest, attendance, finance

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    if (_subView == 'login') {
      return AppLoginScreen(
        controller: ctrl,
        onSuccess: () => setState(() => _subView = 'main'),
        onOpenRegister: () => setState(() => _subView = 'register'),
        onGuestAccess: () => setState(() => _subView = 'guest'),
      );
    }
    if (_subView == 'register') {
      return AppRegisterScreen(
        onComplete: () => setState(() => _subView = 'main'),
        onBack: () => setState(() => _subView = 'login'),
      );
    }

    Widget body;
    if (ctrl.visualState == PreviewVisualState.loading) {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SwanSkeleton(height: 120, radius: 12),
          SizedBox(height: 12),
          SwanSkeleton(height: 80, radius: 12),
          SizedBox(height: 12),
          SwanSkeleton(height: 160, radius: 12),
        ],
      );
    } else if (ctrl.visualState == PreviewVisualState.empty) {
      body = SwanStateView.empty(
        actionLabel: 'Normale dön',
        onAction: () => ctrl.setVisualState(PreviewVisualState.normal),
      );
    } else if (ctrl.visualState == PreviewVisualState.error) {
      body = SwanStateView.error(
        onAction: () => ctrl.setVisualState(PreviewVisualState.normal),
      );
    } else if (_subView == 'guest') {
      body = AppGuestScreen(controller: ctrl, onLogin: () => setState(() => _subView = 'login'));
    } else if (_subView == 'attendance') {
      body = AppAttendanceHistoryScreen(controller: ctrl);
    } else if (_subView == 'finance') {
      body = AppFinanceScreen(controller: ctrl);
    } else {
      body = switch (ctrl.appNavIndex) {
        0 => AppHomeScreen(
            controller: ctrl,
            onOpenPayments: () => setState(() => _subView = 'finance'),
            onOpenAttendance: () => setState(() => _subView = 'attendance'),
            onOpenCalendar: () => ctrl.setAppNav(2),
          ),
        1 => AppSocialScreen(controller: ctrl),
        2 => AppCalendarScreen(controller: ctrl),
        _ => AppProfileAndMoreScreen(
            controller: ctrl,
            onOpenClub: () => setState(() => _subView = 'guest'),
          ),
      };
    }

    final title = switch (_subView) {
      'guest' => 'Keşfet',
      'attendance' => 'Yoklama Geçmişi',
      'finance' => 'Aidat & Ödemeler',
      _ => switch (ctrl.appNavIndex) {
          0 => ctrl.activeClub.name,
          1 => 'Sosyal Akış',
          2 => 'Takvim',
          _ => 'Profil & Ayarlar',
        },
    };

    return Scaffold(
      appBar: AppBar(
        leading: _subView != 'main'
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _subView = 'main'),
              )
            : const Padding(
                padding: EdgeInsets.only(left: 12),
                child: Center(child: SwanBrandMark(size: 30, showLabel: false)),
              ),
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: [
          SwanIconButton(
            icon: Icons.login_outlined,
            tooltip: 'Giriş ekranı',
            onPressed: () => setState(() => _subView = 'login'),
          ),
          SwanIconButton(
            icon: Icons.notifications_outlined,
            tooltip: 'Bildirimler',
            badgeCount: 2,
            onPressed: () => showSwanToast(context, '2 yeni bildirim var (simülasyon).'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (ctrl.isOffline)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SwanOfflineBanner(
                isOffline: true,
                pendingCount: ctrl.pendingAttendanceChanges,
                onSync: ctrl.syncOfflineSimulated,
              ),
            ),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: ctrl.appNavIndex,
        onDestinationSelected: (idx) {
          setState(() => _subView = 'main');
          ctrl.setAppNav(idx);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.dynamic_feed_outlined), selectedIcon: Icon(Icons.dynamic_feed), label: 'Akış'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Takvim'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
