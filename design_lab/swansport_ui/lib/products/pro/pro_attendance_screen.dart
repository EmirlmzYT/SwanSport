import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../design_system/components/swan_design_system.dart';
import '../../shared/tr_format.dart';

/// PRO-05 Canlı Yoklama ekranı — saha kullanımı için hız ve yüksek kontrast odaklı.
class ProLiveAttendanceScreen extends StatefulWidget {
  const ProLiveAttendanceScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  State<ProLiveAttendanceScreen> createState() => _ProLiveAttendanceScreenState();
}

class _ProLiveAttendanceScreenState extends State<ProLiveAttendanceScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final c = context.swanColors;
    final session = ctrl.sessions.first;
    final filtered = ctrl.athletes
        .where((a) => _query.isEmpty || a.name.toLowerCase().contains(_query.toLowerCase()) || a.teamName.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Column(
      children: [
        // Kompakt saha başlığı
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${session.teamName} • ${TrFormat.time(session.date)} • ${session.field}',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SwanStatusBadge(
                    label: '${TrFormat.percent(ctrl.attendanceRatePercent)} katılım',
                    tone: SwanTone.brand,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Canlı özet şeridi
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  SwanStatusBadge(label: 'Var: ${ctrl.presentCount}', tone: SwanTone.success, icon: Icons.check_circle, compact: true),
                  SwanStatusBadge(label: 'Yok: ${ctrl.absentCount}', tone: SwanTone.error, icon: Icons.cancel, compact: true),
                  SwanStatusBadge(label: 'İzinli: ${ctrl.excusedCount}', tone: SwanTone.info, icon: Icons.event_busy, compact: true),
                  SwanStatusBadge(label: 'Geç: ${ctrl.lateCount}', tone: SwanTone.warning, icon: Icons.schedule, compact: true),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SwanSearchField(
                      hint: 'Sporcu ara...',
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      onClear: () => setState(() => _query = ''),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SwanButton(
                    label: 'Tümü Var',
                    variant: SwanButtonVariant.secondary,
                    compact: true,
                    icon: Icons.done_all,
                    onPressed: () {
                      ctrl.markAllPresent();
                      showSwanToast(context, 'Tüm sporcular "Var" olarak işaretlendi.');
                    },
                  ),
                ],
              ),
              if (ctrl.isOffline || ctrl.pendingAttendanceChanges > 0 || ctrl.isSyncing) ...[
                const SizedBox(height: 10),
                SwanOfflineBanner(
                  isOffline: ctrl.isOffline,
                  pendingCount: ctrl.pendingAttendanceChanges,
                  syncing: ctrl.isSyncing,
                  onSync: ctrl.syncOfflineSimulated,
                ),
              ],
            ],
          ),
        ),
        // Sporcu listesi
        Expanded(
          child: filtered.isEmpty
              ? SwanStateView.empty(
                  title: 'Sporcu bulunamadı',
                  message: '"$_query" aramasına uygun kayıt yok.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final a = filtered[idx];
                    final mark = ctrl.attendance[a.id] ?? SwanAttendanceMark.present;
                    return SwanCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SwanAvatar(name: a.name, size: 34),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(a.name, style: Theme.of(context).textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                                    Text('#${a.jerseyNumber} • ${a.position} • ${a.teamName}', style: Theme.of(context).textTheme.bodySmall),
                                  ],
                                ),
                              ),
                              SwanStatusBadge(
                                label: mark.label,
                                tone: switch (mark) {
                                  SwanAttendanceMark.present => SwanTone.success,
                                  SwanAttendanceMark.absent => SwanTone.error,
                                  SwanAttendanceMark.excused => SwanTone.info,
                                  SwanAttendanceMark.late => SwanTone.warning,
                                },
                                icon: mark.icon,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SwanAttendanceSelector(
                            value: mark,
                            onChanged: (next) => ctrl.setAttendance(a.id, next),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        // Yapışkan kaydet çubuğu
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ctrl.pendingAttendanceChanges > 0
                            ? '${ctrl.pendingAttendanceChanges} kaydedilmemiş değişiklik'
                            : 'Tüm seçimler güncel',
                        style: Theme.of(context).textTheme.labelLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        ctrl.isOffline ? 'Çevrimdışı — yerel saklanacak' : 'Simülasyon kaydı',
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: SwanButton(
                    label: ctrl.isOffline ? 'Yerelde tut' : 'Kaydet',
                    icon: ctrl.isOffline ? Icons.save_outlined : Icons.check_circle_outline,
                    compact: true,
                    loading: ctrl.isSyncing,
                    onPressed: () async {
                      await ctrl.saveAttendanceSimulated();
                      if (!context.mounted) return;
                      showSwanToast(
                        context,
                        ctrl.isOffline
                            ? 'Çevrimdışı mod: değişiklikler yerel olarak bekletiliyor (simülasyon).'
                            : 'Yoklama kaydedildi: ${ctrl.presentCount} Var, ${ctrl.absentCount} Yok (simülasyon).',
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
