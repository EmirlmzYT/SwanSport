import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../../app/design/swan_palette.dart';
import '../../../app/design/swan_shape.dart';
import '../../../app/design/swan_type.dart';
import '../../../app/widgets/swan_bottom_nav.dart';
import '../../../app/widgets/swan_module_app_bar.dart';
import '../../../app/widgets/swan_scaffold.dart';

/// Lists coaches who opted in and have approved credentials in search_coaches.
class CoachDiscoveryScreen extends ConsumerStatefulWidget {
  const CoachDiscoveryScreen({super.key});

  @override
  ConsumerState<CoachDiscoveryScreen> createState() =>
      _CoachDiscoveryScreenState();
}

class _CoachDiscoveryScreenState extends ConsumerState<CoachDiscoveryScreen> {
  final _search = TextEditingController();
  String? _query;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? SwanPalette.dark
        : SwanPalette.light;
    final search =
        coachSearchProvider((query: _query, sport: null, city: null));
    final coaches = ref.watch(search);

    return SwanScaffold(
      appBar: swanModuleAppBar(context, title: 'Antrenör Bul'),
      backgroundColor: palette.bg,
      bottomNavigationBar: const SwanBottomNav(),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 132),
              children: [
                Text('Antrenör Bul', style: SwanType.h1(palette.ink)),
                const SizedBox(height: SwanSpace.xs),
                Text(
                  'Görünmeyi seçmiş doğrulanmış antrenörlerle iletişime geç.',
                  style: SwanType.bodySm(palette.inkMuted),
                ),
                const SizedBox(height: SwanSpace.lg),
                TextField(
                  controller: _search,
                  onChanged: (value) => setState(() {
                    final query = value.trim();
                    _query = query.isEmpty ? null : query;
                  }),
                  decoration: InputDecoration(
                    hintText: 'Antrenör adına göre ara',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: palette.surface,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: palette.line),
                      borderRadius: BorderRadius.circular(SwanRadius.md),
                    ),
                  ),
                ),
                const SizedBox(height: SwanSpace.lg),
                Text('Antrenörler', style: SwanType.h3(palette.ink)),
                const SizedBox(height: SwanSpace.md),
                coaches.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, __) => _SearchState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Antrenörler yüklenemedi',
                    message: 'Bağlantını kontrol edip tekrar dene.',
                    action: TextButton(
                      onPressed: () => ref.invalidate(search),
                      child: const Text('Tekrar Dene'),
                    ),
                  ),
                  data: (results) => results.isEmpty
                      ? const _SearchState(
                          icon: Icons.person_search_rounded,
                          title: 'Antrenör bulunamadı',
                          message: 'Arama ifadesini değiştirip tekrar dene.',
                        )
                      : Column(
                          children: [
                            for (final coach in results)
                              _CoachCard(coach: coach, palette: palette),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.coach, required this.palette});

  final CoachResult coach;
  final SwanPalette palette;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: palette.surface,
      margin: const EdgeInsets.only(bottom: SwanSpace.md),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: palette.line),
        borderRadius: BorderRadius.circular(SwanRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SwanSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(coach.fullName, style: SwanType.h3(palette.ink)),
            const SizedBox(height: SwanSpace.xs),
            Text(
              [coach.levelLabel, coach.cityCode, ...coach.sports]
                  .where((value) => value != null && value.isNotEmpty)
                  .join(' · '),
              style: SwanType.bodySm(palette.inkMuted),
            ),
            if ((coach.bio ?? '').isNotEmpty) ...[
              const SizedBox(height: SwanSpace.sm),
              Text(coach.bio!, style: SwanType.bodySm(palette.ink)),
            ],
            const SizedBox(height: SwanSpace.md),
            Wrap(
              spacing: SwanSpace.sm,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/profil',
                    arguments: coach.profileId,
                  ),
                  child: const Text('Profili Gör'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/sohbet',
                    arguments: {'id': coach.profileId, 'name': coach.fullName},
                  ),
                  child: const Text('Mesaj Gönder'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchState extends StatelessWidget {
  const _SearchState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? SwanPalette.dark
        : SwanPalette.light;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SwanSpace.xl),
      child: Column(
        children: [
          Icon(icon, size: 36, color: palette.inkMuted),
          const SizedBox(height: SwanSpace.sm),
          Text(title, style: SwanType.h3(palette.ink)),
          Text(message, style: SwanType.bodySm(palette.inkMuted)),
          if (action != null) action!,
        ],
      ),
    );
  }
}
