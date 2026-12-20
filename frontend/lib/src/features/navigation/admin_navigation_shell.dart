import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_attendance_deadline_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_academic_structure_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_attendance_deadline_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_dashboard_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Admin Navigation Shell.
/// Houses the persistent Bottom Navigation Bar with four tabs:
/// 1. Home (Institutional Overview & Governance)
/// 2. Users (Student & Faculty Directories and Provisioning)
/// 3. Academics (Academic Management Hub & Attendance Deadlines)
/// 4. Profile (Administrator Identity & Institutional Settings)
///
/// Keeps tabs in memory using IndexedStack to preserve scroll position and filter state.
class AdminNavigationShell extends StatefulWidget {
  final String adminIdentifier;
  final AdminStudentRepository studentRepository;
  final AdminTeacherRepository teacherRepository;
  final AdminAcademicStructureRepository academicStructureRepository;
  final AdminAttendanceDeadlineRepository attendanceDeadlineRepository;
  final VoidCallback? onSignOut;
  final int initialIndex;

  const AdminNavigationShell({
    super.key,
    required this.adminIdentifier,
    required this.studentRepository,
    required this.teacherRepository,
    required this.academicStructureRepository,
    required this.attendanceDeadlineRepository,
    this.onSignOut,
    this.initialIndex = 0,
  });

  @override
  State<AdminNavigationShell> createState() => _AdminNavigationShellState();
}

class _AdminNavigationShellState extends State<AdminNavigationShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildTopAppBar(context),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Home (Institutional Overview & Useful Quick Actions)
          AdminDashboardScreen(
            key: const Key('admin_home_tab_dashboard'),
            adminIdentifier: widget.adminIdentifier,
            studentRepository: widget.studentRepository,
            teacherRepository: widget.teacherRepository,
            academicStructureRepository: widget.academicStructureRepository,
            viewMode: AdminDashboardViewMode.home,
            onNavigateToTab: _onTabSelected,
            onNavigateToAttendanceDeadlines: () => _navigateToAttendanceDeadlines(context),
            onSignOut: widget.onSignOut,
          ),

          // Tab 1: Users (Student & Faculty Directories and Provisioning)
          AdminDashboardScreen(
            key: const Key('admin_users_tab_dashboard'),
            adminIdentifier: widget.adminIdentifier,
            studentRepository: widget.studentRepository,
            teacherRepository: widget.teacherRepository,
            academicStructureRepository: widget.academicStructureRepository,
            viewMode: AdminDashboardViewMode.users,
            onSignOut: widget.onSignOut,
          ),

          // Tab 2: Academics (Hub for Structure Catalog & Attendance Deadline Governance)
          _buildAcademicsTab(context),

          // Tab 3: Profile (Administrator Profile & Sign Out)
          _buildProfileTab(context),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  PreferredSizeWidget _buildTopAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(
            bottom: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // MET Emblem
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B0000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'M',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        fontFamily: 'serif',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Title and Subtitle
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Campus ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8B0000),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'LMS',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0E3D64),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'MET INSTITUTE • ADMIN PORTAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0E3D64),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Administrator Avatar with Navy Ring
                GestureDetector(
                  key: const Key('admin_top_avatar_button'),
                  onTap: () => _onTabSelected(3),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF8B0000), width: 2),
                      color: AppColors.brandRedLight,
                    ),
                    child: Center(
                      child: Text(
                        widget.adminIdentifier.isNotEmpty
                            ? widget.adminIdentifier[0].toUpperCase()
                            : 'A',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandRedDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: BottomNavigationBar(
        key: const Key('admin_bottom_navigation_bar'),
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.cardBg,
        selectedItemColor: const Color(0xFF8B0000),
        unselectedItemColor: AppColors.textMuted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people_rounded),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school_rounded),
            label: 'Academics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicsTab(BuildContext context) {
    return SafeArea(
      key: const Key('admin_academics_tab_view'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hub Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.brandRedLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.account_balance,
                          color: AppColors.brandRed,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Academic Management Hub',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'MET Institute of Management',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Central management for institutional academic structures, curriculum catalogs, course offerings, and attendance deadline governance.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 1: Academic Structure & Catalog
            AppCard(
              key: const Key('admin_academics_structure_card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.brandRedLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.account_tree_outlined,
                          color: AppColors.brandRed,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Academic Structure & Catalog',
                              style: AppTypography.cardTitle,
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Programs, terms, courses & faculty assignments',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const PillBadge(
                        label: 'Catalog',
                        backgroundColor: AppColors.brandRedLight,
                        textColor: AppColors.brandRedDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Inspect authoritative degree programs (BCA, MCA, MBA), academic cohorts, terms, registered courses, and course teacher assignments.',
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const Key('admin_navigate_academic_structure_button'),
                      onPressed: () => _navigateToAcademicStructure(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brandRedDark,
                        side: const BorderSide(color: AppColors.brandRedBorder),
                        backgroundColor: AppColors.brandRedLight,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.account_tree_outlined, size: 18),
                      label: const Text(
                        'View Academic Structure →',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 2: Attendance Deadline Governance
            AppCard(
              key: const Key('admin_academics_attendance_card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.greenLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.more_time_outlined,
                          color: AppColors.green,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Attendance Deadline Management',
                              style: AppTypography.cardTitle,
                            ),
                            SizedBox(height: 2),
                            Text(
                              '7-day policy review & teacher extensions',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      const PillBadge(
                        label: 'Exceptions',
                        backgroundColor: AppColors.greenLight,
                        textColor: AppColors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Review overdue lecture sessions across departments and grant exceptional deadline extensions to assigned faculty members for attendance entry.',
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.shield_outlined, size: 16, color: AppColors.textMuted),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Administrative Policy: Admins never edit student attendance directly. Extensions grant permission to assigned faculty.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('admin_navigate_attendance_deadlines_button'),
                      onPressed: () => _navigateToAttendanceDeadlines(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.event_available_outlined, size: 18),
                      label: const Text(
                        'Manage Attendance Deadlines →',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 3: Governance Policy Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: AppColors.textMuted,
                    size: 22,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Authoritative Data & Governance Rules',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'PostgreSQL is the authoritative source of truth for all academic and attendance records. Direct database modification of attendance is prohibited; all updates require teacher verification or approved extensions.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context) {
    final String initial = widget.adminIdentifier.isNotEmpty
        ? widget.adminIdentifier[0].toUpperCase()
        : 'A';

    return SafeArea(
      key: const Key('admin_profile_tab_view'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Avatar with Maroon Ring
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF8B0000), width: 3),
                color: AppColors.brandRedLight,
              ),
              child: Center(
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8B0000),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'System Administrator',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.adminIdentifier} • Administrator Portal',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            // Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  _buildProfileRow(
                    icon: Icons.account_balance_outlined,
                    label: 'Institution',
                    value: 'MET Institute of Management',
                  ),
                  const Divider(height: 20, color: AppColors.cardBorder),
                  _buildProfileRow(
                    icon: Icons.badge_outlined,
                    label: 'Administrator ID',
                    value: widget.adminIdentifier,
                  ),
                  const Divider(height: 20, color: AppColors.cardBorder),
                  _buildProfileRow(
                    icon: Icons.email_outlined,
                    label: 'Institutional Email',
                    value: widget.adminIdentifier,
                  ),
                  const Divider(height: 20, color: AppColors.cardBorder),
                  _buildProfileRow(
                    icon: Icons.domain_outlined,
                    label: 'Office',
                    value: 'Directorate of Academic Affairs',
                  ),
                  const Divider(height: 20, color: AppColors.cardBorder),
                  _buildProfileRow(
                    icon: Icons.verified_user_outlined,
                    label: 'System Role',
                    value: 'Institutional Administrator (ADMIN)',
                  ),
                  const Divider(height: 20, color: AppColors.cardBorder),
                  _buildProfileRow(
                    icon: Icons.security_outlined,
                    label: 'Governance Authority',
                    value: 'Authoritative Academic Governance',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Sign Out Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('admin_profile_signout_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text(
                  'Sign Out from Administrator Portal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onPressed: () => _showSignOutDialog(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textNavy,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out', style: AppTypography.cardTitle),
        content: const Text(
          'Are you sure you want to sign out from the Administrator Portal?',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_signout_cancel_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_signout_confirm_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              if (widget.onSignOut != null) {
                widget.onSignOut!();
              } else {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _navigateToAcademicStructure(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminAcademicStructureScreen(
          repository: widget.academicStructureRepository,
          teacherRepository: widget.teacherRepository,
          studentRepository: widget.studentRepository,
        ),
      ),
    );
  }

  void _navigateToAttendanceDeadlines(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminAttendanceDeadlineScreen(
          repository: widget.attendanceDeadlineRepository,
        ),
      ),
    );
  }
}
