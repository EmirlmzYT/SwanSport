import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../demo_data/demo_dataset.dart';
import '../../design_system/components/swan_design_system.dart';
import '../../shared/tr_format.dart';

/// PRO-02 Antrenör ve PRO-03 Kulüp Yöneticisi özet paneli.
class ProDashboardScreen extends StatelessWidget {
  const ProDashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenAttendance,
    required this.onOpenFinance,
    required this.onOpenAthletes,
  });

  final DemoController controller;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenFinance;
  final VoidCallback onOpenAthletes;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final nextSession = controller.sessions.first;
    final isManager = controller.activeRole == DemoRole.manager || controller.activeRole == DemoRole.owner;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero aksiyon kartı — saha hızına odaklı tek net eylem
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.brandNavy,
            borderRadius: SwanRadiusTokens.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: SwanStatusBadge(
                      label: isManager ? 'Kulüp Operasyonu' : 'Bugünkü Antrenman',
                      tone: SwanTone.brand,
                      compact: true,
                      icon: Icons.bolt,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    TrFormat.time(nextSession.date),
                    style: const TextStyle(color: Colors.white, fontFamily: 'Sora', fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                nextSession.title,
                style: const TextStyle(color: Colors.white, fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '${nextSession.teamName} • ${nextSession.field} • ${controller.athletes.length} sporcu',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 13),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SwanButton(
                    label: 'Canlı yoklama al',
                    icon: Icons.fact_check_outlined,
                    compact: true,
                    onPressed: onOpenAttendance,
                  ),
                  SwanButton(
                    label: 'Sporcular',
                    variant: SwanButtonVariant.secondary,
                    compact: true,
                    onPressed: onOpenAthletes,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final kpi1 = SwanKpiCard(
              label: 'Katılım (Son)',
              value: TrFormat.percent(controller.attendanceRatePercent),
              deltaLabel: '${controller.presentCount} Var • ${controller.absentCount} Yok',
              tone: SwanTone.success,
              icon: Icons.groups_outlined,
              onTap: onOpenAttendance,
            );
            final kpi2 = SwanKpiCard(
              label: 'Aylık Tahsilat',
              value: TrFormat.currency(controller.totalCollected, decimals: false),
              deltaLabel: '${TrFormat.currency(controller.totalOutstanding, decimals: false)} kalan',
              tone: SwanTone.warning,
              icon: Icons.payments_outlined,
              onTap: onOpenFinance,
            );
            if (constraints.maxWidth < 340) {
              return Column(children: [kpi1, const SizedBox(height: 10), kpi2]);
            }
            return Row(
              children: [
                Expanded(child: kpi1),
                const SizedBox(width: 10),
                Expanded(child: kpi2),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        const SwanSectionHeader(title: 'Atanan Takımlar'),
        const SizedBox(height: 10),
        for (final team in controller.teams) ...[
          SwanCard(
            onTap: onOpenAttendance,
            child: Row(
              children: [
                SwanAvatar(name: team.name, size: 42, isClub: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(team.name, style: Theme.of(context).textTheme.titleSmall),
                      Text('${team.branch} • ${team.athleteCount} sporcu • ${team.schedule}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                SwanStatusBadge(label: TrFormat.percent(team.attendanceRate), tone: SwanTone.success, compact: true),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 10),
        const SwanSectionHeader(title: 'Bekleyen İşler'),
        const SizedBox(height: 8),
        SwanCard(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.pending_actions, color: c.warning),
                title: const Text('Aralık aidatı bekleyen 5 sporcu'),
                subtitle: Text('Toplam ${TrFormat.currency(controller.totalOutstanding)} açık bakiye'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenFinance,
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.campaign_outlined, color: c.brandPrimary),
                title: const Text('Veli toplantısı duyurusu hazır'),
                subtitle: const Text('Taslak önizleme — gönderim simüle edilir'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showSwanToast(context, 'Duyuru oluşturucu önizlemesi açıldı.'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// PRO-06 Sporcu listesi + PRO-14/15 Aidat ve kısmi ödeme girişi.
class ProAthletesAndDuesScreen extends StatefulWidget {
  const ProAthletesAndDuesScreen({super.key, required this.controller, this.financeOnly = false});

  final DemoController controller;
  final bool financeOnly;

  @override
  State<ProAthletesAndDuesScreen> createState() => _ProAthletesAndDuesScreenState();
}

class _ProAthletesAndDuesScreenState extends State<ProAthletesAndDuesScreen> {
  String _filter = 'tumu';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final list = ctrl.athletes.where((a) {
      if (_query.isNotEmpty && !a.name.toLowerCase().contains(_query.toLowerCase())) return false;
      if (_filter == 'borclu') return !a.isPaid;
      if (_filter == 'odendi') return a.isPaid;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.financeOnly) ...[
          SwanCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aralık 2026 Aidat Özeti', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                SwanProgressBar(
                  value: ctrl.totalAccrued <= 0 ? 0 : ctrl.totalCollected / ctrl.totalAccrued,
                  label: 'Tahsil edilen: ${TrFormat.currency(ctrl.totalCollected)}',
                  trailingLabel: 'Kalan: ${TrFormat.currency(ctrl.totalOutstanding)}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        SwanSearchField(hint: 'Sporcu ara...', onChanged: (v) => setState(() => _query = v.trim())),
        const SizedBox(height: 10),
        SwanFilterChipBar<String>(
          selected: _filter,
          onChanged: (v) => setState(() => _filter = v),
          items: [
            (value: 'tumu', label: 'Tümü (${ctrl.athletes.length})'),
            (value: 'borclu', label: 'Borçlu (${ctrl.athletes.where((a) => !a.isPaid).length})'),
            (value: 'odendi', label: 'Ödendi (${ctrl.athletes.where((a) => a.isPaid).length})'),
          ],
        ),
        const SizedBox(height: 12),
        for (final a in list) ...[
          SwanCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SwanAvatar(name: a.name, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: Theme.of(context).textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                      Text('${a.teamName} • ${a.parentName}', style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SwanStatusBadge(
                      label: a.isPaid ? 'Ödendi' : TrFormat.currency(a.outstanding, decimals: false),
                      tone: a.isPaid ? SwanTone.success : SwanTone.error,
                      compact: true,
                    ),
                    if (!a.isPaid) ...[
                      const SizedBox(height: 6),
                      SwanButton(
                        label: 'Ödeme al',
                        compact: true,
                        variant: SwanButtonVariant.secondary,
                        onPressed: () => _openPaymentSheet(context, a),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Future<void> _openPaymentSheet(BuildContext context, DemoAthlete athlete) async {
    final amountCtrl = TextEditingController(text: (athlete.outstanding / 2).round().toString());
    String method = 'Nakit';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ödeme Girişi (Simülasyon)', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('${athlete.name} • Kalan borç: ${TrFormat.currency(athlete.outstanding)}', style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 14),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tutar (TL)'),
              ),
              const SizedBox(height: 12),
              SwanSegmentedControl<String>(
                selected: method,
                onChanged: (v) => setSheet(() => method = v),
                items: const [
                  (value: 'Nakit', label: 'Nakit', icon: Icons.payments_outlined),
                  (value: 'Havale', label: 'Havale', icon: Icons.account_balance_outlined),
                  (value: 'Kart', label: 'Kart', icon: Icons.credit_card_outlined),
                ],
              ),
              const SizedBox(height: 16),
              SwanButton(
                label: 'Ödemeyi kaydet',
                expand: true,
                onPressed: () {
                  final val = double.tryParse(amountCtrl.text.replaceAll(',', '.')) ?? 0;
                  widget.controller.recordPaymentSimulated(athlete.id, val, method);
                  Navigator.of(ctx).pop();
                  showSwanToast(context, '${TrFormat.currency(val)} ödeme kaydedildi (simülasyon).');
                },
              ),
            ],
          ),
        ),
      ),
    );
    amountCtrl.dispose();
  }
}

/// PRO-17 Gelen Kutusu — etiketler kırpılmaz.
class ProInboxScreen extends StatelessWidget {
  const ProInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SwanSectionHeader(title: 'Gelen Kutusu', subtitle: 'Veliler, antrenörler ve kulüp duyuruları'),
        const SizedBox(height: 10),
        for (final msg in DemoDataset.messages) ...[
          SwanCard(
            onTap: () => showSwanToast(context, '${msg.sender} konuşması açıldı (simülasyon).'),
            child: Row(
              children: [
                SwanAvatar(name: msg.sender, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(msg.sender, style: Theme.of(context).textTheme.titleSmall, overflow: TextOverflow.ellipsis)),
                          Text(msg.timeLabel, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(msg.preview, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (msg.unread) ...[
                  const SizedBox(width: 8),
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: c.brandPrimary, shape: BoxShape.circle)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
