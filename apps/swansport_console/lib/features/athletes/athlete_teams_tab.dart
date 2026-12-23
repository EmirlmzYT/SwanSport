import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../app/theme/console_theme.dart';

/// Shows the athlete's memberships in the active club's teams.
class AthleteTeamsTab extends ConsumerWidget {
  const AthleteTeamsTab({required this.athleteId, super.key});

  final String athleteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(teamsProvider);
    final canEdit =
        ref.watch(activeClubProvider).valueOrNull?.role == 'club_admin';
    return teams.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Takımlar yüklenemedi.')),
      data: (rows) => rows.isEmpty
          ? const Center(child: Text('Bu kulüpte takım yok.'))
          : ListView.separated(
              padding: const EdgeInsets.all(ConsoleDensity.lg),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) => _TeamMembershipTile(
                team: rows[index],
                athleteId: athleteId,
                canEdit: canEdit,
              ),
            ),
    );
  }
}

class _TeamMembershipTile extends ConsumerStatefulWidget {
  const _TeamMembershipTile({
    required this.team,
    required this.athleteId,
    required this.canEdit,
  });

  final TeamRow team;
  final String athleteId;
  final bool canEdit;

  @override
  ConsumerState<_TeamMembershipTile> createState() =>
      _TeamMembershipTileState();
}

class _TeamMembershipTileState extends ConsumerState<_TeamMembershipTile> {
  bool busy = false;

  /// Adds or removes a membership and refreshes the server-backed roster.
  Future<void> _change(String? membershipId) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final club = ref.read(activeClubProvider).valueOrNull;
      if (club?.role != 'club_admin') {
        throw StateError('Takım düzenleme yetkisi değişti.');
      }
      if (membershipId == null) {
        await ref.read(teamRosterAddCommandProvider)(
          widget.team.id,
          widget.athleteId,
        );
      } else {
        await ref.read(teamRosterRemoveCommandProvider)(membershipId);
      }
      ref.invalidate(teamRosterProvider(widget.team.id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(membershipId == null
              ? 'Sporcu takıma eklendi.'
              : 'Sporcu takımdan çıkarıldı.'),
        ));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(teamMembershipErrorMessage(error)),
        ));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roster = ref.watch(teamRosterProvider(widget.team.id));
    return roster.when(
      loading: () => ListTile(
        title: Text(widget.team.name),
        trailing: const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => ListTile(
        title: Text(widget.team.name),
        subtitle: const Text('Takım kadrosu yüklenemedi.'),
        trailing: IconButton(
          tooltip: 'Yeniden dene',
          onPressed: () => ref.invalidate(teamRosterProvider(widget.team.id)),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ),
      data: (members) {
        final matches = members.where((m) => m.athleteId == widget.athleteId);
        final membershipId = matches.isEmpty ? null : matches.first.id;
        return ListTile(
          title: Text(widget.team.name),
          subtitle: Text(membershipId == null ? 'Üye değil' : 'Takım üyesi'),
          trailing: widget.canEdit
              ? TextButton(
                  onPressed: busy ? null : () => _change(membershipId),
                  child: Text(membershipId == null ? 'Takıma ekle' : 'Çıkar'),
                )
              : null,
        );
      },
    );
  }
}

/// Turns known roster eligibility failures into actionable Turkish guidance.
String teamMembershipErrorMessage(Object error) {
  final message = error.toString();
  if (message.contains('branş lisans kaydı gerekli')) {
    return 'Bu sporcu için geçerli branş lisansı olmadan takım üyeliği oluşturulamaz.';
  }
  if (message.contains('Veli') || message.contains('veli')) {
    return 'Reşit olmayan sporcu için doğrulanmış veli bağlantısı gerekli.';
  }
  if (message.contains('yetkisi değişti')) {
    return 'Takım düzenleme yetkiniz değişti. Sayfayı yenileyin.';
  }
  return 'Takım üyeliği güncellenemedi.';
}
