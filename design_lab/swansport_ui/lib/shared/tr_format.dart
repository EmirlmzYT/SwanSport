/// Türkçe para, tarih, saat ve gün/ay biçimlendirme yardımcıları.
class TrFormat {
  const TrFormat._();

  static const List<String> months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> days = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  static const List<String> shortDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  /// 15500 -> "15.500,00 TL"
  static String currency(double amount, {bool decimals = true}) {
    final isNeg = amount < 0;
    final abs = amount.abs();
    final fixed = abs.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buf.write(intPart[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    final sign = isNeg ? '-' : '';
    return decimals ? '$sign${buf.toString()},$decPart TL' : '$sign${buf.toString()} TL';
  }

  /// DateTime(2026, 12, 24) -> "24 Aralık 2026"
  static String date(DateTime dt) => '${dt.day} ${months[dt.month - 1]} ${dt.year}';

  /// "24 Aralık Perşembe"
  static String dayMonthWeekday(DateTime dt) =>
      '${dt.day} ${months[dt.month - 1]} ${days[dt.weekday - 1]}';

  /// "18:30"
  static String time(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  /// "24 Ara"
  static String shortDate(DateTime dt) => '${dt.day} ${months[dt.month - 1].substring(0, 3)}';

  /// "%90"
  static String percent(num value) => '%${value.round()}';
}
