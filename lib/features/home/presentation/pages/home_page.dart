import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kinyayang/app/theme/app_theme.dart';
import 'package:kinyayang/features/medicines/presentation/pages/add_medicine_page.dart';
import 'package:table_calendar/table_calendar.dart';

// ── Font helpers ──────────────────────────────────────────────
// _k = Kanit  (UI chrome: headings, labels, medicine names, buttons)
// _s = Sarabun (body: descriptions, captions, status text, dates)

TextStyle _k(double size, FontWeight weight, Color color, {double height = 1.4}) =>
    GoogleFonts.kanit(fontSize: size, fontWeight: weight, color: color, height: height);

TextStyle _s(double size, FontWeight weight, Color color, {double height = 1.5}) =>
    GoogleFonts.sarabun(fontSize: size, fontWeight: weight, color: color, height: height);

// ── Domain models ─────────────────────────────────────────────

enum DoseStatus { taken, due, upcoming, missed, snoozed }

class MedicineItem {
  final String id;
  final String name;
  final String dosage;
  final String instruction;

  const MedicineItem({
    required this.id,
    required this.name,
    required this.dosage,
    required this.instruction,
  });
}

class MealSchedule {
  final String mealLabel;
  final String mealEmoji;
  final String timeLabel;
  DoseStatus status;
  final List<MedicineItem> medicines;
  final String? completedAt;

  MealSchedule({
    required this.mealLabel,
    required this.mealEmoji,
    required this.timeLabel,
    required this.status,
    required this.medicines,
    this.completedAt,
  });
}

// ── Mock data (Thai strings) ───────────────────────────────────

List<MealSchedule> _buildMockSchedule() => [
      MealSchedule(
        mealLabel: 'มื้อเช้า',
        mealEmoji: '🌅',
        timeLabel: '08:00 น.',
        status: DoseStatus.taken,
        completedAt: '08:04 น.',
        medicines: const [
          MedicineItem(
            id: 'met-am',
            name: 'เมโทฟอร์มิน - Metformin',
            dosage: '500 มก.',
            instruction: 'รับประทาน 1 เม็ด หลังอาหาร',
          ),
          MedicineItem(
            id: 'lis',
            name: 'ไลซิโนพริล - Lisinopril',
            dosage: '10 มก.',
            instruction: 'รับประทาน 1 เม็ด หลังอาหาร',
          ),
        ],
      ),
      MealSchedule(
        mealLabel: 'มื้อกลางวัน',
        mealEmoji: '☀️',
        timeLabel: '12:30 น.',
        status: DoseStatus.due,
        medicines: const [
          MedicineItem(
            id: 'aml',
            name: 'แอมโลดิพีน - Amlodipine',
            dosage: '5 มก.',
            instruction: 'รับประทาน 1 เม็ด หลังอาหาร',
          ),
        ],
      ),
      MealSchedule(
        mealLabel: 'มื้อเย็น',
        mealEmoji: '🌆',
        timeLabel: '18:30 น.',
        status: DoseStatus.upcoming,
        medicines: const [
          MedicineItem(
            id: 'ato',
            name: 'อะทอร์วาสแตติน - Atorvastatin',
            dosage: '20 มก.',
            instruction: 'รับประทาน 1 เม็ด หลังอาหาร',
          ),
          MedicineItem(
            id: 'met-pm',
            name: 'เมโทฟอร์มิน - Metformin',
            dosage: '500 มก.',
            instruction: 'รับประทาน 1 เม็ด หลังอาหาร',
          ),
        ],
      ),
      MealSchedule(
        mealLabel: 'ก่อนนอน',
        mealEmoji: '🌙',
        timeLabel: '22:00 น.',
        status: DoseStatus.upcoming,
        medicines: const [
          MedicineItem(
            id: 'mel',
            name: 'เมลาโทนิน - Melatonin',
            dosage: '5 มก.',
            instruction: 'รับประทาน 1 แคปซูล ก่อนนอน',
          ),
        ],
      ),
    ];

// Mock last-7-days adherence (true = taken)
const _weekHistory = [true, true, false, true, true, true, true];
// Thai day abbreviations: จ อ พ พฤ ศ ส อา
const _weekDayLabels = ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'];

// ── Page ──────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late List<MealSchedule> _schedule;
  late AnimationController _pulseController;
  final int _streakDays = 6;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _schedule = _buildMockSchedule();
    _selectedDay = _focusedDay;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  int get _totalDoses =>
      _schedule.fold(0, (sum, s) => sum + s.medicines.length);

  int get _takenDoses => _schedule
      .where((s) => s.status == DoseStatus.taken)
      .fold(0, (sum, s) => sum + s.medicines.length);

  double get _adherenceToday =>
      _totalDoses == 0 ? 0 : _takenDoses / _totalDoses;

  String _greeting() {
    final h = TimeOfDay.now().hour;
    if (h < 12) return 'สวัสดีตอนเช้า';
    if (h < 17) return 'สวัสดีตอนบ่าย';
    return 'สวัสดีตอนเย็น';
  }

  String _todayLabel() {
    final now = DateTime.now();
    const thaiDays = [
      'วันจันทร์', 'วันอังคาร', 'วันพุธ',
      'วันพฤหัสบดี', 'วันศุกร์', 'วันเสาร์', 'วันอาทิตย์',
    ];
    const thaiMonths = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    return '${thaiDays[now.weekday - 1]}, ${now.day} ${thaiMonths[now.month - 1]}';
  }

  void _markTaken(int index) =>
      setState(() => _schedule[index].status = DoseStatus.taken);

  void _markSnoozed(int index) =>
      setState(() => _schedule[index].status = DoseStatus.snoozed);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _TopBar(greeting: _greeting(), dateLabel: _todayLabel()),

          SliverToBoxAdapter(child: _buildAdherenceCard()), // let adding a card on left side of this components, to shown just an fire streak number
          SliverToBoxAdapter(child: _buildScheduleHeader()),

          _buildQuickActionPulse(),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == _schedule.length) {
                  return const SizedBox(height: 110);
                }
                return _MealSection(
                  schedule: _schedule[index],
                  onTaken: () => _markTaken(index),
                  onSnoozed: () => _markSnoozed(index),
                );
              },
              childCount: _schedule.length + 1,
            ),
          ),

          // under this components, let adding calendar
          SliverToBoxAdapter(child: _buildCalendarSection()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home_fab',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const AddMedicinePage(),
          ),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text('เพิ่มรายการยา',
            style: GoogleFonts.kanit(fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }

  Widget _buildAdherenceCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: IntrinsicHeight(
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Streak card ───────────────────────────────────────
          Container(
            width: 90,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1B5E20),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B5E20).withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 28)),
                const SizedBox(height: 6),
                Text(
                  '$_streakDays',
                  style: _k(30, FontWeight.w900, Colors.white, height: 1.0),
                ),
                const SizedBox(height: 2),
                Text(
                  'วัน',
                  style: _s(18, FontWeight.w500,
                      Colors.white.withValues(alpha: 0.75)),
                ),
                // const SizedBox(height: 2),
                // Text(
                //   'ติดต่อกัน',
                //   style: _s(10, FontWeight.w400,
                //       Colors.white.withValues(alpha: 0.6)),
                //   textAlign: TextAlign.center,
                // ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // ── Adherence card ────────────────────────────────────
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF388E3C), Color(0xFF43A047)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(80, 80),
                              painter: _RingPainter(
                                progress: _adherenceToday,
                                foreground: Colors.white,
                                background: Colors.white24,
                                strokeWidth: 9,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${(_adherenceToday * 100).round()}%',
                                  style: _k(20, FontWeight.w800, Colors.white,
                                      height: 1.1),
                                ),
                                Text(
                                  'วันนี้',
                                  style: _s(11, FontWeight.w400,
                                      Colors.white.withValues(alpha: 0.7)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'การรับประทานยาวันนี้',
                              style: _s(13, FontWeight.w400,
                                  Colors.white.withValues(alpha: 0.8)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'รับประทานแล้ว $_takenDoses\nจาก $_totalDoses มื้อ',
                              style: _k(16, FontWeight.w700, Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      final done = _weekHistory[i];
                      final isToday = i == 6;
                      return Column(
                        children: [
                          Text(
                            _weekDayLabels[i],
                            style: _s(11, FontWeight.w500,
                                Colors.white.withValues(alpha: 0.65)),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: done
                                  ? Colors.white.withValues(
                                      alpha: isToday ? 1.0 : 0.85)
                                  : Colors.white.withValues(alpha: 0.15),
                              border: isToday
                                  ? Border.all(color: Colors.white, width: 2.5)
                                  : null,
                            ),
                            child: Icon(
                              done ? Icons.check_rounded : Icons.close_rounded,
                              size: 14,
                              color: done
                                  ? AppColors.primaryGreen
                                  : Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildScheduleHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(
        children: [
          Text('ตารางยาวันนี้',
              style: _k(20, FontWeight.w700, AppColors.textPrimary)),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.greenSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$_takenDoses / $_totalDoses มื้อ',
              style: _k(14, FontWeight.w600, AppColors.primaryGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionPulse() {
    // Find the first meal that is 'due' or 'snoozed'
    final dueIndex = _schedule.indexWhere(
        (s) => s.status == DoseStatus.due || s.status == DoseStatus.snoozed);

    final dueMeal = dueIndex != -1 ? _schedule[dueIndex] : null;

    return SliverToBoxAdapter(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: (dueIndex == -1 || dueMeal == null)
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: SizedBox(
                    width: 320,
                    height: 320,
                    child: GestureDetector(
                      onTap: () => _markTaken(dueIndex),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Pulse effect circles
                          ...List.generate(3, (index) {
                            return AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                final progress =
                                    (_pulseController.value + (index / 3)) % 1.0;
                                return Container(
                                  width: 180 + (progress * 140),
                                  height: 180 + (progress * 140),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primaryGreen
                                        .withValues(alpha: (1.0 - progress) * 0.2),
                                  ),
                                );
                              },
                            );
                          }),
                          // Main Giant Circle Button
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primaryGreen,
                                  AppColors.lightGreen
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryGreen
                                      .withValues(alpha: 0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 48),
                                const SizedBox(height: 8),
                                Text(
                                  'ทาน${dueMeal.mealLabel}แล้ว',
                                  style: _k(18, FontWeight.w700, Colors.white),
                                ),
                                Text(
                                  'แตะเพื่อบันทึก',
                                  style: _s(14, FontWeight.w400,
                                      Colors.white.withValues(alpha: 0.8)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
  Widget _buildCalendarSection() {
    final isMonth = _calendarFormat == CalendarFormat.month;

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Section header ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Pill photo thumbnail
                // ClipRRect(
                //   borderRadius: BorderRadius.circular(10),
                //   child: Image.asset(
                //     'assets/images/pill_01.jpg',
                //     width: 38,
                //     height: 38,
                //     fit: BoxFit.cover,
                //   ),
                // ),
                const SizedBox(width: 10),
                Text('ปฏิทินการทานยา',
                    style: _k(20, FontWeight.w700, AppColors.textPrimary)),
                const Spacer(),
                // Expand / collapse toggle
                GestureDetector(
                  onTap: () => setState(() {
                    _calendarFormat = isMonth
                        ? CalendarFormat.week
                        : CalendarFormat.month;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.greenSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedRotation(
                          turns: isMonth ? 0 : 0.5,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(
                            Icons.keyboard_arrow_up_rounded,
                            size: 18,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isMonth ? 'ย่อลง' : 'รายเดือน',
                          style: _k(13, FontWeight.w600, AppColors.primaryGreen),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Calendar card ────────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TableCalendar(
                locale: 'th_TH',
                firstDay: DateTime.utc(2025, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  }
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() => _calendarFormat = format);
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle:
                      _k(17, FontWeight.w700, AppColors.textPrimary),
                  leftChevronIcon: const Icon(Icons.chevron_left_rounded,
                      color: AppColors.textSecondary),
                  rightChevronIcon: const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textSecondary),
                  headerPadding:
                      const EdgeInsets.symmetric(vertical: 12),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle:
                      _s(13, FontWeight.w600, AppColors.textSecondary),
                  weekendStyle: _s(13, FontWeight.w600,
                      AppColors.red.withValues(alpha: 0.7)),
                ),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color:
                        AppColors.primaryGreen.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle:
                      _k(15, FontWeight.w700, AppColors.primaryGreen),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle:
                      _k(15, FontWeight.w700, Colors.white),
                  defaultTextStyle:
                      _s(15, FontWeight.w500, AppColors.textPrimary),
                  weekendTextStyle:
                      _s(15, FontWeight.w500, AppColors.textPrimary),
                  outsideDaysVisible: false,
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    if (date.isBefore(DateTime.now()) &&
                        date.day % 3 != 0) {
                      return Positioned(
                        bottom: 6,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: AppColors.lightGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                ),
              ),
            ),
          ),

          // ── Selected day info ────────────────────────────────
          if (_selectedDay != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 14, 25, 0),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 15, color: AppColors.textSecondary),
                  const SizedBox(width: 7),
                  Text(
                    'ข้อมูลสำคัญ: สิ้นสุดการทานยาในอีก 12 วัน (10 พ.ค.)',
                    style:
                        _s(13, FontWeight.w400, AppColors.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── App bar ───────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final String greeting;
  final String dateLabel;

  const _TopBar({required this.greeting, required this.dateLabel});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      expandedHeight: 80,
      collapsedHeight: 56,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 0, 12),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting 👋',
              style: _k(20, FontWeight.w700, AppColors.textPrimary,
                  height: 1.2),
            ),
            Text(
              dateLabel,
              style:
                  _s(12, FontWeight.w400, AppColors.textSecondary),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Badge(
            smallSize: 7,
            child: const Icon(Icons.notifications_outlined,
                color: AppColors.textPrimary),
          ),
          onPressed: () {},
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () {},
            child: CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.greenSurface,
              child: Text(
                'น',
                style: _k(14, FontWeight.w700, AppColors.primaryGreen),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Ring painter ──────────────────────────────────────────────

class _RingPainter extends CustomPainter {
  final double progress;
  final Color foreground;
  final Color background;
  final double strokeWidth;

  const _RingPainter({
    required this.progress,
    required this.foreground,
    required this.background,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = background
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = foreground
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.foreground != foreground;
}

// ── Meal section ──────────────────────────────────────────────

class _MealSection extends StatelessWidget {
  final MealSchedule schedule;
  final VoidCallback onTaken;
  final VoidCallback onSnoozed;

  const _MealSection({
    required this.schedule,
    required this.onTaken,
    required this.onSnoozed,
  });

  Color get _accentColor {
    switch (schedule.status) {
      case DoseStatus.taken:
        return AppColors.lightGreen;
      case DoseStatus.due:
      case DoseStatus.snoozed:
        return AppColors.amber;
      case DoseStatus.missed:
        return AppColors.red;
      case DoseStatus.upcoming:
        return AppColors.textSecondary;
    }
  }

  String get _statusLabel {
    switch (schedule.status) {
      case DoseStatus.taken:
        return schedule.completedAt != null
            ? 'รับประทานแล้ว · ${schedule.completedAt}'
            : 'รับประทานแล้ว';
      case DoseStatus.due:
        return 'ถึงเวลาแล้ว';
      case DoseStatus.missed:
        return 'ลืมรับประทาน';
      case DoseStatus.upcoming:
        return schedule.timeLabel;
      case DoseStatus.snoozed:
        return 'เลื่อนเวลาแล้ว';
    }
  }

  IconData get _statusIcon {
    switch (schedule.status) {
      case DoseStatus.taken:
        return Icons.check_circle_rounded;
      case DoseStatus.due:
        return Icons.alarm_rounded;
      case DoseStatus.missed:
        return Icons.cancel_rounded;
      case DoseStatus.upcoming:
        return Icons.schedule_rounded;
      case DoseStatus.snoozed:
        return Icons.snooze_rounded;
    }
  }

  bool get _isActionable =>
      schedule.status == DoseStatus.due ||
      schedule.status == DoseStatus.snoozed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Meal label row
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 7),
            child: Row(
              children: [
                // Text(schedule.mealEmoji,
                //     style: const TextStyle(fontSize: 14)),
                // const SizedBox(width: 5),
                Text(schedule.mealLabel,
                    style:
                        _k(16, FontWeight.w300, AppColors.textPrimary)),
                const SizedBox(width: 6),
                Container(
                    width: 1, height: 11, color: AppColors.divider),
                const SizedBox(width: 6),
                Icon(_statusIcon, size: 15, color: _accentColor),
                const SizedBox(width: 3),
                Text(
                  _statusLabel,
                  style: _s(15, FontWeight.w500, _accentColor),
                ),
              ],
            ),
          ),
          // Card
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isActionable
                    ? AppColors.amber.withValues(alpha: 0.45)
                    : AppColors.divider,
              ),
              boxShadow: _isActionable
                  ? [
                      BoxShadow(
                        color: AppColors.amber.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : null,
            ),
            child: Column(
              children: [
                ...schedule.medicines.asMap().entries.map((e) {
                  final isLast = e.key == schedule.medicines.length - 1;
                  return Column(
                    children: [
                      _MedicineTile(
                          medicine: e.value,
                          status: schedule.status),
                      if (!isLast)
                        const Divider(
                            height: 1,
                            indent: 68,
                            color: AppColors.divider),
                    ],
                  );
                }),
                if (_isActionable) ...[
                  const Divider(height: 1, color: AppColors.divider),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onSnoozed,
                            icon: const Icon(Icons.snooze_rounded,
                                size: 15),
                            label: Text('เลื่อน 30 นาที',
                                style: _s(15, FontWeight.w500,
                                    AppColors.textSecondary)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              side: const BorderSide(
                                  color: AppColors.divider),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: onTaken,
                            icon: const Icon(Icons.check_rounded,
                                size: 18),
                            label: Text('บันทึกการทาน',
                                style: _k(15, FontWeight.w600,
                                    Colors.white)),
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  AppColors.primaryGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Medicine tile ─────────────────────────────────────────────

class _MedicineTile extends StatelessWidget {
  final MedicineItem medicine;
  final DoseStatus status;

  const _MedicineTile(
      {required this.medicine, required this.status});

  static const _bgPalette = [
    Color(0xFFE3F2FD), Color(0xFFF3E5F5), Color(0xFFE8F5E9),
    Color(0xFFFFF8E1), Color(0xFFFFEBEE), Color(0xFFE0F2F1),
  ];

  static const _pillImages = [
    'assets/images/pill_01.jpg',
    'assets/images/pill_02.jpg',
    'assets/images/pill_03.jpg',
  ];

  Color get _pillBg =>
      _bgPalette[medicine.id.hashCode.abs() % _bgPalette.length];

  String get _pillImage =>
      _pillImages[medicine.id.hashCode.abs() % _pillImages.length];

  void _showPillModal(BuildContext context) {
    final image = _pillImage;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'pill image',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: Center(
              child: GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      image,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTaken = status == DoseStatus.taken;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showPillModal(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isTaken ? const Color(0xFFF0F0F0) : _pillBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ColorFiltered(
                  colorFilter: isTaken
                      ? const ColorFilter.matrix([
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0,      0,      0,      1, 0,
                        ])
                      : const ColorFilter.mode(
                          Colors.transparent, BlendMode.dst),
                  child: Image.asset(
                    _pillImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.name,
                  style: _k(
                    20,
                    FontWeight.w300,
                    isTaken
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ).copyWith(
                    decoration:
                        isTaken ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${medicine.dosage}  ·  ${medicine.instruction}',
                  style:
                      _s(14, FontWeight.w500, AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (isTaken)
            const Icon(Icons.check_circle_rounded,
                color: AppColors.lightGreen, size: 22)
          else if (status == DoseStatus.upcoming)
            Icon(Icons.chevron_right_rounded,
                color:
                    AppColors.textSecondary.withValues(alpha: 0.4),
                size: 20),
        ],
      ),
    );
  }
}
