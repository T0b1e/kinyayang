import 'package:kinyayang/features/history/domain/models/dose_record.dart';

// 7 days of realistic mock dose history (newest first).
// Anchor: April 29, 2026.
List<DoseRecord> get mockHistory {
  final base = DateTime(2026, 4, 29);

  DateTime day(int daysAgo) =>
      DateTime(base.year, base.month, base.day - daysAgo);

  DoseRecord t(
    DateTime d,
    String id,
    String med,
    String dose,
    String meal,
    String emoji,
    int sH, // scheduled hour
    int tH,
    int tM, // taken time
  ) =>
      DoseRecord(
        id: '${id}_${d.day}',
        medicineName: med,
        dosage: dose,
        mealLabel: meal,
        mealEmoji: emoji,
        scheduledAt: DateTime(d.year, d.month, d.day, sH),
        takenAt: DateTime(d.year, d.month, d.day, tH, tM),
        status: RecordStatus.taken,
      );

  DoseRecord m(
    DateTime d,
    String id,
    String med,
    String dose,
    String meal,
    String emoji,
    int sH,
  ) =>
      DoseRecord(
        id: '${id}_${d.day}_miss',
        medicineName: med,
        dosage: dose,
        mealLabel: meal,
        mealEmoji: emoji,
        scheduledAt: DateTime(d.year, d.month, d.day, sH),
        takenAt: null,
        status: RecordStatus.missed,
      );

  return [
    // ── April 29 (today) — morning done, rest pending ───────────
    t(day(0), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  4),
    t(day(0), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8,  8,  4),

    // ── April 28 — full adherence ────────────────────────────────
    t(day(1), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  7),
    t(day(1), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8,  8,  7),
    t(day(1), 'aml',  'แอมโลดิพีน - Amlodipine',   '5 มก.',    'มื้อกลางวัน',   '☀️', 12, 12, 35),
    t(day(1), 'ato',  'อะทอร์วาสแตติน - Atorvastatin', '20 มก.',   'มื้อเย็น',      '🌆', 18, 18, 42),
    t(day(1), 'metp', 'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเย็น',      '🌆', 18, 18, 42),
    t(day(1), 'mel',  'เมลาโทนิน - Melatonin',      '5 มก.',    'ก่อนนอน',       '🌙', 22, 22, 15),

    // ── April 27 — missed lunch ──────────────────────────────────
    t(day(2), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  12),
    t(day(2), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8,  8,  12),
    m(day(2), 'aml',  'แอมโลดิพีน - Amlodipine',   '5 มก.',    'มื้อกลางวัน',   '☀️', 12),
    t(day(2), 'ato',  'อะทอร์วาสแตติน - Atorvastatin', '20 มก.',   'มื้อเย็น',      '🌆', 18, 18, 30),
    t(day(2), 'metp', 'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเย็น',      '🌆', 18, 18, 30),
    t(day(2), 'mel',  'เมลาโทนิน - Melatonin',      '5 มก.',    'ก่อนนอน',       '🌙', 22, 22,  8),

    // ── April 26 — missed bedtime ────────────────────────────────
    t(day(3), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  3),
    t(day(3), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8,  8,  3),
    t(day(3), 'aml',  'แอมโลดิพีน - Amlodipine',   '5 มก.',    'มื้อกลางวัน',   '☀️', 12, 12, 45),
    t(day(3), 'ato',  'อะทอร์วาสแตติน - Atorvastatin', '20 มก.',   'มื้อเย็น',      '🌆', 18, 19,  2),
    t(day(3), 'metp', 'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเย็น',      '🌆', 18, 19,  2),
    m(day(3), 'mel',  'เมลาโทนิน - Melatonin',      '5 มก.',    'ก่อนนอน',       '🌙', 22),

    // ── April 25 — full adherence ────────────────────────────────
    t(day(4), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  20),
    t(day(4), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8,  8,  20),
    t(day(4), 'aml',  'แอมโลดิพีน - Amlodipine',   '5 มก.',    'มื้อกลางวัน',   '☀️', 12, 13,  5),
    t(day(4), 'ato',  'อะทอร์วาสแตติน - Atorvastatin', '20 มก.',   'มื้อเย็น',      '🌆', 18, 18, 55),
    t(day(4), 'metp', 'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเย็น',      '🌆', 18, 18, 55),
    t(day(4), 'mel',  'เมลาโทนิน - Melatonin',      '5 มก.',    'ก่อนนอน',       '🌙', 22, 22, 30),

    // ── April 24 — missed breakfast Lisinopril ───────────────────
    t(day(5), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  5),
    m(day(5), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8),
    t(day(5), 'aml',  'แอมโลดิพีน - Amlodipine',   '5 มก.',    'มื้อกลางวัน',   '☀️', 12, 12, 30),
    t(day(5), 'ato',  'อะทอร์วาสแตติน - Atorvastatin', '20 มก.',   'มื้อเย็น',      '🌆', 18, 18, 40),
    t(day(5), 'metp', 'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเย็น',      '🌆', 18, 18, 40),
    t(day(5), 'mel',  'เมลาโทนิน - Melatonin',      '5 มก.',    'ก่อนนอน',       '🌙', 22, 22,  0),

    // ── April 23 — full adherence ────────────────────────────────
    t(day(6), 'met',  'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเช้า',      '🌅', 8,  8,  10),
    t(day(6), 'lis',  'ไลซิโนพริล - Lisinopril',    '10 มก.',   'มื้อเช้า',      '🌅', 8,  8,  10),
    t(day(6), 'aml',  'แอมโลดิพีน - Amlodipine',   '5 มก.',    'มื้อกลางวัน',   '☀️', 12, 12, 20),
    t(day(6), 'ato',  'อะทอร์วาสแตติน - Atorvastatin', '20 มก.',   'มื้อเย็น',      '🌆', 18, 18, 45),
    t(day(6), 'metp', 'เมโทฟอร์มิน - Metformin',   '500 มก.',  'มื้อเย็น',      '🌆', 18, 18, 45),
    t(day(6), 'mel',  'เมลาโทนิน - Melatonin',      '5 มก.',    'ก่อนนอน',       '🌙', 22, 22, 10),
  ];
}
