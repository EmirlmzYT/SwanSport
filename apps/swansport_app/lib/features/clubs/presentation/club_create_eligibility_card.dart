import 'package:flutter/material.dart';

import '../../../app/design/swan_palette.dart';
import '../../../app/design/swan_shape.dart';
import '../../../app/design/swan_type.dart';

/// Shows the distinct entry requirements for academies and official clubs.
class ClubCreateEligibilityCard extends StatelessWidget {
  const ClubCreateEligibilityCard({
    required this.academy,
    required this.verified,
    required this.coachApproved,
    required this.onVerify,
    super.key,
  });

  final bool academy;
  final bool verified;
  final bool coachApproved;
  final ValueChanged<int> onVerify;

  @override
  Widget build(BuildContext context) {
    final c = context.swan;
    if (academy) {
      return Text(
        'Akademi için doğrulanmış kimlik gerekir. Bu kulüp federasyon tescili veya resmî müsabaka yetkisi kazanmaz.',
        style: SwanType.caption(c.ink),
      );
    }

    final eligible = verified && coachApproved;
    final tone = eligible ? c.accent : c.warning;
    return Container(
      padding: const EdgeInsets.all(SwanSpace.md),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: eligible ? 0.08 : 0.1),
        borderRadius: BorderRadius.circular(SwanRadius.md),
        border: Border.all(color: tone.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                eligible ? Icons.verified_rounded : Icons.verified_user_rounded,
                color: tone,
                size: 22,
              ),
              const SizedBox(width: SwanSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eligible
                          ? 'Yetkili Antrenör Profili'
                          : 'Doğrulanmış Hesap Gerekli',
                      style: SwanType.bodySm(tone, w: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      eligible
                          ? 'Onaylı antrenör belgeniz mevcut. Kulüp kurulduğunda kurucu ve yönetici olarak atanacaksınız.'
                          : !verified
                              ? 'Resmî kulüp için kimlik doğrulaması ve en az 2. kademe antrenör belgesi gerekir.'
                              : 'Federasyon onaylı en az 2. kademe antrenör belgenizi doğrulatın.',
                      style: SwanType.caption(c.ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!eligible) ...[
            const SizedBox(height: SwanSpace.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => onVerify(verified ? 0 : 2),
                style: TextButton.styleFrom(
                  backgroundColor: c.warning.withValues(alpha: 0.15),
                  padding: const EdgeInsets.symmetric(
                    horizontal: SwanSpace.sm,
                    vertical: 6,
                  ),
                ),
                icon: Icon(Icons.arrow_forward_rounded, size: 15, color: c.ink),
                label: Text(
                  verified
                      ? 'Antrenör Belgesi Yükle'
                      : 'Kimlik Doğrulamaya Git',
                  style: SwanType.caption(c.ink, w: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
