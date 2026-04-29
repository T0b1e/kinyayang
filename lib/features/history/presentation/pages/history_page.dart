import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kinyayang/app/theme/app_theme.dart';
import 'package:kinyayang/features/history/data/mock_history_data.dart';
import 'package:kinyayang/features/history/domain/models/dose_record.dart';
import 'package:kinyayang/features/history/services/pdf_export_service.dart';

TextStyle _k(double size, FontWeight weight, Color color, {double height = 1.4}) =>
    GoogleFonts.kanit(fontSize: size, fontWeight: weight, color: color, height: height);

TextStyle _s(double size, FontWeight weight, Color color, {double height = 1.5}) =>
    GoogleFonts.sarabun(fontSize: size, fontWeight: weight, color: color, height: height);

// ── Pill images (cycled by medicine name hash) ────────────────
const _pillImages = [
  'assets/images/pill_01.jpg',
  'assets/images/pill_02.jpg',
  'assets/images/pill_03.jpg',
];
String _pillImageFor(String name) =>
    _pillImages[name.hashCode.abs() % _pillImages.length];

// ── Unique medicine names extracted from records ──────────────
List<String> _uniqueMedicineNames(List<DoseRecord> records) {
  final seen = <String>{};
  final names = <String>[];
  for (final r in records) {
    if (seen.add(r.medicineName)) names.add(r.medicineName);
  }
  names.sort();
  return names;
}

// ── Page ──────────────────────────────────────────────────────

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _all = mockHistory;

  // Filters
  RecordStatus? _statusFilter;
  String _searchQuery = '';
  DateTime? _dateFilter;
  String? _medicineFilter;

  bool _showAll = false;
  static const _pageSize = 7;

  bool _exporting = false;

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Derived / filtered list ───────────────────────────────────

  List<DoseRecord> get _filtered {
    return _all.where((r) {
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (_searchQuery.isNotEmpty &&
          !r.medicineName.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      if (_dateFilter != null) {
        final d = r.scheduledAt;
        final f = _dateFilter!;
        if (d.year != f.year || d.month != f.month || d.day != f.day) {
          return false;
        }
      }
      if (_medicineFilter != null && r.medicineName != _medicineFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  int get _takenCount => _all.where((r) => r.status == RecordStatus.taken).length;
  int get _missedCount => _all.where((r) => r.status == RecordStatus.missed).length;
  int get _totalCount => _all.length;
  int get _adherencePct =>
      _totalCount == 0 ? 0 : ((_takenCount / _totalCount) * 100).round();

  List<MapEntry<String, List<DoseRecord>>> get _grouped {
    final map = <String, List<DoseRecord>>{};
    for (final r in _filtered) {
      map.putIfAbsent(r.dateKey, () => []).add(r);
    }
    return map.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
  }

  List<_SliverItem> get _sliverItems {
    final items = <_SliverItem>[];
    var recordCount = 0;
    for (final entry in _grouped) {
      final date = DateTime.parse(entry.key);
      final records = _showAll
          ? entry.value
          : entry.value.take((_pageSize - recordCount).clamp(0, entry.value.length)).toList();
      if (records.isEmpty) break;
      items.add(_SliverItem.header(DoseRecord.formatDate(date)));
      for (final r in records) {
        items.add(_SliverItem.record(r));
        recordCount++;
        if (!_showAll && recordCount >= _pageSize) return items;
      }
    }
    return items;
  }

  bool get _hasMore {
    var total = 0;
    for (final entry in _grouped) {
      total += entry.value.length;
    }
    return !_showAll && total > _pageSize;
  }

  // ── Helpers ───────────────────────────────────────────────────

  void _clearAllFilters() {
    setState(() {
      _statusFilter = null;
      _searchQuery = '';
      _dateFilter = null;
      _medicineFilter = null;
      _searchController.clear();
    });
  }

  bool get _hasActiveFilter =>
      _statusFilter != null ||
      _searchQuery.isNotEmpty ||
      _dateFilter != null ||
      _medicineFilter != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      locale: const Locale('th', 'TH'),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.primaryGreen,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateFilter = picked);
  }

  Future<void> _pickMedicine() async {
    final names = _uniqueMedicineNames(_all);
    final chosen = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _MedicinePickerSheet(names: names),
    );
    if (chosen != null) setState(() => _medicineFilter = chosen);
  }

  // ── PDF export ────────────────────────────────────────────────

  Future<void> _exportPdf() async {
    setState(() => _exporting = true);
    try {
      await PdfExportService.share(
        records: _all,
        patientName: 'นรกอร์น',
        dateRange: DateTimeRange(
          start: DateTime(2026, 4, 23),
          end: DateTime(2026, 4, 29),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ไม่สามารถสร้าง PDF ได้: $e',
                style: GoogleFonts.sarabun()),
            backgroundColor: AppColors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final items = _sliverItems;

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
            title: Text('ประวัติการรับประทานยา',
                style: _k(20, FontWeight.w700, AppColors.textPrimary)),
            actions: [
              _exporting
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    )
                  : IconButton(
                      tooltip: 'ส่งออก PDF',
                      icon: const Icon(Icons.picture_as_pdf_rounded,
                          color: AppColors.primaryGreen),
                      onPressed: _exportPdf,
                    ),
            ],
          ),

          // ── Summary stats ────────────────────────────────────
          SliverToBoxAdapter(child: _buildSummaryRow()),

          // ── Search bar ───────────────────────────────────────
          SliverToBoxAdapter(child: _buildSearchBar()),

          // ── Filter row ───────────────────────────────────────
          SliverToBoxAdapter(child: _buildFilterRow()),

          // ── Active filter chips ──────────────────────────────
          if (_hasActiveFilter)
            SliverToBoxAdapter(child: _buildActiveFilters()),

          // ── Empty state ──────────────────────────────────────
          if (items.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 52,
                        color: AppColors.textSecondary.withValues(alpha: 0.4)),
                    const SizedBox(height: 14),
                    Text('ไม่มีรายการที่ตรงกัน',
                        style: _s(17, FontWeight.w500, AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _clearAllFilters,
                      child: Text('ล้างตัวกรอง',
                          style: _k(15, FontWeight.w600, AppColors.primaryGreen)),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final item = items[i];
                  return item.isHeader
                      ? _DateHeader(label: item.label!)
                      : _RecordTile(record: item.record!);
                },
                childCount: items.length,
              ),
            ),
            SliverToBoxAdapter(
              child: _hasMore
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _showAll = true),
                        icon: const Icon(Icons.expand_more_rounded,
                            color: AppColors.primaryGreen),
                        label: Text('ดูเพิ่มเติม',
                            style: _k(15, FontWeight.w600,
                                AppColors.primaryGreen)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.primaryGreen, width: 1.5),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    )
                  : const SizedBox(height: 32),
            ),
          ],
        ],
      ),
    );
  }

  // ── Summary row ───────────────────────────────────────────────

  Widget _buildSummaryRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          _StatChip(
            label: 'ทั้งหมด',
            value: '$_totalCount',
            color: AppColors.textSecondary,
            bg: AppColors.divider,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'รับประทาน',
            value: '$_takenCount',
            color: AppColors.primaryGreen,
            bg: AppColors.greenSurface,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: 'ลืม',
            value: '$_missedCount',
            color: AppColors.red,
            bg: AppColors.redSurface,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$_adherencePct%',
                    style: _k(16, FontWeight.w800, Colors.white, height: 1.2)),
                const SizedBox(width: 5),
                Text('ปฏิบัติตาม',
                    style: _s(12, FontWeight.w400,
                        Colors.white.withValues(alpha: 0.9))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Search bar ────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: TextField(
                controller: _searchController,
                style: _s(15, FontWeight.w400, AppColors.textPrimary),
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'ค้นหาชื่อยา...',
                  hintStyle:
                      _s(15, FontWeight.w400, AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textSecondary, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? GestureDetector(
                          onTap: () => setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          }),
                          child: const Icon(Icons.close_rounded,
                              color: AppColors.textSecondary, size: 18),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Date filter button
          _IconFilterBtn(
            icon: Icons.calendar_month_rounded,
            active: _dateFilter != null,
            onTap: _pickDate,
            tooltip: 'กรองตามวันที่',
          ),
          const SizedBox(width: 8),
          // Medicine filter button
          _IconFilterBtn(
            icon: Icons.medication_rounded,
            active: _medicineFilter != null,
            onTap: _pickMedicine,
            tooltip: 'กรองตามชื่อยา',
          ),
        ],
      ),
    );
  }

  // ── Status filter chips ───────────────────────────────────────

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: 'ทั้งหมด',
              selected: _statusFilter == null,
              onTap: () => setState(() => _statusFilter = null),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: '✅  รับประทานแล้ว',
              selected: _statusFilter == RecordStatus.taken,
              onTap: () => setState(() => _statusFilter = RecordStatus.taken),
              selectedColor: AppColors.primaryGreen,
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: '❌  ลืมรับประทาน',
              selected: _statusFilter == RecordStatus.missed,
              onTap: () => setState(() => _statusFilter = RecordStatus.missed),
              selectedColor: AppColors.red,
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: '⏰  เลื่อนเวลา',
              selected: _statusFilter == RecordStatus.snoozed,
              onTap: () => setState(() => _statusFilter = RecordStatus.snoozed),
              selectedColor: AppColors.amber,
            ),
          ],
        ),
      ),
    );
  }

  // ── Active filter pills ───────────────────────────────────────

  Widget _buildActiveFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          if (_dateFilter != null)
            _ActiveFilterPill(
              label: DoseRecord.formatDateShort(_dateFilter!),
              icon: Icons.calendar_month_rounded,
              onRemove: () => setState(() => _dateFilter = null),
            ),
          if (_medicineFilter != null)
            _ActiveFilterPill(
              label: _medicineFilter!,
              icon: Icons.medication_rounded,
              onRemove: () => setState(() => _medicineFilter = null),
            ),
          if (_hasActiveFilter)
            GestureDetector(
              onTap: _clearAllFilters,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.redSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('ล้างทั้งหมด',
                    style: _k(12, FontWeight.w600, AppColors.red)),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Sliver item ───────────────────────────────────────────────

class _SliverItem {
  final bool isHeader;
  final String? label;
  final DoseRecord? record;

  const _SliverItem._({required this.isHeader, this.label, this.record});

  factory _SliverItem.header(String label) =>
      _SliverItem._(isHeader: true, label: label);

  factory _SliverItem.record(DoseRecord r) =>
      _SliverItem._(isHeader: false, record: r);
}

// ── Date header ───────────────────────────────────────────────

class _DateHeader extends StatelessWidget {
  final String label;

  const _DateHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      child: Row(
        children: [
          Text(label, style: _k(15, FontWeight.w300, AppColors.textSecondary)),
          const SizedBox(width: 10),
          Expanded(
            child: Divider(
                height: 1, color: AppColors.divider, thickness: 0.8),
          ),
        ],
      ),
    );
  }
}

// ── Record tile ───────────────────────────────────────────────

class _RecordTile extends StatelessWidget {
  final DoseRecord record;

  const _RecordTile({required this.record});

  Color get _statusColor {
    switch (record.status) {
      case RecordStatus.taken:
        return AppColors.lightGreen;
      case RecordStatus.missed:
        return AppColors.red;
      case RecordStatus.snoozed:
        return AppColors.amber;
    }
  }

  IconData get _statusIcon {
    switch (record.status) {
      case RecordStatus.taken:
        return Icons.check_circle_rounded;
      case RecordStatus.missed:
        return Icons.cancel_rounded;
      case RecordStatus.snoozed:
        return Icons.snooze_rounded;
    }
  }

  String get _statusLabel {
    switch (record.status) {
      case RecordStatus.taken:
        return record.formattedTakenTime;
      case RecordStatus.missed:
        return 'ลืมรับประทาน';
      case RecordStatus.snoozed:
        return 'เลื่อนเวลา';
    }
  }

  void _showPillModal(BuildContext context) {
    final image = _pillImageFor(record.medicineName);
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
            begin: const Offset(0, 0.12),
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
                  child: Image.asset(image, fit: BoxFit.contain),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            // Pill photo thumbnail (tappable)
            GestureDetector(
              onTap: () => _showPillModal(context),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                      color: _statusColor.withValues(alpha: 0.3), width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColorFiltered(
                    colorFilter: record.status == RecordStatus.missed
                        ? const ColorFilter.matrix([
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0,      0,      0,      1, 0,
                          ])
                        : const ColorFilter.mode(
                            Colors.transparent, BlendMode.dst),
                    child: Image.asset(
                      _pillImageFor(record.medicineName),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),

            // Medicine info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.medicineName,
                      style: _k(16, FontWeight.w300, AppColors.textPrimary)),
                  const SizedBox(height: 3),
                  Text(record.dosage,
                      style: _s(14, FontWeight.w500, AppColors.textSecondary)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      // Text(record.mealEmoji,
                      //     style: const TextStyle(fontSize: 12)),
                      // const SizedBox(width: 4),
                      Text(record.mealLabel,
                          style: _s(13, FontWeight.w300,
                              AppColors.textSecondary)),
                      const SizedBox(width: 6),
                      Text('·',
                          style: _s(13, FontWeight.w300,
                              AppColors.textSecondary)),
                      const SizedBox(width: 6),
                      Text(record.formattedScheduledTime,
                          style: _s(13, FontWeight.w300,
                              AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),

            // Status badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(_statusIcon, color: _statusColor, size: 20),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel,
                    style: _k(12, FontWeight.w600, _statusColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat chip ─────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _StatChip(
      {required this.label,
      required this.value,
      required this.color,
      required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(value, style: _k(18, FontWeight.w700, color, height: 1.1)),
          Text(label, style: _s(11, FontWeight.w400, color)),
        ],
      ),
    );
  }
}

// ── Status filter chip ────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = AppColors.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? selectedColor.withValues(alpha: 0.12)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? selectedColor : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: _k(
            13,
            selected ? FontWeight.w600 : FontWeight.w400,
            selected ? selectedColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ── Icon filter button ────────────────────────────────────────

class _IconFilterBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final String tooltip;

  const _IconFilterBtn({
    required this.icon,
    required this.active,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: active ? AppColors.greenSurface : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? AppColors.primaryGreen : AppColors.divider,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Icon(icon,
              size: 20,
              color: active
                  ? AppColors.primaryGreen
                  : AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ── Active filter pill ────────────────────────────────────────

class _ActiveFilterPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onRemove;

  const _ActiveFilterPill({
    required this.label,
    required this.icon,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.greenSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryGreen),
          const SizedBox(width: 5),
          Text(label,
              style: _k(12, FontWeight.w600, AppColors.primaryGreen)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 14, color: AppColors.primaryGreen),
          ),
        ],
      ),
    );
  }
}

// ── Medicine picker bottom sheet ──────────────────────────────

class _MedicinePickerSheet extends StatefulWidget {
  final List<String> names;

  const _MedicinePickerSheet({required this.names});

  @override
  State<_MedicinePickerSheet> createState() => _MedicinePickerSheetState();
}

class _MedicinePickerSheetState extends State<_MedicinePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.names
        .where((n) => n.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('เลือกชื่อยา',
                style: _k(18, FontWeight.w700, AppColors.textPrimary)),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: TextField(
                autofocus: true,
                style: _s(15, FontWeight.w400, AppColors.textPrimary),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'ค้นหา...',
                  hintStyle:
                      _s(15, FontWeight.w400, AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 18, color: AppColors.textSecondary),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final name = filtered[i];
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      _pillImageFor(name),
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(name,
                      style: _s(15, FontWeight.w500, AppColors.textPrimary)),
                  onTap: () => Navigator.of(context).pop(name),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
