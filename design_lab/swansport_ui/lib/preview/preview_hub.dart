import 'package:flutter/material.dart';
import '../demo_data/demo_controller.dart';
import '../demo_data/demo_dataset.dart';
import '../design_system/components/swan_design_system.dart';
import '../products/app/swansport_app_shell.dart';
import '../products/console/swansport_console_shell.dart';
import '../products/pro/swansport_pro_shell.dart';
import '../approved/preview/approved_preview_hub.dart';
import '../concepts/studio/comparison_studio.dart';
import 'component_gallery_screen.dart';

/// Bağımsız Faz 2A önizleme çubuğu ve ürün anahtarlayıcı.
/// Üstteki kontrol şeridi gizlenerek ürün saf hâliyle incelenebilir.
class PreviewHub extends StatelessWidget {
  const PreviewHub({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final activeView = switch (controller.surface) {
      PreviewSurface.app => SwanSportAppShell(controller: controller),
      PreviewSurface.pro => SwanSportProShell(controller: controller),
      PreviewSurface.console => SwanSportConsoleShell(controller: controller),
      PreviewSurface.gallery => const Scaffold(body: SafeArea(child: ComponentGalleryScreen())),
      PreviewSurface.concepts => const ConceptComparisonStudio(),
      PreviewSurface.approved => const ApprovedPreviewHub(),
    };

    final scaledView = MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(controller.simulatedTextScale),
      ),
      child: activeView,
    );

    if (!controller.showPreviewChrome) {
      return Stack(
        children: [
          scaledView,
          Positioned(
            right: 12,
            bottom: 12,
            child: FloatingActionButton.small(
              tooltip: 'Önizleme kontrollerini göster',
              onPressed: () => controller.setShowPreviewChrome(true),
              backgroundColor: c.brandNavy,
              foregroundColor: Colors.white,
              child: const Icon(Icons.tune, size: 18),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Material(
          color: c.brandNavy,
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  const Text(
                    'Faz 2A UI Lab',
                    style: TextStyle(color: Colors.white, fontFamily: 'Sora', fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  const SizedBox(width: 10),
                  for (final entry in const [
                    (PreviewSurface.app, 'App'),
                    (PreviewSurface.pro, 'Pro'),
                    (PreviewSurface.console, 'Console'),
                    (PreviewSurface.gallery, 'Galeri'),
                    (PreviewSurface.concepts, '9 Konsept'),
                    (PreviewSurface.approved, 'Onaylı'),
                  ]) ...[
                    _pill(
                      label: entry.$2,
                      active: controller.surface == entry.$1,
                      onTap: () => controller.switchSurface(entry.$1),
                    ),
                    const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 8),
                  _pill(
                    label: controller.activeClub.name,
                    active: false,
                    icon: Icons.shield_outlined,
                    onTap: () => controller.switchClub(
                      controller.activeClubId == DemoClubId.swanAkademi
                          ? DemoClubId.novaSpor
                          : DemoClubId.swanAkademi,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _pill(
                    label: controller.activeRole.label,
                    active: false,
                    icon: Icons.badge_outlined,
                    onTap: () {
                      final values = DemoRole.values;
                      final next = values[(values.indexOf(controller.activeRole) + 1) % values.length];
                      controller.setRole(next);
                    },
                  ),
                  const SizedBox(width: 4),
                  _pill(
                    label: controller.themeMode == ThemeMode.dark ? 'Koyu' : 'Açık',
                    active: controller.themeMode == ThemeMode.dark,
                    icon: controller.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                    onTap: () => controller.setThemeMode(
                      controller.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _pill(
                    label: '${(controller.simulatedTextScale * 100).round()}%',
                    active: controller.simulatedTextScale > 1.0,
                    icon: Icons.format_size,
                    onTap: () {
                      final next = controller.simulatedTextScale == 1.0
                          ? 1.3
                          : controller.simulatedTextScale == 1.3
                              ? 2.0
                              : 1.0;
                      controller.setTextScale(next);
                    },
                  ),
                  const SizedBox(width: 4),
                  _pill(
                    label: switch (controller.visualState) {
                      PreviewVisualState.normal => 'Normal',
                      PreviewVisualState.loading => 'Yükleme',
                      PreviewVisualState.empty => 'Boş',
                      PreviewVisualState.error => 'Hata',
                    },
                    active: controller.visualState != PreviewVisualState.normal,
                    onTap: () {
                      final values = PreviewVisualState.values;
                      final next = values[(values.indexOf(controller.visualState) + 1) % values.length];
                      controller.setVisualState(next);
                    },
                  ),
                  const SizedBox(width: 4),
                  _pill(
                    label: 'Sıfırla',
                    active: false,
                    icon: Icons.refresh,
                    onTap: controller.resetAll,
                  ),
                  const SizedBox(width: 4),
                  _pill(
                    label: 'Gizle',
                    active: false,
                    icon: Icons.visibility_off_outlined,
                    onTap: () => controller.setShowPreviewChrome(false),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: scaledView),
      ],
    );
  }

  Widget _pill({
    required String label,
    required bool active,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF007F83) : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
