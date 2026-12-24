import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import 'bulk_team_assignment.dart';

/// Shows server-backed team assignment for the selected athletes.
Future<bool?> showBulkTeamDialog(
  BuildContext context, {
  required Set<String> athleteIds,
  required String clubId,
  required String accountId,
}) =>
    showDialog<bool>(
      context: context,
      builder: (_) => _BulkTeamDialog(
        athleteIds: athleteIds,
        clubId: clubId,
        accountId: accountId,
      ),
    );

class _BulkTeamDialog extends ConsumerStatefulWidget {
  const _BulkTeamDialog({
    required this.athleteIds,
    required this.clubId,
    required this.accountId,
  });

  final Set<String> athleteIds;
  final String clubId;
  final String accountId;

  @override
  ConsumerState<_BulkTeamDialog> createState() => _BulkTeamDialogState();
}

class _BulkTeamDialogState extends ConsumerState<_BulkTeamDialog> {
  String? teamId;
  bool busy = false;
  List<BulkTeamResult> results = const [];
  Map<String, AthleteRow> athletes = const {};

  bool get _sameScope =>
      ref.read(authSessionProvider).valueOrNull?.user.id == widget.accountId &&
      ref.read(activeClubProvider).valueOrNull?.id == widget.clubId &&
      ref.read(activeClubProvider).valueOrNull?.role == 'club_admin';

  /// Loads selected records afresh so page changes cannot hide stale status.
  Future<List<AthleteRow>> _loadAthletes() async {
    if (!_sameScope) throw StateError('Oturum veya kulüp değişti.');
    final service = ref.read(athleteServiceProvider);
    final rows = <AthleteRow>[];
    for (final id in widget.athleteIds) {
      final athlete = await service.fetchAthlete(id);
      if (athlete == null) continue;
      rows.add(AthleteRow(
        id: athlete.id,
        firstName: athlete.firstName,
        lastName: athlete.lastName,
        status: athlete.status,
      ));
    }
    if (!_sameScope) throw StateError('Oturum veya kulüp değişti.');
    return rows;
  }

  /// Applies the existing per-athlete rules and preserves row-level failures.
  Future<void> _assign({bool retry = false}) async {
    if (busy || teamId == null) return;
    setState(() => busy = true);
    try {
      final rows = await _loadAthletes();
      final picked = retry
          ? rows.where((row) => results.any(
                (result) => result.athleteId == row.id && result.canRetry,
              ))
          : rows;
      final roster =
          await ref.read(clubDataServiceProvider).teamRoster(teamId!);
      if (!_sameScope) throw StateError('Oturum veya kulüp değişti.');
      final assignment = BulkTeamAssignment(
        loadStatus: (athleteId, id) async {
          if (!_sameScope) throw StateError('Oturum veya kulüp değişti.');
          return ref
              .read(clubTrainingRegistrationServiceProvider)
              .status(athleteId, id);
        },
        addMember: (id, athleteId) async {
          if (!_sameScope) throw StateError('Oturum veya kulüp değişti.');
          await ref.read(teamRosterAddCommandProvider)(id, athleteId);
        },
      );
      final updated = await assignment.assign(
        teamId: teamId!,
        athletes: picked.toList(),
        currentMemberIds: roster.map((entry) => entry.athleteId).toSet(),
      );
      if (!mounted) return;
      ref.invalidate(teamRosterProvider(teamId!));
      setState(() {
        athletes = {for (final row in rows) row.id: row};
        results = retry
            ? [
                ...results.where((old) =>
                    !updated.any((fresh) => fresh.athleteId == old.athleteId)),
                ...updated,
              ]
            : updated;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Toplu atama başlatılamadı: $error'),
        ));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider);
    final added =
        results.where((r) => r.outcome == BulkTeamOutcome.added).length;
    final waiting = results.where((r) => r.canRetry).length;
    return AlertDialog(
      title: const Text('Toplu takım atama'),
      content: SizedBox(
        width: 520,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.athleteIds.length} sporcu seçildi'),
            const SizedBox(height: 12),
            teams.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Takımlar yüklenemedi.'),
              data: (rows) => DropdownButtonFormField<String>(
                initialValue: teamId,
                decoration: const InputDecoration(labelText: 'Hedef takım'),
                items: [
                  for (final team in rows)
                    DropdownMenuItem(value: team.id, child: Text(team.name)),
                ],
                onChanged: busy
                    ? null
                    : (value) => setState(() {
                          teamId = value;
                          results = const [];
                        }),
              ),
            ),
            const SizedBox(height: 12),
            if (results.isNotEmpty)
              Text('$added eklendi · $waiting işlem bekliyor · '
                  '${results.length - added - waiting} zaten takımda'),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final result = results[index];
                  final athlete = athletes[result.athleteId];
                  return ListTile(
                    dense: true,
                    title: Text(athlete?.fullName ?? result.athleteId),
                    subtitle: Text(result.message),
                    leading: Icon(
                      result.outcome == BulkTeamOutcome.added ||
                              result.outcome == BulkTeamOutcome.alreadyMember
                          ? Icons.check_circle_outline
                          : Icons.warning_amber_rounded,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context, added > 0),
          child: const Text('Kapat'),
        ),
        if (waiting > 0)
          OutlinedButton(
            onPressed: busy ? null : () => _assign(retry: true),
            child: const Text('Bekleyenleri yeniden dene'),
          ),
        FilledButton(
          onPressed: busy || teamId == null ? null : _assign,
          child: Text(busy ? 'İşleniyor…' : 'Takıma ata'),
        ),
      ],
    );
  }
}
