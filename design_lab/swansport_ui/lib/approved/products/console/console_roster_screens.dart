import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// CONSOLE-04 Sporcu Detayı
class ConsoleAthleteDetailView extends StatelessWidget {
  const ConsoleAthleteDetailView({
    super.key,
    required this.athlete,
    required this.onEdit,
    required this.onBack,
  });

  final ApprovedAthleteModel? athlete;
  final VoidCallback onEdit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final a = athlete;
    if (a == null) {
      return ApprovedStateView(
        icon: Icons.person_search_outlined,
        title: 'Sporcu seçilmedi',
        message: 'Detaylarını görmek için sporcu listesinden bir kayıt seçin.',
        actionLabel: 'Listeye dön',
        onAction: onBack,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            ApprovedAvatar(name: a.name, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.name, style: ApprovedTokens.display(context, size: 20)),
                  Text('${a.id} • ${a.teamName} • ${a.position} • #${a.jersey}', style: ApprovedTokens.caption(context)),
                ],
              ),
            ),
            ApprovedButton(label: 'Düzenle', icon: Icons.edit_outlined, compact: true, onPressed: onEdit),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(width: 220, child: ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Katılım Oranı', style: ApprovedTokens.caption(context)), const SizedBox(height: 6), Text('%${a.attendanceRate}', style: ApprovedTokens.display(context, size: 22, color: ApprovedTokens.accent(context)))]))),
            SizedBox(width: 220, child: ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Kalan Aidat', style: ApprovedTokens.caption(context)), const SizedBox(height: 6), Text(formatTrLira(a.outstanding), style: ApprovedTokens.display(context, size: 20, color: a.isPaid ? ApprovedTokens.success(context) : ApprovedTokens.danger(context)))]))),
            SizedBox(width: 220, child: ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Son Yoklama', style: ApprovedTokens.caption(context)), const SizedBox(height: 6), ApprovedPill(label: a.status.label, icon: a.status.icon)]))),
          ],
        ),
        const SizedBox(height: 14),
        ApprovedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Veli & İletişim Bilgileri', style: ApprovedTokens.body(context, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Veli: ${a.parentName}'),
              Text('Telefon: ${a.parentPhone}'),
              Text('Yaş: ${a.age}'),
              Text('Ödenen Aidat: ${formatTrLira(a.duesPaid)} / ${formatTrLira(a.duesTotal)}'),
            ],
          ),
        ),
      ],
    );
  }
}

/// CONSOLE-05 Sporcu Oluşturma / CONSOLE-06 Sporcu Düzenleme
class ConsoleAthleteFormView extends StatefulWidget {
  const ConsoleAthleteFormView({
    super.key,
    required this.isEdit,
    required this.teams,
    this.athlete,
    required this.onSave,
    required this.onCancel,
  });

  final bool isEdit;
  final List<ApprovedTeamModel> teams;
  final ApprovedAthleteModel? athlete;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  State<ConsoleAthleteFormView> createState() => _ConsoleAthleteFormViewState();
}

class _ConsoleAthleteFormViewState extends State<ConsoleAthleteFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.isEdit ? (widget.athlete?.name ?? '') : '');
  late final _jerseyCtrl = TextEditingController(text: widget.isEdit ? '${widget.athlete?.jersey ?? 10}' : '');
  late final _parentCtrl = TextEditingController(text: widget.isEdit ? (widget.athlete?.parentName ?? '') : '');
  late final _phoneCtrl = TextEditingController(text: widget.isEdit ? (widget.athlete?.parentPhone ?? '') : '');
  late String _team = widget.athlete?.teamName ?? (widget.teams.isNotEmpty ? widget.teams.first.name : '');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _jerseyCtrl.dispose();
    _parentCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEdit && widget.athlete == null) {
      return ApprovedStateView(
        icon: Icons.edit_off_outlined,
        title: 'Düzenlenecek sporcu yok',
        message: 'Önce sporcu listesinden bir kayıt seçin.',
        actionLabel: 'Listeye dön',
        onAction: widget.onCancel,
      );
    }
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(widget.isEdit ? 'Sporcu Düzenle — ${widget.athlete!.name}' : 'Yeni Sporcu Kaydı', style: ApprovedTokens.display(context, size: 19)),
          const SizedBox(height: 14),
          ApprovedCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Ad Soyad *'),
                  validator: (v) => (v == null || v.trim().length < 2) ? 'Ad soyad zorunlu' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: widget.teams.any((t) => t.name == _team) ? _team : null,
                        decoration: const InputDecoration(labelText: 'Takım'),
                        items: [for (final t in widget.teams) DropdownMenuItem(value: t.name, child: Text(t.name))],
                        onChanged: (v) => setState(() => _team = v ?? _team),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 120,
                      child: TextFormField(
                        controller: _jerseyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Forma No'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _parentCtrl, decoration: const InputDecoration(labelText: 'Veli Adı Soyadı')),
                const SizedBox(height: 12),
                TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Veli Telefonu')),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ApprovedButton(label: 'Vazgeç', secondary: true, onPressed: widget.onCancel),
                    const SizedBox(width: 10),
                    ApprovedButton(
                      label: widget.isEdit ? 'Değişiklikleri Kaydet' : 'Sporcuyu Kaydet',
                      icon: Icons.check,
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${_nameCtrl.text.trim()} kaydedildi (simülasyon).')),
                          );
                          widget.onSave();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// CONSOLE-08 Takım Yönetimi & CONSOLE-09 Takım Detayı
class ConsoleTeamsView extends StatelessWidget {
  const ConsoleTeamsView({super.key, required this.teams, required this.onSelectTeam});

  final List<ApprovedTeamModel> teams;
  final ValueChanged<String> onSelectTeam;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) {
      return const ApprovedStateView(icon: Icons.shield_outlined, title: 'Henüz takım yok', message: 'Yeni bir takım oluşturarak başlayın.');
    }
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Takım Yönetimi (${teams.length})', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        for (final t in teams) ...[
          ApprovedCard(
            onTap: () => onSelectTeam(t.id),
            child: Row(
              children: [
                ApprovedAvatar(name: t.name, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.name, style: ApprovedTokens.body(context, size: 14.5, weight: FontWeight.w700)),
                      Text('${t.branch} • ${t.coachName} • ${t.schedule}', style: ApprovedTokens.caption(context)),
                    ],
                  ),
                ),
                ApprovedPill(label: '${t.athleteCount} sporcu'),
                const SizedBox(width: 8),
                ApprovedPill(label: '%${t.attendanceRate} katılım'),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class ConsoleTeamDetailView extends StatelessWidget {
  const ConsoleTeamDetailView({super.key, required this.team, required this.athletes, required this.onOpenAthlete});

  final ApprovedTeamModel? team;
  final List<ApprovedAthleteModel> athletes;
  final ValueChanged<String> onOpenAthlete;

  @override
  Widget build(BuildContext context) {
    final t = team;
    if (t == null) {
      return const ApprovedStateView(icon: Icons.shield_outlined, title: 'Takım seçilmedi', message: 'Takım listesinden bir kayıt seçin.');
    }
    final roster = athletes.where((a) => a.teamName == t.name).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('${t.name} — Takım Detayı', style: ApprovedTokens.display(context, size: 20)),
        Text('${t.branch} • ${t.coachName} • ${t.schedule}', style: ApprovedTokens.caption(context)),
        const SizedBox(height: 14),
        ApprovedCard(
          padding: EdgeInsets.zero,
          child: DataTable(
            columns: const [DataColumn(label: Text('Sporcu')), DataColumn(label: Text('Mevki')), DataColumn(label: Text('Katılım')), DataColumn(label: Text('İşlem'))],
            rows: [
              for (final a in roster)
                DataRow(cells: [
                  DataCell(Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(a.position)),
                  DataCell(Text('%${a.attendanceRate}')),
                  DataCell(TextButton(onPressed: () => onOpenAthlete(a.id), child: const Text('Detay'))),
                ]),
            ],
          ),
        ),
      ],
    );
  }
}

/// CONSOLE-10 Antrenörler, CONSOLE-11 Personel & Roller, CONSOLE-12 Veli Bağlantıları
class ConsoleCoachesView extends StatelessWidget {
  const ConsoleCoachesView({super.key, required this.teams});
  final List<ApprovedTeamModel> teams;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Antrenör Yönetimi', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        for (final t in teams) ...[
          ApprovedCard(
            child: Row(
              children: [
                ApprovedAvatar(name: t.coachName, size: 42),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.coachName, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('${t.name} • ${t.branch} • ${t.schedule}', style: ApprovedTokens.caption(context))])),
                const ApprovedPill(label: 'Aktif'),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class ConsoleStaffRolesView extends StatelessWidget {
  const ConsoleStaffRolesView({super.key});

  @override
  Widget build(BuildContext context) {
    const staff = [
      ('Deniz Koral', 'Kulüp Yöneticisi', 'Tam erişim'),
      ('Ayşe Demir', 'Muhasebe', 'Finans & tahsilat'),
      ('Selim Ak', 'Baş Antrenör', 'Yoklama & kadro (finans gizli)'),
      ('Deniz Kurt', 'Yardımcı Antrenör', 'Yoklama & takvim'),
    ];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Personel ve Yetki Matrisi', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: EdgeInsets.zero,
          child: DataTable(
            columns: const [DataColumn(label: Text('Ad Soyad')), DataColumn(label: Text('Rol')), DataColumn(label: Text('Yetki Kapsamı'))],
            rows: [
              for (final s in staff) DataRow(cells: [DataCell(Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w600))), DataCell(ApprovedPill(label: s.$2)), DataCell(Text(s.$3))]),
            ],
          ),
        ),
      ],
    );
  }
}

class ConsoleParentsView extends StatelessWidget {
  const ConsoleParentsView({super.key, required this.athletes, required this.onOpenAthlete});
  final List<ApprovedAthleteModel> athletes;
  final ValueChanged<String> onOpenAthlete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Veli Bağlantıları (${athletes.length})', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [DataColumn(label: Text('Veli')), DataColumn(label: Text('Telefon')), DataColumn(label: Text('Bağlı Sporcu')), DataColumn(label: Text('Takım')), DataColumn(label: Text('İşlem'))],
              rows: [
                for (final a in athletes)
                  DataRow(cells: [
                    DataCell(Text(a.parentName, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(a.parentPhone)),
                    DataCell(Text(a.name)),
                    DataCell(Text(a.teamName)),
                    DataCell(TextButton(onPressed: () => onOpenAthlete(a.id), child: const Text('Sporcuya Git'))),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
