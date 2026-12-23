import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../components/glass/swan_glass.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// Onaylı B1 SwanSport App ekran kimlikleri (APP-01..APP-23 — toplam 23 ekran).
const List<({String id, String title})> kAppScreens = [
  (id: 'APP-01', title: 'Giriş'),
  (id: 'APP-02', title: 'Kayıt'),
  (id: 'APP-03', title: 'Şifre Kurtarma'),
  (id: 'APP-04', title: 'Misafir Keşif'),
  (id: 'APP-05', title: 'Ana Sayfa'),
  (id: 'APP-06', title: 'Sosyal Akış'),
  (id: 'APP-07', title: 'Gönderi Detayı'),
  (id: 'APP-08', title: 'Gönderi Oluştur'),
  (id: 'APP-09', title: 'Sporcu Paneli'),
  (id: 'APP-10', title: 'Veli Paneli'),
  (id: 'APP-11', title: 'Çocuk Seçimi'),
  (id: 'APP-12', title: 'Sporcu Profili'),
  (id: 'APP-13', title: 'Kulüp Profili'),
  (id: 'APP-14', title: 'Antrenman Takvimi'),
  (id: 'APP-15', title: 'Antrenman Detayı'),
  (id: 'APP-16', title: 'Yoklama Geçmişi'),
  (id: 'APP-17', title: 'Finans Özeti'),
  (id: 'APP-18', title: 'Ödeme Geçmişi'),
  (id: 'APP-19', title: 'Bildirimler'),
  (id: 'APP-20', title: 'Mesajlar'),
  (id: 'APP-21', title: 'Sohbet'),
  (id: 'APP-22', title: 'Ayarlar'),
  (id: 'APP-23', title: 'Profil Düzenleme'),
];

/// Onaylı B1 Swan Glass — SwanSport App kabuğu (DemoController bağımlılığı yok).
class ApprovedAppShell extends StatefulWidget {
  const ApprovedAppShell({
    super.key,
    required this.state,
    required this.onToggleLike,
    required this.onSelectChild,
    required this.onSwitchClub,
    this.initialScreenId = 'APP-05',
  });

  final ApprovedViewState state;
  final ValueChanged<String> onToggleLike;
  final ValueChanged<String> onSelectChild;
  final ValueChanged<String> onSwitchClub;
  final String initialScreenId;

  @override
  State<ApprovedAppShell> createState() => _ApprovedAppShellState();
}

class _ApprovedAppShellState extends State<ApprovedAppShell> {
  late String _screenId = widget.initialScreenId;

  static const _navItems = [
    ApprovedNavDest(id: 'APP-05', label: 'Ana Sayfa', icon: Icons.home_outlined, selectedIcon: Icons.home),
    ApprovedNavDest(id: 'APP-06', label: 'Akış', icon: Icons.dynamic_feed_outlined, selectedIcon: Icons.dynamic_feed),
    ApprovedNavDest(id: 'APP-14', label: 'Takvim', icon: Icons.calendar_month_outlined, selectedIcon: Icons.calendar_month),
    ApprovedNavDest(id: 'APP-12', label: 'Profil', icon: Icons.person_outline, selectedIcon: Icons.person),
  ];

  void _go(String id) => setState(() => _screenId = id);

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final title = kAppScreens.firstWhere((e) => e.id == _screenId, orElse: () => kAppScreens[4]).title;
    final isRootTab = _navItems.any((n) => n.id == _screenId);
    final unread = s.notifications.where((n) => n.unread).length;

    Widget content;
    if (s.dataState == ApprovedDataState.loading) {
      content = ListView(
        padding: const EdgeInsets.fromLTRB(16, 76, 16, 100),
        children: [
          for (final h in const [130.0, 90.0, 150.0]) ...[
            Container(height: h, decoration: BoxDecoration(color: ApprovedTokens.surfaceAlt(context), borderRadius: BorderRadius.circular(ApprovedTokens.rLg))),
            const SizedBox(height: 12),
          ],
        ],
      );
    } else if (s.dataState == ApprovedDataState.empty) {
      content = const ApprovedStateView(icon: Icons.inbox_outlined, title: 'Henüz içerik yok', message: 'Bu görünümde gösterilecek örnek kayıt bulunmuyor.');
    } else if (s.dataState == ApprovedDataState.error) {
      content = const ApprovedStateView(icon: Icons.error_outline, title: 'Bağlantı hatası', message: 'Veriler yüklenemedi. Lütfen tekrar deneyin.');
    } else {
      content = _buildScreen(context, s);
    }

    return Scaffold(
      backgroundColor: ApprovedTokens.bg(context),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(top: 62),
              child: content,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SwanGlassHeader(
              title: isRootTab ? s.activeClub.name : title,
              subtitle: isRootTab ? '${s.role.label} • ${s.activeClub.branch}' : _screenId,
              showBack: !isRootTab,
              onBack: () => _go('APP-05'),
              notificationCount: unread,
              onNotify: () => _go('APP-19'),
            ),
          ),
          if (isRootTab)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SwanGlassNavigationBar(
                items: _navItems,
                selectedId: _screenId,
                onSelect: _go,
                showCreateButton: true,
                onCreate: () => _go('APP-08'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScreen(BuildContext context, ApprovedViewState s) {
    return switch (_screenId) {
      'APP-01' => _authForm(context, 'Tekrar hoş geldiniz', 'Giriş Yap', () => _go('APP-05'), showLinks: true),
      'APP-02' => _authForm(context, 'Yeni hesap oluştur', 'Kaydı Tamamla', () => _go('APP-05')),
      'APP-03' => _authForm(context, 'Şifre Kurtarma', 'Bağlantı Gönder', () => _go('APP-01')),
      'APP-04' => _guestView(context, s),
      'APP-06' => _feedView(context, s),
      'APP-07' => _postDetail(context, s.posts.first),
      'APP-08' => _createPost(context),
      'APP-09' => _homeView(context, s, forceParent: false),
      'APP-10' => _homeView(context, s, forceParent: true),
      'APP-11' => _childPicker(context, s),
      'APP-12' => _profileView(context, s),
      'APP-13' => _clubView(context, s),
      'APP-14' => _calendarView(context, s),
      'APP-15' => _sessionDetail(context, s.sessions.first),
      'APP-16' => _attendanceHistory(context, s),
      'APP-17' => _financeView(context, s, showOnlyHistory: false),
      'APP-18' => _financeView(context, s, showOnlyHistory: true),
      'APP-19' => _notificationsView(context, s),
      'APP-20' => _messagesView(context, s),
      'APP-21' => _conversationView(context, s),
      'APP-22' => _settingsView(context),
      'APP-23' => _editProfileView(context, s),
      _ => _homeView(context, s, forceParent: s.role == ApprovedRole.parent),
    };
  }

  Widget _homeView(BuildContext context, ApprovedViewState s, {required bool forceParent}) {
    final child = s.activeChild;
    final next = s.sessions.first;
    final dark = ApprovedTokens.isDark(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
      children: [
        if (forceParent) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in s.athletes.take(3)) ...[
                  ChoiceChip(
                    avatar: ApprovedAvatar(name: c.name, size: 22),
                    label: Text(c.name.split(' ').first),
                    selected: c.id == child.id,
                    onSelected: (_) => widget.onSelectChild(c.id),
                    showCheckmark: false,
                  ),
                  const SizedBox(width: 8),
                ],
                ActionChip(label: const Text('Tümü'), onPressed: () => _go('APP-11')),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ApprovedTokens.rLg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [const Color(0xFF143A40), const Color(0xFF162436)]
                  : [const Color(0xFFE7F6F5), const Color(0xFFFFFFFF)],
            ),
            border: Border.all(
              color: dark ? ApprovedTokens.darkAccent.withValues(alpha: 0.28) : ApprovedTokens.primary.withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ApprovedPill(label: next.teamName, icon: Icons.verified_outlined),
                  const Spacer(),
                  Text(next.timeLabel, style: ApprovedTokens.display(context, size: 18)),
                ],
              ),
              const SizedBox(height: 10),
              Text(next.title, style: ApprovedTokens.display(context, size: 20)),
              const SizedBox(height: 4),
              Text('${next.field} • ${next.dateLabel}', style: ApprovedTokens.caption(context, size: 12, weight: FontWeight.w500)),
              const SizedBox(height: 14),
              Row(
                children: [
                  ApprovedAvatar(name: child.name, size: 30),
                  const SizedBox(width: 8),
                  Expanded(child: Text('${s.presentCount}/${s.athletes.length} sporcu hazır', style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w600))),
                  ApprovedButton(label: 'Detay', compact: true, onPressed: () => _go('APP-15')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _capChip(context, Icons.fact_check_outlined, 'Katılım', '%${s.attendanceRate}', () => _go('APP-16')),
              const SizedBox(width: 8),
              _capChip(context, Icons.account_balance_wallet_outlined, 'Aidat', formatTrLira(child.outstanding, decimals: false), () => _go('APP-17')),
              const SizedBox(width: 8),
              _capChip(context, Icons.chat_bubble_outline, 'Mesajlar', '${s.messages.where((m) => m.unread).length}', () => _go('APP-20')),
              const SizedBox(width: 8),
              _capChip(context, Icons.shield_outlined, 'Kulüp', s.activeClub.name, () => _go('APP-13')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text('Öne Çıkan Akış', style: ApprovedTokens.display(context, size: 16.5)),
            const Spacer(),
            TextButton(onPressed: () => _go('APP-06'), child: const Text('Tümü')),
          ],
        ),
        for (final post in s.posts.take(2)) ...[
          _postCard(context, post),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _capChip(BuildContext context, IconData icon, String label, String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: ApprovedTokens.surface(context),
          borderRadius: BorderRadius.circular(ApprovedTokens.rPill),
          border: Border.all(color: ApprovedTokens.border(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: ApprovedTokens.accent(context)),
            const SizedBox(width: 6),
            Text('$label ', style: ApprovedTokens.caption(context, size: 11.5)),
            Text(value, style: ApprovedTokens.body(context, size: 12.5, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _postCard(BuildContext context, ApprovedPostModel post) {
    return ApprovedCard(
      radius: ApprovedTokens.rLg,
      onTap: () => _go('APP-07'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ApprovedTokens.logo(size: 24),
              const SizedBox(width: 8),
              Expanded(child: Text(post.author, style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700))),
              Text(post.timeLabel, style: ApprovedTokens.caption(context, size: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(post.title, style: ApprovedTokens.body(context, size: 14.5, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(post.body, style: ApprovedTokens.caption(context, size: 12.5, weight: FontWeight.w400)),
          const SizedBox(height: 10),
          Row(
            children: [
              InkWell(
                onTap: () => widget.onToggleLike(post.id),
                child: Row(
                  children: [
                    Icon(post.liked ? Icons.favorite : Icons.favorite_border, size: 16, color: post.liked ? ApprovedTokens.danger(context) : ApprovedTokens.inkMuted(context)),
                    const SizedBox(width: 4),
                    Text('${post.likes}', style: ApprovedTokens.caption(context, size: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Icon(Icons.chat_bubble_outline, size: 15, color: ApprovedTokens.inkMuted(context)),
              const SizedBox(width: 4),
              Text('${post.comments}', style: ApprovedTokens.caption(context, size: 12)),
              const Spacer(),
              ApprovedPill(label: post.tag),
            ],
          ),
        ],
      ),
    );
  }

  Widget _feedView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
        children: [for (final p in s.posts) ...[_postCard(context, p), const SizedBox(height: 10)]],
      );

  Widget _postDetail(BuildContext context, ApprovedPostModel post) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _postCard(context, post),
          const SizedBox(height: 14),
          Text('Yorumlar (${post.comments})', style: ApprovedTokens.display(context, size: 15)),
          const SizedBox(height: 8),
          const ApprovedCard(child: Text('Veli Demir: Çok verimli bir program olmuş, teşekkürler.')),
          const SizedBox(height: 8),
          const TextField(decoration: InputDecoration(hintText: 'Yorum yaz (simülasyon)...')),
        ],
      );

  Widget _createPost(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TextField(decoration: InputDecoration(labelText: 'Başlık')),
          const SizedBox(height: 12),
          const TextField(maxLines: 4, decoration: InputDecoration(labelText: 'İçerik')),
          const SizedBox(height: 14),
          ApprovedButton(label: 'Paylaş (Simülasyon)', expand: true, onPressed: () => _go('APP-06')),
        ],
      );

  Widget _authForm(BuildContext context, String heading, String cta, VoidCallback onDone, {bool showLinks = false}) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: ApprovedTokens.logo(size: 52)),
          const SizedBox(height: 14),
          ApprovedCard(
            radius: ApprovedTokens.rLg,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(heading, style: ApprovedTokens.display(context, size: 20)),
                const SizedBox(height: 14),
                const TextField(decoration: InputDecoration(labelText: 'E-posta')),
                const SizedBox(height: 10),
                const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Şifre')),
                const SizedBox(height: 14),
                ApprovedButton(label: cta, expand: true, onPressed: onDone),
                if (showLinks) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      TextButton(onPressed: () => _go('APP-03'), child: const Text('Şifremi unuttum')),
                      TextButton(onPressed: () => _go('APP-02'), child: const Text('Kayıt Ol')),
                    ],
                  ),
                  TextButton(onPressed: () => _go('APP-04'), child: const Text('Misafir Olarak Keşfet')),
                ],
              ],
            ),
          ),
        ],
      );

  Widget _guestView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final c in s.clubs) ...[
            ApprovedCard(
              onTap: () { widget.onSwitchClub(c.id); _go('APP-05'); },
              child: Row(
                children: [
                  ApprovedAvatar(name: c.name, size: 42),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(c.name, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('${c.branch} • ${c.city}', style: ApprovedTokens.caption(context))])),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      );

  Widget _childPicker(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final a in s.athletes.take(5)) ...[
            ApprovedCard(
              onTap: () { widget.onSelectChild(a.id); _go('APP-10'); },
              child: Row(
                children: [
                  ApprovedAvatar(name: a.name),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text(a.teamName, style: ApprovedTokens.caption(context))])),
                  if (a.id == s.selectedChildId) const ApprovedPill(label: 'Seçili'),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );

  Widget _profileView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
        children: [
          ApprovedCard(
            radius: ApprovedTokens.rLg,
            child: Row(
              children: [
                ApprovedAvatar(name: s.userName, size: 52),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.userName, style: ApprovedTokens.display(context, size: 17)), Text('${s.role.label} • ${s.activeClub.name}', style: ApprovedTokens.caption(context))])),
                IconButton(onPressed: () => _go('APP-23'), icon: const Icon(Icons.edit_outlined)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final link in const [
            ('APP-16', 'Yoklama Geçmişi', Icons.fact_check_outlined),
            ('APP-17', 'Finans & Aidat Özeti', Icons.account_balance_wallet_outlined),
            ('APP-18', 'Ödeme Geçmişi', Icons.receipt_long_outlined),
            ('APP-20', 'Mesajlar', Icons.chat_bubble_outline),
            ('APP-13', 'Kulüp Profili', Icons.shield_outlined),
            ('APP-22', 'Ayarlar', Icons.settings_outlined),
          ]) ...[
            ApprovedCard(
              onTap: () => _go(link.$1),
              child: Row(children: [Icon(link.$3, size: 20, color: ApprovedTokens.accent(context)), const SizedBox(width: 12), Expanded(child: Text(link.$2, style: ApprovedTokens.body(context, weight: FontWeight.w600))), const Icon(Icons.chevron_right)]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );

  Widget _clubView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ApprovedCard(
            radius: ApprovedTokens.rLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [ApprovedTokens.logo(size: 40), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.activeClub.name, style: ApprovedTokens.display(context, size: 18)), Text('${s.activeClub.facility} • ${s.activeClub.city}', style: ApprovedTokens.caption(context))]))]),
                const SizedBox(height: 12),
                Text('Branşlar: ${s.activeClub.branch} • Kuruluş: ${s.activeClub.foundedYear}', style: ApprovedTokens.body(context, size: 13)),
              ],
            ),
          ),
        ],
      );

  Widget _calendarView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 98),
        children: [
          for (final se in s.sessions) ...[
            ApprovedCard(
              onTap: () => _go('APP-15'),
              child: Row(
                children: [
                  Container(width: 56, padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: ApprovedTokens.tealTint(context), borderRadius: BorderRadius.circular(ApprovedTokens.rSm)), alignment: Alignment.center, child: Text(se.timeLabel, style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700, color: ApprovedTokens.tealInk(context)))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(se.title, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('${se.teamName} • ${se.dateLabel}', style: ApprovedTokens.caption(context))])),
                  ApprovedPill(label: se.isMatch ? 'Maç' : 'Antrenman'),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );

  Widget _sessionDetail(BuildContext context, ApprovedSessionModel se) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ApprovedCard(
            radius: ApprovedTokens.rLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApprovedPill(label: se.isMatch ? 'MAÇ' : 'ANTRENMAN'),
                const SizedBox(height: 10),
                Text(se.title, style: ApprovedTokens.display(context, size: 20)),
                const SizedBox(height: 6),
                Text('${se.dateLabel} • ${se.timeLabel} • ${se.field}', style: ApprovedTokens.body(context, size: 13.5)),
                const SizedBox(height: 4),
                Text('Antrenör: ${se.coachName} • Takım: ${se.teamName}', style: ApprovedTokens.caption(context)),
                const SizedBox(height: 14),
                ApprovedButton(label: 'Katılacağım (Simülasyon)', expand: true, onPressed: () => _go('APP-14')),
              ],
            ),
          ),
        ],
      );

  Widget _attendanceHistory(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ApprovedCard(child: Row(children: [ApprovedArcGauge(value: s.attendanceRate / 100, centerValue: '%${s.attendanceRate}', centerLabel: 'Katılım', size: 96), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Genel Devamlılık', style: ApprovedTokens.display(context, size: 16)), Text('${s.presentCount} Var • ${s.absentCount} Yok', style: ApprovedTokens.caption(context))]))])),
          const SizedBox(height: 12),
          for (final se in s.sessions) ...[
            ApprovedCard(child: Row(children: [Expanded(child: Text('${se.dateLabel} — ${se.title}', style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w600))), const ApprovedPill(label: 'Var', icon: Icons.check_circle)])),
            const SizedBox(height: 8),
          ],
        ],
      );

  Widget _financeView(BuildContext context, ApprovedViewState s, {required bool showOnlyHistory}) {
    final child = s.activeChild;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!showOnlyHistory) ...[
          ApprovedCard(
            radius: ApprovedTokens.rLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${child.name} — Aralık Aidat', style: ApprovedTokens.body(context, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(formatTrLira(child.outstanding), style: ApprovedTokens.display(context, size: 24, color: child.isPaid ? ApprovedTokens.success(context) : ApprovedTokens.danger(context))),
                Text('Ödenen: ${formatTrLira(child.duesPaid)} / Toplam: ${formatTrLira(child.duesTotal)}', style: ApprovedTokens.caption(context)),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final tx in s.transactions.where((t) => t.isIncome)) ...[
          ApprovedCard(child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tx.title, style: ApprovedTokens.body(context, size: 13, weight: FontWeight.w700)), Text('${tx.party} • ${tx.dateLabel}', style: ApprovedTokens.caption(context))])), Text('+${formatTrLira(tx.amount, decimals: false)}', style: ApprovedTokens.display(context, size: 14, color: ApprovedTokens.success(context)))])),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _notificationsView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final n in s.notifications) ...[ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(n.title, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text(n.body, style: ApprovedTokens.caption(context)), Text(n.timeLabel, style: ApprovedTokens.caption(context, size: 10.5))])), const SizedBox(height: 8)]],
      );

  Widget _messagesView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final m in s.messages) ...[ApprovedCard(onTap: () => _go('APP-21'), child: Row(children: [ApprovedAvatar(name: m.sender), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.sender, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text(m.preview, maxLines: 1, overflow: TextOverflow.ellipsis, style: ApprovedTokens.caption(context))])), Text(m.timeLabel, style: ApprovedTokens.caption(context, size: 10.5))])), const SizedBox(height: 8)]],
      );

  Widget _conversationView(BuildContext context, ApprovedViewState s) => Column(
        children: [
          Expanded(child: ListView(padding: const EdgeInsets.all(16), children: const [ApprovedCard(child: Text('Antrenör: Yarınki antrenman 18:30’da başlayacak.')), SizedBox(height: 8), ApprovedCard(child: Text('Siz: Teşekkürler, zamanında oradayız.'))])),
          const Padding(padding: EdgeInsets.all(12), child: TextField(decoration: InputDecoration(hintText: 'Mesaj yaz (simülasyon)...'))),
        ],
      );

  Widget _settingsView(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ApprovedCard(child: Text('Bildirim tercihleri • Açık')),
          SizedBox(height: 8),
          ApprovedCard(child: Text('Dil • Türkçe (TR)')),
          SizedBox(height: 8),
          ApprovedCard(child: Text('Veri modu • Sentetik önizleme')),
        ],
      );

  Widget _editProfileView(BuildContext context, ApprovedViewState s) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(initialValue: s.userName, decoration: const InputDecoration(labelText: 'Ad Soyad')),
          const SizedBox(height: 12),
          TextFormField(initialValue: s.activeClub.city, decoration: const InputDecoration(labelText: 'Şehir')),
          const SizedBox(height: 14),
          ApprovedButton(label: 'Kaydet (Simülasyon)', expand: true, onPressed: () => _go('APP-12')),
        ],
      );
}
