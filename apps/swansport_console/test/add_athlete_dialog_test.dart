import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_console/features/athletes/add_athlete_dialog.dart';

void main() {
  testWidgets('sporcu formu ad ve soyad ister, sonra kaydeder', (tester) async {
    final saved = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return TextButton(
            onPressed: () => showAddAthleteDialog(
              context,
              onSave: (first, last, position) async {
                saved.add('$first|$last|${position ?? ''}');
              },
            ),
            child: const Text('Aç'),
          );
        }),
      ),
    ));

    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Ad gerekli.'), findsOneWidget);
    expect(find.text('Soyad gerekli.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), '  Ada  ');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Soyad'), '  Yalın  ');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Mevki (isteğe bağlı)'), 'Kaleci');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(saved, ['Ada|Yalın|Kaleci']);
    expect(find.text('Sporcu ekle'), findsNothing);
  });

  testWidgets('kayıt hatasında form açık kalır ve güvenli mesaj gösterir',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return TextButton(
            onPressed: () => showAddAthleteDialog(
              context,
              onSave: (_, __, ___) async => throw StateError('private detail'),
            ),
            child: const Text('Aç'),
          );
        }),
      ),
    ));

    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Ada');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Soyad'), 'Yalın');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Sporcu ekle'), findsOneWidget);
    expect(find.textContaining('Sporcu kaydedilemedi'), findsOneWidget);
    expect(find.textContaining('private detail'), findsNothing);
  });
}
