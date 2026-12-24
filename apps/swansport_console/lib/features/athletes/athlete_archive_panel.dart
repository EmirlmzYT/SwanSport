import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

/// Reads archive status independently from training membership and licensing.
final athleteArchiveProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, athleteId) async {
  final row = await ref
      .watch(supabaseClientProvider)
      .from('athletes')
      .select('archived_at')
      .eq('id', athleteId)
      .single();
  return row['archived_at'] != null;
});

/// Keeps historical records while the administrator archives or restores a file.
class AthleteArchivePanel extends ConsumerStatefulWidget {
  const AthleteArchivePanel({required this.athleteId, super.key});
  final String athleteId;

  @override
  ConsumerState<AthleteArchivePanel> createState() =>
      _AthleteArchivePanelState();
}

class _AthleteArchivePanelState extends ConsumerState<AthleteArchivePanel> {
  bool busy = false;

  /// Changes only the archive dimension and refreshes the server-backed status.
  Future<void> _change(bool archived) async {
    final club = ref.read(activeClubProvider).valueOrNull;
    if (busy || club?.role != 'club_admin') return;
    setState(() => busy = true);
    try {
      await ref.read(supabaseClientProvider).rpc<void>('set_athlete_archive',
          params: {'p_athlete': widget.athleteId, 'p_archived': archived});
      ref.invalidate(athleteArchiveProvider(widget.athleteId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Arşiv durumu değiştirilemedi.')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(activeClubProvider).valueOrNull?.role != 'club_admin') {
      return const SizedBox.shrink();
    }
    return ref.watch(athleteArchiveProvider(widget.athleteId)).when(
          loading: () => const LinearProgressIndicator(),
          error: (_, __) => TextButton(
            onPressed: () =>
                ref.invalidate(athleteArchiveProvider(widget.athleteId)),
            child: const Text('Arşiv bilgisi yüklenemedi. Yeniden dene'),
          ),
          data: (archived) => ListTile(
            title: Text(archived ? 'Arşivlenmiş sporcu' : 'Sporcu dosyası'),
            subtitle: const Text(
                'Arşivleme yoklama, finans ve üyelik geçmişini korur.'),
            trailing: OutlinedButton(
              onPressed: busy ? null : () => _change(!archived),
              child: Text(archived ? 'Arşivden geri al' : 'Arşivle'),
            ),
          ),
        );
  }
}
