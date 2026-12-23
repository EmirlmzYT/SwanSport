import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../components/glass/swan_glass.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';
import 'console_finance_screens.dart';
import 'console_ops_screens.dart';
import 'console_roster_screens.dart';
import 'console_wizards.dart';

/// Onaylı B3 + C3 SwanSport Console ekran kimlikleri (CONSOLE-01..CONSOLE-28 — toplam 28 ekran).
const List<({String id, String title, String group, IconData icon})> kConsoleScreens = [
  (id: 'CONSOLE-01', title: 'Giriş', group: 'GENEL', icon: Icons.login_outlined),
  (id: 'CONSOLE-02', title: 'Genel Bakış', group: 'GENEL', icon: Icons.dashboard_outlined),
  (id: 'CONSOLE-03', title: 'Sporcular', group: 'KADRO', icon: Icons.groups_outlined),
  (id: 'CONSOLE-04', title: 'Sporcu Detayı', group: 'KADRO', icon: Icons.badge_outlined),
  (id: 'CONSOLE-05', title: 'Yeni Sporcu', group: 'KADRO', icon: Icons.person_add_outlined),
  (id: 'CONSOLE-06', title: 'Sporcu Düzenle', group: 'KADRO', icon: Icons.edit_outlined),
  (id: 'CONSOLE-07', title: 'CSV İçe Aktar', group: 'KADRO', icon: Icons.upload_file_outlined),
  (id: 'CONSOLE-08', title: 'Takımlar', group: 'KADRO', icon: Icons.shield_outlined),
  (id: 'CONSOLE-09', title: 'Takım Detayı', group: 'KADRO', icon: Icons.sports_outlined),
  (id: 'CONSOLE-10', title: 'Antrenörler', group: 'KADRO', icon: Icons.record_voice_over_outlined),
  (id: 'CONSOLE-11', title: 'Personel & Roller', group: 'YÖNETİM', icon: Icons.admin_panel_settings_outlined),
  (id: 'CONSOLE-12', title: 'Veli Bağlantıları', group: 'KADRO', icon: Icons.family_restroom_outlined),
  (id: 'CONSOLE-13', title: 'Haftalık Program', group: 'OPERASYON', icon: Icons.calendar_month_outlined),
  (id: 'CONSOLE-14', title: 'Antrenman Yönetimi', group: 'OPERASYON', icon: Icons.event_note_outlined),
  (id: 'CONSOLE-15', title: 'Yoklama Matrisi', group: 'OPERASYON', icon: Icons.grid_on_outlined),
  (id: 'CONSOLE-16', title: 'Yoklama Raporları', group: 'OPERASYON', icon: Icons.bar_chart_outlined),
  (id: 'CONSOLE-17', title: 'Finans Paneli', group: 'FİNANS', icon: Icons.payments_outlined),
  (id: 'CONSOLE-18', title: 'Tahsilatlar', group: 'FİNANS', icon: Icons.south_west_outlined),
  (id: 'CONSOLE-19', title: 'Açık Borçlar', group: 'FİNANS', icon: Icons.warning_amber_outlined),
  (id: 'CONSOLE-20', title: 'Toplu Aidat', group: 'FİNANS', icon: Icons.playlist_add_outlined),
  (id: 'CONSOLE-21', title: 'Gelir & Gider', group: 'FİNANS', icon: Icons.swap_vert_outlined),
  (id: 'CONSOLE-22', title: 'İşlem Detayı', group: 'FİNANS', icon: Icons.receipt_long_outlined),
  (id: 'CONSOLE-23', title: 'Finansal Raporlar', group: 'FİNANS', icon: Icons.summarize_outlined),
  (id: 'CONSOLE-24', title: 'Kulüp Kurulumu', group: 'YÖNETİM', icon: Icons.rocket_launch_outlined),
  (id: 'CONSOLE-25', title: 'Kulüp Ayarları', group: 'YÖNETİM', icon: Icons.settings_outlined),
  (id: 'CONSOLE-26', title: 'Duyurular', group: 'İLETİŞİM', icon: Icons.campaign_outlined),
  (id: 'CONSOLE-27', title: 'Bildirimler', group: 'İLETİŞİM', icon: Icons.notifications_outlined),
  (id: 'CONSOLE-28', title: 'Tercihler', group: 'YÖNETİM', icon: Icons.tune_outlined),
];

/// Onaylı B3 Swan Glass masaüstü kabuğu + C3 Athletic veri görselleştirme.
/// Hiçbir genel placeholder içermez; tüm 28 ekran kendi özel bileşenine yönlenir.
class ApprovedConsoleShell extends StatefulWidget {
  const ApprovedConsoleShell({
    super.key,
    required this.state,
    required this.onRecordPayment,
    required this.onSwitchClub,
    this.initialScreenId = 'CONSOLE-02',
    this.initialSelectedAthleteId,
    this.initialSelectedTeamId,
    this.initialSelectedTransactionId,
  });

  final ApprovedViewState state;
  final PaymentOutcome Function(String athleteId, double amount, String method) onRecordPayment;
  final ValueChanged<String> onSwitchClub;
  final String initialScreenId;
  final String? initialSelectedAthleteId;
  final String? initialSelectedTeamId;
  final String? initialSelectedTransactionId;

  @override
  State<ApprovedConsoleShell> createState() => _ApprovedConsoleShellState();
}

class _ApprovedConsoleShellState extends State<ApprovedConsoleShell> {
  late String _screenId = widget.initialScreenId;
  late String? _selectedAthleteId = widget.initialSelectedAthleteId;
  late String? _selectedTeamId = widget.initialSelectedTeamId;
  late String? _selectedTransactionId = widget.initialSelectedTransactionId;
  bool _collapsed = false;
  String _search = '';

  static final List<ApprovedNavDest> _sidebarItems = [
    for (final s in kConsoleScreens.where((e) => const [
          'CONSOLE-02', 'CONSOLE-03', 'CONSOLE-08', 'CONSOLE-10', 'CONSOLE-12',
          'CONSOLE-13', 'CONSOLE-15', 'CONSOLE-16', 'CONSOLE-17', 'CONSOLE-18',
          'CONSOLE-19', 'CONSOLE-21', 'CONSOLE-07', 'CONSOLE-24', 'CONSOLE-25', 'CONSOLE-26',
        ].contains(e.id)))
      ApprovedNavDest(id: s.id, label: s.title, icon: s.icon, selectedIcon: s.icon, group: s.group),
  ];

  void _go(String id) => setState(() => _screenId = id);

  ApprovedAthleteModel? _findAthlete(ApprovedViewState s) {
    if (_selectedAthleteId == null) return null;
    for (final a in s.athletes) {
      if (a.id == _selectedAthleteId) return a;
    }
    return null;
  }

  ApprovedTeamModel? _findTeam(ApprovedViewState s) {
    if (_selectedTeamId == null) return null;
    for (final t in s.teams) {
      if (t.id == _selectedTeamId) return t;
    }
    return null;
  }

  ApprovedTransactionModel? _findTransaction(ApprovedViewState s) {
    if (_selectedTransactionId == null) return null;
    for (final tx in s.transactions) {
      if (tx.id == _selectedTransactionId) return tx;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final current = kConsoleScreens.firstWhere((e) => e.id == _screenId, orElse: () => kConsoleScreens[1]);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    if (_screenId == 'CONSOLE-01') {
      return Scaffold(
        backgroundColor: ApprovedTokens.bg(context),
        body: Center(
          child: SizedBox(
            width: 400,
            child: ApprovedCard(
              radius: ApprovedTokens.rLg,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [ApprovedTokens.logo(size: 36), const SizedBox(width: 10), Text('SwanSport Konsol', style: ApprovedTokens.display(context, size: 19))]),
                  const SizedBox(height: 16),
                  const TextField(decoration: InputDecoration(labelText: 'E-posta')),
                  const SizedBox(height: 10),
                  const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Şifre')),
                  const SizedBox(height: 14),
                  ApprovedButton(label: 'Giriş Yap', expand: true, onPressed: () => _go('CONSOLE-02')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final sidebar = SwanGlassSidebar(
      items: _sidebarItems,
      selectedId: _screenId,
      onSelect: (id) {
        _go(id);
        if (!isWide) Navigator.of(context).maybePop();
      },
      clubName: s.activeClub.name,
      userName: s.userName,
      userRole: s.role.label,
      collapsed: _collapsed,
      onToggleCollapse: () => setState(() => _collapsed = !_collapsed),
      onSwitchClub: () => widget.onSwitchClub(s.activeClub.id == 'swan' ? 'nova' : 'swan'),
    );

    final body = switch (s.dataState) {
      ApprovedDataState.loading => ListView(padding: const EdgeInsets.all(20), children: [for (final h in const [96.0, 220.0, 160.0]) ...[Container(height: h, decoration: BoxDecoration(color: ApprovedTokens.surfaceAlt(context), borderRadius: BorderRadius.circular(ApprovedTokens.rMd))), const SizedBox(height: 14)]]),
      ApprovedDataState.empty => const ApprovedStateView(icon: Icons.inbox_outlined, title: 'Veri yok', message: 'Seçili ekran için kayıt bulunmuyor.'),
      ApprovedDataState.error => const ApprovedStateView(icon: Icons.error_outline, title: 'Hata oluştu', message: 'Lütfen yeniden deneyin.'),
      _ => _buildContent(context, s),
    };

    return Scaffold(
      backgroundColor: ApprovedTokens.bg(context),
      drawer: isWide ? null : Drawer(child: SafeArea(child: sidebar)),
      body: Row(
        children: [
          if (isWide) sidebar,
          Expanded(
            child: Column(
              children: [
                SwanGlassToolbar(
                  title: current.title,
                  clubName: s.activeClub.name,
                  dateLabel: '24 Aralık 2026',
                  notificationCount: s.notifications.where((n) => n.unread).length,
                  onSearch: (v) => setState(() => _search = v.trim()),
                  onNotify: () => _go('CONSOLE-27'),
                  trailing: !isWide ? IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(context).openDrawer()) : null,
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, ApprovedViewState s) {
    return switch (_screenId) {
      'CONSOLE-02' => _executiveDashboard(context, s),
      'CONSOLE-03' => _athletesTable(context, s),
      'CONSOLE-04' => ConsoleAthleteDetailView(
          athlete: _findAthlete(s),
          onEdit: () => _go('CONSOLE-06'),
          onBack: () => _go('CONSOLE-03'),
        ),
      'CONSOLE-05' => ConsoleAthleteFormView(
          isEdit: false,
          teams: s.teams,
          onSave: () => _go('CONSOLE-03'),
          onCancel: () => _go('CONSOLE-03'),
        ),
      'CONSOLE-06' => ConsoleAthleteFormView(
          isEdit: true,
          teams: s.teams,
          athlete: _findAthlete(s),
          onSave: () => _go('CONSOLE-04'),
          onCancel: () => _go('CONSOLE-04'),
        ),
      'CONSOLE-07' => ConsoleCsvImportView(
          athletes: s.athletes,
          onComplete: () => _go('CONSOLE-03'),
        ),
      'CONSOLE-08' => ConsoleTeamsView(
          teams: s.teams,
          onSelectTeam: (id) {
            setState(() {
              _selectedTeamId = id;
              _screenId = 'CONSOLE-09';
            });
          },
        ),
      'CONSOLE-09' => ConsoleTeamDetailView(
          team: _findTeam(s),
          athletes: s.athletes,
          onOpenAthlete: (id) {
            setState(() {
              _selectedAthleteId = id;
              _screenId = 'CONSOLE-04';
            });
          },
        ),
      'CONSOLE-10' => ConsoleCoachesView(teams: s.teams),
      'CONSOLE-11' => const ConsoleStaffRolesView(),
      'CONSOLE-12' => ConsoleParentsView(
          athletes: s.athletes,
          onOpenAthlete: (id) {
            setState(() {
              _selectedAthleteId = id;
              _screenId = 'CONSOLE-04';
            });
          },
        ),
      'CONSOLE-13' => ConsoleScheduleView(sessions: s.sessions),
      'CONSOLE-14' => ConsoleTrainingMgmtView(sessions: s.sessions, onOpenMatrix: () => _go('CONSOLE-15')),
      'CONSOLE-15' => _attendanceMatrix(context, s),
      'CONSOLE-16' => ConsoleAttendanceReportsView(state: s),
      'CONSOLE-17' => _financeDashboard(context, s),
      'CONSOLE-18' => ConsoleCollectionsView(
          transactions: s.transactions,
          onOpenTransaction: (id) {
            setState(() {
              _selectedTransactionId = id;
              _screenId = 'CONSOLE-22';
            });
          },
        ),
      'CONSOLE-19' => _debtorsScreen(context, s),
      'CONSOLE-20' => ConsoleBulkDuesView(athletes: s.athletes),
      'CONSOLE-21' => ConsoleIncomeExpensesView(
          transactions: s.transactions,
          onOpenTransaction: (id) {
            setState(() {
              _selectedTransactionId = id;
              _screenId = 'CONSOLE-22';
            });
          },
        ),
      'CONSOLE-22' => ConsoleTransactionDetailView(
          transaction: _findTransaction(s),
          onBack: () => _go('CONSOLE-18'),
        ),
      'CONSOLE-23' => ConsoleFinancialReportsView(state: s),
      'CONSOLE-24' => ConsoleOnboardingView(onFinish: () => _go('CONSOLE-02')),
      'CONSOLE-25' => ConsoleClubSettingsView(club: s.activeClub),
      'CONSOLE-26' => ConsoleAnnouncementsView(posts: s.posts),
      'CONSOLE-27' => ConsoleNotificationsMgmtView(notifications: s.notifications),
      'CONSOLE-28' => const ConsoleUserPreferencesView(),
      _ => _executiveDashboard(context, s),
    };
  }

  /// Düzeltilmiş Executive Dashboard:
  /// - Katılım (%90 / 18 Var • 2 Yok) ve Tahsilat (%77,5 / 15.500 / 4.500 TL) ayrı.
  /// - Bugünkü oturumlar (24 Aralık) ve Yaklaşan etkinlikler (25-26 Aralık) ayrı.
  Widget _executiveDashboard(BuildContext context, ApprovedViewState s) {
    final collectionPct = s.totalAccrued <= 0 ? 0.0 : s.totalCollected / s.totalAccrued;
    final debtors = s.athletes.where((a) => !a.isPaid).toList();
    final todaySessions = s.sessions.where((e) => e.dateLabel.startsWith('24 Aralık')).toList();
    final upcomingSessions = s.sessions.where((e) => !e.dateLabel.startsWith('24 Aralık')).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        LayoutBuilder(
          builder: (ctx, c) {
            final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 520 ? 2 : 1);
            final kpis = [
              _kpi(ctx, 'Aktif Sporcu', '${s.athletes.length}', '${s.teams.length} takım', Icons.groups_outlined, () => _go('CONSOLE-03')),
              _kpi(ctx, 'Aylık Tahsilat', formatTrLira(s.totalCollected, decimals: false), '%${(collectionPct * 100).toStringAsFixed(1)} • Hedef ${formatTrLira(s.totalAccrued, decimals: false)}', Icons.payments_outlined, () => _go('CONSOLE-17'), color: ApprovedTokens.success(ctx)),
              _kpi(ctx, 'Kalan Borç', formatTrLira(s.totalOutstanding, decimals: false), '${debtors.length} açık bakiye', Icons.warning_amber_outlined, () => _go('CONSOLE-19'), color: ApprovedTokens.danger(ctx)),
              _kpi(ctx, 'Katılım Oranı', '%${s.attendanceRate}', '${s.presentCount} Var • ${s.absentCount} Yok', Icons.fact_check_outlined, () => _go('CONSOLE-15'), color: ApprovedTokens.accent(ctx)),
            ];
            if (cols == 1) return Column(children: [for (final k in kpis) ...[k, const SizedBox(height: 10)]]);
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: cols == 4 ? 2.1 : 2.3,
              children: kpis,
            );
          },
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (ctx, c) {
            final wide = c.maxWidth >= 820;
            final left = ApprovedCard(
              radius: ApprovedTokens.rLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Text('Aylık Tahsilat Eğilimi (TL)', style: ApprovedTokens.body(ctx, weight: FontWeight.w700)), const Spacer(), ApprovedPill(label: '%${(collectionPct * 100).toStringAsFixed(1)} tahsil')]),
                  const SizedBox(height: 12),
                  ApprovedBarChart(values: s.collectionTrend, labels: s.trendLabels, height: 150, formatValue: (v) => '${(v / 1000).toStringAsFixed(1)}b'),
                ],
              ),
            );
            final right = ApprovedCard(
              radius: ApprovedTokens.rLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Text('Katılım Performansı (%)', style: ApprovedTokens.body(ctx, weight: FontWeight.w700)), const Spacer(), ApprovedPill(label: '${s.presentCount} Var • ${s.absentCount} Yok')]),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ApprovedArcGauge(value: s.attendanceRate / 100, centerValue: '%${s.attendanceRate}', centerLabel: 'Katılım', size: 96, color: ApprovedTokens.accent(ctx)),
                      const SizedBox(width: 14),
                      Expanded(child: ApprovedLineChart(values: s.attendanceTrend, labels: s.trendLabels, height: 112)),
                    ],
                  ),
                ],
              ),
            );
            if (!wide) return Column(children: [left, const SizedBox(height: 12), right]);
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 6, child: left), const SizedBox(width: 14), Expanded(flex: 6, child: right)]);
          },
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (ctx, c) {
            final wide = c.maxWidth >= 820;
            final ops = ApprovedCard(
              radius: ApprovedTokens.rLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Text('Bugünkü Oturumlar (24 Aralık)', style: ApprovedTokens.body(ctx, weight: FontWeight.w700)), const Spacer(), TextButton(onPressed: () => _go('CONSOLE-13'), child: const Text('Program'))]),
                  for (final se in todaySessions) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [ApprovedPill(label: se.timeLabel), const SizedBox(width: 10), Expanded(child: Text('${se.title} • ${se.teamName}', overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(ctx, size: 13, weight: FontWeight.w600))), Text(se.field, style: ApprovedTokens.caption(ctx, size: 11))]),
                    ),
                  ],
                  const Divider(height: 16),
                  Text('Yaklaşan Etkinlikler', style: ApprovedTokens.caption(ctx, size: 11.5)),
                  const SizedBox(height: 6),
                  for (final se in upcomingSessions)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [ApprovedPill(label: se.dateLabel), const SizedBox(width: 10), Expanded(child: Text('${se.title} • ${se.teamName}', overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(ctx, size: 12.5))), Text(se.timeLabel, style: ApprovedTokens.caption(ctx, size: 11))]),
                    ),
                ],
              ),
            );
            final txCard = ApprovedCard(
              radius: ApprovedTokens.rLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Text('Son Finansal İşlemler', style: ApprovedTokens.body(ctx, weight: FontWeight.w700)), const Spacer(), TextButton(onPressed: () => _go('CONSOLE-18'), child: const Text('Tahsilatlar'))]),
                  for (final tx in s.transactions.take(4)) ...[
                    InkWell(
                      onTap: () => setState(() {
                        _selectedTransactionId = tx.id;
                        _screenId = 'CONSOLE-22';
                      }),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tx.title, overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(ctx, size: 13, weight: FontWeight.w600)), Text('${tx.party} • ${tx.statusLabel}', style: ApprovedTokens.caption(ctx, size: 10.5))])),
                          Text('${tx.isIncome ? "+" : "-"}${formatTrLira(tx.amount, decimals: false)}', style: ApprovedTokens.display(ctx, size: 13, color: tx.isIncome ? ApprovedTokens.success(ctx) : ApprovedTokens.danger(ctx))),
                        ]),
                      ),
                    ),
                    Divider(color: ApprovedTokens.border(ctx), height: 1),
                  ],
                ],
              ),
            );
            if (!wide) return Column(children: [ops, const SizedBox(height: 12), txCard]);
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: ops), const SizedBox(width: 14), Expanded(child: txCard)]);
          },
        ),
      ],
    );
  }

  Widget _kpi(BuildContext context, String label, String value, String sub, IconData icon, VoidCallback onTap, {Color? color}) {
    return ApprovedCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [Expanded(child: Text(label, style: ApprovedTokens.caption(context, size: 11.5))), Icon(icon, size: 16, color: color ?? ApprovedTokens.accent(context))]),
          const SizedBox(height: 6),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: ApprovedTokens.display(context, size: 22, color: color))),
          const SizedBox(height: 4),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context, size: 10.5)),
        ],
      ),
    );
  }

  Widget _athletesTable(BuildContext context, ApprovedViewState s) {
    final rows = s.athletes.where((a) => _search.isEmpty || a.name.toLowerCase().contains(_search.toLowerCase())).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [
          Text('Sporcu Yönetimi (${rows.length})', style: ApprovedTokens.display(context, size: 18)),
          Wrap(spacing: 8, children: [
            ApprovedButton(label: 'Yeni Sporcu', compact: true, onPressed: () => _go('CONSOLE-05')),
            ApprovedButton(label: 'CSV İçe Aktar', secondary: true, compact: true, onPressed: () => _go('CONSOLE-07')),
          ]),
        ]),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [DataColumn(label: Text('Sporcu')), DataColumn(label: Text('Takım')), DataColumn(label: Text('Katılım')), DataColumn(label: Text('Durum')), DataColumn(label: Text('Kalan')), DataColumn(label: Text('İşlem'))],
              rows: [
                for (final a in rows)
                  DataRow(cells: [
                    DataCell(Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(a.teamName)),
                    DataCell(Text('%${a.attendanceRate}')),
                    DataCell(ApprovedPill(label: a.isPaid ? 'Tam ödeme' : (a.isPartial ? 'Kısmi ödeme' : 'Bekliyor'))),
                    DataCell(Text(formatTrLira(a.outstanding))),
                    DataCell(TextButton(onPressed: () => setState(() { _selectedAthleteId = a.id; _screenId = 'CONSOLE-04'; }), child: const Text('Detay'))),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _attendanceMatrix(BuildContext context, ApprovedViewState s) {
    const dates = ['10 Ara', '12 Ara', '15 Ara', '17 Ara', '19 Ara', '22 Ara', '24 Ara'];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Yoklama Matrisi (${s.presentCount} Var • ${s.absentCount} Yok)', style: ApprovedTokens.display(context, size: 18)),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 156,
                child: Column(children: [
                  Container(height: 40, padding: const EdgeInsets.symmetric(horizontal: 10), alignment: Alignment.centerLeft, color: ApprovedTokens.surfaceAlt(context), child: const Text('Sporcu', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                  for (final a in s.athletes) Container(height: 38, padding: const EdgeInsets.symmetric(horizontal: 10), alignment: Alignment.centerLeft, decoration: BoxDecoration(border: Border(top: BorderSide(color: ApprovedTokens.border(context)))), child: Text(a.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5))),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Column(children: [
                    Row(children: [for (final d in dates) Container(width: 72, height: 40, alignment: Alignment.center, color: ApprovedTokens.surfaceAlt(context), child: Text(d, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)))]),
                    for (var r = 0; r < s.athletes.length; r++)
                      Row(children: [
                        for (var c = 0; c < dates.length; c++)
                          Container(
                            width: 72,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(border: Border(top: BorderSide(color: ApprovedTokens.border(context)))),
                            child: ApprovedPill(
                              label: c == dates.length - 1 ? s.athletes[r].status.label : 'Var',
                              color: (c == dates.length - 1 && s.athletes[r].status == ApprovedAttendanceStatus.absent) ? ApprovedTokens.danger(context) : ApprovedTokens.success(context),
                              bg: ((c == dates.length - 1 && s.athletes[r].status == ApprovedAttendanceStatus.absent) ? ApprovedTokens.danger(context) : ApprovedTokens.success(context)).withValues(alpha: 0.12),
                            ),
                          ),
                      ]),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _financeDashboard(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(width: 240, child: _kpi(context, 'Tahakkuk', formatTrLira(s.totalAccrued), '20 × 1.000 TL', Icons.receipt_outlined, () => _go('CONSOLE-20'))),
              SizedBox(width: 240, child: _kpi(context, 'Tahsilat', formatTrLira(s.totalCollected), 'Aralık 2026', Icons.check_circle_outline, () => _go('CONSOLE-18'), color: ApprovedTokens.success(context))),
              SizedBox(width: 240, child: _kpi(context, 'Kalan Borç', formatTrLira(s.totalOutstanding), 'Açık bakiye', Icons.warning_amber_outlined, () => _go('CONSOLE-19'), color: ApprovedTokens.danger(context))),
            ],
          ),
          const SizedBox(height: 14),
          ApprovedCard(child: ApprovedBarChart(values: s.collectionTrend, labels: s.trendLabels, height: 170, formatValue: (v) => '${(v / 1000).toStringAsFixed(1)}b')),
        ],
      );

  Widget _debtorsScreen(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text('Açık Borçlar', style: ApprovedTokens.display(context, size: 18)),
          const SizedBox(height: 12),
          for (final a in s.athletes.where((e) => !e.isPaid)) ...[
            ApprovedCard(
              child: Row(
                children: [
                  ApprovedAvatar(name: a.name),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('Kalan: ${formatTrLira(a.outstanding)}', style: ApprovedTokens.caption(context))])),
                  ApprovedButton(
                    label: '500 TL Kısmi Al',
                    compact: true,
                    secondary: true,
                    onPressed: () {
                      final res = widget.onRecordPayment(a.id, 500, 'Havale');
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${a.name}: ${res.label} (${formatTrLira(res.paymentAmount)}).')));
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
}
