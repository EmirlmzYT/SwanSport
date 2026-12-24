import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../../../app/widgets/quick_form.dart';

/// Creates a team with an explicit configured training sport.
Future<void> createTeamFromDirectory(
    BuildContext context, WidgetRef ref, String clubId) async {
  final sports = await ref.read(activeClubSportsProvider.future);
  if (!context.mounted) return;
  if (sports.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Önce Kulüp Ayarları bölümünden branş ekleyin.'),
    ));
    return;
  }
  final name = FormField_('Takım adı', hint: 'U16 Klasik Yay');
  final sport = FormField_(
    'Branş',
    hint: 'Branş seçin',
    choices: {for (final item in sports) item.code: item.name},
  );
  final age = FormField_('Yaş grubu', hint: 'U16', required: false);
  final gender =
      FormField_('Cinsiyet', hint: 'Kadın / Erkek / Karma', required: false);
  final ok = await showQuickForm(
    context,
    title: 'Yeni Takım Oluştur',
    fields: [name, sport, age, gender],
    onSubmit: () => ref.read(teamCreateCommandProvider)(
      clubId,
      name.value,
      ageGroup: age.value.isEmpty ? null : age.value,
      gender: gender.value.isEmpty ? null : gender.value,
      sportCode: sport.value,
    ),
  );
  if (ok == true) ref.invalidate(teamsProvider);
}
