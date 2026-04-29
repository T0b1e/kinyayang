import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kinyayang/app/theme/app_theme.dart';

TextStyle _k(double size, FontWeight weight, Color color, {double height = 1.4}) =>
    GoogleFonts.kanit(fontSize: size, fontWeight: weight, color: color, height: height);

TextStyle _s(double size, FontWeight weight, Color color, {double height = 1.5}) =>
    GoogleFonts.sarabun(fontSize: size, fontWeight: weight, color: color, height: height);

// ── Constants ─────────────────────────────────────────────────

const _categories = [
  ('ยาลดความดัน', Icons.favorite_rounded),
  ('ยาเบาหวาน', Icons.water_drop_rounded),
  ('ยาลดไขมัน', Icons.monitor_heart_rounded),
  ('ยานอนหลับ', Icons.bedtime_rounded),
  ('วิตามิน', Icons.star_rounded),
  ('ยาแก้ปวด', Icons.healing_rounded),
  ('อื่นๆ', Icons.more_horiz_rounded),
];

const _forms = ['เม็ด', 'แคปซูล', 'น้ำเชื่อม', 'ยาพ่น', 'ยาทา', 'อื่นๆ'];

const _units = ['มก.', 'มล.', 'IU', 'mcg', '%'];

const _meals = [
  ('มื้อเช้า', '🌅'),
  ('มื้อกลางวัน', '☀️'),
  ('มื้อเย็น', '🌆'),
  ('ก่อนนอน', '🌙'),
];

// ── Page ──────────────────────────────────────────────────────

class AddMedicinePage extends StatefulWidget {
  const AddMedicinePage({super.key});

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Photo
  String _photoAsset = 'assets/images/pill_01.jpg';
  int _photoIndex = 0;

  // Basic info
  final _thaiNameCtrl = TextEditingController();
  final _engNameCtrl = TextEditingController();
  String? _category;
  final _strengthCtrl = TextEditingController();
  String _unit = 'มก.';
  String? _form;

  // Schedule
  int _doseQty = 1;
  final Set<String> _selectedMeals = {};
  bool _afterMeal = true;

  // Duration
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime? _expiryDate;

  // Inventory
  final _totalPillsCtrl = TextEditingController();
  final _alertThresholdCtrl = TextEditingController();

  // Doctor info
  final _doctorCtrl = TextEditingController();
  final _hospitalCtrl = TextEditingController();

  // Notes
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _thaiNameCtrl.dispose();
    _engNameCtrl.dispose();
    _strengthCtrl.dispose();
    _totalPillsCtrl.dispose();
    _alertThresholdCtrl.dispose();
    _doctorCtrl.dispose();
    _hospitalCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // ── Date picker helper ────────────────────────────────────────

  Future<DateTime?> _pickDate({DateTime? initial, DateTime? first, DateTime? last}) =>
      showDatePicker(
        context: context,
        initialDate: initial ?? DateTime.now(),
        firstDate: first ?? DateTime(2020),
        lastDate: last ?? DateTime(2035),
        builder: (ctx, child) => Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        ),
      );

  String _fmt(DateTime? d) {
    if (d == null) return 'เลือกวันที่';
    const months = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year + 543}';
  }

  // ── Submit ────────────────────────────────────────────────────

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      _showSnack('กรุณาเลือกประเภทยา');
      return;
    }
    if (_form == null) {
      _showSnack('กรุณาเลือกรูปแบบยา');
      return;
    }
    if (_selectedMeals.isEmpty) {
      _showSnack('กรุณาเลือกมื้ออาหารอย่างน้อย 1 มื้อ');
      return;
    }
    // TODO: persist to data layer
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('บันทึกรายการยาเรียบร้อย',
            style: GoogleFonts.sarabun(fontSize: 15)),
        backgroundColor: AppColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.sarabun(fontSize: 14)),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('เพิ่มรายการยา',
            style: _k(20, FontWeight.w700, AppColors.textPrimary)),
        actions: [
          TextButton(
            onPressed: _submit,
            child: Text('บันทึก',
                style: _k(16, FontWeight.w700, AppColors.primaryGreen)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            _buildPhotoSection(),
            _buildSection('ข้อมูลยา', [
              _buildTextField(_thaiNameCtrl, 'ชื่อยาภาษาไทย',
                  hint: 'เช่น เมโทฟอร์มิน', required: true),
              _buildTextField(_engNameCtrl, 'ชื่อสามัญ / ภาษาอังกฤษ',
                  hint: 'เช่น Metformin'),
              _buildCategoryPicker(),
              _buildStrengthRow(),
              _buildFormPicker(),
            ]),
            _buildSection('ตารางการรับประทาน', [
              _buildDoseQtyRow(),
              _buildMealPicker(),
              _buildMealTimingToggle(),
            ]),
            _buildSection('ระยะเวลาการรักษา', [
              _buildDateRow('วันเริ่มต้น', _startDate, Icons.play_arrow_rounded,
                  AppColors.primaryGreen, () async {
                final d = await _pickDate(first: DateTime(2020), last: DateTime(2035));
                if (d != null) setState(() => _startDate = d);
              }),
              _buildDateRow('วันสิ้นสุด', _endDate, Icons.stop_rounded,
                  AppColors.red, () async {
                final d = await _pickDate(
                  initial: _startDate,
                  first: _startDate ?? DateTime.now(),
                  last: DateTime(2035),
                );
                if (d != null) setState(() => _endDate = d);
              }),
              _buildDateRow('วันหมดอายุของยา', _expiryDate,
                  Icons.warning_amber_rounded, AppColors.amber, () async {
                final d = await _pickDate(
                    first: DateTime.now(), last: DateTime(2040));
                if (d != null) setState(() => _expiryDate = d);
              }),
            ]),
            _buildSection('คลังยา', [
              _buildTextField(_totalPillsCtrl, 'จำนวนยาทั้งหมด',
                  hint: 'เช่น 30',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  suffix: 'เม็ด/หน่วย'),
              _buildTextField(_alertThresholdCtrl, 'แจ้งเตือนเมื่อยาเหลือ',
                  hint: 'เช่น 7',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  suffix: 'เม็ด/หน่วย'),
            ]),
            _buildSection('ข้อมูลแพทย์', [
              _buildTextField(_doctorCtrl, 'แพทย์ผู้สั่งยา',
                  hint: 'เช่น นพ. สมชาย ใจดี',
                  prefixIcon: Icons.person_rounded),
              _buildTextField(_hospitalCtrl, 'โรงพยาบาล / คลินิก',
                  hint: 'เช่น โรงพยาบาลรามาธิบดี',
                  prefixIcon: Icons.local_hospital_rounded),
            ]),
            _buildSection('หมายเหตุ', [
              _buildTextField(_notesCtrl, 'คำแนะนำพิเศษ / หมายเหตุ',
                  hint: 'เช่น ห้ามรับประทานกับนม หรือ แอลกอฮอล์',
                  maxLines: 4),
            ]),
          ],
        ),
      ),
    );
  }

  // ── Photo section ─────────────────────────────────────────────

  Widget _buildPhotoSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _photoIndex = (_photoIndex + 1) % 3;
              _photoAsset = 'assets/images/pill_0${_photoIndex + 1}.jpg';
            }),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.primaryGreen.withValues(alpha: 0.4),
                        width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child:
                        Image.asset(_photoAsset, fit: BoxFit.cover),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('แตะเพื่อเปลี่ยนรูปภาพยา',
              style: _s(13, FontWeight.w400, AppColors.textSecondary)),
        ],
      ),
    );
  }

  // ── Section wrapper ───────────────────────────────────────────

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(title,
                  style:
                      _k(17, FontWeight.w700, AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children
                  .expand((w) => [w, const SizedBox(height: 14)])
                  .toList()
                ..removeLast(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Text field ────────────────────────────────────────────────

  Widget _buildTextField(
    TextEditingController ctrl,
    String label, {
    String hint = '',
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter> inputFormatters = const [],
    String? suffix,
    IconData? prefixIcon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: _s(14, FontWeight.w600, AppColors.textPrimary)),
            if (required)
              Text(' *', style: _s(14, FontWeight.w600, AppColors.red)),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          style: _s(15, FontWeight.w400, AppColors.textPrimary),
          validator: required
              ? (v) => (v == null || v.trim().isEmpty) ? 'กรุณากรอกข้อมูล' : null
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: _s(14, FontWeight.w400, AppColors.textSecondary),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon,
                    size: 18, color: AppColors.textSecondary)
                : null,
            suffixText: suffix,
            suffixStyle: _s(13, FontWeight.w400, AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: AppColors.primaryGreen, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.red),
            ),
          ),
        ),
      ],
    );
  }

  // ── Category picker ───────────────────────────────────────────

  Widget _buildCategoryPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('ประเภทยา',
                style: _s(14, FontWeight.w600, AppColors.textPrimary)),
            Text(' *', style: _s(14, FontWeight.w600, AppColors.red)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories.map((c) {
            final selected = _category == c.$1;
            return GestureDetector(
              onTap: () => setState(() => _category = c.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryGreen
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? AppColors.primaryGreen
                        : AppColors.divider,
                    width: selected ? 0 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(c.$2,
                        size: 14,
                        color: selected
                            ? Colors.white
                            : AppColors.textSecondary),
                    const SizedBox(width: 5),
                    Text(
                      c.$1,
                      style: _k(
                        13,
                        selected ? FontWeight.w600 : FontWeight.w400,
                        selected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Strength + unit ───────────────────────────────────────────

  Widget _buildStrengthRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ขนาดยา (Dosage Strength)',
            style: _s(14, FontWeight.w600, AppColors.textPrimary)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _strengthCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: _s(15, FontWeight.w400, AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'เช่น 500',
                  hintStyle: _s(14, FontWeight.w400, AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primaryGreen, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _unit,
                  items: _units
                      .map((u) => DropdownMenuItem(
                            value: u,
                            child: Text(u,
                                style: _s(14, FontWeight.w500,
                                    AppColors.textPrimary)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _unit = v!),
                  icon: const Icon(Icons.expand_more_rounded,
                      color: AppColors.textSecondary, size: 18),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Form picker ───────────────────────────────────────────────

  Widget _buildFormPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('รูปแบบยา',
                style: _s(14, FontWeight.w600, AppColors.textPrimary)),
            Text(' *', style: _s(14, FontWeight.w600, AppColors.red)),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _forms.map((f) {
            final selected = _form == f;
            return GestureDetector(
              onTap: () => setState(() => _form = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.greenSurface
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? AppColors.primaryGreen
                        : AppColors.divider,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  f,
                  style: _k(
                    13,
                    selected ? FontWeight.w600 : FontWeight.w400,
                    selected
                        ? AppColors.primaryGreen
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Dose quantity stepper ─────────────────────────────────────

  Widget _buildDoseQtyRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('จำนวนต่อครั้ง',
                  style: _s(14, FontWeight.w600, AppColors.textPrimary)),
              Text('เม็ด / แคปซูล / หน่วย',
                  style: _s(12, FontWeight.w400, AppColors.textSecondary)),
            ],
          ),
        ),
        Row(
          children: [
            _StepBtn(
              icon: Icons.remove_rounded,
              onTap: _doseQty > 1
                  ? () => setState(() => _doseQty--)
                  : null,
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18),
              child: Text('$_doseQty',
                  style: _k(22, FontWeight.w700, AppColors.textPrimary)),
            ),
            _StepBtn(
              icon: Icons.add_rounded,
              onTap: _doseQty < 10
                  ? () => setState(() => _doseQty++)
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  // ── Meal picker ───────────────────────────────────────────────

  Widget _buildMealPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('มื้ออาหาร',
                style: _s(14, FontWeight.w600, AppColors.textPrimary)),
            Text(' *', style: _s(14, FontWeight.w600, AppColors.red)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: _meals.map((m) {
            final selected = _selectedMeals.contains(m.$1);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _selectedMeals.remove(m.$1);
                    } else {
                      _selectedMeals.add(m.$1);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.greenSurface
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryGreen
                            : AppColors.divider,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(m.$2,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 3),
                        Text(
                          m.$1.replaceAll('มื้อ', ''),
                          style: _k(
                            10,
                            selected ? FontWeight.w600 : FontWeight.w400,
                            selected
                                ? AppColors.primaryGreen
                                : AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Before/after meal toggle ──────────────────────────────────

  Widget _buildMealTimingToggle() {
    return Row(
      children: [
        Expanded(
          child: Text('เวลาที่รับประทาน',
              style: _s(14, FontWeight.w600, AppColors.textPrimary)),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              _ToggleBtn(
                label: 'ก่อนอาหาร',
                selected: !_afterMeal,
                onTap: () => setState(() => _afterMeal = false),
              ),
              _ToggleBtn(
                label: 'หลังอาหาร',
                selected: _afterMeal,
                onTap: () => setState(() => _afterMeal = true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Date row ──────────────────────────────────────────────────

  Widget _buildDateRow(String label, DateTime? value, IconData icon,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: _s(13, FontWeight.w400, AppColors.textSecondary)),
                Text(
                  _fmt(value),
                  style: _k(
                    15,
                    FontWeight.w600,
                    value != null ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
            size: 20,
          ),
        ],
      ),
    );
  }
}

// ── Step button ───────────────────────────────────────────────

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? AppColors.greenSurface : AppColors.divider,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.primaryGreen : AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ── Toggle button ─────────────────────────────────────────────

class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleBtn(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? AppColors.primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: _k(
            13,
            selected ? FontWeight.w600 : FontWeight.w400,
            selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
