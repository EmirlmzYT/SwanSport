import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swansport_data/swansport_data.dart';

import '../../../app/design/swan_palette.dart';
import '../../../app/design/swan_shape.dart';
import '../../../app/design/swan_type.dart';
import '../../../app/widgets/action_gate.dart';
import 'club_create_eligibility_card.dart';
import 'club_create_error_card.dart';
import 'club_create_fields.dart';
import 'club_create_header.dart';

/// Yeni kulüp oluşturma bottom sheet'i.
Future<ClubRef?> showClubCreateSheet(BuildContext context) =>
    showModalBottomSheet<ClubRef?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ClubCreateSheet(),
    );

class _ClubCreateSheet extends ConsumerStatefulWidget {
  const _ClubCreateSheet();

  @override
  ConsumerState<_ClubCreateSheet> createState() => _ClubCreateSheetState();
}

class _ClubCreateSheetState extends ConsumerState<_ClubCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _shortNameController = TextEditingController();
  CityRow? _selectedCity;

  bool _loading = false;
  bool _academy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final hasVerifiedIdentity =
        ref.read(swanAccessProvider).hasVerifiedIdentity;
    final creds = ref.read(myCredentialsProvider).valueOrNull;
    final isApprovedCoach = creds?.any(
          (cr) =>
              cr.isCoach &&
              cr.status == 'approved' &&
              (cr.coachLevel ?? 0) >= 2,
        ) ??
        false;

    // Doğrulanmış hesap kontrolü (Yönlendirmeli uyarı)
    if (!hasVerifiedIdentity || (!_academy && !isApprovedCoach)) {
      final req = !hasVerifiedIdentity
          ? VerificationRequirement(
              title: 'Doğrulanmış Hesap Gerekli',
              description: _academy
                  ? 'Spor okulu veya akademi kurmak için kimlik doğrulamanızı tamamlamanız gerekir.'
                  : 'Resmî kulüp başvurusu için kimlik doğrulamanızı tamamlamanız ve hesabınızın onaylanmış olması gerekir.',
              targetMode: 2,
              actionLabel: 'Kimlik Doğrulamaya Git',
            )
          : const VerificationRequirement(
              title: '2. Kademe Antrenör Belgesi Gerekli',
              description:
                  'Kulüp kurabilmek ve federasyona bağlı kadro oluşturabilmek için en az 2. kademe onaylı antrenör belgenizin doğrulanmış olması gerekir.',
              targetMode: 0,
              actionLabel: 'Antrenör Belgesi Yükle',
            );

      await showVerificationRequiredSheet(context, requirement: req);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final name = _nameController.text.trim();
      final shortName = _shortNameController.text.trim();
      final city = _selectedCity?.name;

      final service = ref.read(athleteServiceProvider);
      final club = _academy
          ? await service.createAcademyClub(
              name,
              shortName: shortName.isNotEmpty ? shortName : null,
              city: city != null && city.isNotEmpty ? city : null,
            )
          : await service.createClub(
              name,
              shortName: shortName.isNotEmpty ? shortName : null,
              city: city != null && city.isNotEmpty ? city : null,
            );

      ref.invalidate(myClubsProvider);
      ref.invalidate(activeClubProvider);
      ref.invalidate(swanAccessProvider);

      if (!mounted) return;
      Navigator.pop(context, club);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${club.name} kulübü başarıyla oluşturuldu!'),
          backgroundColor: context.swan.accent,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);

      final req = VerificationRequirement.detect(e);
      if (req != null) {
        await showVerificationRequiredSheet(context, requirement: req);
      } else {
        final cleanMsg = cleanPostgresMessage(e);
        setState(() {
          _error = 'Kulüp oluşturulamadı: $cleanMsg';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.swan;
    final creds = ref.watch(myCredentialsProvider).valueOrNull;
    final hasVerifiedIdentity =
        ref.watch(swanAccessProvider).hasVerifiedIdentity;
    final isApprovedCoach = creds?.any(
          (cr) =>
              cr.isCoach &&
              cr.status == 'approved' &&
              (cr.coachLevel ?? 0) >= 2,
        ) ??
        false;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SwanRadius.lg),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            SwanSpace.lg,
            SwanSpace.md,
            SwanSpace.lg,
            SwanSpace.xl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: SwanSpace.md),
                ClubCreateHeader(onClose: () => Navigator.pop(context)),
                const SizedBox(height: SwanSpace.lg),

                DropdownButtonFormField<bool>(
                  initialValue: _academy,
                  decoration: InputDecoration(
                    labelText: 'Kulüp türü',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SwanRadius.md),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: false,
                      child: Text('Resmî spor kulübü'),
                    ),
                    DropdownMenuItem(
                      value: true,
                      child: Text('Spor okulu / akademi'),
                    ),
                  ],
                  onChanged: _loading
                      ? null
                      : (value) => setState(() => _academy = value ?? false),
                ),
                const SizedBox(height: SwanSpace.md),

                if (_error != null) ...[
                  ClubCreateErrorCard(
                    message: _error!,
                    onVerify: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/dogrulama');
                    },
                  ),
                  const SizedBox(height: SwanSpace.md),
                ],

                ClubCreateEligibilityCard(
                  academy: _academy,
                  verified: hasVerifiedIdentity,
                  coachApproved: isApprovedCoach,
                  onVerify: (mode) {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/dogrulama', arguments: mode);
                  },
                ),
                const SizedBox(height: SwanSpace.md),

                ClubCreateFields(
                  nameController: _nameController,
                  shortNameController: _shortNameController,
                  selectedCity: _selectedCity,
                  onCityChanged: (city) => setState(() => _selectedCity = city),
                ),
                const SizedBox(height: SwanSpace.lg),

                // Kur butonu
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SwanRadius.md),
                      ),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Kulübü Kur',
                            style: SwanType.bodySm(
                              Colors.white,
                              w: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
