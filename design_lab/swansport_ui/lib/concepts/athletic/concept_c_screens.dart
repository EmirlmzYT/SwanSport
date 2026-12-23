import 'package:flutter/material.dart';
import '../shared/concept_charts.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// C1 — SwanSport App Athletic: Apple Fitness / Sports esintili kişisel performans deneyimi.
class ConceptCAppBody extends StatelessWidget {
  const ConceptCAppBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        // SwanSport performans yayı (Apple Activity Rings kopyası değil)
        SwanSurfaceBox(
          radius: SwanDna.rLg,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SwanPerformanceArc(
                value: data.attendanceRate / 100,
                centerValue: '%${data.attendanceRate}',
                centerLabel: 'Katılım',
                size: 110,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SwanPill(label: '6 Haftalık Seri', icon: Icons.local_fire_department_outlined),
                    const SizedBox(height: 8),
                    Text('Haftalık Hedefin', style: SwanDna.display(context, size: 17)),
                    const SizedBox(height: 3),
                    Text('${data.weeklySessionsDone} / ${data.weeklySessionsTarget} antrenman tamamlandı', style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: data.weeklySessionsDone / data.weeklySessionsTarget,
                        minHeight: 8,
                        backgroundColor: SwanDna.border(context),
                        valueColor: AlwaysStoppedAnimation<Color>(SwanDna.accent(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Kompakt Apple Sports tarzı yaklaşan maç şeridi
        SwanSurfaceBox(
          radius: SwanDna.rMd,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SwanPill(label: 'YAKLAŞAN MAÇ', icon: Icons.sports_outlined),
                  const Spacer(),
                  Text('26 Ara • 14:00', style: SwanDna.caption(context, size: 11.5)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text(data.clubName, style: SwanDna.body(context, size: 14, weight: FontWeight.w700))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: SwanDna.surfaceAlt(context),
                      borderRadius: BorderRadius.circular(SwanDna.rSm),
                    ),
                    child: Text('VS', style: SwanDna.display(context, size: 12, color: SwanDna.accent(context))),
                  ),
                  Expanded(
                    child: Text(
                      data.secondaryClubName,
                      textAlign: TextAlign.end,
                      style: SwanDna.body(context, size: 14, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SwanSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Katılım Eğilimi', style: SwanDna.body(context, size: 14.5, weight: FontWeight.w700)),
                  const Spacer(),
                  Text('Son 6 ay', style: SwanDna.caption(context, size: 11.5)),
                ],
              ),
              const SizedBox(height: 12),
              SwanTrendLineChart(values: data.attendanceTrend, labels: data.trendLabels, height: 100),
            ],
          ),
        ),
      ],
    );
  }
}

/// C2 — SwanSport Pro Athletic: Antrenör performans ve kadro hazırlık paneli.
class ConceptCProBody extends StatelessWidget {
  const ConceptCProBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        SwanSurfaceBox(
          radius: SwanDna.rLg,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SwanPerformanceArc(
                value: data.presentCount / data.athleteCount,
                centerValue: '${data.presentCount}/${data.athleteCount}',
                centerLabel: 'Hazır',
                size: 104,
                color: SwanDna.successColor(context),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.teamName, style: SwanDna.display(context, size: 18)),
                    const SizedBox(height: 2),
                    Text('${data.nextSessionTime} • ${data.nextSessionTitle}', style: SwanDna.caption(context, size: 12, weight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 44,
                      decoration: BoxDecoration(
                        color: SwanDna.ink(context),
                        borderRadius: BorderRadius.circular(SwanDna.rSm),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Yoklamaya Başla',
                        style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700, color: SwanDna.surface(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SwanSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Takım Katılım Trendi (%)', style: SwanDna.body(context, size: 14.5, weight: FontWeight.w700)),
              const SizedBox(height: 12),
              SwanConceptBarChart(
                values: data.attendanceTrend,
                labels: data.trendLabels,
                height: 118,
                formatValue: (v) => '%${v.round()}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Devamsızlık / Uyarılar', style: SwanDna.display(context, size: 15.5)),
        const SizedBox(height: 8),
        for (final a in data.athletes.where((e) => !e.present || e.attendanceRate < 80)) ...[
          SwanSurfaceBox(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                SwanConceptAvatar(name: a.name, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                      Text('Aylık katılım: %${a.attendanceRate}', style: SwanDna.caption(context, size: 11.5)),
                    ],
                  ),
                ),
                SwanPill(
                  label: 'Yok',
                  icon: Icons.cancel_outlined,
                  color: SwanDna.dangerColor(context),
                  bg: SwanDna.dangerColor(context).withValues(alpha: 0.14),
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

/// C3 — SwanSport Console Athletic: Yüksek yoğunluklu analitik spor yönetim paneli.
class ConceptCConsoleBody extends StatelessWidget {
  const ConceptCConsoleBody({super.key, required this.data});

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
              flex: 4,
              child: SwanSurfaceBox(
                child: Row(
                  children: [
                    SwanPerformanceArc(
                      value: data.attendanceRate / 100,
                      centerValue: '%${data.attendanceRate}',
                      centerLabel: 'Katılım',
                      size: 106,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kulüp Performansı', style: SwanDna.body(context, size: 14.5, weight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text('${data.presentCount} Var • ${data.absentCount} Yok', style: SwanDna.caption(context, size: 12)),
                          const SizedBox(height: 6),
                          Text('${data.athleteCount} aktif sporcu', style: SwanDna.caption(context, size: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 4,
              child: SwanSurfaceBox(
                child: Row(
                  children: [
                    SwanPerformanceArc(
                      value: data.monthlyCollected / data.monthlyAccrued,
                      centerValue: '%${((data.monthlyCollected / data.monthlyAccrued) * 100).round()}',
                      centerLabel: 'Tahsilat',
                      size: 106,
                      color: SwanDna.successColor(context),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Aidat Tahsilatı', style: SwanDna.body(context, size: 14.5, weight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text('15.500 TL tahsil', style: SwanDna.caption(context, size: 12)),
                          const SizedBox(height: 4),
                          Text('4.500 TL kalan', style: SwanDna.caption(context, size: 12, color: SwanDna.dangerColor(context))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: SwanSurfaceBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Katılım Eğilimi (Son 6 Ay)', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    SwanTrendLineChart(values: data.attendanceTrend, labels: data.trendLabels, height: 150),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 5,
              child: SwanSurfaceBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aylık Tahsilat (TL)', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    SwanConceptBarChart(
                      values: data.collectionTrend,
                      labels: data.trendLabels,
                      height: 170,
                      formatValue: (v) => '${(v / 1000).toStringAsFixed(1)}b',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
