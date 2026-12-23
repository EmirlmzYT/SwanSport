import 'package:flutter/material.dart';
import '../design_system/components/swan_design_system.dart';
import '../shared/tr_format.dart';

/// Tasarım sistemindeki tüm belirteçleri ve bileşenleri bağımsız sergiler.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  String _segment = 'hafta';
  SwanAttendanceMark _mark = SwanAttendanceMark.present;
  String _clubId = 'swan';
  bool _loading = false;
  bool _switchValue = true;
  bool _checkValue = true;
  String _filter = 'tumu';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final primaryContrast = SwanAccessibility.contrastRatio(c.onBrandPrimary, c.brandPrimary);
    final textContrast = SwanAccessibility.contrastRatio(c.textPrimary, c.surface);
    final mutedContrast = SwanAccessibility.contrastRatio(c.textSecondary, c.surface);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SwanBrandMark(size: 42, subtitle: 'Faz 2A Tasarım Sistemi Galerisi'),
        const SizedBox(height: 6),
        Text(
          'Semantik renkler, Türkçe tipografi (Sora + PlusJakartaSans), WCAG 2.2 AA kontrast ve yeniden kullanılabilir bileşenler.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),

        const SwanSectionHeader(title: 'Renk Belirteçleri ve Kontrast'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _swatch(context, 'Birincil Teal', c.brandPrimary, c.onBrandPrimary, primaryContrast),
            _swatch(context, 'Koyu Lacivert', c.brandNavy, Colors.white, SwanAccessibility.contrastRatio(Colors.white, c.brandNavy)),
            _swatch(context, 'Mint Vurgu', c.accentMint, c.brandNavy, SwanAccessibility.contrastRatio(c.brandNavy, c.accentMint)),
            _swatch(context, 'Başarı', c.success, Colors.white, SwanAccessibility.contrastRatio(Colors.white, c.success)),
            _swatch(context, 'Uyarı', c.warning, Colors.white, SwanAccessibility.contrastRatio(Colors.white, c.warning)),
            _swatch(context, 'Hata', c.error, Colors.white, SwanAccessibility.contrastRatio(Colors.white, c.error)),
            _swatch(context, 'Metin / Yüzey', c.surface, c.textPrimary, textContrast),
            _swatch(context, 'İkincil Metin', c.surface, c.textSecondary, mutedContrast),
          ],
        ),
        const SizedBox(height: 24),

        const SwanSectionHeader(title: 'Tipografi ve Finansal Sayılar'),
        const SizedBox(height: 10),
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gelişim ve Performans (Sora Display)', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Türkçe karakter testi: ÇĞİÖŞÜ çğıöşü — 24 Aralık 2026 • 18:30', style: Theme.of(context).textTheme.bodyMedium),
              const Divider(height: 24),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tahsilat', style: Theme.of(context).textTheme.labelMedium),
                      Text(TrFormat.currency(15500), style: SwanTextTheme.numeric(context, size: 22, color: c.successText)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kalan Borç', style: Theme.of(context).textTheme.labelMedium),
                      Text(TrFormat.currency(4500), style: SwanTextTheme.numeric(context, size: 22, color: c.errorText)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Katılım Oranı', style: Theme.of(context).textTheme.labelMedium),
                      Text(TrFormat.percent(90), style: SwanTextTheme.numeric(context, size: 22)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const SwanSectionHeader(title: 'Aksiyonlar ve Butonlar'),
        const SizedBox(height: 10),
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SwanButton(
                    label: 'Kaydet',
                    icon: Icons.check,
                    loading: _loading,
                    onPressed: () {
                      setState(() => _loading = true);
                      Future<void>.delayed(const Duration(milliseconds: 600), () {
                        if (mounted) {
                          setState(() => _loading = false);
                          showSwanToast(context, 'Kayıt simülasyonu tamamlandı.');
                        }
                      });
                    },
                  ),
                  SwanButton(
                    label: 'İkincil',
                    variant: SwanButtonVariant.secondary,
                    icon: Icons.tune,
                    onPressed: () => showSwanToast(context, 'İkincil aksiyon tıklandı.'),
                  ),
                  SwanButton(
                    label: 'Sil',
                    variant: SwanButtonVariant.destructive,
                    icon: Icons.delete_outline,
                    onPressed: () async {
                      final ok = await showSwanConfirmDialog(
                        context,
                        title: 'Örnek Onay',
                        message: 'Bu işlem yalnızca önizleme amaçlıdır.',
                        destructive: true,
                      );
                      if (ok && context.mounted) {
                        showSwanToast(context, 'Onay verildi (simülasyon).');
                      }
                    },
                  ),
                  SwanButton(label: 'Metin', variant: SwanButtonVariant.ghost, onPressed: () {}),
                  const SwanButton(label: 'Pasif', onPressed: null),
                  SwanIconButton(
                    icon: Icons.notifications_outlined,
                    tooltip: 'Bildirimler',
                    badgeCount: 3,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SwanSegmentedControl<String>(
                selected: _segment,
                onChanged: (v) => setState(() => _segment = v),
                items: const [
                  (value: 'gun', label: 'Gün', icon: Icons.today),
                  (value: 'hafta', label: 'Hafta', icon: Icons.view_week),
                  (value: 'ay', label: 'Ay', icon: Icons.calendar_month),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const SwanSectionHeader(title: 'Yoklama Seçici (Yüksek Kontrast & Renkten Bağımsız)'),
        const SizedBox(height: 10),
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Seçili durum: ${_mark.label}', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              SwanAttendanceSelector(value: _mark, onChanged: (m) => setState(() => _mark = m)),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const SwanSectionHeader(title: 'Formlar, Seçiciler ve Filtreler'),
        const SizedBox(height: 10),
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwanSearchField(hint: 'Sporcu veya takım ara...', controller: _searchCtrl, onChanged: (_) => setState(() {})),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SwanClubSelector(
                    selectedId: _clubId,
                    onChanged: (v) => setState(() => _clubId = v),
                    clubs: const [
                      (id: 'swan', name: 'Swan Akademi', branch: 'Voleybol'),
                      (id: 'nova', name: 'Nova Spor', branch: 'Futbol'),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(value: _checkValue, onChanged: (v) => setState(() => _checkValue = v ?? false)),
                      const Text('SMS hatırlatması'),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(value: _switchValue, onChanged: (v) => setState(() => _switchValue = v)),
                      const Text('Aktif kayıt'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwanFilterChipBar<String>(
                selected: _filter,
                onChanged: (v) => setState(() => _filter = v),
                items: const [
                  (value: 'tumu', label: 'Tümü (20)'),
                  (value: 'odendi', label: 'Ödendi (15)'),
                  (value: 'kismi', label: 'Kısmi (1)'),
                  (value: 'borclu', label: 'Gecikmiş (4)'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const SwanSectionHeader(title: 'Rozetler, KPI, Grafik ve Durumlar'),
        const SizedBox(height: 10),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SwanStatusBadge(label: 'Var', tone: SwanTone.success, icon: Icons.check_circle),
            SwanStatusBadge(label: 'Yok', tone: SwanTone.error, icon: Icons.cancel),
            SwanStatusBadge(label: 'İzinli', tone: SwanTone.info, icon: Icons.event_busy),
            SwanStatusBadge(label: 'Geç', tone: SwanTone.warning, icon: Icons.schedule),
            SwanStatusBadge(label: 'Sentetik Veri', tone: SwanTone.brand, icon: Icons.science_outlined),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 560;
            final cards = [
              const SwanKpiCard(
                label: 'Aktif Sporcu',
                value: '20',
                deltaLabel: '+3 bu ay',
                icon: Icons.groups_outlined,
              ),
              SwanKpiCard(
                label: 'Aylık Tahsilat',
                value: TrFormat.currency(15500, decimals: false),
                deltaLabel: '%77,5 oran',
                tone: SwanTone.success,
                icon: Icons.payments_outlined,
              ),
              SwanKpiCard(
                label: 'Kalan Borç',
                value: TrFormat.currency(4500, decimals: false),
                deltaLabel: '5 sporcu',
                tone: SwanTone.error,
                icon: Icons.warning_amber_outlined,
              ),
            ];
            if (!twoCol) {
              return Column(
                children: [
                  for (final kpi in cards) ...[kpi, const SizedBox(height: 10)],
                ],
              );
            }
            return Row(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  Expanded(child: cards[i]),
                  if (i < cards.length - 1) const SizedBox(width: 12),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SwanProgressBar(
                value: 0.775,
                label: 'Aralık Aidat Tahsilatı',
                trailingLabel: '15.500 / 20.000 TL',
              ),
              const SizedBox(height: 16),
              SwanMiniBarChart(
                values: const [11200, 13400, 14800, 16200, 14900, 15500],
                labels: const ['Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'],
                valueFormatter: (v) => '${(v / 1000).toStringAsFixed(1)}b',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SwanOfflineBanner(isOffline: true, pendingCount: 3),
        const SizedBox(height: 12),
        const SwanCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwanSkeleton(width: 180, height: 16),
              SizedBox(height: 8),
              SwanSkeleton(height: 12),
              SizedBox(height: 6),
              SwanSkeleton(width: 240, height: 12),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _swatch(BuildContext context, String name, Color bg, Color fg, double ratio) {
    final passes = ratio >= SwanAccessibility.aaNormalText;
    return Container(
      width: 168,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SwanRadiusTokens.control,
        border: Border.all(color: context.swanColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            '${ratio.toStringAsFixed(1)}:1 ${passes ? "AA ✓" : "Büyük"}',
            style: TextStyle(color: fg.withValues(alpha: 0.9), fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
