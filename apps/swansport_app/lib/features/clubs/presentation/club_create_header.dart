import 'package:flutter/material.dart';

import '../../../app/design/swan_palette.dart';
import '../../../app/design/swan_shape.dart';
import '../../../app/design/swan_type.dart';

/// The existing club creation sheet heading.
class ClubCreateHeader extends StatelessWidget {
  const ClubCreateHeader({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.swan;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(SwanRadius.md),
          ),
          child: Icon(Icons.add_business_rounded, color: c.accent, size: 24),
        ),
        const SizedBox(width: SwanSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Yeni Kulüp Kur', style: SwanType.h2(c.ink)),
              Text(
                'Kulübünü oluştur, kadronu kur ve yönet.',
                style: SwanType.caption(c.inkMuted),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(Icons.close_rounded, color: c.inkMuted),
          onPressed: onClose,
        ),
      ],
    );
  }
}
