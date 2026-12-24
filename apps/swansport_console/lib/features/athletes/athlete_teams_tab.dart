import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../app/theme/console_theme.dart';
import 'club_training_dialog.dart';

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

  /// Saves the active club's training enrollment for this team sport.
  Future<void> _register(ClubTrainingStatus status) async {
    final club = ref.read(activeClubProvider).valueOrNull;
    if (club?.role != 'club_admin') return;
    final saved = await showClubTrainingDialog(
      context,
      sportCode: status.sportCode,
      initialKind: status.membershipKind,
      onSave: (kind, validUntil) async {
        if (ref.read(activeClubProvider).valueOrNull?.id != club!.id ||
            ref.read(activeClubProvider).valueOrNull?.role != 'club_admin') {
          throw StateError('Kulüp veya yetki değişti.');
        }
        await ref.read(clubTrainingRegisterCommandProvider)(
          athleteId: widget.athleteId,
          clubId: club.id,
          sportCode: status.sportCode,
          membershipKind: kind,
          validUntil: validUntil,
        );
      },
    );
    if (saved == true) {
      ref.invalidate(
          clubTrainingStatusProvider((widget.athleteId, widget.team.id)));
    }
  }

  /// Creates a code for the guardian's existing App redemption screen.
  Future<void> _inviteGuardian() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (ref.read(activeClubProvider).valueOrNull?.role != 'club_admin') {
        throw StateError('Yetki değişti.');
      }
      final code =
          await ref.read(guardianInviteCreateCommandProvider)(widget.athleteId);
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Veli bağlantı daveti'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                    'Sentetik veli hesabı bu kodu App içindeki Veli Bağla ekranında kullanabilir.'),
                const SizedBox(height: 12),
                SelectableText(code,
                    style: Theme.of(dialogContext).textTheme.headlineSmall),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Kapat'),
              )
            ],
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Veli daveti oluşturulamadı.'),
        ));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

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
    final enrollment = ref.watch(
      clubTrainingStatusProvider((widget.athleteId, widget.team.id)),
    );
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
        return enrollment.when(
          loading: () => ListTile(
              title: Text(widget.team.name),
              trailing: const CircularProgressIndicator(strokeWidth: 2)),
          error: (_, __) => ListTile(
              title: Text(widget.team.name),
              subtitle: const Text('Üyelik durumu yüklenemedi.'),
              trailing: IconButton(
                  tooltip: 'Yeniden dene',
                  onPressed: () => ref.invalidate(clubTrainingStatusProvider(
                      (widget.athleteId, widget.team.id))),
                  icon: const Icon(Icons.refresh_rounded))),
          data: (status) => ListTile(
            title: Text(widget.team.name),
            subtitle: Text(membershipId != null
                ? 'Takım üyesi · ${_membershipLabel(status)}'
                : 'Üye değil · ${_membershipLabel(status)}'),
            trailing: widget.canEdit
                ? TextButton(
                    onPressed: busy
                        ? null
                        : membershipId != null
                            ? () => _change(membershipId)
                            : !status.clubRegistrationActive &&
                                    status.licenseStatus != 'licensed'
                                ? () => _register(status)
                                : !status.guardianLinked
                                    ? _inviteGuardian
                                    : () => _change(null),
                    child: Text(membershipId != null
                        ? 'Çıkar'
                        : !status.clubRegistrationActive &&
                                status.licenseStatus != 'licensed'
                            ? 'Branş kaydı'
                            : !status.guardianLinked
                                ? 'Veli daveti'
                                : 'Takıma ekle'),
                  )
                : null,
          ),
        );
      },
    );
  }
}

String _membershipLabel(ClubTrainingStatus status) {
  if (status.licenseStatus == 'licensed') return 'Lisanslı sporcu';
  if (status.licenseStatus == 'expired') return 'Lisansı sona ermiş sporcu';
  if (status.membershipKind == 'trial') return 'Deneme sporcusu';
  if (status.membershipKind == 'academy') return 'Akademi öğrencisi';
  return 'Branş kaydı yok';
}

/// Turns known roster eligibility failures into actionable Turkish guidance.
String teamMembershipErrorMessage(Object error) {
  final message = error.toString();
  if (message.contains('branş lisans kaydı gerekli')) {
    return 'Bu sporcu için geçerli branş lisansı olmadan takım üyeliği oluşturulamaz.';
  }
  if (message.contains('kulüp içi branş kaydı gerekli')) {
    return 'Takıma eklemeden önce kulüp içi branş kaydı oluşturun.';
  }
  if (message.contains('Veli') || message.contains('veli')) {
    return 'Reşit olmayan sporcu için doğrulanmış veli bağlantısı gerekli.';
  }
  if (message.contains('yetkisi değişti')) {
    return 'Takım düzenleme yetkiniz değişti. Sayfayı yenileyin.';
  }
  return 'Takım üyeliği güncellenemedi.';
}
