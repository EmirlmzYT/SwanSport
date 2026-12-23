import 'package:flutter/material.dart';

/// Opens the existing roster creation service through a validated form.
Future<bool?> showAddAthleteDialog(
  BuildContext context, {
  required Future<void> Function(
          String firstName, String lastName, String? position)
      onSave,
}) =>
    showDialog<bool>(
      context: context,
      builder: (_) => _AddAthleteDialog(onSave: onSave),
    );

class _AddAthleteDialog extends StatefulWidget {
  const _AddAthleteDialog({required this.onSave});

  final Future<void> Function(String, String, String?) onSave;

  @override
  State<_AddAthleteDialog> createState() => _AddAthleteDialogState();
}

class _AddAthleteDialogState extends State<_AddAthleteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _position = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _position.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final position = _position.text.trim();
      await widget.onSave(
        _firstName.text.trim(),
        _lastName.text.trim(),
        position.isEmpty ? null : position,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Sporcu kaydedilemedi. Yetkini ve bağlantını kontrol et.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Sporcu ekle'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _firstName,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Ad'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ad gerekli.'
                      : null,
                ),
                TextFormField(
                  controller: _lastName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Soyad'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Soyad gerekli.'
                      : null,
                ),
                TextFormField(
                  controller: _position,
                  decoration:
                      const InputDecoration(labelText: 'Mevki (isteğe bağlı)'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Kaydediliyor…' : 'Kaydet'),
          ),
        ],
      );
}
