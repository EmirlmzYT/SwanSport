import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import 'team_membership_error.dart';

/// Runs selected operations with per-row results and explicit administrator intent.
class BulkClubOperationsDialog extends ConsumerStatefulWidget {
  const BulkClubOperationsDialog(
      {required this.ids,
      required this.clubId,
      required this.accountId,
      super.key});
  final Set<String> ids;
  final String clubId, accountId;
  @override
  ConsumerState<BulkClubOperationsDialog> createState() =>
      _BulkClubOperationsDialogState();
}

class _BulkClubOperationsDialogState
    extends ConsumerState<BulkClubOperationsDialog> {
  String action = 'invite';
  String? team, source;
  bool busy = false;
  final results = <String, String>{};
  final codes = <String, String>{};
  final failed = <String>{};
  bool get sameScope =>
      ref.read(activeClubProvider).valueOrNull?.id == widget.clubId &&
      ref.read(activeClubProvider).valueOrNull?.role == 'club_admin' &&
      ref.read(authSessionProvider).valueOrNull?.user.id == widget.accountId;

  /// Rechecks account and club before every mutation; successes survive partial failure.
  Future<void> run({bool retry = false}) async {
    if (busy) return;
    setState(() => busy = true);
    for (final id in retry ? failed.toList() : widget.ids) {
      try {
        if (!sameScope) throw StateError('Oturum veya kulüp değişti');
        final client = ref.read(supabaseClientProvider);
        final guardians = ref.read(guardianLinkManagementServiceProvider);
        if (action == 'invite' || action == 'renew' || action == 'cancel') {
          final overview = await guardians.overview(widget.clubId);
          if (!overview.athletes.any((a) => a.id == id))
            throw StateError('Sporcu kulüpte bulunamadı');
          final invitations =
              overview.pendingInvites.where((i) => i.athleteId == id).toList();
          if (action == 'invite' && invitations.any((i) => !i.isExpired)) {
            results[id] =
                'Bekleyen davet var; yenileme için ayrı işlemi seçin.';
          } else {
            for (final invitation in invitations) {
              if (!sameScope) throw StateError('Oturum değişti');
              await guardians.cancelPendingInvite(invitation.id);
            }
            if (action != 'cancel') {
              if (!sameScope) throw StateError('Oturum değişti');
              codes[id] = await guardians.createInvite(id);
              results[id] = 'Davet oluşturuldu. Kullanıcı kontrollü paylaşın.';
            } else {
              codes.remove(id);
              results[id] = 'Bekleyen davetler iptal edildi.';
            }
          }
        } else {
          if (team == null) throw StateError('Hedef takım seçin');
          if (action == 'register') {
            final status = await ref
                .read(clubTrainingRegistrationServiceProvider)
                .status(id, team!);
            if (!sameScope) throw StateError('Oturum değişti');
            await ref.read(clubTrainingRegistrationServiceProvider).register(
                athleteId: id,
                clubId: widget.clubId,
                sportCode: status.sportCode,
                membershipKind: 'academy');
            results[id] =
                'Akademi branş kaydı kaydedildi; veli koşulu ayrıca geçerli.';
          } else if (action == 'intent') {
            await client.rpc<void>('save_team_assignment_intent', params: {
              'p_club': widget.clubId,
              'p_athlete': id,
              'p_team': team
            });
            results[id] =
                'Bekleyen atama kaydedildi; aktif üyelik oluşturulmadı.';
          } else {
            final outcome =
                await client.rpc<String>('manage_training_team', params: {
              'p_club': widget.clubId,
              'p_athlete': id,
              'p_team': team,
              'p_action': action,
              'p_source': source
            });
            results[id] = outcome == 'existing'
                ? 'Zaten takımda.'
                : outcome == 'removed'
                    ? 'Takımdan çıkarıldı.'
                    : 'Takım işlemi tamamlandı.';
            ref.invalidate(teamRosterProvider(team!));
            if (source != null) ref.invalidate(teamRosterProvider(source!));
          }
        }
        failed.remove(id);
      } catch (error) {
        failed.add(id);
        results[id] = teamMembershipErrorMessage(error);
      }
      if (!mounted) return;
      setState(() {});
    }
    ref.invalidate(clubGuardianLinkOverviewProvider);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider).valueOrNull ?? const <TeamRow>[];
    return PopScope(
        canPop: !busy,
        child: AlertDialog(
          title: const Text('Toplu üyelik ve davet işlemleri'),
          content: SizedBox(
              width: 600,
              height: 470,
              child: Column(children: [
                Text(
                    '${widget.ids.length} sporcu seçildi. Uygula ile işlemi onaylayın.'),
                DropdownButtonFormField<String>(
                    initialValue: action,
                    items: const [
                      DropdownMenuItem(
                          value: 'invite', child: Text('Veli daveti oluştur')),
                      DropdownMenuItem(
                          value: 'renew', child: Text('Veli davetini yenile')),
                      DropdownMenuItem(
                          value: 'cancel',
                          child: Text('Veli davetini iptal et')),
                      DropdownMenuItem(
                          value: 'register',
                          child: Text('Akademi branş kaydı')),
                      DropdownMenuItem(
                          value: 'intent',
                          child: Text('Bekleyen takım ataması kaydet')),
                      DropdownMenuItem(
                          value: 'add',
                          child: Text('Takıma ekle / bekleyenleri tamamla')),
                      DropdownMenuItem(
                          value: 'remove', child: Text('Takımdan çıkar')),
                      DropdownMenuItem(
                          value: 'move', child: Text('Başka takıma taşı')),
                    ],
                    onChanged: busy
                        ? null
                        : (v) => setState(() {
                              action = v!;
                              results.clear();
                              failed.clear();
                              codes.clear();
                            })),
                if (!['invite', 'renew', 'cancel'].contains(action))
                  DropdownButtonFormField<String>(
                      initialValue: team,
                      decoration:
                          const InputDecoration(labelText: 'Hedef takım'),
                      items: [
                        for (final t in teams)
                          DropdownMenuItem(value: t.id, child: Text(t.name))
                      ],
                      onChanged: busy ? null : (v) => setState(() => team = v)),
                if (action == 'move')
                  DropdownButtonFormField<String>(
                      initialValue: source,
                      decoration:
                          const InputDecoration(labelText: 'Kaynak takım'),
                      items: [
                        for (final t in teams)
                          DropdownMenuItem(value: t.id, child: Text(t.name))
                      ],
                      onChanged:
                          busy ? null : (v) => setState(() => source = v)),
                Expanded(
                    child: ListView(children: [
                  for (final entry in results.entries)
                    ListTile(
                        title: Text(entry.key),
                        subtitle: Text(entry.value),
                        trailing: codes.containsKey(entry.key)
                            ? IconButton(
                                tooltip: 'Davet metnini kopyala',
                                icon: const Icon(Icons.copy),
                                onPressed: () => Clipboard.setData(ClipboardData(
                                    text:
                                        'SwanSport App > Veli Bağla ekranında kişisel davet kodunu kullan: ${codes[entry.key]}')))
                            : null)
                ])),
              ])),
          actions: [
            TextButton(
                onPressed: busy ? null : () => Navigator.pop(context),
                child: const Text('Kapat')),
            if (failed.isNotEmpty)
              OutlinedButton(
                  onPressed: busy ? null : () => run(retry: true),
                  child: Text('${failed.length} başarısızı yeniden dene')),
            FilledButton(
                onPressed: busy ? null : run,
                child: Text(busy ? 'İşleniyor…' : 'Uygula'))
          ],
        ));
  }
}
