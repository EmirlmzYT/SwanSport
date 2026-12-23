import 'package:flutter/material.dart';
import '../tokens/swan_color_tokens.dart';
import '../tokens/swan_layout_tokens.dart';

enum SwanTone { neutral, brand, success, warning, error, info }

/// Renkten bağımsız ikon + metin destekli durum rozeti.
class SwanStatusBadge extends StatelessWidget {
  const SwanStatusBadge({
    super.key,
    required this.label,
    this.tone = SwanTone.neutral,
    this.icon,
    this.compact = false,
  });

  final String label;
  final SwanTone tone;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final (bg, fg, border) = switch (tone) {
      SwanTone.brand => (c.brandContainer, c.selectedText, c.brandPrimary.withValues(alpha: 0.25)),
      SwanTone.success => (c.successBg, c.successText, c.success.withValues(alpha: 0.25)),
      SwanTone.warning => (c.warningBg, c.warningText, c.warning.withValues(alpha: 0.25)),
      SwanTone.error => (c.errorBg, c.errorText, c.error.withValues(alpha: 0.25)),
      SwanTone.info => (c.infoBg, c.infoText, c.info.withValues(alpha: 0.25)),
      SwanTone.neutral => (c.surfaceSubtle, c.textSecondary, c.border),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SwanRadiusTokens.pill),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 12 : 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baş harfli sporcu/kullanıcı avatarı.
class SwanAvatar extends StatelessWidget {
  const SwanAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.isClub = false,
    this.accentColor,
  });

  final String name;
  final double size;
  final bool isClub;
  final Color? accentColor;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final palette = c.chartPalette;
    final color = accentColor ?? palette[name.hashCode.abs() % palette.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: isClub ? BorderRadius.circular(size * 0.26) : null,
        shape: isClub ? BoxShape.rectangle : BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _initials,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

/// Kullanıcı profil başlığı.
class SwanProfileHeader extends StatelessWidget {
  const SwanProfileHeader({
    super.key,
    required this.name,
    required this.subtitle,
    this.badgeLabel,
    this.trailing,
  });

  final String name;
  final String subtitle;
  final String? badgeLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Row(
      children: [
        SwanAvatar(name: name, size: 52),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleLarge, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.textSecondary)),
              if (badgeLabel != null) ...[
                const SizedBox(height: 6),
                SwanStatusBadge(label: badgeLabel!, tone: SwanTone.brand, compact: true, icon: Icons.verified_outlined),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
