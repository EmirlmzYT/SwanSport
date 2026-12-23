import 'package:flutter/material.dart';
import '../shared/concept_charts.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// Console üst araç çubuğu varyantları: TOOLBAR-A (Orijinal), TOOLBAR-B (Yüzen Kapsül), TOOLBAR-C (Analitik).
class SwanConsoleToolbar extends StatelessWidget {
  const SwanConsoleToolbar({
    super.key,
    required this.variant,
    required this.sectionTitle,
    required this.clubName,
    required this.dateLabel,
    required this.attendanceRate,
  });

  final ToolbarVariant variant;
  final String sectionTitle;
  final String clubName;
  final String dateLabel;
  final int attendanceRate;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      ToolbarVariant.toolbarA => _buildClassic(context),
      ToolbarVariant.toolbarB => _buildMacCapsule(context),
      ToolbarVariant.toolbarC => _buildAnalytical(context),
    };
  }

  Widget _buildClassic(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        border: Border(bottom: BorderSide(color: SwanDna.border(context))),
      ),
      child: Row(
        children: [
          Text('Kulüp', style: SwanDna.body(context, size: 13, color: SwanDna.inkMuted(context))),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right, size: 16, color: SwanDna.inkMuted(context)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(sectionTitle, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 14, weight: FontWeight.w700)),
          ),
          SwanPill(label: clubName, icon: Icons.shield_outlined),
          const SizedBox(width: 10),
          Icon(Icons.search, size: 19, color: SwanDna.inkMuted(context)),
          const SizedBox(width: 12),
          Icon(Icons.notifications_outlined, size: 19, color: SwanDna.inkMuted(context)),
        ],
      ),
    );
  }

  Widget _buildMacCapsule(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: SwanDna.bg(context),
        border: Border(bottom: BorderSide(color: SwanDna.border(context))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(sectionTitle, overflow: TextOverflow.ellipsis, style: SwanDna.display(context, size: 18)),
          ),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: SwanDna.surface(context),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: SwanDna.border(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search, size: 16, color: SwanDna.inkMuted(context)),
                const SizedBox(width: 8),
                Text('Komut veya sporcu ara...  ⌘K', style: SwanDna.caption(context, size: 11.5)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SwanPill(label: dateLabel, icon: Icons.calendar_today_outlined, bg: SwanDna.surface(context), color: SwanDna.ink(context)),
        ],
      ),
    );
  }

  Widget _buildAnalytical(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        border: Border(bottom: BorderSide(color: SwanDna.border(context))),
      ),
      child: Row(
        children: [
          Text(sectionTitle, style: SwanDna.body(context, size: 14, weight: FontWeight.w700)),
          const SizedBox(width: 14),
          SwanPill(label: 'Katılım %$attendanceRate', icon: Icons.trending_up),
          const SizedBox(width: 8),
          SwanPill(label: dateLabel, bg: SwanDna.surfaceAlt(context), color: SwanDna.ink(context)),
          const Spacer(),
          Text(clubName, style: SwanDna.caption(context, size: 11.5)),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: SwanDna.actionFill(context),
              borderRadius: BorderRadius.circular(SwanDna.rSm),
            ),
            child: Text(
              'Rapor Al',
              style: SwanDna.caption(context, size: 11.5, color: SwanDna.onActionFill(context)),
            ),
          ),
        ],
      ),
    );
  }
}
