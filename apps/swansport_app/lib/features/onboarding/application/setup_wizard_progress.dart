import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pendingKey = 'setup_wizard_pending_accounts_v1';
const _draftPrefix = 'setup_wizard_draft_v1_';

class SetupWizardDraft {
  const SetupWizardDraft({
    this.step = 0,
    this.role = 'athlete',
    this.athleteType = 'licensed',
    this.staffType = 'coach',
  });

  final int step;
  final String role;
  final String athleteType;
  final String staffType;
}

/// Restores only the current account's unfinished role guide selection.
Future<SetupWizardDraft> loadSetupWizardDraft(String accountId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList('$_draftPrefix$accountId');
    if (values == null || values.length != 4) return const SetupWizardDraft();
    final step = int.tryParse(values[0]) ?? 0;
    return SetupWizardDraft(
      step: step.clamp(0, 5),
      role: const {'athlete', 'staff', 'guardian'}.contains(values[1])
          ? values[1]
          : 'athlete',
      athleteType: const {'licensed', 'individual'}.contains(values[2])
          ? values[2]
          : 'licensed',
      staffType:
          const {'coach', 'admin'}.contains(values[3]) ? values[3] : 'coach',
    );
  } catch (_) {
    return const SetupWizardDraft();
  }
}

/// Saves progress after every page or role selection for crash-safe resume.
Future<void> saveSetupWizardDraft(
  String accountId,
  SetupWizardDraft draft,
) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_draftPrefix$accountId', [
      '${draft.step.clamp(0, 5)}',
      draft.role,
      draft.athleteType,
      draft.staffType,
    ]);
  } catch (_) {
    // A storage failure should not block navigation through the guide.
  }
}

/// Only successful registrations enter the guide queue. Existing accounts do
/// not become new users merely because a device has no local seen flag.
Future<void> queueSetupWizard(String accountId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final pending = {...?prefs.getStringList(_pendingKey), accountId};
    await prefs.setStringList(_pendingKey, pending.toList());
  } catch (_) {
    // Storage failure must not turn a successful registration into an error.
  }
}

Future<bool> setupWizardRequired(String accountId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_pendingKey) ?? []).contains(accountId) &&
        !(prefs.getBool('setup_wizard_seen_v1_$accountId') ?? false);
  } catch (_) {
    return false;
  }
}

Future<void> markSetupWizardSeen(String accountId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setup_wizard_seen_v1_$accountId', true);
    await prefs.remove('$_draftPrefix$accountId');
    final pending = (prefs.getStringList(_pendingKey) ?? [])
        .where((id) => id != accountId)
        .toList();
    await prefs.setStringList(_pendingKey, pending);
  } catch (_) {
    // The user can still leave the guide if local storage is unavailable.
  }
}

final setupWizardRequiredProvider =
    FutureProvider.autoDispose.family<bool, String>(
  (ref, accountId) => setupWizardRequired(accountId),
);
