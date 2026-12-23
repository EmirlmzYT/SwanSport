import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../demo_data/demo_dataset.dart';
import '../../design_system/components/swan_design_system.dart';
import '../../shared/tr_format.dart';

/// APP-03 Misafir Keşif ekranı.
class AppGuestScreen extends StatelessWidget {
  const AppGuestScreen({super.key, required this.controller, required this.onLogin});

  final DemoController controller;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.brandNavy,
            borderRadius: SwanRadiusTokens.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SwanStatusBadge(label: 'Canlı Keşif • Önizleme', tone: SwanTone.brand, icon: Icons.explore_outlined),
              const SizedBox(height: 10),
              const Text(
                'Bölgendeki kulüpleri, maçları ve spor tesislerini keşfet',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 12),
              SwanButton(label: 'Giriş yap veya katıl', onPressed: onLogin, compact: true),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SwanSectionHeader(title: 'Öne Çıkan Kulüpler'),
        const SizedBox(height: 10),
        for (final club in DemoDataset.clubs) ...[
          SwanCard(
            onTap: () {
              controller.switchClub(club.id);
              showSwanToast(context, '${club.name} seçildi (sentetik).');
            },
            child: Row(
              children: [
                SwanAvatar(name: club.name, size: 46, isClub: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(club.name, style: Theme.of(context).textTheme.titleMedium),
                      Text('${club.branch} • ${club.city}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        const SwanSectionHeader(title: 'Canlı Skor Önizleme'),
        const SizedBox(height: 10),
        SwanCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text('Swan Akademi U16', style: Theme.of(context).textTheme.titleSmall)),
              const SwanStatusBadge(label: '2 - 1 • 3. Set', tone: SwanTone.success, icon: Icons.circle),
              Expanded(
                child: Text(
                  'Nova Spor U16',
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// APP-04 Sosyal Akış ekranı.
class AppSocialScreen extends StatelessWidget {
  const AppSocialScreen({super.key, required this.controller});

  final DemoController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwanSectionHeader(
          title: 'Kulüp Akışı',
          subtitle: '${controller.activeClub.name} • Duyurular, maçlar ve başarılar',
        ),
        const SizedBox(height: 12),
        for (final post in controller.announcements) ...[
          SwanCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SwanAvatar(name: post.author, size: 36, isClub: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.author, style: Theme.of(context).textTheme.titleSmall),
                          Text('${TrFormat.shortDate(post.date)} • ${TrFormat.time(post.date)}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    SwanStatusBadge(
                      label: post.tag,
                      tone: post.tag == 'Başarı'
                          ? SwanTone.success
                          : post.tag == 'Maç Sonucu'
                              ? SwanTone.info
                              : SwanTone.brand,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(post.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(post.body, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                Divider(color: c.border, height: 1),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _socialAction(
                      context,
                      icon: controller.likedAnnouncementIds.contains(post.id) ? Icons.favorite : Icons.favorite_border,
                      label: '${post.likes + (controller.likedAnnouncementIds.contains(post.id) ? 1 : 0)}',
                      active: controller.likedAnnouncementIds.contains(post.id),
                      onTap: () => controller.toggleLike(post.id),
                    ),
                    const SizedBox(width: 12),
                    _socialAction(
                      context,
                      icon: Icons.chat_bubble_outline,
                      label: '${post.comments}',
                      onTap: () => showSwanToast(context, 'Yorum önizlemesi açıldı (simülasyon).'),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Paylaş',
                      icon: Icon(Icons.share_outlined, size: 18, color: c.textSecondary),
                      onPressed: () => showSwanToast(context, 'Paylaşım önizlemesi kopyalandı.'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _socialAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final c = context.swanColors;
    final color = active ? c.error : c.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: SwanRadiusTokens.control,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}

/// APP-05 Sporcu Ana Sayfa & APP-06 Veli Ana Sayfa.
class AppHomeScreen extends StatelessWidget {
  const AppHomeScreen({
    super.key,
    required this.controller,
    required this.onOpenPayments,
    required this.onOpenAttendance,
    required this.onOpenCalendar,
  });

  final DemoController controller;
  final VoidCallback onOpenPayments;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final isParent = controller.activeRole == DemoRole.parent;
    final athlete = controller.athletes.firstWhere(
      (a) => a.id == controller.selectedChildId,
      orElse: () => controller.athletes.first,
    );
    final nextSession = controller.sessions.first;
    final c = context.swanColors;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isParent) ...[
          Text('Çocuk seçimi', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final child in controller.athletes.take(3)) ...[
                  ChoiceChip(
                    avatar: SwanAvatar(name: child.name, size: 22),
                    label: Text(child.name.split(' ').first),
                    selected: child.id == athlete.id,
                    onSelected: (_) => controller.setSelectedChild(child.id),
                    selectedColor: c.selectedBg,
                    side: BorderSide(color: child.id == athlete.id ? c.selectedBorder : c.border),
                    showCheckmark: false,
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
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
                  const Flexible(
                    child: SwanStatusBadge(
                      label: 'Sıradaki Antrenman',
                      tone: SwanTone.brand,
                      icon: Icons.sports_volleyball_outlined,
                      compact: true,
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
                '${nextSession.teamName} • ${nextSession.field} • ${TrFormat.dayMonthWeekday(nextSession.date)}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 13),
              ),
              const SizedBox(height: 12),
              SwanButton(
                label: 'Takvimi aç',
                compact: true,
                icon: Icons.calendar_today_outlined,
                onPressed: onOpenCalendar,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SwanKpiCard(
                label: 'Katılım Oranı',
                value: TrFormat.percent(athlete.attendanceRate),
                deltaLabel: 'Son 30 gün',
                tone: SwanTone.success,
                icon: Icons.fact_check_outlined,
                onTap: onOpenAttendance,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SwanKpiCard(
                label: isParent ? 'Kalan Aidat' : 'Aylık Durum',
                value: TrFormat.currency(athlete.outstanding, decimals: false),
                deltaLabel: athlete.isPaid ? 'Ödendi' : 'Ödeme bekliyor',
                tone: athlete.isPaid ? SwanTone.success : SwanTone.warning,
                icon: Icons.account_balance_wallet_outlined,
                onTap: onOpenPayments,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SwanSectionHeader(
          title: isParent ? '${athlete.name} — Özet' : 'Kişisel Gelişim',
          actionLabel: 'Tüm ödemeler',
          onAction: onOpenPayments,
        ),
        const SizedBox(height: 10),
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwanProgressBar(
                value: athlete.attendanceRate / 100,
                label: 'Aralık antrenman devamlılığı',
                trailingLabel: TrFormat.percent(athlete.attendanceRate),
                color: c.success,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SwanAvatar(name: athlete.name, size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${athlete.teamName} • #${athlete.jerseyNumber}', style: Theme.of(context).textTheme.titleSmall),
                        Text('${athlete.position} • ${controller.activeClub.name}', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SwanStatusBadge(label: 'Aktif', tone: SwanTone.success, compact: true),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SwanSectionHeader(title: 'Son Duyurular'),
        const SizedBox(height: 10),
        for (final item in controller.announcements.take(2)) ...[
          SwanCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
