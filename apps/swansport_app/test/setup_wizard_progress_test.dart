import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swansport_app/features/onboarding/application/setup_wizard_progress.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('existing accounts are not queued merely because seen is absent',
      () async {
    expect(await setupWizardRequired('existing'), isFalse);
  });

  test('registration survives confirmation delay and is account scoped',
      () async {
    await queueSetupWizard('new-account');
    expect(await setupWizardRequired('new-account'), isTrue);
    expect(await setupWizardRequired('another-account'), isFalse);
    await markSetupWizardSeen('another-account');
    expect(await setupWizardRequired('new-account'), isTrue);
    await markSetupWizardSeen('new-account');
    expect(await setupWizardRequired('new-account'), isFalse);
  });

  test('queueing twice is idempotent and completion remains seen', () async {
    await queueSetupWizard('new-account');
    await queueSetupWizard('new-account');
    await markSetupWizardSeen('new-account');
    await queueSetupWizard('new-account');
    expect(await setupWizardRequired('new-account'), isFalse);
  });

  test('draft is account scoped and removed when guide is finished', () async {
    await queueSetupWizard('club-owner');
    await saveSetupWizardDraft(
      'club-owner',
      const SetupWizardDraft(
        step: 3,
        role: 'staff',
        staffType: 'admin',
      ),
    );
    final restored = await loadSetupWizardDraft('club-owner');
    expect(restored.step, 3);
    expect(restored.role, 'staff');
    expect(restored.staffType, 'admin');
    expect((await loadSetupWizardDraft('other-account')).step, 0);

    await markSetupWizardSeen('club-owner');
    expect((await loadSetupWizardDraft('club-owner')).step, 0);
    expect(await setupWizardRequired('club-owner'), isFalse);
  });

  test('invalid saved draft cannot open an unknown role or page', () async {
    SharedPreferences.setMockInitialValues({
      'setup_wizard_draft_v1_account': ['99', 'unknown', 'wrong', 'wrong'],
    });
    final restored = await loadSetupWizardDraft('account');
    expect(restored.step, 5);
    expect(restored.role, 'athlete');
    expect(restored.athleteType, 'licensed');
    expect(restored.staffType, 'coach');
  });
}
