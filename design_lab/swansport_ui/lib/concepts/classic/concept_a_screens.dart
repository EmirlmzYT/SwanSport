import 'package:flutter/material.dart';
import '../shared/concept_charts.dart';
import '../shared/concept_models.dart';
import '../shared/concept_tokens.dart';

/// A1 — SwanSport App Classic: Orijinal yapının hizalanmış, rafine sonraki sürümü.
class ConceptAAppBody extends StatelessWidget {
  const ConceptAAppBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // Sıradaki antrenman — temiz kenarlıklı orijinal kart
        SwanSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(child: SwanPill(label: 'SIRADAKİ ANTRENMAN', icon: Icons.schedule)),
                  Text(data.nextSessionTime, style: SwanDna.display(context, size: 17)),
                ],
              ),
              const SizedBox(height: 10),
              Text(data.nextSessionTitle, style: SwanDna.display(context, size: 19)),
              const SizedBox(height: 4),
              Text(data.nextSessionMeta, style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w500)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _primaryBtn(context, 'Programı Aç', Icons.calendar_today_outlined),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _secondaryBtn(context, 'Katılacağım', Icons.check_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SwanSurfaceBox(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Katılım Özeti', style: SwanDna.caption(context, size: 12)),
                    const SizedBox(height: 6),
                    Text('%${data.attendanceRate}', style: SwanDna.display(context, size: 24)),
                    const SizedBox(height: 4),
                    Text('${data.presentCount} Var • ${data.absentCount} Yok', style: SwanDna.caption(context, size: 11)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SwanSurfaceBox(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Haftalık Hedef', style: SwanDna.caption(context, size: 12)),
                    const SizedBox(height: 6),
                    Text('${data.weeklySessionsDone}/${data.weeklySessionsTarget}', style: SwanDna.display(context, size: 24)),
                    const SizedBox(height: 4),
                    Text('${data.weeklyStreak} hafta seri', style: SwanDna.caption(context, size: 11, color: SwanDna.tealInk(context))),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text('Kulüp Duyuruları', style: SwanDna.display(context, size: 16)),
        const SizedBox(height: 10),
        for (final item in data.announcements) ...[
          SwanSurfaceBox(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SwanPill(label: item.tag),
                    const Spacer(),
                    Text(item.time, style: SwanDna.caption(context, size: 11)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item.title, style: SwanDna.body(context, size: 14, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(item.body, style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w400)),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// A2 — SwanSport Pro Classic: Günlük saha aksiyonlarına odaklı rafine panel.
class ConceptAProBody extends StatelessWidget {
  const ConceptAProBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SwanSurfaceBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SwanPill(label: 'CANLI OPERASYON', icon: Icons.fact_check_outlined),
              const SizedBox(height: 10),
              Text('Günün yoklamasını tamamla', style: SwanDna.display(context, size: 20)),
              const SizedBox(height: 4),
              Text('${data.teamName} • ${data.nextSessionTime} • ${data.nextSessionTitle}', style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w500)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SwanPill(label: '${data.athleteCount} sporcu', icon: Icons.groups_outlined, bg: SwanDna.surfaceAlt(context), color: SwanDna.ink(context)),
                  SwanPill(label: '${data.presentCount} Var • ${data.absentCount} Yok', icon: Icons.check_circle_outline),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: _primaryBtn(context, 'Yoklamayı Başlat', Icons.play_arrow_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Hızlı Erişim', style: SwanDna.display(context, size: 16)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _quickTile(context, Icons.groups_outlined, 'Sporcular', '${data.athleteCount} kayıt')),
            const SizedBox(width: 10),
            Expanded(child: _quickTile(context, Icons.family_restroom_outlined, 'Veliler', '18 bağlı')),
          ],
        ),
        const SizedBox(height: 10),
        if (data.role.canViewClubFinance)
          SwanSurfaceBox(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.payments_outlined, color: SwanDna.accent(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aralık Aidat Tahsilatı', style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                      Text('15.500,00 TL tahsil • 4.500,00 TL kalan', style: SwanDna.caption(context, size: 11.5)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          )
        else
          SwanSurfaceBox(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.pending_actions_outlined, color: SwanDna.accent(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bekleyen Antrenman Görevleri', style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                      Text('1 maç kadrosu onayı • 2 izin notu', style: SwanDna.caption(context, size: 11.5)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Text('Bugünkü Program', style: SwanDna.display(context, size: 16)),
        const SizedBox(height: 10),
        for (final s in data.sessions) ...[
          SwanSurfaceBox(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                Container(
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: SwanDna.surfaceAlt(context),
                    borderRadius: BorderRadius.circular(SwanDna.rSm),
                  ),
                  alignment: Alignment.center,
                  child: Text(s.time, style: SwanDna.body(context, size: 13, weight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                      Text('${s.team} • ${s.field}', style: SwanDna.caption(context, size: 11.5)),
                    ],
                  ),
                ),
                SwanPill(label: s.dateLabel, bg: s.isMatch ? SwanDna.info.withValues(alpha: 0.14) : SwanDna.tealTint(context), color: s.isMatch ? SwanDna.info : SwanDna.tealInk(context)),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _quickTile(BuildContext context, IconData icon, String title, String sub) {
    return SwanSurfaceBox(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: SwanDna.tealTint(context), borderRadius: BorderRadius.circular(SwanDna.rSm)),
            child: Icon(icon, size: 19, color: SwanDna.tealInk(context)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700)),
                Text(sub, style: SwanDna.caption(context, size: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A3 — SwanSport Console Classic: Düzenli, dengeli kurumsal yönetim özeti.
class ConceptAConsoleBody extends StatelessWidget {
  const ConceptAConsoleBody({super.key, required this.data});

  final ConceptViewData data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('${data.clubName} — Genel Bakış', style: SwanDna.display(context, size: 22)),
        const SizedBox(height: 2),
        Text('24 Aralık 2026 • Günlük operasyon ve aidat durumu', style: SwanDna.caption(context, size: 12.5, weight: FontWeight.w500)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _kpi(context, 'Aktif Sporcu', '${data.athleteCount}', '2 takım')),
            const SizedBox(width: 12),
            Expanded(child: _kpi(context, 'Katılım Oranı', '%${data.attendanceRate}', '${data.presentCount} Var • ${data.absentCount} Yok')),
            const SizedBox(width: 12),
            Expanded(child: _kpi(context, 'Aylık Tahsilat', '15.500 TL', 'Hedef 20.000 TL')),
            const SizedBox(width: 12),
            Expanded(child: _kpi(context, 'Kalan Borç', '4.500 TL', '5 açık bakiye', danger: true)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: SwanSurfaceBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tahsilat Eğilimi (Son 6 Ay)', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    SwanConceptBarChart(
                      values: data.collectionTrend,
                      labels: data.trendLabels,
                      height: 168,
                      formatValue: (v) => '${(v / 1000).toStringAsFixed(1)}b',
                    ),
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
                    Text('Son İşlemler', style: SwanDna.body(context, size: 15, weight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    for (final tx in data.transactions) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tx.title, style: SwanDna.body(context, size: 13, weight: FontWeight.w600)),
                                  Text(tx.subtitle, style: SwanDna.caption(context, size: 11)),
                                ],
                              ),
                            ),
                            Text(
                              tx.amountLabel,
                              style: SwanDna.display(
                                context,
                                size: 13.5,
                                color: tx.isIncome ? SwanDna.successColor(context) : SwanDna.dangerColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(color: SwanDna.border(context), height: 1),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kpi(BuildContext context, String label, String value, String sub, {bool danger = false}) {
    return SwanSurfaceBox(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: SwanDna.caption(context, size: 12)),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: SwanDna.display(context, size: 22, color: danger ? SwanDna.dangerColor(context) : null)),
          ),
          const SizedBox(height: 6),
          Text(sub, style: SwanDna.caption(context, size: 11)),
        ],
      ),
    );
  }
}

Widget _primaryBtn(BuildContext context, String label, IconData icon) => Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: SwanDna.actionFill(context),
        borderRadius: BorderRadius.circular(SwanDna.rSm),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: SwanDna.onActionFill(context)),
          const SizedBox(width: 7),
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w700, color: SwanDna.onActionFill(context))),
          ),
        ],
      ),
    );

Widget _secondaryBtn(BuildContext context, String label, IconData icon) => Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: SwanDna.surfaceAlt(context),
        borderRadius: BorderRadius.circular(SwanDna.rSm),
        border: Border.all(color: SwanDna.border(context)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: SwanDna.ink(context)),
          const SizedBox(width: 7),
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis, style: SwanDna.body(context, size: 13.5, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
