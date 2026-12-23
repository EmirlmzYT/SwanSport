import 'package:flutter/material.dart';
import '../../../app/design/swan_palette.dart';
import '../../../app/design/swan_type.dart';
import '../../../app/widgets/swan_module_app_bar.dart';
import '../../../app/widgets/swan_scaffold.dart';

class CartCheckoutScreen extends StatelessWidget {
  const CartCheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? SwanPalette.dark
        : SwanPalette.light;
    return SwanScaffold(
      appBar: swanModuleAppBar(context, title: 'Sepet'),
      backgroundColor: palette.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 44,
                color: palette.inkMuted,
              ),
              const SizedBox(height: 16),
              Text(
                'Sepet şu anda kullanılamıyor',
                style: SwanType.h3(palette.ink),
              ),
              const SizedBox(height: 8),
              Text(
                'Ürünleri pazaryerinde inceleyebilirsin. Sepet ve ödeme işlemleri henüz açık değil.',
                textAlign: TextAlign.center,
                style: SwanType.bodySm(palette.inkMuted),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Geri Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
