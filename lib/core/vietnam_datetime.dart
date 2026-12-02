abstract final class VietnamDateTime {
  static const _offset = Duration(hours: 7);

  static String formatDateTime(DateTime value) =>
      formatIso(value.toIso8601String());

  static String formatIso(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;

    final vietnamTime = parsed.toUtc().add(_offset);
    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return '${twoDigits(vietnamTime.hour)}:${twoDigits(vietnamTime.minute)} '
        '${twoDigits(vietnamTime.day)}/${twoDigits(vietnamTime.month)}/'
        '${vietnamTime.year}';
  }
}
