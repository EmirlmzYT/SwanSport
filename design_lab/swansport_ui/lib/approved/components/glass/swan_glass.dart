import 'dart:ui';
import 'package:flutter/material.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// Swan Glass materyal yüzeyi (erişilebilirlik/düşük performans için opak yedekli).
class SwanGlassSurface extends StatelessWidget {
  const SwanGlassSurface({
    super.key,
    required this.child,
    this.radius = ApprovedTokens.rMd,
    this.padding = EdgeInsets.zero,
    this.blur = 16,
    this.opaqueFallback = false,
    this.border,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final bool opaqueFallback;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final dark = ApprovedTokens.isDark(context);
    final disableFx = opaqueFallback || (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final fill = (dark ? ApprovedTokens.darkSurface : ApprovedTokens.lightSurface)
        .withValues(alpha: disableFx ? 1.0 : (dark ? 0.80 : 0.86));
    final rim = border ??
        Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.85),
        );

    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: rim,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.30 : 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );

    if (disableFx) return inner;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: inner,
      ),
    );
  }
}

/// Yüzen cam alt navigasyon (B1 App & B2 Pro).
class SwanGlassNavigationBar extends StatelessWidget {
  const SwanGlassNavigationBar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
    this.showCreateButton = false,
    this.onCreate,
  });

  final List<ApprovedNavDest> items;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final bool showCreateButton;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final bar = SwanGlassSurface(
      radius: ApprovedTokens.rPill,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: item.id == selectedId,
                label: item.label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(item.id),
                  child: AnimatedContainer(
                    duration: ApprovedTokens.motion(context, ApprovedTokens.mElement),
                    curve: Curves.easeOutCubic,
                    constraints: const BoxConstraints(minHeight: 46),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                    decoration: BoxDecoration(
                      color: item.id == selectedId
                          ? ApprovedTokens.tealTint(context)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.id == selectedId ? item.selectedIcon : item.icon,
                          size: 19,
                          color: item.id == selectedId
                              ? ApprovedTokens.tealInk(context)
                              : ApprovedTokens.inkMuted(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ApprovedTokens.caption(
                            context,
                            size: 10,
                            weight: item.id == selectedId ? FontWeight.w700 : FontWeight.w500,
                            color: item.id == selectedId
                                ? ApprovedTokens.tealInk(context)
                                : ApprovedTokens.inkMuted(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Row(
          children: [
            Expanded(child: bar),
            if (showCreateButton) ...[
              const SizedBox(width: 8),
              SwanGlassButton(
                icon: Icons.add,
                tooltip: 'Yeni paylaşım',
                onPressed: onCreate ?? () {},
                filled: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cam dairesel buton.
class SwanGlassButton extends StatelessWidget {
  const SwanGlassButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
    this.size = 48,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool filled;
  final double size;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final bg = filled ? ApprovedTokens.actionFill(context) : ApprovedTokens.surface(context);
    final fg = filled ? ApprovedTokens.onActionFill(context) : ApprovedTokens.ink(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: bg,
          shape: CircleBorder(
            side: filled ? BorderSide.none : BorderSide(color: ApprovedTokens.border(context)),
          ),
          elevation: filled ? 2 : 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Tooltip(
              message: tooltip,
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(icon, size: filled ? 23 : 20, color: fg),
              ),
            ),
          ),
        ),
        if (badge != null && badge! > 0)
          Positioned(
            right: 2,
            top: 2,
            child: IgnorePointer(
              child: Container(
                width: 17,
                height: 17,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ApprovedTokens.danger(context),
                  shape: BoxShape.circle,
                  border: Border.all(color: ApprovedTokens.surface(context), width: 1.5),
                ),
                child: Text(
                  badge! > 9 ? '9+' : '$badge',
                  style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700, height: 1),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Cam üst başlık (App B1 & Pro B2).
class SwanGlassHeader extends StatelessWidget {
  const SwanGlassHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.isPro = false,
    this.showBack = false,
    this.onBack,
    this.notificationCount = 0,
    this.onNotify,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final bool isPro;
  final bool showBack;
  final VoidCallback? onBack;
  final int notificationCount;
  final VoidCallback? onNotify;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SwanGlassSurface(
      radius: 0,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      border: Border(bottom: BorderSide(color: ApprovedTokens.border(context))),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (showBack) ...[
              SwanGlassButton(icon: Icons.arrow_back, tooltip: 'Geri', onPressed: onBack ?? () {}, size: 40),
              const SizedBox(width: 8),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: ApprovedTokens.surfaceAlt(context),
                  borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                  border: Border.all(color: ApprovedTokens.border(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ApprovedTokens.logo(size: 20),
                    const SizedBox(width: 6),
                    Text(
                      isPro ? 'Pro' : 'SwanSport',
                      style: ApprovedTokens.body(context, size: 12.5, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(context, size: 14, weight: FontWeight.w700)),
                  if (subtitle != null)
                    Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context, size: 10.5)),
                ],
              ),
            ),
            if (trailing != null) ...[trailing!, const SizedBox(width: 6)],
            if (onNotify != null)
              SwanGlassButton(
                icon: Icons.notifications_outlined,
                tooltip: 'Bildirimler',
                onPressed: onNotify!,
                size: 40,
                badge: notificationCount,
              ),
          ],
        ),
      ),
    );
  }
}

/// Cam segment kontrolü.
class SwanGlassSegmentedControl<T> extends StatelessWidget {
  const SwanGlassSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  final List<({T value, String label})> items;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ApprovedTokens.surfaceAlt(context),
        borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
        border: Border.all(color: ApprovedTokens.border(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            Flexible(
              child: GestureDetector(
                onTap: () => onChanged(item.value),
                child: AnimatedContainer(
                  duration: ApprovedTokens.motion(context, ApprovedTokens.mMicro),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: item.value == selected ? ApprovedTokens.surface(context) : Colors.transparent,
                    borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                  ),
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: ApprovedTokens.caption(
                      context,
                      size: 12,
                      weight: item.value == selected ? FontWeight.w700 : FontWeight.w500,
                      color: item.value == selected ? ApprovedTokens.ink(context) : ApprovedTokens.inkMuted(context),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// B3 macOS esintili cam masaüstü kenar çubuğu (daraltılabilir + gruplu).
class SwanGlassSidebar extends StatelessWidget {
  const SwanGlassSidebar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
    required this.clubName,
    required this.userName,
    required this.userRole,
    required this.collapsed,
    required this.onToggleCollapse,
    this.onSwitchClub,
  });

  final List<ApprovedNavDest> items;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final String clubName;
  final String userName;
  final String userRole;
  final bool collapsed;
  final VoidCallback onToggleCollapse;
  final VoidCallback? onSwitchClub;

  @override
  Widget build(BuildContext context) {
    final dark = ApprovedTokens.isDark(context);
    final groups = <String, List<ApprovedNavDest>>{};
    for (final item in items) {
      groups.putIfAbsent(item.group ?? 'GENEL', () => []).add(item);
    }

    return Container(
      width: collapsed ? 72 : 236,
      decoration: BoxDecoration(
        color: (dark ? ApprovedTokens.darkSurface : ApprovedTokens.lightSurfaceAlt).withValues(alpha: dark ? 0.85 : 0.90),
        border: Border(right: BorderSide(color: ApprovedTokens.border(context))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 8, 10),
            child: Row(
              children: [
                ApprovedTokens.logo(size: 28),
                if (!collapsed) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('SwanSport', overflow: TextOverflow.ellipsis, style: ApprovedTokens.display(context, size: 15.5)),
                  ),
                ],
                IconButton(
                  tooltip: collapsed ? 'Genişlet' : 'Daralt',
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                  icon: Icon(collapsed ? Icons.chevron_right : Icons.chevron_left, color: ApprovedTokens.inkMuted(context)),
                  onPressed: onToggleCollapse,
                ),
              ],
            ),
          ),
          if (!collapsed)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                onTap: onSwitchClub,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: ApprovedTokens.surface(context),
                    borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                    border: Border.all(color: ApprovedTokens.border(context)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 16, color: ApprovedTokens.accent(context)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(clubName, overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(context, size: 12.5, weight: FontWeight.w700))),
                      Icon(Icons.unfold_more, size: 15, color: ApprovedTokens.inkMuted(context)),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final entry in groups.entries) ...[
                  if (!collapsed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                      child: Text(entry.key, style: ApprovedTokens.caption(context, size: 9.5)),
                    ),
                  for (final item in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Tooltip(
                        message: item.label,
                        child: Material(
                          color: item.id == selectedId ? ApprovedTokens.tealTint(context) : Colors.transparent,
                          borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                            onTap: () => onSelect(item.id),
                            child: Container(
                              height: 36,
                              padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
                              alignment: collapsed ? Alignment.center : Alignment.centerLeft,
                              child: Row(
                                mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    item.id == selectedId ? item.selectedIcon : item.icon,
                                    size: 17,
                                    color: item.id == selectedId ? ApprovedTokens.tealInk(context) : ApprovedTokens.inkMuted(context),
                                  ),
                                  if (!collapsed) ...[
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        item.label,
                                        overflow: TextOverflow.ellipsis,
                                        style: ApprovedTokens.body(
                                          context,
                                          size: 12.5,
                                          weight: item.id == selectedId ? FontWeight.w700 : FontWeight.w500,
                                          color: item.id == selectedId ? ApprovedTokens.tealInk(context) : ApprovedTokens.ink(context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          Divider(color: ApprovedTokens.border(context), height: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: ApprovedTokens.tealTint(context),
                  child: Text(
                    userName.isEmpty ? 'S' : userName[0].toUpperCase(),
                    style: ApprovedTokens.caption(context, size: 11, color: ApprovedTokens.tealInk(context)),
                  ),
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName, overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(context, size: 12, weight: FontWeight.w700)),
                        Text(userRole, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context, size: 10)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// B3 cam üst araç çubuğu (Console).
class SwanGlassToolbar extends StatelessWidget {
  const SwanGlassToolbar({
    super.key,
    required this.title,
    required this.clubName,
    required this.dateLabel,
    this.notificationCount = 0,
    this.onSearch,
    this.onNotify,
    this.trailing,
  });

  final String title;
  final String clubName;
  final String dateLabel;
  final int notificationCount;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onNotify;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 1100;
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: ApprovedTokens.bg(context),
        border: Border(bottom: BorderSide(color: ApprovedTokens.border(context))),
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(title, overflow: TextOverflow.ellipsis, style: ApprovedTokens.display(context, size: 17)),
          ),
          const SizedBox(width: 12),
          const Spacer(),
          if (!compact) ...[
            SizedBox(
              width: 230,
              height: 36,
              child: TextField(
                onChanged: onSearch,
                decoration: InputDecoration(
                  hintText: 'Ara...  Ctrl+K',
                  prefixIcon: Icon(Icons.search, size: 16, color: ApprovedTokens.inkMuted(context)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                    borderSide: BorderSide(color: ApprovedTokens.border(context)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                    borderSide: BorderSide(color: ApprovedTokens.border(context)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: ApprovedTokens.surface(context),
              borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
              border: Border.all(color: ApprovedTokens.border(context)),
            ),
            child: Text(dateLabel, style: ApprovedTokens.caption(context, size: 11.5, color: ApprovedTokens.ink(context))),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          const SizedBox(width: 8),
          SwanGlassButton(
            icon: Icons.notifications_outlined,
            tooltip: 'Bildirimler',
            onPressed: onNotify ?? () {},
            size: 38,
            badge: notificationCount,
          ),
        ],
      ),
    );
  }
}
