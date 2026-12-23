import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../demo_data/demo_dataset.dart';
import '../../design_system/components/swan_design_system.dart';
import '../../shared/tr_format.dart';

/// CONSOLE-02 Yönetici Paneli (Desktop SaaS).
class ConsoleDashboardScreen extends StatelessWidget {
  const ConsoleDashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final DemoController controller;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${controller.activeClub.name} — Genel Bakış', style: Theme.of(context).textTheme.headlineMedium),
                Text('Aralık 2026 • Sentetik yönetim verisi', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                SwanButton(
                  label: 'CSV İçe Aktar',
                  variant: SwanButtonVariant.secondary,
                  icon: Icons.upload_file_outlined,
                  compact: true,
                  onPressed: () => onNavigate(4),
                ),
                SwanButton(
                  label: 'Yoklama Matrisi',
                  icon: Icons.grid_on_outlined,
                  compact: true,
                  onPressed: () => onNavigate(2),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 900 ? 4 : (constraints.maxWidth >= 520 ? 2 : 1);
            final kpis = [
              SwanKpiCard(
                label: 'Aktif Sporcu',
                value: '${controller.athletes.length}',
                deltaLabel: '${controller.teams.length} takım',
                icon: Icons.groups_outlined,
                onTap: () => onNavigate(1),
              ),
              SwanKpiCard(
                label: 'Aylık Tahsilat',
                value: TrFormat.currency(controller.totalCollected, decimals: false),
                deltaLabel: 'Hedef: ${TrFormat.currency(controller.totalAccrued, decimals: false)}',
                tone: SwanTone.success,
                icon: Icons.payments_outlined,
                onTap: () => onNavigate(3),
              ),
              SwanKpiCard(
                label: 'Kalan Borç',
                value: TrFormat.currency(controller.totalOutstanding, decimals: false),
                deltaLabel: '${controller.athletes.where((a) => !a.isPaid).length} sporcu açık',
                tone: SwanTone.error,
                icon: Icons.warning_amber_outlined,
                onTap: () => onNavigate(3),
              ),
              SwanKpiCard(
                label: 'Katılım Oranı',
                value: TrFormat.percent(controller.attendanceRatePercent),
                deltaLabel: '${controller.presentCount} Var • ${controller.absentCount} Yok',
                tone: SwanTone.info,
                icon: Icons.fact_check_outlined,
                onTap: () => onNavigate(2),
              ),
            ];
            if (cols == 1) {
              return Column(
                children: [for (final k in kpis) ...[k, const SizedBox(height: 10)]],
              );
            }
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: cols == 4 ? 1.85 : 2.1,
              children: kpis,
            );
          },
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            final trendCard = SwanCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SwanSectionHeader(
                    title: 'Tahsilat Eğilimi',
                    subtitle: 'Son 6 ay (TL)',
                  ),
                  const SizedBox(height: 14),
                  SwanMiniBarChart(
                    values: DemoDataset.monthlyCollectionTrend,
                    labels: DemoDataset.trendLabels,
                    height: 160,
                    valueFormatter: (v) => '${(v / 1000).toStringAsFixed(1)}b',
                  ),
                ],
              ),
            );
            final txCard = SwanCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwanSectionHeader(
                    title: 'Son İşlemler',
                    actionLabel: 'Finansa git',
                    onAction: () => onNavigate(3),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < controller.transactions.take(4).length; i++) ...[
                    SwanTransactionRow(
                      title: controller.transactions[i].title,
                      subtitle: '${controller.transactions[i].athleteName} • ${controller.transactions[i].method}',
                      amount: controller.transactions[i].amount,
                      isIncome: controller.transactions[i].isIncome,
                      statusLabel: controller.transactions[i].statusLabel,
                      statusTone: controller.transactions[i].isIncome ? SwanTone.success : SwanTone.neutral,
                    ),
                    if (i < 3) Divider(color: c.border, height: 1),
                  ],
                ],
              ),
            );
            if (!wide) {
              return Column(children: [trendCard, const SizedBox(height: 14), txCard]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: trendCard),
                const SizedBox(width: 14),
                Expanded(flex: 5, child: txCard),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// CONSOLE-03 Sporcu Yönetimi tablosu.
class ConsoleAthletesScreen extends StatefulWidget {
  const ConsoleAthletesScreen({super.key, required this.controller, required this.onOpenCsv});

  final DemoController controller;
  final VoidCallback onOpenCsv;

  @override
  State<ConsoleAthletesScreen> createState() => _ConsoleAthletesScreenState();
}

class _ConsoleAthletesScreenState extends State<ConsoleAthletesScreen> {
  String _query = '';
  String _filter = 'tumu';
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final rows = ctrl.athletes.where((a) {
      if (_query.isNotEmpty && !a.name.toLowerCase().contains(_query.toLowerCase())) return false;
      if (_filter == 'borclu') return !a.isPaid;
      if (_filter == 'odendi') return a.isPaid;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sporcu Yönetimi', style: Theme.of(context).textTheme.headlineMedium),
                Text('${rows.length} kayıt listeleniyor • ${_selected.length} seçili', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                SwanButton(
                  label: 'CSV İçe Aktar',
                  variant: SwanButtonVariant.secondary,
                  icon: Icons.upload_file_outlined,
                  compact: true,
                  onPressed: widget.onOpenCsv,
                ),
                SwanButton(
                  label: 'Dışa Aktar',
                  variant: SwanButtonVariant.secondary,
                  icon: Icons.download_outlined,
                  compact: true,
                  onPressed: () => showSwanToast(context, 'CSV dışa aktarma önizlemesi hazırlandı (simülasyon).'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 280,
              child: SwanSearchField(hint: 'Sporcu adı ara...', onChanged: (v) => setState(() => _query = v.trim())),
            ),
            SwanFilterChipBar<String>(
              selected: _filter,
              onChanged: (v) => setState(() => _filter = v),
              items: [
                (value: 'tumu', label: 'Tümü (${ctrl.athletes.length})'),
                (value: 'borclu', label: 'Borçlu (${ctrl.athletes.where((a) => !a.isPaid).length})'),
                (value: 'odendi', label: 'Ödendi (${ctrl.athletes.where((a) => a.isPaid).length})'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        SwanCard(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(context.swanColors.surfaceSubtle),
              columns: const [
                DataColumn(label: Text('Sporcu')),
                DataColumn(label: Text('Takım')),
                DataColumn(label: Text('Veli')),
                DataColumn(label: Text('Katılım')),
                DataColumn(label: Text('Aidat Durumu')),
                DataColumn(label: Text('Kalan Borç')),
              ],
              rows: [
                for (final a in rows)
                  DataRow(
                    selected: _selected.contains(a.id),
                    onSelectChanged: (val) => setState(() {
                      if (val == true) {
                        _selected.add(a.id);
                      } else {
                        _selected.remove(a.id);
                      }
                    }),
                    cells: [
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SwanAvatar(name: a.name, size: 28),
                          const SizedBox(width: 8),
                          Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      )),
                      DataCell(Text(a.teamName)),
                      DataCell(Text(a.parentName)),
                      DataCell(Text(TrFormat.percent(a.attendanceRate))),
                      DataCell(SwanStatusBadge(
                        label: a.isPaid ? 'Ödendi' : (a.duesPaid > 0 ? 'Kısmi' : 'Bekliyor'),
                        tone: a.isPaid ? SwanTone.success : (a.duesPaid > 0 ? SwanTone.warning : SwanTone.error),
                        compact: true,
                      )),
                      DataCell(Text(
                        TrFormat.currency(a.outstanding),
                        style: SwanTextTheme.numeric(context, size: 13, color: a.isPaid ? context.swanColors.successText : context.swanColors.errorText),
                      )),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// CONSOLE-08 Yoklama Matrisi (yapışkan sporcu sütunu + yatay tarih kaydırma).
class ConsoleAttendanceMatrixScreen extends StatelessWidget {
  const ConsoleAttendanceMatrixScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    const dates = ['10 Ara', '12 Ara', '15 Ara', '17 Ara', '19 Ara', '22 Ara', '24 Ara'];
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Yoklama Matrisi', style: Theme.of(context).textTheme.headlineMedium),
        Text(
          'Son oturum: ${controller.presentCount} Var • ${controller.absentCount} Yok (${TrFormat.percent(controller.attendanceRatePercent)})',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        SwanCard(
          padding: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Yapışkan sporcu sütunu
              SizedBox(
                width: 170,
                child: Column(
                  children: [
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: c.surfaceSubtle,
                        border: Border(right: BorderSide(color: c.border), bottom: BorderSide(color: c.border)),
                      ),
                      child: const Text('Sporcu', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                    for (final a in controller.athletes)
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          border: Border(right: BorderSide(color: c.border), bottom: BorderSide(color: c.border)),
                        ),
                        child: Text(a.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
              // Yatay kaydırılan tarih hücreleri
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (final d in dates)
                            Container(
                              width: 78,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.surfaceSubtle,
                                border: Border(right: BorderSide(color: c.border), bottom: BorderSide(color: c.border)),
                              ),
                              child: Text(d, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                            ),
                        ],
                      ),
                      for (var r = 0; r < controller.athletes.length; r++)
                        Row(
                          children: [
                            for (var col = 0; col < dates.length; col++)
                              Container(
                                width: 78,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border(right: BorderSide(color: c.border), bottom: BorderSide(color: c.border)),
                                ),
                                child: _matrixBadge(
                                  col == dates.length - 1
                                      ? (controller.attendance[controller.athletes[r].id] ?? SwanAttendanceMark.present)
                                      : ((r + col) % 9 == 0 ? SwanAttendanceMark.excused : SwanAttendanceMark.present),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _matrixBadge(SwanAttendanceMark mark) {
    final tone = switch (mark) {
      SwanAttendanceMark.present => SwanTone.success,
      SwanAttendanceMark.absent => SwanTone.error,
      SwanAttendanceMark.excused => SwanTone.info,
      SwanAttendanceMark.late => SwanTone.warning,
    };
    return SwanStatusBadge(label: mark.label, tone: tone, compact: true);
  }
}

/// CONSOLE-09..15 Finans Paneli + CONSOLE-16 CSV İçe Aktarma Sihirbazı.
class ConsoleFinanceScreen extends StatelessWidget {
  const ConsoleFinanceScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    final debtors = controller.athletes.where((a) => !a.isPaid).toList();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Finans ve Aidat Yönetimi', style: Theme.of(context).textTheme.headlineMedium),
        Text('Aralık 2026 • Tahakkuk / Tahsilat / Kalan Borç mutabakatı', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 240,
              child: SwanKpiCard(
                label: 'Toplam Tahakkuk',
                value: TrFormat.currency(controller.totalAccrued),
                deltaLabel: '20 sporcu × 1.000 TL',
                tone: SwanTone.info,
              ),
            ),
            SizedBox(
              width: 240,
              child: SwanKpiCard(
                label: 'Tahsil Edilen',
                value: TrFormat.currency(controller.totalCollected),
                deltaLabel: '%${((controller.totalCollected / controller.totalAccrued) * 100).round()} tahsil',
                tone: SwanTone.success,
              ),
            ),
            SizedBox(
              width: 240,
              child: SwanKpiCard(
                label: 'Kalan Borç',
                value: TrFormat.currency(controller.totalOutstanding),
                deltaLabel: '${debtors.length} açık bakiye',
                tone: SwanTone.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SwanSectionHeader(title: 'Açık Bakiyesi Olan Sporcular'),
        const SizedBox(height: 10),
        SwanCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < debtors.length; i++) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SwanAvatar(name: debtors[i].name, size: 34),
                  title: Text(debtors[i].name, style: Theme.of(context).textTheme.titleSmall),
                  subtitle: Text('${debtors[i].teamName} • Ödenen: ${TrFormat.currency(debtors[i].duesPaid)}'),
                  trailing: SwanButton(
                    label: '500 TL Al',
                    compact: true,
                    variant: SwanButtonVariant.secondary,
                    onPressed: () {
                      controller.recordPaymentSimulated(debtors[i].id, 500, 'Havale');
                      showSwanToast(context, '${debtors[i].name} için 500,00 TL tahsilat simüle edildi.');
                    },
                  ),
                ),
                if (i < debtors.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// CONSOLE-16 CSV İçe Aktarma Sihirbazı (Önizleme).
class ConsoleCsvImportWizard extends StatefulWidget {
  const ConsoleCsvImportWizard({super.key});

  @override
  State<ConsoleCsvImportWizard> createState() => _ConsoleCsvImportWizardState();
}

class _ConsoleCsvImportWizardState extends State<ConsoleCsvImportWizard> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('CSV Sporcu İçe Aktarma Sihirbazı', style: Theme.of(context).textTheme.headlineMedium),
        Text('Adım adım dosya doğrulama ve sütun eşleştirme önizlemesi', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        SwanProgressBar(
          value: (_step + 1) / 3,
          label: 'Adım ${_step + 1} / 3',
          trailingLabel: _step == 0
              ? 'Dosya seçimi'
              : _step == 1
                  ? 'Doğrulama önizlemesi'
                  : 'Tamamlandı',
        ),
        const SizedBox(height: 16),
        SwanCard(
          padding: const EdgeInsets.all(20),
          child: _step == 0
              ? Column(
                  children: [
                    Icon(Icons.upload_file_outlined, size: 42, color: c.brandPrimary),
                    const SizedBox(height: 10),
                    Text('ornek_sporcular_aralik_2026.csv', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('20 satır • 5 sütun • UTF-8 Türkçe karakter uyumlu (sentetik örnek)', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    SwanButton(label: 'Doğrulamaya geç', onPressed: () => setState(() => _step = 1)),
                  ],
                )
              : _step == 1
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SwanStatusBadge(label: '18 geçerli • 2 uyarı • 0 hata', tone: SwanTone.success, icon: Icons.verified_outlined),
                        const SizedBox(height: 12),
                        const Text('• Ad Soyad → ad_soyad (otomatik eşleşti)'),
                        const Text('• Takım → takim_adi (otomatik eşleşti)'),
                        const Text('• Veli Telefon → telefon (otomatik eşleşti)'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            SwanButton(label: 'Geri', variant: SwanButtonVariant.secondary, onPressed: () => setState(() => _step = 0)),
                            const SizedBox(width: 10),
                            SwanButton(
                              label: 'İçe aktarmayı simüle et',
                              onPressed: () {
                                setState(() => _step = 2);
                                showSwanToast(context, 'CSV içe aktarma simülasyonu tamamlandı.');
                              },
                            ),
                          ],
                        ),
                      ],
                    )
                  : SwanStateView.success(
                      title: 'Simülasyon tamamlandı',
                      message: '20 sporcu satırı doğrulandı. Gerçek veritabanına yazılmadı.',
                      actionLabel: 'Başlangıç adımına dön',
                      onAction: () => setState(() => _step = 0),
                    ),
        ),
      ],
    );
  }
}
