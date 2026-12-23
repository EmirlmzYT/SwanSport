import 'package:flutter/material.dart';
import '../motion/swan_motion.dart';
import '../tokens/swan_color_tokens.dart';
import '../tokens/swan_layout_tokens.dart';

enum SwanButtonVariant { primary, secondary, destructive, ghost }

/// SwanSport birleşik buton bileşeni (loading, icon, erişilebilir odak desteği).
class SwanButton extends StatelessWidget {
  const SwanButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SwanButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final SwanButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final enabled = onPressed != null && !loading;

    final (bg, fg, border) = switch (variant) {
      SwanButtonVariant.primary => (
          enabled ? c.brandPrimary : c.disabledBg,
          enabled ? c.onBrandPrimary : c.disabledText,
          Colors.transparent,
        ),
      SwanButtonVariant.secondary => (
          enabled ? c.surface : c.disabledBg,
          enabled ? c.textPrimary : c.disabledText,
          enabled ? c.borderStrong : c.border,
        ),
      SwanButtonVariant.destructive => (
          enabled ? c.error : c.disabledBg,
          enabled ? Colors.white : c.disabledText,
          Colors.transparent,
        ),
      SwanButtonVariant.ghost => (
          Colors.transparent,
          enabled ? c.brandPrimary : c.disabledText,
          Colors.transparent,
        ),
    };

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: compact ? 16 : 18, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 13 : 14,
            ),
          ),
        ),
      ],
    );

    final button = Material(
      color: bg,
      borderRadius: SwanRadiusTokens.control,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: SwanRadiusTokens.control,
        child: AnimatedContainer(
          duration: SwanMotion.resolve(context, SwanMotion.micro),
          constraints: BoxConstraints(minHeight: compact ? 38 : 44),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            borderRadius: SwanRadiusTokens.control,
            border: border == Colors.transparent ? null : Border.all(color: border),
          ),
          child: child,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// İkon butonu — mobil dokunma alanı >= 40/48 px.
class SwanIconButton extends StatelessWidget {
  const SwanIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.backgroundColor,
    this.badgeCount,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    Widget btn = IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20, color: color ?? c.textSecondary),
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        minimumSize: const Size(40, 40),
        shape: RoundedRectangleBorder(borderRadius: SwanRadiusTokens.control),
      ),
    );
    if (badgeCount != null && badgeCount! > 0) {
      btn = Stack(
        clipBehavior: Clip.none,
        children: [
          btn,
          Positioned(
            right: 4,
            top: 4,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: c.error,
                  borderRadius: BorderRadius.circular(SwanRadiusTokens.pill),
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                alignment: Alignment.center,
                child: Text(
                  badgeCount! > 9 ? '9+' : '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return btn;
  }
}

/// Segmentli seçim kontrolü.
class SwanSegmentedControl<T> extends StatelessWidget {
  const SwanSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  final List<({T value, String label, IconData? icon})> items;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        borderRadius: SwanRadiusTokens.control,
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            Flexible(
              child: GestureDetector(
                onTap: () => onChanged(item.value),
                child: AnimatedContainer(
                  duration: SwanMotion.resolve(context, SwanMotion.micro),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: item.value == selected ? c.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: item.value == selected
                        ? SwanShadowTokens.subtle(Theme.of(context).brightness)
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (item.icon != null) ...[
                        Icon(
                          item.icon,
                          size: 14,
                          color: item.value == selected ? c.brandPrimary : c.textSecondary,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          item.label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: item.value == selected ? FontWeight.w600 : FontWeight.w500,
                            color: item.value == selected ? c.textPrimary : c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
