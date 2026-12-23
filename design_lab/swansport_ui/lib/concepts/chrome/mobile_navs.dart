import 'dart:ui';
import 'package:flutter/material.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// Mobil alt navigasyon varyantları: NAV-A (Orijinal), NAV-B (Yüzen Cam), NAV-C (Atletik).
class SwanMobileNav extends StatelessWidget {
  const SwanMobileNav({
    super.key,
    required this.variant,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    this.showCreateAction = false,
    this.onCreate,
  });

  final NavVariant variant;
  final List<ConceptNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool showCreateAction;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      NavVariant.navA => _buildClassic(context),
      NavVariant.navB => _buildGlass(context),
      NavVariant.navC => _buildAthletic(context),
    };
  }

  /// NAV-A: Rafine orijinal yüzey, net etiket ve aktif vurgu.
  Widget _buildClassic(BuildContext context) {
    final accent = SwanDna.accent(context);
    return Container(
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        border: Border(top: BorderSide(color: SwanDna.border(context))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(SwanDna.rSm),
                    onTap: () => onSelect(i),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                            decoration: BoxDecoration(
                              color: selectedIndex == i ? SwanDna.tealTint(context) : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Icon(
                              selectedIndex == i ? items[i].selectedIcon : items[i].icon,
                              size: 20,
                              color: selectedIndex == i ? accent : SwanDna.inkMuted(context),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwanDna.caption(
                              context,
                              size: 10.5,
                              weight: selectedIndex == i ? FontWeight.w700 : FontWeight.w500,
                              color: selectedIndex == i ? SwanDna.tealInk(context) : SwanDna.inkMuted(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// NAV-B: Apple Liquid Glass esintili yüzen yarı saydam navigasyon + isteğe bağlı bağımsız oluşturma butonu.
  Widget _buildGlass(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: (isDark ? SwanDna.darkSurface : SwanDna.lightSurface).withValues(alpha: isDark ? 0.80 : 0.86),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.9),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      constraints: const BoxConstraints(minHeight: 46),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                      decoration: BoxDecoration(
                        color: selectedIndex == i
                            ? (isDark ? SwanDna.darkAccent.withValues(alpha: 0.22) : SwanDna.softTeal)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selectedIndex == i ? items[i].selectedIcon : items[i].icon,
                            size: 19,
                            color: selectedIndex == i ? SwanDna.tealInk(context) : SwanDna.inkMuted(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwanDna.caption(
                              context,
                              size: 10,
                              weight: selectedIndex == i ? FontWeight.w700 : FontWeight.w500,
                              color: selectedIndex == i ? SwanDna.tealInk(context) : SwanDna.inkMuted(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Row(
          children: [
            Expanded(child: bar),
            if (showCreateAction) ...[
              const SizedBox(width: 10),
              Material(
                color: SwanDna.actionFill(context),
                shape: const CircleBorder(),
                elevation: 2,
                shadowColor: Colors.black.withValues(alpha: 0.2),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onCreate ?? () {},
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: Icon(Icons.add, color: SwanDna.onActionFill(context), size: 24),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// NAV-C: Atletik, güçlü aktif hap vurgulu spor navigasyonu.
  Widget _buildAthletic(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? SwanDna.darkAccent : SwanDna.lightText;
    final activeFg = isDark ? SwanDna.darkBg : Colors.white;
    return Container(
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        border: Border(top: BorderSide(color: SwanDna.border(context))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      constraints: const BoxConstraints(minHeight: 46),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      decoration: BoxDecoration(
                        color: selectedIndex == i ? activeBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(SwanDna.rSm),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selectedIndex == i ? items[i].selectedIcon : items[i].icon,
                            size: 19,
                            color: selectedIndex == i ? activeFg : SwanDna.inkMuted(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwanDna.caption(
                              context,
                              size: 10,
                              weight: FontWeight.w700,
                              color: selectedIndex == i ? activeFg : SwanDna.inkMuted(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
