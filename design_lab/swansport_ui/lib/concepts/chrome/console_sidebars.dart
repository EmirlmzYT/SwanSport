import 'dart:ui';
import 'package:flutter/material.dart';
import '../shared/concept_charts.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// Console sol menü varyantları: SIDEBAR-A (Orijinal), SIDEBAR-B (macOS Cam), SIDEBAR-C (Kompakt Analitik).
class SwanConsoleSidebar extends StatelessWidget {
  const SwanConsoleSidebar({
    super.key,
    required this.variant,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.clubName,
    required this.userName,
    required this.userRole,
  });

  final SidebarVariant variant;
  final List<ConceptNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String clubName;
  final String userName;
  final String userRole;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      SidebarVariant.sidebarA => _buildClassic(context),
      SidebarVariant.sidebarB => _buildMacGlass(context),
      SidebarVariant.sidebarC => _buildCompact(context),
    };
  }

  Widget _buildClassic(BuildContext context) {
    return Container(
      width: 236,
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        border: Border(right: BorderSide(color: SwanDna.border(context))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
            child: Row(
              children: [
                SwanDna.logo(size: 28),
                const SizedBox(width: 9),
                Expanded(child: Text('SwanSport', overflow: TextOverflow.ellipsis, style: SwanDna.display(context, size: 16))),
                Text('KONSOL', style: SwanDna.caption(context, size: 9.5)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SwanDna.surfaceAlt(context),
                borderRadius: BorderRadius.circular(SwanDna.rSm),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_outlined, size: 17, color: SwanDna.accent(context)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ÇALIŞMA ALANI', style: SwanDna.caption(context, size: 9)),
                        Text(clubName, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 13, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (var i = 0; i < items.length; i++)
                  _itemTile(context, items[i], selectedIndex == i, () => onSelect(i), trailingBar: true),
              ],
            ),
          ),
          Divider(color: SwanDna.border(context), height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SwanConceptAvatar(name: userName, size: 32),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 12.5, weight: FontWeight.w700)),
                      Text(userRole, overflow: TextOverflow.ellipsis, style: SwanDna.caption(context, size: 10.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacGlass(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: 226,
          decoration: BoxDecoration(
            color: (isDark ? SwanDna.darkSurface : SwanDna.lightSurfaceAlt).withValues(alpha: isDark ? 0.72 : 0.80),
            border: Border(right: BorderSide(color: SwanDna.border(context))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 14, 12),
                child: Row(
                  children: [
                    SwanDna.logo(size: 26),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(clubName, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: Text('YÖNETİM', style: SwanDna.caption(context, size: 10)),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    for (var i = 0; i < items.length; i++)
                      _itemTile(context, items[i], selectedIndex == i, () => onSelect(i), macStyle: true),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: SwanDna.surface(context).withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(SwanDna.rSm),
                    border: Border.all(color: SwanDna.border(context)),
                  ),
                  child: Row(
                    children: [
                      SwanConceptAvatar(name: userName, size: 28),
                      const SizedBox(width: 8),
                      Expanded(child: Text(userName, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 12, weight: FontWeight.w600))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 74,
      decoration: BoxDecoration(
        color: isDark ? SwanDna.darkSurface : SwanDna.lightText,
        border: Border(right: BorderSide(color: SwanDna.border(context))),
      ),
      child: Column(
        children: [
          const SizedBox(height: 14),
          SwanDna.logo(size: 32),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (var i = 0; i < items.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Tooltip(
                      message: items[i].label,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(SwanDna.rSm),
                        onTap: () => onSelect(i),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selectedIndex == i ? SwanDna.darkAccent.withValues(alpha: 0.22) : Colors.transparent,
                            borderRadius: BorderRadius.circular(SwanDna.rSm),
                          ),
                          child: Icon(
                            selectedIndex == i ? items[i].selectedIcon : items[i].icon,
                            size: 20,
                            color: selectedIndex == i ? SwanDna.darkAccent : Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SwanConceptAvatar(name: userName, size: 32),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _itemTile(
    BuildContext context,
    ConceptNavItem item,
    bool selected,
    VoidCallback onTap, {
    bool trailingBar = false,
    bool macStyle = false,
  }) {
    final accent = SwanDna.accent(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected
            ? (macStyle ? accent.withValues(alpha: 0.14) : SwanDna.tealTint(context))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(SwanDna.rSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(SwanDna.rSm),
          onTap: onTap,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 18,
                  color: selected ? SwanDna.tealInk(context) : SwanDna.inkMuted(context),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: SwanDna.body(
                      context,
                      size: 13,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? SwanDna.tealInk(context) : SwanDna.ink(context),
                    ),
                  ),
                ),
                if (trailingBar && selected)
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(999)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
