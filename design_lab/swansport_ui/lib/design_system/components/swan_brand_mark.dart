import 'package:flutter/material.dart';
import '../tokens/swan_color_tokens.dart';

/// Resmi SwanSport logosunu ve marka başlığını gösterir.
class SwanBrandMark extends StatelessWidget {
  const SwanBrandMark({
    super.key,
    this.size = 36,
    this.showLabel = true,
    this.subtitle,
    this.labelColor,
  });

  final double size;
  final bool showLabel;
  final String? subtitle;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final logo = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        'assets/branding/official_swan_logo.jpg',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: c.brandPrimary,
          alignment: Alignment.center,
          child: Text(
            'S',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: size * 0.52,
            ),
          ),
        ),
      ),
    );

    if (!showLabel) return logo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SwanSport',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w700,
                      color: labelColor ?? c.textPrimary,
                      letterSpacing: -0.3,
                    ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: (labelColor ?? c.textMuted).withValues(alpha: 0.85),
                      ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
