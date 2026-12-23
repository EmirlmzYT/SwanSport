import 'package:flutter/material.dart';
import '../adapters/approved_preview_adapter.dart';
import '../foundation/approved_tokens.dart';
import '../models/approved_models.dart';
import '../products/app/approved_app_shell.dart';
import '../products/console/approved_console_shell.dart';
import '../products/pro/approved_pro_shell.dart';

/// Onaylı SS-P2-003 tekil önizleme merkezi (App B1, Pro B2+A2, Console B3+C3).
class ApprovedPreviewHub extends StatefulWidget {
  const ApprovedPreviewHub({
    super.key,
    this.initialProduct = ApprovedProduct.app,
    this.initialThemeMode = ThemeMode.light,
    this.initialScreenId,
    this.cleanMode = false,
  });

  final ApprovedProduct initialProduct;
  final ThemeMode initialThemeMode;
  final String? initialScreenId;
  final bool cleanMode;

  @override
  State<ApprovedPreviewHub> createState() => _ApprovedPreviewHubState();
}

class _ApprovedPreviewHubState extends State<ApprovedPreviewHub> {
  late final ApprovedPreviewAdapter _adapter = ApprovedPreviewAdapter()
    ..product = widget.initialProduct
    ..role = widget.initialProduct == ApprovedProduct.console
        ? ApprovedRole.manager
        : (widget.initialProduct == ApprovedProduct.app
            ? ApprovedRole.parent
            : ApprovedRole.coach)
    ..themeMode = widget.initialThemeMode
    ..showPreviewChrome = !widget.cleanMode;

  @override
  void dispose() {
    _adapter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _adapter,
      builder: (context, _) {
        final s = _adapter.state;
        final surface = switch (_adapter.product) {
          ApprovedProduct.app => ApprovedAppShell(
              state: s,
              onToggleLike: _adapter.toggleLike,
              onSelectChild: _adapter.setSelectedChild,
              onSwitchClub: _adapter.switchClub,
              initialScreenId: widget.initialScreenId ?? 'APP-05',
            ),
          ApprovedProduct.pro => ApprovedProShell(
              state: s,
              onSetAttendance: _adapter.setAttendance,
              onMarkAllPresent: _adapter.markAllPresent,
              onSaveAttendance: _adapter.saveAttendance,
              onRecordPayment: _adapter.recordPayment,
              onSelectTeam: _adapter.setActiveTeam,
              onSwitchClub: _adapter.switchClub,
              initialScreenId: widget.initialScreenId ?? 'PRO-02',
            ),
          ApprovedProduct.console => ApprovedConsoleShell(
              state: s,
              onRecordPayment: _adapter.recordPayment,
              onSwitchClub: _adapter.switchClub,
              initialScreenId: widget.initialScreenId ?? 'CONSOLE-02',
            ),
        };

        final themed = Theme(
          data: _adapter.themeMode == ThemeMode.dark
              ? ApprovedTokens.darkTheme()
              : ApprovedTokens.lightTheme(),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(_adapter.textScale),
            ),
            child: surface,
          ),
        );

        if (!_adapter.showPreviewChrome) return themed;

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
                      const Text(
                        'Onaylı SS-P2-003',
                        style: TextStyle(color: Colors.white, fontFamily: ApprovedTokens.displayFont, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      for (final p in ApprovedProduct.values) ...[
                        _pill(
                          p == ApprovedProduct.app
                              ? 'App (B1)'
                              : p == ApprovedProduct.pro
                                  ? 'Pro (B2+A2)'
                                  : 'Console (B3+C3)',
                          _adapter.product == p,
                          () => _adapter.setProduct(p),
                        ),
                        const SizedBox(width: 4),
                      ],
                      const SizedBox(width: 6),
                      _pill(s.activeClub.name, false, () => _adapter.switchClub(s.activeClub.id == 'swan' ? 'nova' : 'swan')),
                      const SizedBox(width: 4),
                      _pill(s.role.label, false, () {
                        final vals = ApprovedRole.values;
                        _adapter.setRole(vals[(vals.indexOf(s.role) + 1) % vals.length]);
                      }),
                      const SizedBox(width: 4),
                      _pill(_adapter.themeMode == ThemeMode.dark ? 'Koyu' : 'Açık', _adapter.themeMode == ThemeMode.dark, () {
                        _adapter.setThemeMode(_adapter.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
                      }),
                      const SizedBox(width: 4),
                      _pill('${(_adapter.textScale * 100).round()}%', _adapter.textScale > 1, () {
                        _adapter.setTextScale(_adapter.textScale == 1.0 ? 1.3 : (_adapter.textScale == 1.3 ? 2.0 : 1.0));
                      }),
                      const SizedBox(width: 4),
                      _pill(s.dataState.name, s.dataState != ApprovedDataState.normal, () {
                        final vals = ApprovedDataState.values;
                        _adapter.setDataState(vals[(vals.indexOf(s.dataState) + 1) % vals.length]);
                      }),
                      const SizedBox(width: 4),
                      _pill('Sıfırla', false, _adapter.resetAll),
                      const SizedBox(width: 4),
                      _pill('Gizle', false, () => _adapter.setShowChrome(false)),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: themed),
          ],
        );
      },
    );
  }

  Widget _pill(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? ApprovedTokens.primary : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
