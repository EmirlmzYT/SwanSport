import 'package:flutter/material.dart';

/// Collects a club-only enrollment without claiming a federation license.
Future<bool?> showClubTrainingDialog(
  BuildContext context, {
  required String sportCode,
  String? initialKind,
  required Future<void> Function(String kind, DateTime? validUntil) onSave,
}) {
  var kind = initialKind == 'trial' ? 'trial' : 'academy';
  var validUntil = DateTime.now().add(const Duration(days: 30));
  var busy = false;
  String? error;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Kulüp içi branş kaydı'),
        content: SizedBox(
          width: 390,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Branş: $sportCode'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: kind,
                decoration: const InputDecoration(labelText: 'Üyelik türü'),
                items: const [
                  DropdownMenuItem(
                      value: 'academy', child: Text('Akademi öğrencisi')),
                  DropdownMenuItem(
                      value: 'trial', child: Text('Deneme sporcusu')),
                ],
                onChanged: busy
                    ? null
                    : (value) => setState(() => kind = value ?? kind),
              ),
              if (kind == 'trial') ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: validUntil,
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setState(() => validUntil = date);
                          }
                        },
                  icon: const Icon(Icons.event_rounded),
                  label: Text(
                    'Bitiş: ${validUntil.day}.${validUntil.month}.${validUntil.year}',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text('Bu kayıt resmî müsabaka lisansı oluşturmaz.'),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () async {
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    try {
                      await onSave(kind, kind == 'trial' ? validUntil : null);
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, true);
                      }
                    } catch (_) {
                      setState(() {
                        busy = false;
                        error =
                            'Branş kaydı kaydedilemedi. Bilgileri kontrol edin.';
                      });
                    }
                  },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    ),
  );
}
