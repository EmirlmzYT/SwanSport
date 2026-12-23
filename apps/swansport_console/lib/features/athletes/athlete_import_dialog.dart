import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../app/widgets/csv_download_stub.dart'
    if (dart.library.js_interop) '../../app/widgets/csv_download_web.dart'
    as download;
import 'athlete_csv_parser.dart';

/// Opens CSV selection, preview and explicit import confirmation.
Future<bool?> showAthleteImportDialog(
  BuildContext context, {
  required Future<bool> Function(AthleteImportRow row) importRow,
}) =>
    showDialog<bool>(
      context: context,
      builder: (_) => _AthleteImportDialog(importRow: importRow),
    );

class _AthleteImportDialog extends StatefulWidget {
  const _AthleteImportDialog({required this.importRow});

  final Future<bool> Function(AthleteImportRow) importRow;

  @override
  State<_AthleteImportDialog> createState() => _AthleteImportDialogState();
}

class _AthleteImportDialogState extends State<_AthleteImportDialog> {
  AthleteImportPreview? _preview;
  String? _fileName;
  String? _message;
  bool _busy = false;
  bool _hasCreated = false;

  Future<void> _selectFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 5 * 1024 * 1024) {
        setState(() {
          _preview = null;
          _message = 'CSV dosyası 5 MB sınırını aşmamalı.';
        });
        return;
      }
      setState(() {
        _fileName = file.name;
        _preview = parseAthleteCsv(bytes);
        _message = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _preview = null;
          _message = 'CSV dosyası okunamadı.';
        });
      }
    }
  }

  Future<void> _import() async {
    final preview = _preview;
    if (_busy || preview == null || !preview.canImport) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    var created = 0;
    var skipped = 0;
    final failed = <int>[];
    for (final row in preview.rows) {
      try {
        if (await widget.importRow(row)) {
          created++;
        } else {
          skipped++;
        }
      } catch (_) {
        failed.add(row.line);
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = '$created eklendi, $skipped zaten vardı, '
          '${failed.length} başarısız.'
          '${failed.isEmpty ? '' : ' Hatalı satırlar: ${failed.join(', ')}.'}';
      _hasCreated = _hasCreated || created > 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return AlertDialog(
      title: const Text('Sporcu CSV aktar'),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Her sporcu için kulüp içinde benzersiz bir referans kodu kullan. '
                'Aynı ad farklı kişilere ait olabilir.'),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _selectFile,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('CSV seç'),
              ),
              TextButton.icon(
                onPressed: () => download.saveTextFile(
                  fileName: 'sporcu-aktarim-sablonu.csv',
                  text: '\uFEFFreferans_kodu;ad;soyad;mevki\n',
                  mimeType: 'text/csv',
                ),
                icon: const Icon(Icons.download_rounded),
                label: const Text('Şablonu indir'),
              ),
            ]),
            if (_fileName != null) ...[
              const SizedBox(height: 12),
              Text(_fileName!, style: Theme.of(context).textTheme.labelLarge),
            ],
            if (preview != null) ...[
              const SizedBox(height: 12),
              Text('${preview.rows.length} geçerli satır'),
              if (preview.errors.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView(children: [
                    for (final error in preview.errors)
                      Text(error,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                  ]),
                ),
              if (preview.rows.isNotEmpty)
                SizedBox(
                  height: 180,
                  child: ListView.builder(
                    itemCount: preview.rows.length,
                    itemBuilder: (_, index) {
                      final row = preview.rows[index];
                      return ListTile(
                        dense: true,
                        title: Text('${row.firstName} ${row.lastName}'),
                        subtitle: Text(
                            '${row.reference} · ${row.position ?? 'Mevki yok'}'),
                      );
                    },
                  ),
                ),
            ],
            if (_message != null) Text(_message!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, _hasCreated),
          child: const Text('Kapat'),
        ),
        FilledButton(
          onPressed: _busy || preview?.canImport != true ? null : _import,
          child: Text(_busy ? 'Aktarılıyor…' : 'Aktarımı onayla'),
        ),
      ],
    );
  }
}
