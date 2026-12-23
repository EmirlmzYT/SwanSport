import 'dart:ui';
import 'package:flutter/material.dart';
import '../shared/concept_charts.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// Mobil başlık varyantları: HEADER-A (Minimal), HEADER-B (Yarı Saydam Cam), HEADER-C (Atletik).
class SwanMobileHeader extends StatelessWidget {
  const SwanMobileHeader({
    super.key,
    required this.variant,
    required this.title,
    required this.subtitle,
    required this.userName,
    required this.notificationCount,
    this.isPro = false,
    this.onNotify,
  });

  final HeaderVariant variant;
  final String title;
  final String subtitle;
  final String userName;
  final int notificationCount;
  final bool isPro;
  final VoidCallback? onNotify;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      HeaderVariant.headerA => _buildClassic(context),
      HeaderVariant.headerB => _buildGlass(context),
      HeaderVariant.headerC => _buildAthletic(context),
    };
  }

  /// HEADER-A: Rafine orijinal minimal üst çubuk.
  Widget _buildClassic(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        border: Border(bottom: BorderSide(color: SwanDna.border(context))),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            SwanDna.logo(size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isPro ? 'SwanSport Pro' : 'swansport',
                    overflow: TextOverflow.ellipsis,
                    style: SwanDna.display(context, size: 17),
                  ),
                  Text(subtitle, overflow: TextOverflow.ellipsis, style: SwanDna.caption(context, size: 11)),
                ],
              ),
            ),
            _notifButton(context),
          ],
        ),
      ),
    );
  }

  /// HEADER-B: Yarı saydam Liquid Glass esintili kaydırmaya duyarlı başlık.
  Widget _buildGlass(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          decoration: BoxDecoration(
            color: (isDark ? SwanDna.darkSurface : SwanDna.lightSurface).withValues(alpha: isDark ? 0.78 : 0.84),
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.white.withValues(alpha: 0.12) : SwanDna.lightBorder,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: SwanDna.surfaceAlt(context).withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: SwanDna.border(context)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SwanDna.logo(size: 22),
                      const SizedBox(width: 7),
                      Text(
                        isPro ? 'Pro' : 'SwanSport',
                        style: SwanDna.body(context, size: 13, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: SwanDna.body(context, size: 14, weight: FontWeight.w600),
                  ),
                ),
                _notifButton(context, pill: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// HEADER-C: Kişiselleştirilmiş atletik başlık (avatar + kulüp kimliği + aksiyonlar).
  Widget _buildAthletic(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: SwanDna.bg(context),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            SwanConceptAvatar(name: userName, size: 42),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isPro ? 'Merhaba, $userName' : 'Günaydın, ${userName.split(' ').first}',
                    overflow: TextOverflow.ellipsis,
                    style: SwanDna.display(context, size: 17),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      SwanDna.logo(size: 16),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          subtitle,
                          overflow: TextOverflow.ellipsis,
                          style: SwanDna.caption(context, size: 11.5, color: SwanDna.tealInk(context)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _notifButton(context, pill: true),
          ],
        ),
      ),
    );
  }

  Widget _notifButton(BuildContext context, {bool pill = false}) {
    final btn = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: pill ? SwanDna.surface(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: pill ? Border.all(color: SwanDna.border(context)) : null,
          ),
          child: IconButton(
            tooltip: 'Bildirimler',
            onPressed: onNotify ?? () {},
            icon: Icon(Icons.notifications_outlined, size: 20, color: SwanDna.ink(context)),
          ),
        ),
        if (notificationCount > 0)
          Positioned(
            right: 5,
            top: 5,
            child: IgnorePointer(
              child: Container(
                width: 17,
                height: 17,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: SwanDna.dangerColor(context),
                  shape: BoxShape.circle,
                  border: Border.all(color: SwanDna.surface(context), width: 1.5),
                ),
                child: Text(
                  '$notificationCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: SwanDna.bodyFont,
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return btn;
  }
}
