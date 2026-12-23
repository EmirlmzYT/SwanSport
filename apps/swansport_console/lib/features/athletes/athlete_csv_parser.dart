import 'dart:convert';

class AthleteImportRow {
  const AthleteImportRow({
    required this.line,
    required this.reference,
    required this.firstName,
    required this.lastName,
    this.position,
  });

  final int line;
  final String reference;
  final String firstName;
  final String lastName;
  final String? position;
}

class AthleteImportPreview {
  const AthleteImportPreview(this.rows, this.errors);

  final List<AthleteImportRow> rows;
  final List<String> errors;

  bool get canImport => rows.isNotEmpty && errors.isEmpty;
}

/// Parses the published semicolon CSV template without merging equal names.
AthleteImportPreview parseAthleteCsv(List<int> bytes) {
  String source;
  try {
    source = utf8.decode(bytes);
  } on FormatException {
    return const AthleteImportPreview([], ['Dosya UTF-8 biçiminde olmalı.']);
  }
  if (source.startsWith('\uFEFF')) source = source.substring(1);
  final parsed = _parseFields(source);
  if (parsed.error != null) {
    return AthleteImportPreview([], [parsed.error!]);
  }
  final records = parsed.records;
  if (records.isEmpty ||
      records.first.fields.join(';').toLowerCase() !=
          'referans_kodu;ad;soyad;mevki') {
    return const AthleteImportPreview([], [
      'Başlık referans_kodu;ad;soyad;mevki olmalı.',
    ]);
  }
  final rows = <AthleteImportRow>[];
  final errors = <String>[];
  final references = <String>{};
  for (final record in records.skip(1)) {
    final fields = record.fields.map((value) => value.trim()).toList();
    if (fields.every((value) => value.isEmpty)) continue;
    if (fields.length != 4) {
      errors.add('${record.line}. satır: Dört sütun gerekli.');
      continue;
    }
    final reference = fields[0];
    if (reference.isEmpty || reference.length > 100) {
      errors.add('${record.line}. satır: Referans kodu 1–100 karakter olmalı.');
    } else if (!references.add(reference)) {
      errors.add('${record.line}. satır: Referans kodu dosyada tekrarlanıyor.');
    }
    if (fields[1].isEmpty || fields[2].isEmpty) {
      errors.add('${record.line}. satır: Ad ve soyad gerekli.');
    }
    if (reference.isNotEmpty &&
        reference.length <= 100 &&
        fields[1].isNotEmpty &&
        fields[2].isNotEmpty) {
      rows.add(AthleteImportRow(
        line: record.line,
        reference: reference,
        firstName: fields[1],
        lastName: fields[2],
        position: fields[3].isEmpty ? null : fields[3],
      ));
    }
  }
  if (rows.isEmpty && errors.isEmpty) errors.add('Aktarılacak sporcu yok.');
  return AthleteImportPreview(rows, errors);
}

class _Record {
  const _Record(this.line, this.fields);
  final int line;
  final List<String> fields;
}

class _Parsed {
  const _Parsed(this.records, this.error);
  final List<_Record> records;
  final String? error;
}

/// Reads quoted fields and CRLF/LF records with their original line numbers.
_Parsed _parseFields(String source) {
  final records = <_Record>[];
  var fields = <String>[];
  var field = StringBuffer();
  var quoted = false;
  var line = 1;
  var recordLine = 1;
  for (var i = 0; i < source.length; i++) {
    final char = source[i];
    if (char == '"') {
      if (quoted && i + 1 < source.length && source[i + 1] == '"') {
        field.write('"');
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (char == ';' && !quoted) {
      fields.add(field.toString());
      field = StringBuffer();
    } else if ((char == '\n' || char == '\r') && !quoted) {
      fields.add(field.toString());
      records.add(_Record(recordLine, fields));
      fields = [];
      field = StringBuffer();
      if (char == '\r' && i + 1 < source.length && source[i + 1] == '\n') i++;
      line++;
      recordLine = line;
    } else {
      field.write(char);
      if (char == '\n') line++;
    }
  }
  if (quoted) return const _Parsed([], 'CSV dosyasında kapanmamış tırnak var.');
  if (field.isNotEmpty || fields.isNotEmpty) {
    fields.add(field.toString());
    records.add(_Record(recordLine, fields));
  }
  return _Parsed(records, null);
}
