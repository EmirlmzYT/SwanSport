import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// CONSOLE-07 Gerçekçi CSV İçe Aktarma Sihirbazı (20 satır + sütun eşleme + doğrulama).
class ConsoleCsvImportView extends StatefulWidget {
  const ConsoleCsvImportView({super.key, required this.athletes, required this.onComplete});
  final List<ApprovedAthleteModel> athletes;
  final VoidCallback onComplete;

  @override
  State<ConsoleCsvImportView> createState() => _ConsoleCsvImportViewState();
}

class _ConsoleCsvImportViewState extends State<ConsoleCsvImportView> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final total = widget.athletes.length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('CSV Sporcu İçe Aktarma Sihirbazı', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 6),
        Text('Adım ${_step + 1} / 4 • UTF-8 Türkçe şablon (simülasyon)', style: ApprovedTokens.caption(context)),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: (_step + 1) / 4, minHeight: 6, color: ApprovedTokens.accent(context)),
        const SizedBox(height: 14),
        ApprovedCard(
          padding: const EdgeInsets.all(18),
          child: switch (_step) {
            0 => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ApprovedPill(label: 'ornek_sporcular_20.csv', icon: Icons.description_outlined),
                  const SizedBox(height: 10),
                  Text('$total satır algılandı • Şablon sütunları: ad_soyad, takim, mevki, veli, telefon'),
                  const SizedBox(height: 14),
                  ApprovedButton(label: 'Sütun Eşlemeye Geç', onPressed: () => setState(() => _step = 1)),
                ],
              ),
            1 => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sütun Eşleştirme', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('• ad_soyad → Ad Soyad (otomatik)'),
                  const Text('• takim → Takım (otomatik)'),
                  const Text('• veli → Veli Adı (otomatik)'),
                  const Text('• telefon → Veli Telefon (otomatik)'),
                  const SizedBox(height: 14),
                  Row(children: [
                    ApprovedButton(label: 'Geri', secondary: true, onPressed: () => setState(() => _step = 0)),
                    const SizedBox(width: 10),
                    ApprovedButton(label: 'Satırları Doğrula', onPressed: () => setState(() => _step = 2)),
                  ]),
                ],
              ),
            2 => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    ApprovedPill(label: 'Geçerli: ${total - 2}', icon: Icons.check_circle, color: ApprovedTokens.success(context), bg: ApprovedTokens.success(context).withValues(alpha: 0.12)),
                    ApprovedPill(label: 'Yinelenen: 1', icon: Icons.copy_outlined, color: ApprovedTokens.warning(context), bg: ApprovedTokens.warning(context).withValues(alpha: 0.12)),
                    ApprovedPill(label: 'Hatalı: 1', icon: Icons.error_outline, color: ApprovedTokens.danger(context), bg: ApprovedTokens.danger(context).withValues(alpha: 0.12)),
                  ]),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [DataColumn(label: Text('#')), DataColumn(label: Text('Ad Soyad')), DataColumn(label: Text('Takım')), DataColumn(label: Text('Durum'))],
                      rows: [
                        for (var i = 0; i < total.clamp(0, 6); i++)
                          DataRow(cells: [
                            DataCell(Text('${i + 1}')),
                            DataCell(Text(widget.athletes[i].name)),
                            DataCell(Text(widget.athletes[i].teamName)),
                            DataCell(ApprovedPill(label: i == 4 ? 'Yinelenen' : (i == 5 ? 'Telefon eksik' : 'Geçerli'))),
                          ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    ApprovedButton(label: 'Geri', secondary: true, onPressed: () => setState(() => _step = 1)),
                    const SizedBox(width: 10),
                    ApprovedButton(label: 'İçe Aktarmayı Onayla', onPressed: () => setState(() => _step = 3)),
                  ]),
                ],
              ),
            _ => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ApprovedPill(label: 'Simülasyon Tamamlandı', icon: Icons.check_circle),
                  const SizedBox(height: 10),
                  Text('${total - 2} sporcu doğrulandı ve önizlemeye alındı. Gerçek veritabanına yazılmadı.'),
                  const SizedBox(height: 14),
                  ApprovedButton(label: 'Sporculara Git', onPressed: widget.onComplete),
                ],
              ),
          },
        ),
      ],
    );
  }
}

/// CONSOLE-24 9 Adımlı Gerçek Kulüp Kurulum (Onboarding) Sihirbazı.
class ConsoleOnboardingView extends StatefulWidget {
  const ConsoleOnboardingView({super.key, required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<ConsoleOnboardingView> createState() => _ConsoleOnboardingViewState();
}

class _ConsoleOnboardingViewState extends State<ConsoleOnboardingView> {
  int _step = 0;
  final _clubCtrl = TextEditingController(text: 'Swan Akademi');
  final _cityCtrl = TextEditingController(text: 'İstanbul / Kadıköy');
  final _teamCtrl = TextEditingController(text: 'U16 Yıldızlar');
  final _coachCtrl = TextEditingController(text: 'Selim Ak');
  final _feeCtrl = TextEditingController(text: '1000');
  String _branch = 'Voleybol';

  static const _steps = [
    'Kulüp Bilgisi',
    'Logo Önizleme',
    'Branş Seçimi',
    'İlk Takım',
    'Antrenör Daveti',
    'Sporcu Girişi',
    'İlk Antrenman',
    'Aidat Planı',
    'Özet & Onay',
  ];

  @override
  void dispose() {
    _clubCtrl.dispose();
    _cityCtrl.dispose();
    _teamCtrl.dispose();
    _coachCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Kulüp Kurulum Sihirbazı', style: ApprovedTokens.display(context, size: 19)),
        Text('Adım ${_step + 1} / ${_steps.length} — ${_steps[_step]}', style: ApprovedTokens.caption(context)),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: (_step + 1) / _steps.length, minHeight: 6, color: ApprovedTokens.accent(context)),
        const SizedBox(height: 14),
        ApprovedCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              switch (_step) {
                0 => Column(children: [TextField(controller: _clubCtrl, decoration: const InputDecoration(labelText: 'Kulüp Adı *')), const SizedBox(height: 10), TextField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'Şehir / İlçe'))]),
                1 => Row(children: [ApprovedTokens.logo(size: 56), const SizedBox(width: 14), const Expanded(child: Text('Resmi SwanSport logosu önizlemede kullanılıyor (simülasyon).'))]),
                2 => Wrap(spacing: 8, children: [for (final b in const ['Voleybol', 'Basketbol', 'Futbol', 'Atletizm', 'Yüzme']) ChoiceChip(label: Text(b), selected: _branch == b, onSelected: (_) => setState(() => _branch = b))]),
                3 => TextField(controller: _teamCtrl, decoration: const InputDecoration(labelText: 'İlk Takım Adı')),
                4 => TextField(controller: _coachCtrl, decoration: const InputDecoration(labelText: 'Antrenör Adı Soyadı / E-posta')),
                5 => const Text('20 sentetik sporcu CSV ile içe aktarılmaya hazır (isteğe bağlı adım).'),
                6 => const Text('İlk antrenman: 24 Aralık 2026 • 18:30 • Salon A'),
                7 => TextField(controller: _feeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Aylık Aidat Tutarı (TL)')),
                _ => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Kurulum Özeti', style: ApprovedTokens.body(context, weight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text('• Kulüp: ${_clubCtrl.text} (${_cityCtrl.text})'),
                    Text('• Branş: $_branch • İlk Takım: ${_teamCtrl.text}'),
                    Text('• Antrenör: ${_coachCtrl.text}'),
                    Text('• Aidat Planı: ${_feeCtrl.text} TL / ay'),
                  ]),
              },
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_step > 0) ...[
                    ApprovedButton(label: 'Geri', secondary: true, onPressed: () => setState(() => _step--)),
                    const SizedBox(width: 10),
                  ],
                  ApprovedButton(
                    label: _step < _steps.length - 1 ? 'İleri' : 'Kurulumu Tamamla',
                    onPressed: () {
                      if (_step < _steps.length - 1) {
                        setState(() => _step++);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kulüp kurulum simülasyonu tamamlandı.')));
                        widget.onFinish();
                      }
                    },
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
