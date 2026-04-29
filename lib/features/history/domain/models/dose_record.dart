enum RecordStatus { taken, missed, snoozed }

class DoseRecord {
  final String id;
  final String medicineName;
  final String dosage;
  final String mealLabel;
  final String mealEmoji;
  final DateTime scheduledAt;
  final DateTime? takenAt;
  final RecordStatus status;

  const DoseRecord({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.mealLabel,
    required this.mealEmoji,
    required this.scheduledAt,
    required this.takenAt,
    required this.status,
  });

  /// YYYY-MM-DD key used for date grouping.
  String get dateKey {
    final d = scheduledAt;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String get formattedScheduledTime =>
      '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')} น.';

  String get formattedTakenTime {
    if (takenAt == null) return '-';
    return '${takenAt!.hour.toString().padLeft(2, '0')}:${takenAt!.minute.toString().padLeft(2, '0')} น.';
  }

  static String formatDate(DateTime d) {
    const thaiMonths = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    const thaiDays = [
      'วันจันทร์', 'วันอังคาร', 'วันพุธ', 'วันพฤหัสบดี',
      'วันศุกร์', 'วันเสาร์', 'วันอาทิตย์',
    ];
    return '${thaiDays[d.weekday - 1]}, ${d.day} ${thaiMonths[d.month - 1]}';
  }

  static String formatDateShort(DateTime d) {
    const thaiMonths = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    return '${d.day} ${thaiMonths[d.month - 1]} ${d.year}';
  }
}
