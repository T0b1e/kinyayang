import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kinyayang/app/theme/app_theme.dart';
import 'package:kinyayang/features/profile/presentation/pages/master_data_page.dart';

TextStyle _k(double size, FontWeight weight, Color color, {double height = 1.4}) =>
    GoogleFonts.kanit(fontSize: size, fontWeight: weight, color: color, height: height);

TextStyle _s(double size, FontWeight weight, Color color, {double height = 1.5}) =>
    GoogleFonts.sarabun(fontSize: size, fontWeight: weight, color: color, height: height);

// ── Seed master-data lists ────────────────────────────────────

final _hospitals = [
  MasterItem(id: 'h1', label: 'โรงพยาบาลรามาธิบดี', subtitle: 'กรุงเทพมหานคร', isDefault: true),
  MasterItem(id: 'h2', label: 'โรงพยาบาลจุฬาลงกรณ์', subtitle: 'กรุงเทพมหานคร'),
  MasterItem(id: 'h3', label: 'คลินิกชุมชนบางนา', subtitle: 'สมุทรปราการ'),
];

final _doctors = [
  MasterItem(id: 'd1', label: 'นพ. สมชาย ใจดี', subtitle: 'อายุรกรรม', isDefault: true),
  MasterItem(id: 'd2', label: 'พญ. วิไล สุขสม', subtitle: 'ต่อมไร้ท่อ'),
];

final _locations = [
  MasterItem(id: 'l1', label: 'บ้าน', subtitle: '123 ถ.สุขุมวิท กรุงเทพ', isDefault: true),
  MasterItem(id: 'l2', label: 'ที่ทำงาน', subtitle: 'อาคาร A ชั้น 12 สีลม'),
];

final _units = [
  MasterItem(id: 'u1', label: 'มก. (มิลลิกรัม)', isDefault: true),
  MasterItem(id: 'u2', label: 'มล. (มิลลิลิตร)'),
  MasterItem(id: 'u3', label: 'IU (International Unit)'),
  MasterItem(id: 'u4', label: 'mcg (ไมโครกรัม)'),
  MasterItem(id: 'u5', label: '% (เปอร์เซ็นต์)'),
];

final _categories = [
  MasterItem(id: 'c1', label: 'ยาลดความดัน'),
  MasterItem(id: 'c2', label: 'ยาเบาหวาน', isDefault: true),
  MasterItem(id: 'c3', label: 'ยาลดไขมัน'),
  MasterItem(id: 'c4', label: 'ยานอนหลับ'),
  MasterItem(id: 'c5', label: 'วิตามิน'),
  MasterItem(id: 'c6', label: 'ยาแก้ปวด'),
];

final _forms = [
  MasterItem(id: 'f1', label: 'เม็ด', isDefault: true),
  MasterItem(id: 'f2', label: 'แคปซูล'),
  MasterItem(id: 'f3', label: 'น้ำเชื่อม'),
  MasterItem(id: 'f4', label: 'ยาพ่น'),
  MasterItem(id: 'f5', label: 'ยาทา'),
];

final _allergies = [
  MasterItem(id: 'a1', label: 'Penicillin'),
  MasterItem(id: 'a2', label: 'Sulfa drugs'),
];

// ── Page ──────────────────────────────────────────────────────

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notifMedicine = true;
  bool _notifLowStock = true;
  bool _notifExpiry = false;

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────
          SliverToBoxAdapter(child: _buildHeader()),

          // ── Medical info ─────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildSection('ข้อมูลทางการแพทย์', [
              _buildInfoRow(Icons.bloodtype_rounded, 'กรุ๊ปเลือด', 'A+',
                  AppColors.red),
              _buildInfoRow(Icons.warning_amber_rounded, 'แพ้ยา',
                  'Penicillin, Sulfa drugs', AppColors.amber),
              _buildInfoRow(Icons.monitor_heart_rounded, 'โรคประจำตัว',
                  'เบาหวานชนิดที่ 2, ความดันโลหิตสูง', AppColors.primaryGreen),
              _buildInfoRow(Icons.phone_rounded, 'ผู้ติดต่อฉุกเฉิน',
                  'สมศรี ใจดี  |  081-234-5678', AppColors.teal),
            ]),
          ),

          // ── Master data ───────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildSection('จัดการข้อมูลหลัก', [
              _buildNavTile(
                icon: Icons.local_hospital_rounded,
                color: AppColors.red,
                label: 'โรงพยาบาล / คลินิก',
                count: _hospitals.length,
                onTap: () => _push(MasterDataPage(
                  title: 'โรงพยาบาล / คลินิก',
                  addHint: 'เช่น โรงพยาบาลรามาธิบดี',
                  subtitleHint: 'จังหวัด / เขต',
                  initialItems: _hospitals,
                  allowSubtitle: true,
                  allowDefault: true,
                )),
              ),
              _buildNavTile(
                icon: Icons.person_rounded,
                color: const Color(0xFF6A1B9A),
                label: 'แพทย์ผู้ดูแล',
                count: _doctors.length,
                onTap: () => _push(MasterDataPage(
                  title: 'แพทย์ผู้ดูแล',
                  addHint: 'เช่น นพ. สมชาย ใจดี',
                  subtitleHint: 'สาขาเฉพาะทาง',
                  initialItems: _doctors,
                  allowSubtitle: true,
                  allowDefault: true,
                )),
              ),
              _buildNavTile(
                icon: Icons.location_on_rounded,
                color: AppColors.teal,
                label: 'สถานที่',
                count: _locations.length,
                onTap: () => _push(MasterDataPage(
                  title: 'สถานที่',
                  addHint: 'เช่น บ้าน, ที่ทำงาน',
                  subtitleHint: 'ที่อยู่',
                  initialItems: _locations,
                  allowSubtitle: true,
                  allowDefault: true,
                )),
              ),
              _buildNavTile(
                icon: Icons.straighten_rounded,
                color: AppColors.amber,
                label: 'หน่วยวัด',
                count: _units.length,
                onTap: () => _push(MasterDataPage(
                  title: 'หน่วยวัด',
                  addHint: 'เช่น มก., มล., IU',
                  initialItems: _units,
                  allowDefault: true,
                )),
              ),
              _buildNavTile(
                icon: Icons.category_rounded,
                color: AppColors.primaryGreen,
                label: 'ประเภทยา',
                count: _categories.length,
                onTap: () => _push(MasterDataPage(
                  title: 'ประเภทยา',
                  addHint: 'เช่น ยาลดความดัน',
                  initialItems: _categories,
                )),
              ),
              _buildNavTile(
                icon: Icons.medication_rounded,
                color: const Color(0xFF1565C0),
                label: 'รูปแบบยา',
                count: _forms.length,
                onTap: () => _push(MasterDataPage(
                  title: 'รูปแบบยา',
                  addHint: 'เช่น เม็ด, แคปซูล',
                  initialItems: _forms,
                  allowDefault: true,
                )),
              ),
              _buildNavTile(
                icon: Icons.warning_rounded,
                color: AppColors.red,
                label: 'รายการแพ้ยา',
                count: _allergies.length,
                onTap: () => _push(MasterDataPage(
                  title: 'รายการแพ้ยา',
                  addHint: 'เช่น Penicillin',
                  initialItems: _allergies,
                )),
              ),
            ]),
          ),

          // ── Notifications ─────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildSection('การแจ้งเตือน', [
              _buildSwitchTile(
                icon: Icons.alarm_rounded,
                color: AppColors.primaryGreen,
                label: 'แจ้งเตือนเวลารับประทานยา',
                subtitle: 'แจ้งเตือนตามตารางยาที่กำหนด',
                value: _notifMedicine,
                onChanged: (v) => setState(() => _notifMedicine = v),
              ),
              _buildSwitchTile(
                icon: Icons.inventory_rounded,
                color: AppColors.amber,
                label: 'แจ้งเตือนยาใกล้หมด',
                subtitle: 'เมื่อยาเหลือต่ำกว่าที่กำหนด',
                value: _notifLowStock,
                onChanged: (v) => setState(() => _notifLowStock = v),
              ),
              _buildSwitchTile(
                icon: Icons.event_busy_rounded,
                color: AppColors.red,
                label: 'แจ้งเตือนยาใกล้หมดอายุ',
                subtitle: 'ก่อนวันหมดอายุ 30 วัน',
                value: _notifExpiry,
                onChanged: (v) => setState(() => _notifExpiry = v),
              ),
            ]),
          ),

          // ── Caregiver ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildSection('ผู้ดูแลผู้ป่วย', [
              _buildNavTile(
                icon: Icons.supervised_user_circle_rounded,
                color: AppColors.teal,
                label: 'เชิญผู้ดูแล',
                subtitle: 'แชร์ข้อมูลยากับครอบครัว / ผู้ดูแล',
                onTap: () {},
              ),
              _buildNavTile(
                icon: Icons.share_rounded,
                color: AppColors.primaryGreen,
                label: 'ส่งออกรายงาน PDF',
                subtitle: 'สรุปประวัติการรับประทานยา',
                onTap: () {},
              ),
            ]),
          ),

          // ── App info ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildSection('แอปพลิเคชัน', [
              _buildNavTile(
                icon: Icons.info_outline_rounded,
                color: AppColors.textSecondary,
                label: 'เกี่ยวกับแอป',
                subtitle: 'Kinyayang v1.0.0',
                onTap: () {},
              ),
              _buildNavTile(
                icon: Icons.privacy_tip_outlined,
                color: AppColors.textSecondary,
                label: 'นโยบายความเป็นส่วนตัว',
                onTap: () {},
              ),
              _buildNavTile(
                icon: Icons.logout_rounded,
                color: AppColors.red,
                label: 'ออกจากระบบ',
                onTap: () {},
                trailing: const SizedBox.shrink(),
              ),
            ]),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            children: [
              Row(
                children: [
                  // Avatar
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(color: Colors.white38, width: 2),
                        ),
                        child: Center(
                          child: Text('น',
                              style: _k(32, FontWeight.w600, Colors.white)),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded,
                            size: 14, color: AppColors.primaryGreen),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('นายทดสอบ อีกแล้ว',
                            style: _k(20, FontWeight.w600, Colors.white)),
                        const SizedBox(height: 2),
                        Text('narongkorn.tob@gmail.com',
                            style: _s(13, FontWeight.w400,
                                Colors.white.withValues(alpha: 0.8))),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('รหัสผู้ป่วย: KY-2026-001',
                              style:
                                  _k(11, FontWeight.w500, Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded,
                        color: Colors.white70, size: 20),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Stats row
              Row(
                children: [
                  _HeaderStat(label: 'รายการยา', value: '5'),
                  _HeaderDivider(),
                  _HeaderStat(label: 'วันติดต่อกัน', value: '6 🔥'),
                  _HeaderDivider(),
                  _HeaderStat(label: 'ปฏิบัติตาม', value: '87%'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section wrapper ───────────────────────────────────────────

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(title,
                style: _k(15, FontWeight.w500,
                    AppColors.textSecondary)),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: children
                  .asMap()
                  .entries
                  .map((e) => Column(
                        children: [
                          e.value,
                          if (e.key < children.length - 1)
                            const Divider(
                                height: 1,
                                indent: 56,
                                color: AppColors.divider),
                        ],
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Info row ──────────────────────────────────────────────────

  Widget _buildInfoRow(
      IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: _s(12, FontWeight.w400, AppColors.textSecondary)),
              Text(value,
                  style: _s(14, FontWeight.w500, AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Nav tile ──────────────────────────────────────────────────

  Widget _buildNavTile({
    required IconData icon,
    required Color color,
    required String label,
    String? subtitle,
    int? count,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(label,
          style: _s(15, FontWeight.w500, AppColors.textPrimary)),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: _s(12, FontWeight.w400, AppColors.textSecondary))
          : null,
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (count != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.greenSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('$count',
                      style:
                          _k(12, FontWeight.w500, AppColors.primaryGreen)),
                ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary, size: 18),
            ],
          ),
    );
  }

  // ── Switch tile ───────────────────────────────────────────────

  Widget _buildSwitchTile({
    required IconData icon,
    required Color color,
    required String label,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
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
                    style: _s(15, FontWeight.w500, AppColors.textPrimary)),
                if (subtitle != null)
                  Text(subtitle,
                      style: _s(12, FontWeight.w400, AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primaryGreen,
            activeTrackColor: AppColors.greenSurface,
          ),
        ],
      ),
    );
  }
}

// ── Header stat ───────────────────────────────────────────────

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeaderStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: GoogleFonts.kanit(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          Text(label,
              style: GoogleFonts.sarabun(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.75))),
        ],
      ),
    );
  }
}

class _HeaderDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 32,
        color: Colors.white.withValues(alpha: 0.25),
      );
}
