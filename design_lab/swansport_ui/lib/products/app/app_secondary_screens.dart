import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../demo_data/demo_dataset.dart';
import '../../design_system/components/swan_design_system.dart';
import '../../shared/tr_format.dart';

/// APP-08 Takvim ekranı (Gün / Hafta / Ay görünümü).
class AppCalendarScreen extends StatefulWidget {
  const AppCalendarScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  State<AppCalendarScreen> createState() => _AppCalendarScreenState();
}

class _AppCalendarScreenState extends State<AppCalendarScreen> {
  String _view = 'hafta';

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwanSegmentedControl<String>(
          selected: _view,
          onChanged: (v) => setState(() => _view = v),
          items: const [
            (value: 'gun', label: 'Gün', icon: Icons.today),
            (value: 'hafta', label: 'Hafta', icon: Icons.view_week),
            (value: 'ay', label: 'Ay', icon: Icons.calendar_month),
          ],
        ),
        const SizedBox(height: 14),
        SwanSectionHeader(title: 'Aralık 2026', subtitle: '${widget.controller.sessions.length} etkinlik'),
        const SizedBox(height: 10),
        for (final s in widget.controller.sessions) ...[
          SwanCard(
            child: Row(
              children: [
                Container(
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: s.cancelled ? c.errorBg : (s.isMatch ? c.infoBg : c.brandContainer),
                    borderRadius: SwanRadiusTokens.control,
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${s.date.day}',
                        style: SwanTextTheme.numeric(
                          context,
                          size: 18,
                          color: s.cancelled ? c.errorText : (s.isMatch ? c.infoText : c.selectedText),
                        ),
                      ),
                      Text(
                        'Ara',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: s.cancelled ? c.errorText : (s.isMatch ? c.infoText : c.selectedText),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              decoration: s.cancelled ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text('${s.teamName} • ${s.field} • ${TrFormat.time(s.date)}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                SwanStatusBadge(
                  label: s.cancelled ? 'İptal' : (s.isMatch ? 'Maç' : 'Antrenman'),
                  tone: s.cancelled ? SwanTone.error : (s.isMatch ? SwanTone.info : SwanTone.brand),
                  compact: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// APP-09 Yoklama geçmişi ekranı.
class AppAttendanceHistoryScreen extends StatelessWidget {
  const AppAttendanceHistoryScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwanKpiCard(
          label: 'Genel Katılım Oranı',
          value: TrFormat.percent(controller.attendanceRatePercent),
          deltaLabel: '${controller.presentCount} Var • ${controller.absentCount} Yok',
          tone: SwanTone.success,
          icon: Icons.fact_check_outlined,
        ),
        const SizedBox(height: 14),
        const SwanSectionHeader(title: 'Son Antrenmanlar'),
        const SizedBox(height: 10),
        for (final entry in const [
          ('24 Aralık 2026', 'Teknik & Servis Antrenmanı', 'Var', SwanTone.success),
          ('22 Aralık 2026', 'Kondisyon & Koordinasyon', 'Var', SwanTone.success),
          ('19 Aralık 2026', 'Taktik Çalışması', 'İzinli', SwanTone.info),
          ('17 Aralık 2026', 'Takım Antrenmanı', 'Var', SwanTone.success),
          ('15 Aralık 2026', 'Hazırlık Maçı', 'Yok', SwanTone.error),
        ]) ...[
          SwanCard(
            child: Row(
              children: [
                Icon(Icons.event_note_outlined, color: c.brandPrimary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.$2, style: Theme.of(context).textTheme.titleSmall),
                      Text(entry.$1, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                SwanStatusBadge(label: entry.$3, tone: entry.$4, compact: true),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// APP-10 Finans özeti ve ödeme geçmişi.
class AppFinanceScreen extends StatelessWidget {
  const AppFinanceScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    final athlete = controller.athletes.firstWhere(
      (a) => a.id == controller.selectedChildId,
      orElse: () => controller.athletes.first,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aralık 2026 Aidat Durumu', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Toplam Borç', style: Theme.of(context).textTheme.bodySmall),
                        Text(TrFormat.currency(athlete.duesTotal), style: SwanTextTheme.numeric(context, size: 18)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kalan', style: Theme.of(context).textTheme.bodySmall),
                        Text(
                          TrFormat.currency(athlete.outstanding),
                          style: SwanTextTheme.numeric(
                            context,
                            size: 18,
                            color: athlete.isPaid ? context.swanColors.successText : context.swanColors.errorText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwanProgressBar(
                value: athlete.duesTotal <= 0 ? 1 : athlete.duesPaid / athlete.duesTotal,
                label: 'Son ödeme tarihi: 31 Aralık 2026',
                trailingLabel: athlete.isPaid ? 'Tamamlandı' : 'Bekliyor',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SwanSectionHeader(title: 'Ödeme Geçmişi'),
        const SizedBox(height: 8),
        SwanCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < controller.transactions.length; i++) ...[
                SwanTransactionRow(
                  title: controller.transactions[i].title,
                  subtitle: '${controller.transactions[i].athleteName} • ${TrFormat.shortDate(controller.transactions[i].date)}',
                  amount: controller.transactions[i].amount,
                  isIncome: controller.transactions[i].isIncome,
                  statusLabel: controller.transactions[i].statusLabel,
                  statusTone: controller.transactions[i].isIncome ? SwanTone.success : SwanTone.neutral,
                ),
                if (i < controller.transactions.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// APP-07 Profil, APP-12 Mesajlar, APP-13 Kulüp Profili, APP-14 Ayarlar.
class AppProfileAndMoreScreen extends StatelessWidget {
  const AppProfileAndMoreScreen({super.key, required this.controller, required this.onOpenClub});

  final DemoController controller;
  final VoidCallback onOpenClub;

  @override
  Widget build(BuildContext context) {
    final athlete = controller.athletes.first;
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwanCard(
          child: SwanProfileHeader(
            name: athlete.name,
            subtitle: '${athlete.teamName} • ${controller.activeClub.name}',
            badgeLabel: 'Doğrulanmış Sporcu (Simülasyon)',
          ),
        ),
        const SizedBox(height: 14),
        const SwanSectionHeader(title: 'Mesajlar', subtitle: 'Son konuşma önizlemeleri'),
        const SizedBox(height: 8),
        SwanCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < DemoDataset.messages.length; i++) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SwanAvatar(name: DemoDataset.messages[i].sender, size: 38),
                  title: Text(DemoDataset.messages[i].sender, style: Theme.of(context).textTheme.titleSmall),
                  subtitle: Text(DemoDataset.messages[i].preview, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(DemoDataset.messages[i].timeLabel, style: Theme.of(context).textTheme.bodySmall),
                      if (DemoDataset.messages[i].unread)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: c.brandPrimary, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  onTap: () => showSwanToast(context, 'Mesaj önizlemesi açıldı (simülasyon).'),
                ),
                if (i < DemoDataset.messages.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SwanCard(
          onTap: onOpenClub,
          child: Row(
            children: [
              SwanAvatar(name: controller.activeClub.name, size: 42, isClub: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.activeClub.name, style: Theme.of(context).textTheme.titleSmall),
                    Text('${controller.activeClub.facility} • ${controller.activeClub.city}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SwanCard(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Koyu tema'),
            subtitle: const Text('Arayüz görünümünü değiştir'),
            value: controller.themeMode == ThemeMode.dark,
            onChanged: (dark) => controller.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light),
          ),
        ),
      ],
    );
  }
}
