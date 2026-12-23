import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'concept_tokens.dart';

/// SwanSport'a özgü yarım yay performans göstergesi (Apple Activity Rings kopyası değil).
class SwanPerformanceArc extends StatelessWidget {
  const SwanPerformanceArc({
    super.key,
    required this.value,
    required this.centerValue,
    required this.centerLabel,
    this.size = 112,
    this.strokeWidth = 10,
    this.color,
  });

  final double value;
  final String centerValue;
  final String centerLabel;
  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final active = color ?? SwanDna.accent(context);
    final track = SwanDna.border(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ArcPainter(
              value: value.clamp(0.0, 1.0),
              trackColor: track,
              activeColor: active,
              strokeWidth: strokeWidth,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(centerValue, style: SwanDna.display(context, size: size * 0.22)),
              const SizedBox(height: 1),
              Text(centerLabel, style: SwanDna.caption(context, size: size * 0.095)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.value,
    required this.trackColor,
    required this.activeColor,
    required this.strokeWidth,
  });

  final double value;
  final Color trackColor;
  final Color activeColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = math.pi * 0.75;
    const sweepFull = math.pi * 1.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepFull, false, trackPaint);
    canvas.drawArc(rect, startAngle, sweepFull * value, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) =>
      old.value != value || old.activeColor != activeColor || old.trackColor != trackColor;
}

/// İnce çizgi eğilim grafiği (Apple Health esintili).
class SwanTrendLineChart extends StatelessWidget {
  const SwanTrendLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 132,
    this.color,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final lineColor = color ?? SwanDna.accent(context);
    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _TrendPainter(
              values: values,
              lineColor: lineColor,
              gridColor: SwanDna.border(context),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final label in labels)
              Text(label, style: SwanDna.caption(context, size: 11)),
          ],
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
  });

  final List<double> values;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final range = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    final fillPath = Path();
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = size.width * (i / (values.length - 1));
      final norm = (values[i] - minV) / range;
      final y = size.height - (norm * (size.height - 16) + 8);
      final pt = Offset(x, y);
      points.add(pt);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.22),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, strokePaint);

    final dotPaint = Paint()..color = lineColor;
    for (final pt in points) {
      canvas.drawCircle(pt, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.values != values || old.lineColor != lineColor;
}

/// Kompakt çubuk grafik (finans ve haftalık yoğunluk).
class SwanConceptBarChart extends StatelessWidget {
  const SwanConceptBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 136,
    this.formatValue,
    this.accentLast = true,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final String Function(double)? formatValue;
  final bool accentLast;

  @override
  Widget build(BuildContext context) {
    final maxV = values.isEmpty ? 1.0 : values.reduce(math.max);
    final safeMax = maxV <= 0 ? 1.0 : maxV;
    final accent = SwanDna.accent(context);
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
                    if (formatValue != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(formatValue!(values[i]), style: SwanDna.caption(context, size: 10)),
                        ),
                      ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: 0.68,
                          heightFactor: (values[i] / safeMax).clamp(0.1, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: accentLast && i == values.length - 1
                                  ? accent
                                  : accent.withValues(alpha: 0.30),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: SwanDna.caption(context, size: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Standart SwanSport küçük durum hapı.
class SwanPill extends StatelessWidget {
  const SwanPill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.bg,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? SwanDna.tealInk(context);
    final fill = bg ?? SwanDna.tealTint(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SwanDna.caption(context, size: 11, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baş harfli avatar.
class SwanConceptAvatar extends StatelessWidget {
  const SwanConceptAvatar({super.key, required this.name, this.size = 36});

  final String name;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final accent = SwanDna.accent(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: SwanDna.tealTint(context),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Text(
        _initials,
        style: TextStyle(
          fontFamily: SwanDna.bodyFont,
          color: SwanDna.tealInk(context),
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

/// SwanSport konsept kartı (radius 14, ince border).
class SwanSurfaceBox extends StatelessWidget {
  const SwanSurfaceBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = SwanDna.rMd,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? SwanDna.surface(context),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? SwanDna.border(context)),
      ),
      child: child,
    );
  }
}
