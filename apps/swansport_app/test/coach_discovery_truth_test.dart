import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_app/features/marketplace/presentation/cart_checkout_screen.dart';
import 'package:swansport_app/features/network/presentation/coach_discovery_screen.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  testWidgets('coach card opens the real profile and message recipient',
      (tester) async {
    final routes = <String>[];
    final arguments = <Object?>[];
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coachSearchProvider((query: null, sport: null, city: null))
              .overrideWith(
            (ref) async => const [
              CoachResult(
                profileId: '123e4567-e89b-12d3-a456-426614174000',
                fullName: 'Sentetik Antrenör',
                level: 2,
              ),
            ],
          ),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          home: const CoachDiscoveryScreen(),
          onGenerateRoute: (settings) {
            routes.add(settings.name!);
            arguments.add(settings.arguments);
            return MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Hedef')),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sentetik Antrenör'), findsOneWidget);
    expect(find.text('₺850'), findsNothing);
    await tester.tap(find.text('Profili Gör'));
    await tester.pumpAndSettle();
    expect(routes.last, '/profil');
    expect(arguments.last, '123e4567-e89b-12d3-a456-426614174000');
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mesaj Gönder'));
    await tester.pumpAndSettle();
    expect(routes.last, '/sohbet');
    expect(arguments.last, {
      'id': '123e4567-e89b-12d3-a456-426614174000',
      'name': 'Sentetik Antrenör',
    });
  });

  testWidgets(
      'cart route does not claim checkout or show a successful purchase',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CartCheckoutScreen()));
    expect(find.text('Sepet şu anda kullanılamıyor'), findsOneWidget);
    expect(find.textContaining('sepete eklendi'), findsNothing);
    expect(
      find.textContaining('ödeme işlemleri henüz açık değil'),
      findsOneWidget,
    );
  });
}
