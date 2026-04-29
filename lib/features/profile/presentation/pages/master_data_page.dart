import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kinyayang/app/theme/app_theme.dart';

TextStyle _k(double size, FontWeight weight, Color color, {double height = 1.4}) =>
    GoogleFonts.kanit(fontSize: size, fontWeight: weight, color: color, height: height);

TextStyle _s(double size, FontWeight weight, Color color, {double height = 1.5}) =>
    GoogleFonts.sarabun(fontSize: size, fontWeight: weight, color: color, height: height);

// ── Generic master-data item ──────────────────────────────────

class MasterItem {
  final String id;
  String label;
  String? subtitle;
  bool isDefault;

  MasterItem({
    required this.id,
    required this.label,
    this.subtitle,
    this.isDefault = false,
  });
}

// ── Page ──────────────────────────────────────────────────────

class MasterDataPage extends StatefulWidget {
  final String title;
  final String addHint;      // placeholder text for the add field
  final String? subtitleHint;
  final List<MasterItem> initialItems;
  final bool allowSubtitle;
  final bool allowDefault;

  const MasterDataPage({
    super.key,
    required this.title,
    required this.addHint,
    this.subtitleHint,
    required this.initialItems,
    this.allowSubtitle = false,
    this.allowDefault = false,
  });

  @override
  State<MasterDataPage> createState() => _MasterDataPageState();
}

class _MasterDataPageState extends State<MasterDataPage> {
  late List<MasterItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.initialItems);
  }

  // ── Add ───────────────────────────────────────────────────────

  Future<void> _showAddSheet({MasterItem? editing}) async {
    final labelCtrl = TextEditingController(text: editing?.label ?? '');
    final subCtrl = TextEditingController(text: editing?.subtitle ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  editing != null ? 'แก้ไข ${widget.title}' : 'เพิ่ม ${widget.title}',
                  style: _k(18, FontWeight.w700, AppColors.textPrimary),
                ),
                const SizedBox(height: 16),
                _SheetField(
                  controller: labelCtrl,
                  label: widget.title,
                  hint: widget.addHint,
                ),
                if (widget.allowSubtitle && widget.subtitleHint != null) ...[
                  const SizedBox(height: 12),
                  _SheetField(
                    controller: subCtrl,
                    label: widget.subtitleHint!,
                    hint: widget.subtitleHint!,
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final text = labelCtrl.text.trim();
                      if (text.isEmpty) return;
                      if (editing != null) {
                        setState(() {
                          editing.label = text;
                          editing.subtitle = widget.allowSubtitle
                              ? subCtrl.text.trim()
                              : null;
                        });
                      } else {
                        setState(() {
                          _items.add(MasterItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            label: text,
                            subtitle: widget.allowSubtitle
                                ? subCtrl.text.trim()
                                : null,
                          ));
                        });
                      }
                      Navigator.of(ctx).pop();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text('บันทึก',
                        style: _k(16, FontWeight.w600, Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Delete ────────────────────────────────────────────────────

  Future<void> _confirmDelete(MasterItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('ลบรายการ', style: _k(18, FontWeight.w700, AppColors.textPrimary)),
        content: Text('ต้องการลบ "${item.label}" ใช่หรือไม่?',
            style: _s(15, FontWeight.w400, AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('ยกเลิก',
                style: _k(15, FontWeight.w600, AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('ลบ', style: _k(15, FontWeight.w600, AppColors.red)),
          ),
        ],
      ),
    );
    if (ok == true) setState(() => _items.remove(item));
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(widget.title,
            style: _k(20, FontWeight.w700, AppColors.textPrimary)),
        actions: [
          TextButton.icon(
            onPressed: _showAddSheet,
            icon: const Icon(Icons.add_rounded,
                color: AppColors.primaryGreen, size: 18),
            label: Text('เพิ่ม',
                style: _k(15, FontWeight.w600, AppColors.primaryGreen)),
          ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_rounded,
                      size: 52,
                      color: AppColors.textSecondary.withValues(alpha: 0.35)),
                  const SizedBox(height: 12),
                  Text('ยังไม่มีรายการ',
                      style: _s(16, FontWeight.w500, AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _showAddSheet,
                    child: Text('เพิ่มรายการแรก',
                        style: _k(15, FontWeight.w600, AppColors.primaryGreen)),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final item = _items[i];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: item.isDefault
                          ? AppColors.primaryGreen.withValues(alpha: 0.4)
                          : AppColors.divider,
                      width: item.isDefault ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.greenSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          item.label.substring(0, 1).toUpperCase(),
                          style: _k(18, FontWeight.w700, AppColors.primaryGreen),
                        ),
                      ),
                    ),
                    title: Text(item.label,
                        style: _s(15, FontWeight.w600, AppColors.textPrimary)),
                    subtitle: item.subtitle != null && item.subtitle!.isNotEmpty
                        ? Text(item.subtitle!,
                            style:
                                _s(13, FontWeight.w400, AppColors.textSecondary))
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.allowDefault)
                          GestureDetector(
                            onTap: () => setState(() {
                              for (final m in _items) {
                                m.isDefault = m.id == item.id;
                              }
                            }),
                            child: Icon(
                              item.isDefault
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: item.isDefault
                                  ? AppColors.amber
                                  : AppColors.textSecondary.withValues(alpha: 0.4),
                              size: 22,
                            ),
                          ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showAddSheet(editing: item),
                          child: const Icon(Icons.edit_outlined,
                              size: 18, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => _confirmDelete(item),
                          child: const Icon(Icons.delete_outline_rounded,
                              size: 18, color: AppColors.red),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ── Sheet text field ──────────────────────────────────────────

class _SheetField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _s(14, FontWeight.w600, AppColors.textPrimary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          autofocus: true,
          style: _s(15, FontWeight.w400, AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: _s(14, FontWeight.w400, AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
          ),
        ),
      ],
    );
  }
}
