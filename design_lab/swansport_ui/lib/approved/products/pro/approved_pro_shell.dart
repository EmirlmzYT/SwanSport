import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../components/glass/swan_glass.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// Onaylı B2 + A2 SwanSport Pro ekran kimlikleri (PRO-01..PRO-25 — toplam 25 ekran).
const List<({String id, String title})> kProScreens = [
  (id: 'PRO-01', title: 'Giriş'),
  (id: 'PRO-02', title: 'Antrenör Paneli'),
  (id: 'PRO-03', title: 'Yönetici Paneli'),
  (id: 'PRO-04', title: 'Kulüp ve Takım Seçimi'),
  (id: 'PRO-05', title: 'Yoklama Oturum Seçimi'),
  (id: 'PRO-06', title: 'Canlı Yoklama'),
  (id: 'PRO-07', title: 'Yoklama Geçmişi'),
  (id: 'PRO-08', title: 'Yoklama Raporları'),
  (id: 'PRO-09', title: 'Sporcu Listesi'),
  (id: 'PRO-10', title: 'Sporcu Detayı'),
  (id: 'PRO-11', title: 'Yeni Sporcu'),
  (id: 'PRO-12', title: 'Sporcu Düzenle'),
  (id: 'PRO-13', title: 'Takım Yönetimi'),
  (id: 'PRO-14', title: 'Antrenör Atama'),
  (id: 'PRO-15', title: 'Veli Bağlantıları'),
  (id: 'PRO-16', title: 'Haftalık Takvim'),
  (id: 'PRO-17', title: 'Antrenman Oluştur'),
  (id: 'PRO-18', title: 'Antrenman Düzenle'),
  (id: 'PRO-19', title: 'Finans Özeti'),
  (id: 'PRO-20', title: 'Tahsilat Girişi'),
  (id: 'PRO-21', title: 'Geciken Borçlar'),
  (id: 'PRO-22', title: 'Duyuru Oluştur'),
  (id: 'PRO-23', title: 'Gelen Kutusu'),
  (id: 'PRO-24', title: 'Bildirimler'),
  (id: 'PRO-25', title: 'Profil ve Ayarlar'),
];

/// Onaylı B2 Glass Navigation + A2 Classic Operational Organization.
class ApprovedProShell extends StatefulWidget {
  const ApprovedProShell({
    super.key,
    required this.state,
    required this.onSetAttendance,
    required this.onMarkAllPresent,
    required this.onSaveAttendance,
    required this.onRecordPayment,
    required this.onSelectTeam,
    required this.onSwitchClub,
    this.initialScreenId = 'PRO-02',
    this.initialSelectedAthleteId,
  });

  final ApprovedViewState state;
  final void Function(String athleteId, ApprovedAttendanceStatus status) onSetAttendance;
  final VoidCallback onMarkAllPresent;
  final Future<void> Function() onSaveAttendance;
  final PaymentOutcome Function(String athleteId, double amount, String method) onRecordPayment;
  final ValueChanged<String> onSelectTeam;
  final ValueChanged<String> onSwitchClub;
  final String initialScreenId;
  final String? initialSelectedAthleteId;

  @override
  State<ApprovedProShell> createState() => _ApprovedProShellState();
}

class _ApprovedProShellState extends State<ApprovedProShell> {
  late String _screenId = widget.initialScreenId;
  late String? _selectedAthleteId = widget.initialSelectedAthleteId;
  String _search = '';
  final _amountCtrl = TextEditingController(text: '500');
  String _method = 'Havale';

  ApprovedAthleteModel? _findSelectedAthlete(ApprovedViewState s) {
    if (_selectedAthleteId == null) return null;
    for (final a in s.athletes) {
      if (a.id == _selectedAthleteId) return a;
    }
    return null;
  }

  static const _navItems = [
    ApprovedNavDest(id: 'PRO-02', label: 'Panel', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard),
    ApprovedNavDest(id: 'PRO-06', label: 'Yoklama', icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check),
    ApprovedNavDest(id: 'PRO-09', label: 'Sporcu', icon: Icons.groups_outlined, selectedIcon: Icons.groups),
    ApprovedNavDest(id: 'PRO-19', label: 'Aidat', icon: Icons.payments_outlined, selectedIcon: Icons.payments),
    ApprovedNavDest(id: 'PRO-23', label: 'Gelen', icon: Icons.inbox_outlined, selectedIcon: Icons.inbox),
  ];

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _go(String id) => setState(() => _screenId = id);

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final title = kProScreens.firstWhere((e) => e.id == _screenId, orElse: () => kProScreens[1]).title;
    final isRootTab = _navItems.any((n) => n.id == _screenId);
    final unread = s.notifications.where((n) => n.unread).length;

    Widget body;
    if (s.dataState == ApprovedDataState.loading) {
      body = ListView(padding: const EdgeInsets.fromLTRB(16, 76, 16, 100), children: [for (final h in const [120.0, 90.0, 140.0]) ...[Container(height: h, decoration: BoxDecoration(color: ApprovedTokens.surfaceAlt(context), borderRadius: BorderRadius.circular(ApprovedTokens.rMd))), const SizedBox(height: 12)]]);
    } else if (s.dataState == ApprovedDataState.empty) {
      body = const ApprovedStateView(icon: Icons.inbox_outlined, title: 'Kayıt bulunamadı', message: 'Seçili kulüp veya filtre için veri yok.');
    } else if (s.dataState == ApprovedDataState.error) {
      body = const ApprovedStateView(icon: Icons.error_outline, title: 'Senkronizasyon hatası', message: 'Bağlantı kontrol edilerek tekrar denenebilir.');
    } else {
      body = _buildScreen(context, s);
    }

    return Scaffold(
      backgroundColor: ApprovedTokens.bg(context),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: _screenId == 'PRO-06' ? 62 : 62),
              child: body,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SwanGlassHeader(
              isPro: true,
              title: isRootTab ? s.activeTeam.name : title,
              subtitle: isRootTab ? '${s.activeClub.name} • ${s.dataState == ApprovedDataState.offline ? "Çevrimdışı" : "Canlı"}' : _screenId,
              showBack: !isRootTab,
              onBack: () => _go('PRO-02'),
              notificationCount: unread,
              onNotify: () => _go('PRO-24'),
              trailing: isRootTab
                  ? InkWell(
                      onTap: () => _go('PRO-04'),
                      borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: ApprovedTokens.surface(context),
                          borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
                          border: Border.all(color: ApprovedTokens.border(context)),
                        ),
                        child: Icon(
                          s.dataState == ApprovedDataState.offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
                          size: 16,
                          color: s.dataState == ApprovedDataState.offline ? ApprovedTokens.warning(context) : ApprovedTokens.success(context),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
          if (isRootTab && _screenId != 'PRO-06')
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SwanGlassNavigationBar(
                items: _navItems,
                selectedId: _screenId,
                onSelect: _go,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScreen(BuildContext context, ApprovedViewState s) {
    return switch (_screenId) {
      'PRO-01' => _loginView(context),
      'PRO-03' => _dashboard(context, s, managerMode: true),
      'PRO-04' => _clubTeamPicker(context, s),
      'PRO-05' => _sessionPicker(context, s),
      'PRO-06' => _liveAttendance(context, s),
      'PRO-07' => _attendanceHistory(context, s),
      'PRO-08' => _attendanceReports(context, s),
      'PRO-09' => _athleteList(context, s),
      'PRO-10' => _athleteDetail(context, _findSelectedAthlete(s)),
      'PRO-11' => _athleteForm(context, 'Yeni Sporcu Ekle'),
      'PRO-12' => _athleteForm(context, 'Sporcu Düzenle'),
      'PRO-13' => _teamsView(context, s),
      'PRO-14' => _simpleList(context, 'Antrenör Atama', const ['Selim Ak → U16 Yıldızlar', 'Deniz Kurt → U14 Gençler']),
      'PRO-15' => _simpleList(context, 'Veli Bağlantıları', [for (final a in s.athletes.take(6)) '${a.parentName} • ${a.name} (${a.parentPhone})']),
      'PRO-16' => _calendarView(context, s),
      'PRO-17' => _trainingForm(context, 'Yeni Antrenman'),
      'PRO-18' => _trainingForm(context, 'Antrenman Düzenle'),
      'PRO-19' => _financeView(context, s),
      'PRO-20' => _paymentEntryView(context, s),
      'PRO-21' => _debtorsView(context, s),
      'PRO-22' => _announcementForm(context),
      'PRO-23' => _inboxView(context, s),
      'PRO-24' => _notificationsView(context, s),
      'PRO-25' => _settingsView(context, s),
      _ => _dashboard(context, s, managerMode: s.role.canViewFinance),
    };
  }

  /// A2 içerik düzeni + B2 cam navigasyon/başlık.
  Widget _dashboard(BuildContext context, ApprovedViewState s, {required bool managerMode}) {
    final next = s.sessions.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
      children: [
        ApprovedCard(
          padding: const EdgeInsets.all(16),
          borderColor: ApprovedTokens.borderStrong(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: ApprovedPill(label: managerMode ? 'KULÜP OPERASYONU' : 'CANLI OPERASYON', icon: Icons.fact_check_outlined)),
                  const SizedBox(width: 8),
                  Text(next.timeLabel, style: ApprovedTokens.display(context, size: 17)),
                ],
              ),
              const SizedBox(height: 10),
              Text(next.title, style: ApprovedTokens.display(context, size: 19)),
              const SizedBox(height: 3),
              Text('${next.teamName} • ${next.field} • ${s.athletes.length} sporcu', style: ApprovedTokens.caption(context, size: 12)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ApprovedPill(label: 'Var: ${s.presentCount}', icon: Icons.check_circle, color: ApprovedTokens.success(context), bg: ApprovedTokens.success(context).withValues(alpha: 0.12)),
                  ApprovedPill(label: 'Yok: ${s.absentCount}', icon: Icons.cancel, color: ApprovedTokens.danger(context), bg: ApprovedTokens.danger(context).withValues(alpha: 0.12)),
                ],
              ),
              const SizedBox(height: 14),
              ApprovedButton(label: 'Canlı Yoklamayı Başlat', icon: Icons.play_arrow_rounded, expand: true, onPressed: () => _go('PRO-06')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _tile(context, Icons.groups_outlined, 'Sporcular', '${s.athletes.length} kayıt', () => _go('PRO-09'))),
            const SizedBox(width: 10),
            Expanded(child: _tile(context, Icons.family_restroom_outlined, 'Veliler', '18 bağlı', () => _go('PRO-15'))),
          ],
        ),
        const SizedBox(height: 10),
        if (managerMode && s.role.canViewFinance) ...[
          ApprovedCard(
            onTap: () => _go('PRO-19'),
            child: Row(
              children: [
                Icon(Icons.payments_outlined, color: ApprovedTokens.accent(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aralık Aidat Tahsilatı', style: ApprovedTokens.body(context, size: 13.5, weight: FontWeight.w700)),
                      Text('${formatTrLira(s.totalCollected, decimals: false)} tahsil • ${formatTrLira(s.totalOutstanding, decimals: false)} kalan', style: ApprovedTokens.caption(context, size: 11.5)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(child: _tile(context, Icons.calendar_today_outlined, 'Takvim', '${s.sessions.length} oturum', () => _go('PRO-16'))),
            const SizedBox(width: 10),
            Expanded(child: _tile(context, Icons.campaign_outlined, 'Duyuru', 'Yeni oluştur', () => _go('PRO-22'))),
          ],
        ),
        const SizedBox(height: 16),
        Text('Atanan Takımlar', style: ApprovedTokens.display(context, size: 15.5)),
        const SizedBox(height: 8),
        for (final t in s.teams) ...[
          ApprovedCard(
            onTap: () { widget.onSelectTeam(t.id); _go('PRO-06'); },
            child: Row(
              children: [
                ApprovedAvatar(name: t.name, size: 36),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.name, style: ApprovedTokens.body(context, size: 13.5, weight: FontWeight.w700)), Text('${t.branch} • ${t.schedule}', style: ApprovedTokens.caption(context, size: 11))])),
                ApprovedPill(label: '%${t.attendanceRate}'),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 10),
        Text('Bekleyen Görevler & Hatırlatmalar', style: ApprovedTokens.display(context, size: 15.5)),
        const SizedBox(height: 8),
        ApprovedCard(
          onTap: () => _go('PRO-06'),
          child: Row(
            children: [
              Icon(Icons.pending_actions_outlined, color: ApprovedTokens.warning(context)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Yoklama onayı bekliyor', style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700)), Text('${s.activeTeam.name} • ${s.presentCount} Var • ${s.absentCount} Yok', style: ApprovedTokens.caption(context, size: 11))])),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final p in s.posts.take(1))
          ApprovedCard(
            onTap: () => _go('PRO-24'),
            child: Row(
              children: [
                Icon(Icons.campaign_outlined, color: ApprovedTokens.accent(context)),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.title, style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700)), Text(p.timeLabel, style: ApprovedTokens.caption(context, size: 11))])),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return ApprovedCard(
      onTap: onTap,
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: ApprovedTokens.tealTint(context), borderRadius: BorderRadius.circular(ApprovedTokens.rSm)), child: Icon(icon, size: 18, color: ApprovedTokens.tealInk(context))),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700)), Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context, size: 11))])),
        ],
      ),
    );
  }

  /// Açık hava okunaklılığı için opak, yüksek kontrastlı Canlı Yoklama (PRO-06).
  Widget _liveAttendance(BuildContext context, ApprovedViewState s) {
    final filtered = s.athletes.where((a) => _search.isEmpty || a.name.toLowerCase().contains(_search.toLowerCase())).toList();
    return Column(
      children: [
        Container(
          color: ApprovedTokens.surface(context),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ApprovedPill(label: 'Var: ${s.presentCount}', icon: Icons.check_circle, color: ApprovedTokens.success(context), bg: ApprovedTokens.success(context).withValues(alpha: 0.12)),
                  ApprovedPill(label: 'Yok: ${s.absentCount}', icon: Icons.cancel, color: ApprovedTokens.danger(context), bg: ApprovedTokens.danger(context).withValues(alpha: 0.12)),
                  ApprovedPill(label: 'İzinli: ${s.excusedCount}', icon: Icons.event_busy, color: ApprovedTokens.info(context), bg: ApprovedTokens.info(context).withValues(alpha: 0.12)),
                  ApprovedPill(label: 'Geç: ${s.lateCount}', icon: Icons.schedule, color: ApprovedTokens.warning(context), bg: ApprovedTokens.warning(context).withValues(alpha: 0.12)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v.trim()),
                      decoration: const InputDecoration(hintText: 'Sporcu ara...', prefixIcon: Icon(Icons.search, size: 18)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ApprovedButton(label: 'Tümü Var', secondary: true, compact: true, onPressed: widget.onMarkAllPresent),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final a = filtered[i];
              return ApprovedCard(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ApprovedAvatar(name: a.name, size: 32),
                        const SizedBox(width: 9),
                        Expanded(child: Text('${a.name}  #${a.jersey}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.body(ctx, size: 13.5, weight: FontWeight.w700))),
                        ApprovedPill(label: a.status.label, icon: a.status.icon),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final st in ApprovedAttendanceStatus.values)
                          InkWell(
                            borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                            onTap: () => widget.onSetAttendance(a.id, st),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 38, minWidth: 66),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: a.status == st
                                    ? (st == ApprovedAttendanceStatus.present
                                        ? ApprovedTokens.ink(ctx)
                                        : st == ApprovedAttendanceStatus.absent
                                            ? ApprovedTokens.danger(ctx)
                                            : st == ApprovedAttendanceStatus.excused
                                                ? ApprovedTokens.info(ctx)
                                                : ApprovedTokens.warning(ctx))
                                    : ApprovedTokens.surfaceAlt(ctx),
                                borderRadius: BorderRadius.circular(ApprovedTokens.rSm),
                                border: Border.all(color: ApprovedTokens.border(ctx)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(st.icon, size: 14, color: a.status == st ? (st == ApprovedAttendanceStatus.present ? ApprovedTokens.surface(ctx) : Colors.white) : ApprovedTokens.inkMuted(ctx)),
                                  const SizedBox(width: 4),
                                  Text(
                                    st.label,
                                    style: ApprovedTokens.caption(
                                      ctx,
                                      size: 11.5,
                                      color: a.status == st ? (st == ApprovedAttendanceStatus.present ? ApprovedTokens.surface(ctx) : Colors.white) : ApprovedTokens.ink(ctx),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: ApprovedTokens.surface(context), border: Border(top: BorderSide(color: ApprovedTokens.border(context)))),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.pendingAttendanceChanges > 0 ? '${s.pendingAttendanceChanges} değişiklik' : 'Güncel', style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700)),
                      Text(s.dataState == ApprovedDataState.offline ? 'Çevrimdışı yerel' : 'Simülasyon kaydı', style: ApprovedTokens.caption(context, size: 11)),
                    ],
                  ),
                ),
                Flexible(
                  child: ApprovedButton(
                    label: s.dataState == ApprovedDataState.offline ? 'Yerelde tut' : 'Kaydet',
                    compact: true,
                    onPressed: () async {
                      await widget.onSaveAttendance();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Yoklama simülasyonu kaydedildi.')));
                      }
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

  /// Etkileşimli tutar girişli ve düzeltilmiş kısmi ödeme sınıflandırmalı Tahsilat Girişi (PRO-20).
  Widget _paymentEntryView(BuildContext context, ApprovedViewState s) {
    final debtor = s.athletes.firstWhere((a) => !a.isPaid, orElse: () => s.athletes.first);
    final typed = double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;
    final preview = PaymentOutcome.compute(debtor.outstanding, typed);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ApprovedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(debtor.name, style: ApprovedTokens.display(context, size: 17)),
              Text('Önceki borç: ${formatTrLira(debtor.outstanding)}', style: ApprovedTokens.caption(context)),
              const SizedBox(height: 12),
              TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Ödeme tutarı (TL)'),
              ),
              const SizedBox(height: 10),
              SwanGlassSegmentedControl<String>(
                selected: _method,
                onChanged: (v) => setState(() => _method = v),
                items: const [(value: 'Nakit', label: 'Nakit'), (value: 'Havale', label: 'Havale'), (value: 'Kart', label: 'Kart')],
              ),
              const SizedBox(height: 12),
              ApprovedPill(
                label: 'Sınıflandırma: ${preview.label} • Kalan: ${formatTrLira(preview.remainingAfter)}',
                icon: preview.classification == PaymentClassification.full ? Icons.check_circle : Icons.info_outline,
              ),
              const SizedBox(height: 14),
              ApprovedButton(
                label: 'Tahsilatı Kaydet (Simülasyon)',
                expand: true,
                onPressed: () {
                  final res = widget.onRecordPayment(debtor.id, typed, _method);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${res.label}: ${formatTrLira(res.paymentAmount)} alındı, kalan ${formatTrLira(res.remainingAfter)}.')),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _financeView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
        children: [
          ApprovedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aralık 2026 Özeti', style: ApprovedTokens.body(context, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Tahsilat: ${formatTrLira(s.totalCollected)}', style: ApprovedTokens.display(context, size: 20, color: ApprovedTokens.success(context))),
                Text('Kalan Borç: ${formatTrLira(s.totalOutstanding)}', style: ApprovedTokens.body(context, size: 14, color: ApprovedTokens.danger(context))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: ApprovedButton(label: 'Tahsilat Gir', compact: true, onPressed: () => _go('PRO-20'))),
                    const SizedBox(width: 8),
                    Expanded(child: ApprovedButton(label: 'Borçlular', secondary: true, compact: true, onPressed: () => _go('PRO-21'))),
                  ],
                ),
              ],
            ),
          ),
        ],
      );

  Widget _debtorsView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final a in s.athletes.where((e) => !e.isPaid)) ...[ApprovedCard(onTap: () => _go('PRO-20'), child: Row(children: [ApprovedAvatar(name: a.name), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text(a.teamName, style: ApprovedTokens.caption(context))])), ApprovedPill(label: formatTrLira(a.outstanding, decimals: false), color: ApprovedTokens.danger(context), bg: ApprovedTokens.danger(context).withValues(alpha: 0.12))])), const SizedBox(height: 8)]],
      );

  Widget _athleteList(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
        children: [
          ApprovedButton(label: 'Yeni Sporcu Ekle', icon: Icons.person_add_outlined, expand: true, compact: true, onPressed: () => _go('PRO-11')),
          const SizedBox(height: 10),
          for (final a in s.athletes) ...[
            ApprovedCard(onTap: () => setState(() { _selectedAthleteId = a.id; _screenId = 'PRO-10'; }), child: Row(children: [ApprovedAvatar(name: a.name), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('#${a.jersey} • ${a.position} • ${a.teamName}', style: ApprovedTokens.caption(context))])), ApprovedPill(label: a.isPaid ? 'Ödendi' : (a.isPartial ? 'Kısmi' : 'Borçlu'))])),
            const SizedBox(height: 8),
          ],
        ],
      );

  Widget _athleteDetail(BuildContext context, ApprovedAthleteModel? a) {
    if (a == null) {
      return ApprovedStateView(
        icon: Icons.person_search_outlined,
        title: 'Sporcu seçilmedi',
        message: 'Detaylarını görmek için sporcu listesinden bir kayıt seçin.',
        actionLabel: 'Sporculara dön',
        onAction: () => _go('PRO-09'),
      );
    }
    return ListView(padding: const EdgeInsets.all(16), children: [ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, style: ApprovedTokens.display(context, size: 19)), Text('${a.id} • ${a.teamName} • ${a.position} • #${a.jersey}', style: ApprovedTokens.caption(context)), const SizedBox(height: 8), Text('Veli: ${a.parentName} (${a.parentPhone})'), Text('Katılım: %${a.attendanceRate} • Kalan aidat: ${formatTrLira(a.outstanding)}'), const SizedBox(height: 12), ApprovedButton(label: 'Düzenle', compact: true, onPressed: () => _go('PRO-12'))]))]);
  }
  Widget _athleteForm(BuildContext context, String title) => ListView(padding: const EdgeInsets.all(16), children: [Text(title, style: ApprovedTokens.display(context, size: 18)), const SizedBox(height: 12), const TextField(decoration: InputDecoration(labelText: 'Ad Soyad')), const SizedBox(height: 10), const TextField(decoration: InputDecoration(labelText: 'Takım')), const SizedBox(height: 14), ApprovedButton(label: 'Kaydet (Simülasyon)', expand: true, onPressed: () => _go('PRO-09'))]);
  Widget _loginView(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [Center(child: ApprovedTokens.logo(size: 52)), const SizedBox(height: 14), ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('SwanSport Pro Giriş', style: ApprovedTokens.display(context, size: 19)), const SizedBox(height: 12), const TextField(decoration: InputDecoration(labelText: 'E-posta')), const SizedBox(height: 10), const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Şifre')), const SizedBox(height: 14), ApprovedButton(label: 'Giriş Yap', expand: true, onPressed: () => _go('PRO-02'))]))]);
  Widget _clubTeamPicker(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [Text('Kulüpler', style: ApprovedTokens.display(context, size: 15)), const SizedBox(height: 8), for (final c in s.clubs) ...[ApprovedCard(onTap: () { widget.onSwitchClub(c.id); _go('PRO-02'); }, child: Row(children: [Expanded(child: Text(c.name, style: ApprovedTokens.body(context, weight: FontWeight.w700))), if (c.id == s.activeClub.id) const ApprovedPill(label: 'Aktif')])), const SizedBox(height: 8)], const SizedBox(height: 10), Text('Takımlar', style: ApprovedTokens.display(context, size: 15)), const SizedBox(height: 8), for (final t in s.teams) ...[ApprovedCard(onTap: () { widget.onSelectTeam(t.id); _go('PRO-02'); }, child: Row(children: [Expanded(child: Text(t.name, style: ApprovedTokens.body(context, weight: FontWeight.w700))), Text('${t.athleteCount} sporcu', style: ApprovedTokens.caption(context))])), const SizedBox(height: 8)]]);
  Widget _sessionPicker(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [for (final se in s.sessions) ...[ApprovedCard(onTap: () => _go('PRO-06'), child: Row(children: [Expanded(child: Text('${se.dateLabel} • ${se.title}', style: ApprovedTokens.body(context, weight: FontWeight.w700))), const ApprovedPill(label: 'Seç')])), const SizedBox(height: 8)]]);
  Widget _attendanceHistory(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [for (final se in s.sessions) ...[ApprovedCard(child: Text('${se.dateLabel} — ${se.title} (%${s.attendanceRate})')), const SizedBox(height: 8)]]);
  Widget _attendanceReports(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Katılım Eğilimi', style: ApprovedTokens.body(context, weight: FontWeight.w700)), const SizedBox(height: 10), ApprovedBarChart(values: s.attendanceTrend, labels: s.trendLabels, formatValue: (v) => '%${v.round()}')]))]);
  Widget _teamsView(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [for (final t in s.teams) ...[ApprovedCard(child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.name, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('${t.branch} • ${t.coachName}', style: ApprovedTokens.caption(context))])), ApprovedPill(label: '%${t.attendanceRate}')])), const SizedBox(height: 8)]]);
  Widget _simpleList(BuildContext context, String heading, List<String> rows) => ListView(padding: const EdgeInsets.all(16), children: [Text(heading, style: ApprovedTokens.display(context, size: 17)), const SizedBox(height: 10), for (final r in rows) ...[ApprovedCard(child: Text(r)), const SizedBox(height: 8)]]);
  Widget _calendarView(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [ApprovedButton(label: 'Antrenman Oluştur', compact: true, expand: true, onPressed: () => _go('PRO-17')), const SizedBox(height: 10), for (final se in s.sessions) ...[ApprovedCard(onTap: () => _go('PRO-18'), child: Text('${se.dateLabel} ${se.timeLabel} — ${se.title}')), const SizedBox(height: 8)]]);
  Widget _trainingForm(BuildContext context, String heading) => ListView(padding: const EdgeInsets.all(16), children: [Text(heading, style: ApprovedTokens.display(context, size: 17)), const SizedBox(height: 10), const TextField(decoration: InputDecoration(labelText: 'Antrenman adı')), const SizedBox(height: 10), const TextField(decoration: InputDecoration(labelText: 'Saha / Salon')), const SizedBox(height: 12), ApprovedButton(label: 'Kaydet (Simülasyon)', expand: true, onPressed: () => _go('PRO-16'))]);
  Widget _announcementForm(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [const TextField(decoration: InputDecoration(labelText: 'Duyuru başlığı')), const SizedBox(height: 10), const TextField(maxLines: 3, decoration: InputDecoration(labelText: 'Mesaj')), const SizedBox(height: 12), ApprovedButton(label: 'Yayınla (Simülasyon)', expand: true, onPressed: () => _go('PRO-02'))]);
  Widget _inboxView(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 98), children: [for (final m in s.messages) ...[ApprovedCard(child: Row(children: [ApprovedAvatar(name: m.sender), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.sender, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text(m.preview, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context))])), Text(m.timeLabel, style: ApprovedTokens.caption(context, size: 10.5))])), const SizedBox(height: 8)]]);
  Widget _notificationsView(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [for (final n in s.notifications) ...[ApprovedCard(child: Text('${n.title} — ${n.body}')), const SizedBox(height: 8)]]);
  Widget _settingsView(BuildContext context, ApprovedViewState s) => ListView(padding: const EdgeInsets.all(16), children: [ApprovedCard(child: Text('${s.userName} • ${s.role.label} • ${s.activeClub.name}'))]);
}
