import 'package:flutter/material.dart';

import '../../../app/design/swan_palette.dart';
import '../../../app/design/swan_shape.dart';
import '../../../app/design/swan_type.dart';

/// Shows a safe creation error and the existing identity repair route.
class ClubCreateErrorCard extends StatelessWidget {
  const ClubCreateErrorCard({
    required this.message,
    required this.onVerify,
    super.key,
  });

  final String message;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final c = context.swan;
    final needsVerification = message.contains('doğrula') ||
        message.contains('antrenör') ||
        message.contains('kimlik');
    return Container(
      padding: const EdgeInsets.all(SwanSpace.sm),
      decoration: BoxDecoration(
        color: c.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(SwanRadius.md),
        border: Border.all(color: c.danger.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded, color: c.danger, size: 20),
              const SizedBox(width: SwanSpace.xs),
              Expanded(child: Text(message, style: SwanType.caption(c.danger))),
            ],
          ),
          if (needsVerification) ...[
            const SizedBox(height: SwanSpace.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onVerify,
                style: TextButton.styleFrom(foregroundColor: c.danger),
                icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                label: Text(
                  'Doğrulama Sayfasına Git',
                  style: SwanType.caption(c.danger, w: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
