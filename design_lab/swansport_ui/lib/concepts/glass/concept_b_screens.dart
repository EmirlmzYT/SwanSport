import 'package:flutter/material.dart';
import '../shared/concept_charts.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// B1 — SwanSport App Glass: Apple Music / Liquid Glass esintili katmanlı içerik ve yüzen aksiyonlar.
class ConceptBAppBody extends StatelessWidget {
  const ConceptBAppBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        // Katmanlı öne çıkan antrenman modülü (içerik okunaklı ve yüksek kontrastlı)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SwanDna.rLg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF143A40), const Color(0xFF162436)]
                  : [const Color(0xFFE7F6F5), const Color(0xFFFFFFFF)],
            ),
            border: Border.all(
              color: isDark ? SwanDna.darkAccent.withValues(alpha: 0.28) : SwanDna.primary.withValues(alpha: 0.20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SwanPill(label: data.clubName, icon: Icons.verified_outlined),
                  const Spacer(),
                  Text(data.nextSessionTime, style: SwanDna.display(context, size: 18)),
                ],
              ),
              const SizedBox(height: 12),
              Text(data.nextSessionTitle, style: SwanDna.display(context, size: 21)),
              const SizedBox(height: 4),
              Text(data.nextSessionMeta, style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w500)),
              const SizedBox(height: 16),
              Row(
                children: [
                  SwanConceptAvatar(name: data.userName, size: 30),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${data.presentCount}/${data.athleteCount} sporcu hazır', style: SwanDna.body(context, size: 13, weight: FontWeight.w600)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: SwanDna.actionFill(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Detay', style: SwanDna.caption(context, size: 12, color: SwanDna.onActionFill(context))),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Yatay hap özetler
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _metricCapsule(context, Icons.fact_check_outlined, 'Katılım', '%${data.attendanceRate}'),
              const SizedBox(width: 8),
              _metricCapsule(context, Icons.local_fire_department_outlined, 'Seri', '${data.weeklyStreak} hafta'),
              const SizedBox(width: 8),
              _metricCapsule(context, Icons.event_outlined, 'Haftalık', '${data.weeklySessionsDone}/${data.weeklySessionsTarget}'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Öne Çıkan Akış', style: SwanDna.display(context, size: 17)),
        const SizedBox(height: 10),
        for (final post in data.announcements) ...[
          SwanSurfaceBox(
            radius: SwanDna.rLg,
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SwanDna.logo(size: 24),
                    const SizedBox(width: 8),
                    Expanded(child: Text(data.clubName, style: SwanDna.body(context, size: 13, weight: FontWeight.w700))),
                    Text(post.time, style: SwanDna.caption(context, size: 11)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(post.title, style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(post.body, style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w400)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.favorite_border, size: 16, color: SwanDna.inkMuted(context)),
                    const SizedBox(width: 4),
                    Text('${post.likes}', style: SwanDna.caption(context, size: 12)),
                    const Spacer(),
                    SwanPill(label: post.tag),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _metricCapsule(BuildContext context, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: SwanDna.surface(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SwanDna.border(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: SwanDna.accent(context)),
          const SizedBox(width: 7),
          Text('$label ', style: SwanDna.caption(context, size: 12)),
          Text(value, style: SwanDna.body(context, size: 13, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// B2 — SwanSport Pro Glass: Açık hava okunaklılığı yüksek, bağlamsal yüzen araç çubuğu.
class ConceptBProBody extends StatelessWidget {
  const ConceptBProBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        // Takım & senkronizasyon şeridi
        Row(
          children: [
            Expanded(
              child: SwanSurfaceBox(
                radius: 999,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 16, color: SwanDna.accent(context)),
                    const SizedBox(width: 6),
                    Expanded(child: Text('${data.clubName} • ${data.teamName}', overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 12.5, weight: FontWeight.w700))),
                    Icon(Icons.unfold_more, size: 16, color: SwanDna.inkMuted(context)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            const SwanPill(label: 'Canlı', icon: Icons.cloud_done_outlined),
          ],
        ),
        const SizedBox(height: 14),
        SwanSurfaceBox(
          radius: SwanDna.rLg,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sıradaki Oturum', style: SwanDna.caption(context, size: 12)),
                        const SizedBox(height: 2),
                        Text(data.nextSessionTitle, style: SwanDna.display(context, size: 19)),
                      ],
                    ),
                  ),
                  Text(data.nextSessionTime, style: SwanDna.display(context, size: 22, color: SwanDna.accent(context))),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 46,
                decoration: BoxDecoration(
                  color: SwanDna.actionFill(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fact_check_outlined, size: 18, color: SwanDna.onActionFill(context)),
                    const SizedBox(width: 8),
                    Text('Canlı Yoklamayı Aç (${data.presentCount}/${data.athleteCount})', style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700, color: SwanDna.onActionFill(context))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SwanSurfaceBox(
                radius: SwanDna.rLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Katılım', style: SwanDna.caption(context, size: 12)),
                    const SizedBox(height: 4),
                    Text('%${data.attendanceRate}', style: SwanDna.display(context, size: 24)),
                    Text('${data.absentCount} sporcu yok', style: SwanDna.caption(context, size: 11)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SwanSurfaceBox(
                radius: SwanDna.rLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.role.canViewClubFinance ? 'Kalan Aidat' : 'Hazır Kadro', style: SwanDna.caption(context, size: 12)),
                    const SizedBox(height: 4),
                    Text(data.role.canViewClubFinance ? '4.500 TL' : '${data.presentCount} kişi', style: SwanDna.display(context, size: 22)),
                    Text(data.role.canViewClubFinance ? '5 açık bakiye' : '2 izin/eksik', style: SwanDna.caption(context, size: 11)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Kadro Durumu', style: SwanDna.display(context, size: 16)),
        const SizedBox(height: 8),
        for (final a in data.athletes.take(4)) ...[
          SwanSurfaceBox(
            radius: SwanDna.rMd,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                SwanConceptAvatar(name: a.name, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                      Text('#${a.jersey} • ${a.position}', style: SwanDna.caption(context, size: 11)),
                    ],
                  ),
                ),
                SwanPill(
                  label: a.present ? 'Var' : 'Yok',
                  icon: a.present ? Icons.check_circle : Icons.cancel,
                  color: a.present ? SwanDna.successColor(context) : SwanDna.dangerColor(context),
                  bg: (a.present ? SwanDna.successColor(context) : SwanDna.dangerColor(context)).withValues(alpha: 0.14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// B3 — SwanSport Console Glass: macOS masaüstü üretkenlik hissi.
class ConceptBConsoleBody extends StatelessWidget {
  const ConceptBConsoleBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: SwanSurfaceBox(
                radius: SwanDna.rLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Finans & Katılım Özeti', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                        const Spacer(),
                        const SwanPill(label: 'Aralık 2026'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tahsilat', style: SwanDna.caption(context, size: 11.5)),
                              Text('15.500,00 TL', style: SwanDna.display(context, size: 22)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kalan Borç', style: SwanDna.caption(context, size: 11.5)),
                              Text('4.500,00 TL', style: SwanDna.display(context, size: 22, color: SwanDna.dangerColor(context))),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Katılım', style: SwanDna.caption(context, size: 11.5)),
                              Text('%${data.attendanceRate}', style: SwanDna.display(context, size: 22, color: SwanDna.accent(context))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SwanTrendLineChart(values: data.collectionTrend, labels: data.trendLabels, height: 150),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 4,
              child: SwanSurfaceBox(
                radius: SwanDna.rLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yaklaşan Oturumlar', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    for (final s in data.sessions) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: SwanDna.surfaceAlt(context),
                          borderRadius: BorderRadius.circular(SwanDna.rSm),
                        ),
                        child: Row(
                          children: [
                            Text(s.time, style: SwanDna.display(context, size: 14, color: SwanDna.accent(context))),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.title, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 12.5, weight: FontWeight.w700)),
                                  Text('${s.dateLabel} • ${s.team}', style: SwanDna.caption(context, size: 11)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SwanSurfaceBox(
          radius: SwanDna.rLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kadro Durumu (${data.athleteCount} sporcu)', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in data.athletes)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: SwanDna.surfaceAlt(context),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: SwanDna.border(context)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            a.present ? Icons.check_circle : Icons.cancel,
                            size: 14,
                            color: a.present ? SwanDna.successColor(context) : SwanDna.dangerColor(context),
                          ),
                          const SizedBox(width: 6),
                          Text(a.name, style: SwanDna.body(context, size: 12.5, weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
