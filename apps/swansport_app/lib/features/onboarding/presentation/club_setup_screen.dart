import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../../app/widgets/swan_scaffold.dart';
import '../../../app/widgets/swan_module_app_bar.dart';
import '../../clubs/presentation/club_edit_sheet.dart';
import '../../settings/presentation/screens/club_training_sports_sheet.dart';

/// Resumable club setup using existing editors and server-derived evidence.
class ClubSetupScreen extends ConsumerStatefulWidget {
  const ClubSetupScreen({super.key});

  @override
  ConsumerState<ClubSetupScreen> createState() => _ClubSetupScreenState();
}

class _ClubSetupScreenState extends ConsumerState<ClubSetupScreen> {
  Map<String, dynamic>? snapshot;
  String? clubId;
  String? error;
  bool busy = false;
  static const labels = [
    'Kulüp bilgileri',
    'Kulüp kimliği',
    'Branşlar',
    'Takımlar',
    'Personel',
    'Sporcular',
    'İlk antrenman',
    'İlk aidat planı',
    'Kurulum özeti',
  ];

  /// Reloads authoritative records after an editor closes or account changes.
  Future<void> _load(String id) async {
    try {
      final value = await ref.read(supabaseClientProvider).rpc<Map<String, dynamic>>(
        'club_setup_snapshot',
        params: {'p_club': id},
      );
      if (mounted && clubId == id) {
        setState(() {
          snapshot = value;
          error = null;
        });
      }
    } catch (_) {
      if (mounted && clubId == id)
        setState(() => error = 'Kurulum yüklenemedi.');
    }
  }

  /// Saves navigation without claiming unfinished domain actions succeeded.
  Future<void> _move(int step) async {
    if (busy || clubId == null) return;
    final id = clubId!;
    setState(() => busy = true);
    try {
      await ref
          .read(supabaseClientProvider)
          .rpc<void>('save_club_setup_step', params: {'p_club': id, 'p_step': step});
      await _load(id);
    } catch (_) {
      if (mounted)
        setState(() => error = 'Adım kaydedilemedi. Yeniden deneyin.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Opens existing service-backed screens, then refreshes saved evidence.
  Future<void> _edit(int step) async {
    final id = clubId;
    if (id == null) return;
    if (step < 2) {
      await showClubEditSheet(context, id);
    } else if (step == 2) {
      await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => FractionallySizedBox(
              heightFactor: .9, child: ClubTrainingSportsSheet(clubId: id)));
    } else {
      final route = switch (step) {
        3 => '/teams',
        4 => '/antrenor-bul',
        5 => '/athletes',
        6 => '/calendar',
        7 => '/finans',
        _ => '/kulup-yonetim',
      };
      await Navigator.pushNamed(context, route);
    }
    if (mounted && clubId == id) await _load(id);
  }

  @override
  Widget build(BuildContext context) {
    final club = ref.watch(activeClubProvider).valueOrNull;
    if (club?.id != clubId) {
      clubId = club?.id;
      snapshot = null;
      if (clubId != null) Future.microtask(() => _load(clubId!));
    }
    final data = snapshot;
    final step = (data?['step'] as num?)?.toInt() ?? 0;
    final evidence = data == null
        ? <bool>[]
        : [
            data['details'] == true,
            data['identity'] == true,
            (data['sports'] as num) > 0,
            (data['teams'] as num) > 0,
            (data['staff'] as num) > 0,
            (data['athletes'] as num) > 0,
            (data['events'] as num) > 0,
            (data['fees'] as num) > 0,
          ];
    return SwanScaffold(
      appBar: swanModuleAppBar(context, title: 'Kulüp kurulumu'),
      body: club?.role != 'club_admin'
          ? const Center(child: Text('Kulüp yönetici yetkisi gerekli.'))
          : data == null
              ? Center(
                  child: error == null
                      ? const CircularProgressIndicator()
                      : TextButton(
                          onPressed: () => _load(club!.id),
                          child: Text(error!)))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  Text('${data['name']} · ${step + 1}/9',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(labels[step],
                      style: Theme.of(context).textTheme.headlineSmall),
                  const Text(
                      'Kaydedilen bilgiler aşağıdaki kontrol listesine yansır. Eksik adımlara daha sonra dönebilirsiniz.'),
                  if (error != null) Text(error!),
                  FilledButton(
                      onPressed: busy ? null : () => _edit(step),
                      child: Text(step == 8
                          ? 'Yönetim paneline geç'
                          : 'Bilgileri aç ve düzenle')),
                  if (step == 4)
                    TextButton(
                        onPressed: busy
                            ? null
                            : () => Navigator.pushNamed(context, '/basvurular'),
                        child: const Text('Bekleyen antrenör başvuruları')),
                  for (var i = 0; i < 8; i++)
                    ListTile(
                        title: Text(labels[i]),
                        subtitle:
                            Text(evidence[i] ? 'Sunucuda kayıt var' : 'Eksik'),
                        leading: Icon(evidence[i]
                            ? Icons.check_circle_outline
                            : Icons.pending_outlined),
                        onTap: busy ? null : () => _move(i)),
                  Text(
                      'Sporcu: ${data['athletes']} · Aktif: ${data['active_athletes']} · Veli bekleyen: ${data['guardian_pending']}'),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                            onPressed: busy || step == 0
                                ? null
                                : () => _move(step - 1),
                            child: const Text('Geri')),
                        TextButton(
                            onPressed: busy || step == 8
                                ? null
                                : () => _move(step + 1),
                            child: const Text('Sonraki adım')),
                      ]),
                ]),
    );
  }
}
