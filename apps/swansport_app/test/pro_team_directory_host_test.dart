import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_app/app/widgets/swan_bottom_nav.dart';
import 'package:swansport_app/features/teams/presentation/screens/team_roster_directory_screen.dart';
import 'package:swansport_data/swansport_data.dart';

void main() {
  testWidgets('SwanSport keeps its full team directory experience',
      (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(SwanBottomNav), findsOneWidget);
    expect(find.text('Takımlar & Kadrolar'), findsOneWidget);
    expect(find.text('Yarışma Kadroları'), findsOneWidget);
    expect(find.text('U16 Okçuluk'), findsOneWidget);
  });

  testWidgets('typed roster target preserves legacy route and argument map',
      (tester) async {
    RouteSettings? pushed;
    await tester.pumpWidget(_app(onPush: (settings) => pushed = settings));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Kadroyu İncele'));
    await tester.pumpAndSettle();

    expect(pushed?.name, '/takim-kadro');
    expect(
      pushed?.arguments,
      <String, String>{'id': 'team-1', 'name': 'U16 Okçuluk'},
    );
  });

  testWidgets('team creation saves the selected club sport', (tester) async {
    String? savedSport;
    await tester.pumpWidget(_app(
      role: 'club_admin',
      onCreate: (sport) => savedSport = sport,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Takım Ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Yeni takım');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(SportsCatalog.all.first.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(savedSport, SportsCatalog.all.first.code);
  });
}

Widget _app({
  ValueChanged<RouteSettings>? onPush,
  String role = 'coach',
  ValueChanged<String?>? onCreate,
}) =>
    ProviderScope(
      overrides: [
        featureFlagsProvider.overrideWith(
          (ref) async => const FeatureFlags({FeatureFlags.teamHub}),
        ),
        activeClubProvider.overrideWith(
          (ref) async => ClubRef(
            id: 'club-1',
            name: 'Kulüp',
            role: role,
          ),
        ),
        teamsProvider.overrideWith(
          (ref) async => const [
            TeamRow(
              id: 'team-1',
              name: 'U16 Okçuluk',
              ageGroup: 'U16',
            ),
          ],
        ),
        teamCreateCommandProvider.overrideWithValue(
          (clubId, name, {ageGroup, gender, sportCode}) async {
            onCreate?.call(sportCode);
          },
        ),
        activeClubSportsProvider.overrideWith(
          (ref) async => [SportsCatalog.all.first],
        ),
      ],
      child: MaterialApp(
        home: const TeamRosterDirectoryScreen(),
        onGenerateRoute: (settings) {
          onPush?.call(settings);
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(body: Text('Hedef')),
          );
        },
      ),
    );
