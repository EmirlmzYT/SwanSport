import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../foundation/approved_tokens.dart';

/// Onaylı ortak opak kart ve temel bileşenler.
class ApprovedCard extends StatelessWidget {
  const ApprovedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = ApprovedTokens.rMd,
    this.onTap,
    this.borderColor,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? ApprovedTokens.border(context)),
    );
    return Material(
      color: color ?? ApprovedTokens.surface(context),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(onTap: onTap, customBorder: shape, child: Padding(padding: padding, child: child)),
    );
  }
}

class ApprovedPill extends StatelessWidget {
  const ApprovedPill({super.key, required this.label, this.icon, this.color, this.bg});

  final String label;
  final IconData? icon;
  final Color? color;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? ApprovedTokens.tealInk(context);
    final fill = bg ?? ApprovedTokens.tealTint(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(ApprovedTokens.rPill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context, size: 11, color: fg)),
          ),
        ],
      ),
    );
  }
}

class ApprovedButton extends StatelessWidget {
  const ApprovedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.secondary = false,
    this.danger = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary;
  final bool danger;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bg = danger
        ? ApprovedTokens.danger(context)
        : secondary
            ? ApprovedTokens.surfaceAlt(context)
            : ApprovedTokens.actionFill(context);
    final fg = danger
        ? Colors.white
        : secondary
            ? ApprovedTokens.ink(context)
            : ApprovedTokens.onActionFill(context);
    final btn = Material(
      color: onPressed == null ? ApprovedTokens.surfaceAlt(context) : bg,
      borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
      child: InkWell(
        borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
        onTap: onPressed,
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 38 : 44),
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: compact ? 7 : 10),
          decoration: secondary
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                  border: Border.all(color: ApprovedTokens.border(context)),
                )
              : null,
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 17, color: fg), const SizedBox(width: 7)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ApprovedTokens.body(context, size: compact ? 12.5 : 13.5, weight: FontWeight.w700, color: onPressed == null ? ApprovedTokens.inkMuted(context) : fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class ApprovedAvatar extends StatelessWidget {
  const ApprovedAvatar({super.key, required this.name, this.size = 36});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.isEmpty
        ? 'S'
        : parts.length == 1
            ? parts.first[0].toUpperCase()
            : '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ApprovedTokens.tealTint(context),
        shape: BoxShape.circle,
        border: Border.all(color: ApprovedTokens.accent(context).withValues(alpha: 0.25)),
      ),
      child: Text(
        initials,
        style: ApprovedTokens.caption(context, size: size * 0.34, color: ApprovedTokens.tealInk(context)),
      ),
    );
  }
}

/// C3 onaylı yarım yay performans göstergesi.
class ApprovedArcGauge extends StatelessWidget {
  const ApprovedArcGauge({
    super.key,
    required this.value,
    required this.centerValue,
    required this.centerLabel,
    this.size = 104,
    this.color,
  });

  final double value;
  final String centerValue;
  final String centerLabel;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ApprovedArcPainter(
              value: value.clamp(0.0, 1.0),
              track: ApprovedTokens.border(context),
              active: color ?? ApprovedTokens.accent(context),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(centerValue, style: ApprovedTokens.display(context, size: size * 0.22)),
              Text(centerLabel, style: ApprovedTokens.caption(context, size: size * 0.10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ApprovedArcPainter extends CustomPainter {
  _ApprovedArcPainter({required this.value, required this.track, required this.active});
  final double value;
  final Color track;
  final Color active;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: (size.width - 10) / 2);
    final p1 = Paint()..color = track..style = PaintingStyle.stroke..strokeWidth = 9..strokeCap = StrokeCap.round;
    final p2 = Paint()..color = active..style = PaintingStyle.stroke..strokeWidth = 9..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi * 0.75, math.pi * 1.5, false, p1);
    canvas.drawArc(rect, math.pi * 0.75, math.pi * 1.5 * value, false, p2);
  }

  @override
  bool shouldRepaint(covariant _ApprovedArcPainter old) => old.value != value || old.active != active;
}

/// C3 onaylı çizgi eğilim grafiği.
class ApprovedLineChart extends StatelessWidget {
  const ApprovedLineChart({super.key, required this.values, required this.labels, this.height = 132, this.color});

  final List<double> values;
  final List<String> labels;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _ApprovedLinePainter(
              values: values,
              color: color ?? ApprovedTokens.accent(context),
              grid: ApprovedTokens.border(context),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [for (final l in labels) Text(l, style: ApprovedTokens.caption(context, size: 10.5))],
        ),
      ],
    );
  }
}

class _ApprovedLinePainter extends CustomPainter {
  _ApprovedLinePainter({required this.values, required this.color, required this.grid});
  final List<double> values;
  final Color color;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;
    final gp = Paint()..color = grid..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gp);
    }
    final path = Path();
    final fill = Path();
    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = size.width * (i / (values.length - 1));
      final y = size.height - (((values[i] - minV) / span) * (size.height - 16) + 8);
      pts.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
        fill.moveTo(x, size.height);
        fill.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fill.lineTo(x, y);
      }
    }
    fill.lineTo(size.width, size.height);
    fill.close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final dp = Paint()..color = color;
    for (final p in pts) {
      canvas.drawCircle(p, 3.0, dp);
    }
  }

  @override
  bool shouldRepaint(covariant _ApprovedLinePainter old) => old.values != values || old.color != color;
}

/// C3 onaylı çubuk grafik.
class ApprovedBarChart extends StatelessWidget {
  const ApprovedBarChart({super.key, required this.values, required this.labels, this.height = 132, this.formatValue});

  final List<double> values;
  final List<String> labels;
  final double height;
  final String Function(double)? formatValue;

  @override
  Widget build(BuildContext context) {
    final maxV = values.isEmpty ? 1.0 : values.reduce(math.max);
    final safe = maxV <= 0 ? 1.0 : maxV;
    final accent = ApprovedTokens.accent(context);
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
                    if (formatValue != null) ...[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(formatValue!(values[i]), style: ApprovedTokens.caption(context, size: 10)),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: 0.68,
                          heightFactor: (values[i] / safe).clamp(0.1, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: i == values.length - 1 ? accent : accent.withValues(alpha: 0.30),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context, size: 10.5)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Standart yükleme / boş / hata / çevrimdışı durum görünümü.
class ApprovedStateView extends StatelessWidget {
  const ApprovedStateView({super.key, required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: ApprovedTokens.accent(context)),
              const SizedBox(height: 12),
              Text(title, textAlign: TextAlign.center, style: ApprovedTokens.display(context, size: 17)),
              const SizedBox(height: 6),
              Text(message, textAlign: TextAlign.center, style: ApprovedTokens.caption(context, size: 12.5, weight: FontWeight.w500)),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 14),
                ApprovedButton(label: actionLabel!, onPressed: onAction, secondary: true, compact: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
