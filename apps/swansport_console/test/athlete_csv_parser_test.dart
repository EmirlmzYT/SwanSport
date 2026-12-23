import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_console/features/athletes/athlete_csv_parser.dart';

void main() {
  test('UTF-8 BOM, Türkçe karakter ve alıntılı mevkiyi okur', () {
    final preview = parseAthleteCsv(utf8.encode(
      '\uFEFFreferans_kodu;ad;soyad;mevki\r\n'
      'A-01;Çağla;Işık;"Orta; saha"\r\n'
      'A-02;Çağla;Işık;Kaleci\r\n',
    ));
    expect(preview.canImport, isTrue);
    expect(preview.rows.length, 2);
    expect(preview.rows.first.position, 'Orta; saha');
    expect(preview.rows.last.reference, 'A-02');
  });

  test('aynı referansı dosya içinde reddeder, adı kimlik saymaz', () {
    final preview = parseAthleteCsv(utf8.encode(
      'referans_kodu;ad;soyad;mevki\n'
      'A-01;Ada;Yalın;\n'
      'A-01;Ada;Yalın;\n',
    ));
    expect(preview.canImport, isFalse);
    expect(preview.errors.single, contains('tekrarlanıyor'));
  });

  test('eksik alan ve bozuk başlığı satır numarasıyla bildirir', () {
    final preview = parseAthleteCsv(utf8.encode(
      'referans_kodu;ad;soyad;mevki\n'
      'A-01;Ada;;Kaleci\n',
    ));
    expect(preview.canImport, isFalse);
    expect(preview.errors.single, contains('2. satır'));
    expect(
        parseAthleteCsv(utf8.encode('ad;soyad\nAda;Yalın')).canImport, isFalse);
  });

  test('geçersiz UTF-8 ve kapanmamış tırnağı reddeder', () {
    expect(parseAthleteCsv([0xff]).errors.single, contains('UTF-8'));
    expect(
      parseAthleteCsv(
              utf8.encode('referans_kodu;ad;soyad;mevki\nA;"Ada;Yalın;'))
          .errors
          .single,
      contains('tırnak'),
    );
  });
}
