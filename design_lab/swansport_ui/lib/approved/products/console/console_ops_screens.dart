import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// CONSOLE-13 Haftalık Program & CONSOLE-14 Antrenman Yönetimi
class ConsoleScheduleView extends StatelessWidget {
  const ConsoleScheduleView({super.key, required this.sessions});
  final List<ApprovedSessionModel> sessions;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Haftalık Program', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        for (final s in sessions) ...[
          ApprovedCard(
            child: Row(
              children: [
                ApprovedPill(label: '${s.dateLabel} • ${s.timeLabel}'),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.title, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('${s.teamName} • ${s.coachName} • ${s.field}', style: ApprovedTokens.caption(context))])),
                ApprovedPill(label: s.isMatch ? 'Maç' : 'Antrenman'),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class ConsoleTrainingMgmtView extends StatelessWidget {
  const ConsoleTrainingMgmtView({super.key, required this.sessions, required this.onOpenMatrix});
  final List<ApprovedSessionModel> sessions;
  final VoidCallback onOpenMatrix;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(children: [Text('Antrenman Yönetimi', style: ApprovedTokens.display(context, size: 19)), const Spacer(), ApprovedButton(label: 'Yoklama Matrisi', compact: true, onPressed: onOpenMatrix)]),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [DataColumn(label: Text('Oturum')), DataColumn(label: Text('Takım')), DataColumn(label: Text('Tarih')), DataColumn(label: Text('Saat')), DataColumn(label: Text('Salon / Saha'))],
              rows: [
                for (final s in sessions) DataRow(cells: [DataCell(Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600))), DataCell(Text(s.teamName)), DataCell(Text(s.dateLabel)), DataCell(Text(s.timeLabel)), DataCell(Text(s.field))]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// CONSOLE-16 Yoklama Raporları
class ConsoleAttendanceReportsView extends StatelessWidget {
  const ConsoleAttendanceReportsView({super.key, required this.state});
  final ApprovedViewState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Yoklama Raporları', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          child: Row(
            children: [
              ApprovedArcGauge(value: state.attendanceRate / 100, centerValue: '%${state.attendanceRate}', centerLabel: 'Katılım', size: 110),
              const SizedBox(width: 18),
              Expanded(child: ApprovedBarChart(values: state.attendanceTrend, labels: state.trendLabels, height: 140, formatValue: (v) => '%${v.round()}')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ApprovedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Özet Dağılım (${state.athletes.length} sporcu)', style: ApprovedTokens.body(context, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ApprovedPill(label: 'Var: ${state.presentCount}', icon: Icons.check_circle),
                  ApprovedPill(label: 'Yok: ${state.absentCount}', icon: Icons.cancel, color: ApprovedTokens.danger(context), bg: ApprovedTokens.danger(context).withValues(alpha: 0.12)),
                  ApprovedPill(label: 'İzinli: ${state.excusedCount}', icon: Icons.event_busy),
                  ApprovedPill(label: 'Geç: ${state.lateCount}', icon: Icons.schedule),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// CONSOLE-25 Kulüp Ayarları, CONSOLE-26 Duyurular, CONSOLE-27 Bildirimler, CONSOLE-28 Tercihler
class ConsoleClubSettingsView extends StatelessWidget {
  const ConsoleClubSettingsView({super.key, required this.club});
  final ApprovedClubModel club;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Kulüp Ayarları', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(initialValue: club.name, decoration: const InputDecoration(labelText: 'Kulüp Adı')),
              const SizedBox(height: 12),
              TextFormField(initialValue: club.branch, decoration: const InputDecoration(labelText: 'Branşlar')),
              const SizedBox(height: 12),
              TextFormField(initialValue: '${club.facility} • ${club.city}', decoration: const InputDecoration(labelText: 'Tesis & Şehir')),
              const SizedBox(height: 14),
              ApprovedButton(
                label: 'Ayarları Kaydet (Simülasyon)',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kulüp ayarları güncellendi (simülasyon).'))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ConsoleAnnouncementsView extends StatelessWidget {
  const ConsoleAnnouncementsView({super.key, required this.posts});
  final List<ApprovedPostModel> posts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Duyurular (${posts.length})', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        for (final p in posts) ...[
          ApprovedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [ApprovedPill(label: p.tag), const Spacer(), Text(p.timeLabel, style: ApprovedTokens.caption(context))]),
                const SizedBox(height: 8),
                Text(p.title, style: ApprovedTokens.body(context, weight: FontWeight.w700)),
                Text(p.body, style: ApprovedTokens.caption(context)),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class ConsoleNotificationsMgmtView extends StatelessWidget {
  const ConsoleNotificationsMgmtView({super.key, required this.notifications});
  final List<ApprovedNotificationModel> notifications;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Bildirim Yönetimi', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        for (final n in notifications) ...[
          ApprovedCard(
            child: Row(
              children: [
                Icon(Icons.notifications_outlined, color: ApprovedTokens.accent(context)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(n.title, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text(n.body, style: ApprovedTokens.caption(context))])),
                ApprovedPill(label: n.unread ? 'Yeni' : 'Okundu'),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class ConsoleUserPreferencesView extends StatefulWidget {
  const ConsoleUserPreferencesView({super.key});
  @override
  State<ConsoleUserPreferencesView> createState() => _ConsoleUserPreferencesViewState();
}

class _ConsoleUserPreferencesViewState extends State<ConsoleUserPreferencesView> {
  bool _emailDigest = true;
  bool _compactTables = false;
  bool _soundAlerts = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Kullanıcı Tercihleri', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          child: Column(
            children: [
              SwitchListTile(title: const Text('Günlük e-posta özeti'), value: _emailDigest, onChanged: (v) => setState(() => _emailDigest = v)),
              SwitchListTile(title: const Text('Sıkı tablo görünümü'), value: _compactTables, onChanged: (v) => setState(() => _compactTables = v)),
              SwitchListTile(title: const Text('Sesli işlem bildirimleri'), value: _soundAlerts, onChanged: (v) => setState(() => _soundAlerts = v)),
            ],
          ),
        ),
      ],
    );
  }
}
