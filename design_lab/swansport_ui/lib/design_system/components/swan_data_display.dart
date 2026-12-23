import 'package:flutter/material.dart';
import '../../shared/tr_format.dart';
import '../motion/swan_motion.dart';
import '../tokens/swan_color_tokens.dart';
import '../tokens/swan_layout_tokens.dart';
import '../typography/swan_text_theme.dart';
import 'swan_badges.dart';

/// Temel yüzey kartı — net sınır, aşırı yuvarlaklık ve gereksiz gölge yok.
class SwanCard extends StatelessWidget {
  const SwanCard({
    super.key,
    required this.child,
    this.padding = SwanSpacingTokens.card,
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final shape = RoundedRectangleBorder(
      borderRadius: SwanRadiusTokens.card,
      side: BorderSide(color: borderColor ?? c.border),
    );
    return Material(
      color: color ?? c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              customBorder: shape,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}

/// Bölüm başlığı ve isteğe bağlı aksiyon bağlantısı.
class SwanSectionHeader extends StatelessWidget {
  const SwanSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.textSecondary)),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: c.brandPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(actionLabel!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

/// Tıklanabilir KPI özet kartı.
class SwanKpiCard extends StatelessWidget {
  const SwanKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.deltaLabel,
    this.tone = SwanTone.brand,
    this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final String? deltaLabel;
  final SwanTone tone;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final accent = switch (tone) {
      SwanTone.success => c.success,
      SwanTone.warning => c.warning,
      SwanTone.error => c.error,
      SwanTone.info => c.info,
      SwanTone.neutral => c.textSecondary,
      SwanTone.brand => c.brandPrimary,
    };
    return SwanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.textSecondary),
                ),
              ),
              if (icon != null)
                Icon(icon, size: 17, color: accent),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: SwanTextTheme.numeric(context, size: 22)),
          ),
          if (deltaLabel != null) ...[
            const SizedBox(height: 6),
            SwanStatusBadge(label: deltaLabel!, tone: tone, compact: true),
          ],
        ],
      ),
    );
  }
}

/// İlerleme çubuğu — animasyonlu.
class SwanProgressBar extends StatelessWidget {
  const SwanProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 8,
    this.label,
    this.trailingLabel,
  });

  final double value;
  final Color? color;
  final double height;
  final String? label;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final clamped = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null || trailingLabel != null) ...[
          Row(
            children: [
              if (label != null)
                Expanded(child: Text(label!, style: Theme.of(context).textTheme.labelMedium)),
              if (trailingLabel != null)
                Text(trailingLabel!, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(SwanRadiusTokens.pill),
          child: Container(
            height: height,
            width: double.infinity,
            color: c.surfaceSubtle,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clamped),
              duration: SwanMotion.resolve(context, SwanMotion.normal),
              curve: SwanMotion.standard,
              builder: (_, v, __) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                child: Container(
                  decoration: BoxDecoration(
                    color: color ?? c.brandPrimary,
                    borderRadius: BorderRadius.circular(SwanRadiusTokens.pill),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Basit, anlamlı veriye dayalı çubuk grafik.
class SwanMiniBarChart extends StatelessWidget {
  const SwanMiniBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 140,
    this.barColor,
    this.valueFormatter,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final Color? barColor;
  final String Function(double)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final maxVal = values.isEmpty ? 1.0 : values.reduce((a, b) => a > b ? a : b);
    final safeMax = maxVal <= 0 ? 1.0 : maxVal;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (valueFormatter != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            valueFormatter!(values[i]),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: (values[i] / safeMax).clamp(0.08, 1.0),
                          widthFactor: 0.72,
                          child: Tooltip(
                            message: '${labels[i]}: ${valueFormatter?.call(values[i]) ?? values[i].toStringAsFixed(0)}',
                            child: Container(
                              decoration: BoxDecoration(
                                color: i == values.length - 1
                                    ? (barColor ?? c.brandPrimary)
                                    : (barColor ?? c.brandPrimary).withValues(alpha: 0.35),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Finansal işlem satırı.
class SwanTransactionRow extends StatelessWidget {
  const SwanTransactionRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isIncome,
    this.statusLabel,
    this.statusTone = SwanTone.success,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final double amount;
  final bool isIncome;
  final String? statusLabel;
  final SwanTone statusTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final amountColor = isIncome ? c.successText : c.errorText;
    return InkWell(
      onTap: onTap,
      borderRadius: SwanRadiusTokens.control,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isIncome ? c.successBg : c.errorBg,
                borderRadius: SwanRadiusTokens.control,
              ),
              child: Icon(
                isIncome ? Icons.south_west : Icons.north_east,
                size: 18,
                color: amountColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isIncome ? '+' : '-'}${TrFormat.currency(amount.abs(), decimals: false)}',
                  style: SwanTextTheme.numeric(context, size: 14, color: amountColor),
                ),
                if (statusLabel != null) ...[
                  const SizedBox(height: 3),
                  SwanStatusBadge(label: statusLabel!, tone: statusTone, compact: true),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Yoklama durum tipi — yalnızca renge dayanmadan ikon + metin ile ayrılır.
enum SwanAttendanceMark { present, absent, excused, late }

extension SwanAttendanceMarkMeta on SwanAttendanceMark {
  String get label => switch (this) {
        SwanAttendanceMark.present => 'Var',
        SwanAttendanceMark.absent => 'Yok',
        SwanAttendanceMark.excused => 'İzinli',
        SwanAttendanceMark.late => 'Geç',
      };

  IconData get icon => switch (this) {
        SwanAttendanceMark.present => Icons.check_circle,
        SwanAttendanceMark.absent => Icons.cancel,
        SwanAttendanceMark.excused => Icons.event_busy,
        SwanAttendanceMark.late => Icons.schedule,
      };
}

/// Saha kullanımı için yüksek kontrastlı yoklama seçici (Var / Yok / İzinli / Geç).
class SwanAttendanceSelector extends StatelessWidget {
  const SwanAttendanceSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final SwanAttendanceMark value;
  final ValueChanged<SwanAttendanceMark> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final mark in SwanAttendanceMark.values)
          _AttendanceOption(
            mark: mark,
            selected: mark == value,
            colors: c,
            onTap: () => onChanged(mark),
          ),
      ],
    );
  }
}

class _AttendanceOption extends StatelessWidget {
  const _AttendanceOption({
    required this.mark,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final SwanAttendanceMark mark;
  final bool selected;
  final SwanSemanticColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Orijinal SwanSport Pro yoklama dili (SS-VIS-002-after) korunarak yüksek kontrastlı seçim.
    final (activeBg, activeFg) = switch (mark) {
      SwanAttendanceMark.present => (colors.textPrimary, colors.surface),
      SwanAttendanceMark.absent => (colors.error, Colors.white),
      SwanAttendanceMark.excused => (colors.info, Colors.white),
      SwanAttendanceMark.late => (colors.warning, Colors.white),
    };

    return Semantics(
      button: true,
      selected: selected,
      label: '${mark.label} ${selected ? "seçili" : "seç"}',
      child: Material(
        color: selected ? activeBg : colors.surfaceSubtle,
        borderRadius: SwanRadiusTokens.control,
        child: InkWell(
          onTap: onTap,
          borderRadius: SwanRadiusTokens.control,
          child: Container(
            constraints: const BoxConstraints(minHeight: 38, minWidth: 64),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: SwanRadiusTokens.control,
              border: Border.all(
                color: selected ? activeBg : colors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(mark.icon, size: 15, color: selected ? activeFg : colors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  mark.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? activeFg : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
