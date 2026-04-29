import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kinyayang/app/theme/app_theme.dart';
import 'package:kinyayang/features/medicines/presentation/pages/add_medicine_page.dart';

TextStyle _k(double size, FontWeight weight, Color color, {double height = 1.4}) =>
    GoogleFonts.kanit(fontSize: size, fontWeight: weight, color: color, height: height);

TextStyle _s(double size, FontWeight weight, Color color, {double height = 1.5}) =>
    GoogleFonts.sarabun(fontSize: size, fontWeight: weight, color: color, height: height);

// ── Mock data model ───────────────────────────────────────────

class MedicineEntry {
  final String id;
  final String thaiName;
  final String engName;
  final String category;
  final String strength;
  final String unit;
  final String form;
  final List<String> meals;
  final bool afterMeal;
  final int doseQty;
  final int totalPills;
  final int remainingPills;
  final int alertThreshold;
  final DateTime? endDate;
  final DateTime? expiryDate;
  final String? doctor;
  final String? hospital;
  final String pillImage;

  const MedicineEntry({
    required this.id,
    required this.thaiName,
    required this.engName,
    required this.category,
    required this.strength,
    required this.unit,
    required this.form,
    required this.meals,
    required this.afterMeal,
    required this.doseQty,
    required this.totalPills,
    required this.remainingPills,
    required this.alertThreshold,
    this.endDate,
    this.expiryDate,
    this.doctor,
    this.hospital,
    required this.pillImage,
  });

  bool get isLowStock => remainingPills <= alertThreshold;
  double get stockRatio => totalPills == 0 ? 0 : remainingPills / totalPills;

  int get daysRemaining {
    if (endDate == null) return -1;
    return endDate!.difference(DateTime.now()).inDays;
  }
}

const _pillImages = [
  'assets/images/pill_01.jpg',
  'assets/images/pill_02.jpg',
  'assets/images/pill_03.jpg',
];

final _mockMedicines = [
  MedicineEntry(
    id: 'met',
    thaiName: 'เมโทฟอร์มิน',
    engName: 'Metformin',
    category: 'ยาเบาหวาน',
    strength: '500',
    unit: 'มก.',
    form: 'เม็ด',
    meals: ['มื้อเช้า', 'มื้อเย็น'],
    afterMeal: true,
    doseQty: 1,
    totalPills: 60,
    remainingPills: 30,
    alertThreshold: 10,
    endDate: DateTime(2026, 5, 10),
    expiryDate: DateTime(2027, 3, 1),
    doctor: 'นพ. สมชาย ใจดี',
    hospital: 'โรงพยาบาลรามาธิบดี',
    pillImage: _pillImages[0],
  ),
  MedicineEntry(
    id: 'lis',
    thaiName: 'ไลซิโนพริล',
    engName: 'Lisinopril',
    category: 'ยาลดความดัน',
    strength: '10',
    unit: 'มก.',
    form: 'เม็ด',
    meals: ['มื้อเช้า'],
    afterMeal: true,
    doseQty: 1,
    totalPills: 30,
    remainingPills: 28,
    alertThreshold: 7,
    endDate: DateTime(2026, 5, 10),
    expiryDate: DateTime(2026, 12, 1),
    doctor: 'นพ. สมชาย ใจดี',
    hospital: 'โรงพยาบาลรามาธิบดี',
    pillImage: _pillImages[1],
  ),
  MedicineEntry(
    id: 'aml',
    thaiName: 'แอมโลดิพีน',
    engName: 'Amlodipine',
    category: 'ยาลดความดัน',
    strength: '5',
    unit: 'มก.',
    form: 'เม็ด',
    meals: ['มื้อกลางวัน'],
    afterMeal: true,
    doseQty: 1,
    totalPills: 30,
    remainingPills: 15,
    alertThreshold: 7,
    endDate: DateTime(2026, 5, 10),
    expiryDate: DateTime(2027, 6, 1),
    doctor: 'นพ. สมชาย ใจดี',
    hospital: 'โรงพยาบาลรามาธิบดี',
    pillImage: _pillImages[2],
  ),
  MedicineEntry(
    id: 'ato',
    thaiName: 'อะทอร์วาสแตติน',
    engName: 'Atorvastatin',
    category: 'ยาลดไขมัน',
    strength: '20',
    unit: 'มก.',
    form: 'เม็ด',
    meals: ['มื้อเย็น'],
    afterMeal: true,
    doseQty: 1,
    totalPills: 30,
    remainingPills: 6,
    alertThreshold: 7,
    endDate: DateTime(2026, 5, 10),
    expiryDate: DateTime(2026, 8, 1),
    doctor: 'นพ. สมชาย ใจดี',
    hospital: 'โรงพยาบาลรามาธิบดี',
    pillImage: _pillImages[0],
  ),
  MedicineEntry(
    id: 'mel',
    thaiName: 'เมลาโทนิน',
    engName: 'Melatonin',
    category: 'วิตามิน',
    strength: '5',
    unit: 'มก.',
    form: 'แคปซูล',
    meals: ['ก่อนนอน'],
    afterMeal: false,
    doseQty: 1,
    totalPills: 30,
    remainingPills: 20,
    alertThreshold: 5,
    endDate: DateTime(2026, 5, 10),
    expiryDate: DateTime(2027, 1, 1),
    doctor: 'นพ. สมชาย ใจดี',
    hospital: 'โรงพยาบาลรามาธิบดี',
    pillImage: _pillImages[1],
  ),
];

const _mealEmojis = {
  'มื้อเช้า': '🌅',
  'มื้อกลางวัน': '☀️',
  'มื้อเย็น': '🌆',
  'ก่อนนอน': '🌙',
};

const _categoryColors = {
  'ยาเบาหวาน': Color(0xFF1565C0),
  'ยาลดความดัน': Color(0xFFC62828),
  'ยาลดไขมัน': Color(0xFF6A1B9A),
  'วิตามิน': Color(0xFF2E7D32),
  'ยานอนหลับ': Color(0xFF00695C),
  'ยาแก้ปวด': Color(0xFFF57F17),
  'อื่นๆ': Color(0xFF546E7A),
};

const _categoryBgs = {
  'ยาเบาหวาน': Color(0xFFE3F2FD),
  'ยาลดความดัน': Color(0xFFFFEBEE),
  'ยาลดไขมัน': Color(0xFFF3E5F5),
  'วิตามิน': Color(0xFFE8F5E9),
  'ยานอนหลับ': Color(0xFFE0F2F1),
  'ยาแก้ปวด': Color(0xFFFFF8E1),
  'อื่นๆ': Color(0xFFECEFF1),
};

// ── Page ──────────────────────────────────────────────────────

class MedicinesPage extends StatefulWidget {
  const MedicinesPage({super.key});

  @override
  State<MedicinesPage> createState() => _MedicinesPageState();
}

class _MedicinesPageState extends State<MedicinesPage> {
  String _search = '';
  String? _categoryFilter;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<MedicineEntry> get _filtered => _mockMedicines.where((m) {
        if (_search.isNotEmpty &&
            !m.thaiName.toLowerCase().contains(_search.toLowerCase()) &&
            !m.engName.toLowerCase().contains(_search.toLowerCase())) {
          return false;
        }
        if (_categoryFilter != null && m.category != _categoryFilter) {
          return false;
        }
        return true;
      }).toList();

  List<String> get _allCategories {
    final seen = <String>{};
    return _mockMedicines
        .map((m) => m.category)
        .where(seen.add)
        .toList();
  }

  int get _lowStockCount =>
      _mockMedicines.where((m) => m.isLowStock).length;

  @override
  Widget build(BuildContext context) {
    final medicines = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App bar ─────────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            title: Text('รายการยา',
                style: _k(20, FontWeight.w700, AppColors.textPrimary)),
            actions: [
              IconButton(
                icon: const Icon(Icons.sort_rounded,
                    color: AppColors.textSecondary),
                onPressed: () {},
              ),
            ],
          ),

          // ── Summary banner ───────────────────────────────────
          SliverToBoxAdapter(child: _buildSummary()),

          // ── Low stock alert ──────────────────────────────────
          if (_lowStockCount > 0)
            SliverToBoxAdapter(child: _buildLowStockBanner()),

          // ── Search ───────────────────────────────────────────
          SliverToBoxAdapter(child: _buildSearchBar()),

          // ── Category chips ───────────────────────────────────
          SliverToBoxAdapter(child: _buildCategoryRow()),

          // ── Empty ────────────────────────────────────────────
          if (medicines.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.medication_outlined,
                        size: 56,
                        color: AppColors.textSecondary
                            .withValues(alpha: 0.35)),
                    const SizedBox(height: 14),
                    Text('ไม่พบรายการยา',
                        style:
                            _s(17, FontWeight.w500, AppColors.textSecondary)),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _MedicineCard(medicine: medicines[i]),
                  childCount: medicines.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'medicines_fab',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const AddMedicinePage(),
          ),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text('เพิ่มยา',
            style: GoogleFonts.kanit(fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    );
  }

  Widget _buildSummary() {
    final total = _mockMedicines.length;
    final active = _mockMedicines
        .where((m) => m.daysRemaining < 0 || m.daysRemaining >= 0)
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          _SummaryChip(
            label: 'รายการยาทั้งหมด',
            value: '$total',
            color: AppColors.primaryGreen,
            bg: AppColors.greenSurface,
            icon: Icons.medication_rounded,
          ),
          const SizedBox(width: 10),
          _SummaryChip(
            label: 'กำลังใช้งาน',
            value: '$active',
            color: AppColors.teal,
            bg: const Color(0xFFE0F2F1),
            icon: Icons.check_circle_rounded,
          ),
          const SizedBox(width: 10),
          _SummaryChip(
            label: 'ใกล้หมด',
            value: '$_lowStockCount',
            color: AppColors.red,
            bg: AppColors.redSurface,
            icon: Icons.warning_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockBanner() {
    final names = _mockMedicines
        .where((m) => m.isLowStock)
        .map((m) => m.thaiName)
        .join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.redSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.red, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ยาใกล้หมด $_lowStockCount รายการ',
                      style: _k(14, FontWeight.w700, AppColors.red)),
                  Text(names,
                      style: _s(12, FontWeight.w400, AppColors.red),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: TextField(
          controller: _searchCtrl,
          style: _s(15, FontWeight.w400, AppColors.textPrimary),
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText: 'ค้นหาชื่อยา...',
            hintStyle: _s(15, FontWeight.w400, AppColors.textSecondary),
            prefixIcon: const Icon(Icons.search_rounded,
                color: AppColors.textSecondary, size: 20),
            suffixIcon: _search.isNotEmpty
                ? GestureDetector(
                    onTap: () =>
                        setState(() {
                          _search = '';
                          _searchCtrl.clear();
                        }),
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.textSecondary, size: 18),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _CategoryChip(
              label: 'ทั้งหมด',
              selected: _categoryFilter == null,
              color: AppColors.primaryGreen,
              onTap: () => setState(() => _categoryFilter = null),
            ),
            const SizedBox(width: 8),
            ..._allCategories.map((cat) {
              final color = _categoryColors[cat] ?? AppColors.textSecondary;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _CategoryChip(
                  label: cat,
                  selected: _categoryFilter == cat,
                  color: color,
                  onTap: () => setState(() =>
                      _categoryFilter = _categoryFilter == cat ? null : cat),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ── Medicine card ─────────────────────────────────────────────

class _MedicineCard extends StatelessWidget {
  final MedicineEntry medicine;

  const _MedicineCard({required this.medicine});

  void _showPillModal(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'pill',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.1),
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
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(medicine.pillImage, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catColor =
        _categoryColors[medicine.category] ?? AppColors.textSecondary;
    final catBg = _categoryBgs[medicine.category] ?? AppColors.divider;
    final daysLeft = medicine.daysRemaining;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: medicine.isLowStock
              ? AppColors.red.withValues(alpha: 0.35)
              : AppColors.divider,
          width: medicine.isLowStock ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: photo + info + action ──────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pill image
                GestureDetector(
                  onTap: () => _showPillModal(context),
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: catColor.withValues(alpha: 0.25),
                          width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(medicine.pillImage,
                          fit: BoxFit.cover),
                    ),
                  ),
                ),
                const SizedBox(width: 13),

                // Names + badges
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medicine.thaiName,
                          style: _k(17, FontWeight.w700,
                              AppColors.textPrimary)),
                      Text(medicine.engName,
                          style: _s(13, FontWeight.w400,
                              AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _Badge(
                            label: medicine.category,
                            color: catColor,
                            bg: catBg,
                          ),
                          _Badge(
                            label: medicine.form,
                            color: AppColors.textSecondary,
                            bg: AppColors.divider,
                          ),
                          _Badge(
                            label:
                                '${medicine.strength} ${medicine.unit}',
                            color: AppColors.teal,
                            bg: const Color(0xFFE0F2F1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Edit button
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 18, color: AppColors.textSecondary),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 12),

            // ── Meal schedule row ────────────────────────────
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 15, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                ...medicine.meals.map((m) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_mealEmojis[m] ?? '',
                              style: const TextStyle(fontSize: 12)),
                          const SizedBox(width: 3),
                          Text(m,
                              style: _s(12, FontWeight.w500,
                                  AppColors.textSecondary)),
                        ],
                      ),
                    )),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    medicine.afterMeal ? 'หลังอาหาร' : 'ก่อนอาหาร',
                    style: _s(11, FontWeight.w500,
                        AppColors.textSecondary),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Stock bar ────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'คงเหลือ ${medicine.remainingPills} / ${medicine.totalPills} ${medicine.form}',
                            style: _s(12, FontWeight.w500,
                                medicine.isLowStock
                                    ? AppColors.red
                                    : AppColors.textSecondary),
                          ),
                          if (medicine.isLowStock)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.warning_rounded,
                                    size: 13, color: AppColors.red),
                                const SizedBox(width: 3),
                                Text('ยาใกล้หมด',
                                    style: _k(11, FontWeight.w600,
                                        AppColors.red)),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: medicine.stockRatio,
                          minHeight: 6,
                          backgroundColor: AppColors.divider,
                          valueColor: AlwaysStoppedAnimation(
                            medicine.isLowStock
                                ? AppColors.red
                                : medicine.stockRatio > 0.5
                                    ? AppColors.primaryGreen
                                    : AppColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                // Days remaining pill
                if (daysLeft >= 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: daysLeft <= 7
                          ? AppColors.redSurface
                          : AppColors.greenSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'เหลือ $daysLeft วัน',
                      style: _k(
                          12,
                          FontWeight.w600,
                          daysLeft <= 7
                              ? AppColors.red
                              : AppColors.primaryGreen),
                    ),
                  ),
              ],
            ),

            // ── Doctor / hospital ────────────────────────────
            if (medicine.doctor != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.person_rounded,
                      size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 5),
                  Text(medicine.doctor!,
                      style: _s(12, FontWeight.w400,
                          AppColors.textSecondary)),
                  const SizedBox(width: 8),
                  const Icon(Icons.local_hospital_rounded,
                      size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      medicine.hospital ?? '',
                      style: _s(12, FontWeight.w400,
                          AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Summary chip ──────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;
  final IconData icon;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: _k(18, FontWeight.w800, color, height: 1.1)),
                Text(label,
                    style: _s(10, FontWeight.w400, color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Category filter chip ──────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: _k(13, selected ? FontWeight.w600 : FontWeight.w400,
              selected ? color : AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ── Badge ─────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _Badge(
      {required this.label, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: _k(11, FontWeight.w600, color)),
    );
  }
}
