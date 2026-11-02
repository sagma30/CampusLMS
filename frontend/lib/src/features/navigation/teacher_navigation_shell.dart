import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/dashboard/teacher_dashboard_screen.dart';
import 'package:frontend/src/features/profile/models/teacher_profile_model.dart';
import 'package:frontend/src/features/profile/repositories/teacher_profile_repository.dart';

/// Teacher Navigation Shell.
/// Houses the persistent Bottom Navigation Bar with four tabs:
/// 1. Home (Faculty Dashboard)
/// 2. Teachings (Course Hub & Management)
/// 3. Schedule (Faculty Timetable)
/// 4. Profile (Teacher Identity & Institutional Settings)
///
/// Keeps tabs in memory using IndexedStack to preserve scroll position and state.
class TeacherNavigationShell extends StatefulWidget {
  final String teacherIdentifier;
  final String teacherName;
  final TeacherAttendanceRepository attendanceRepository;
  final TeacherAssignmentsRepository assignmentsRepository;
  final TeacherProfileRepository profileRepository;
  final VoidCallback? onSignOut;
  final int initialIndex;

  const TeacherNavigationShell({
    super.key,
    required this.teacherIdentifier,
    this.teacherName = 'Faculty Member',
    required this.attendanceRepository,
    this.assignmentsRepository = const MockTeacherAssignmentsRepository(),
    this.profileRepository = const MockTeacherProfileRepository(),
    this.onSignOut,
    this.initialIndex = 0,
  });

  @override
  State<TeacherNavigationShell> createState() => _TeacherNavigationShellState();
}

class _TeacherNavigationShellState extends State<TeacherNavigationShell> {
  late int _currentIndex;
  TeacherProfile? _liveProfile;
  bool _isProfileLoading = false;
  String? _profileErrorMessage;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    if (widget.profileRepository is MockTeacherProfileRepository) {
      final mock = widget.profileRepository as MockTeacherProfileRepository;
      if (!mock.shouldSimulateError && mock.simulatedDelay == Duration.zero) {
        if (mock.customProfile != null) {
          _liveProfile = mock.customProfile;
        } else if (widget.teacherName == 'Faculty Member') {
          _liveProfile = MockTeacherProfileRepository.defaultMockProfile;
        }
      }
    }
    _loadTeacherProfile();
  }

  @override
  void didUpdateWidget(covariant TeacherNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.teacherIdentifier != widget.teacherIdentifier ||
        oldWidget.profileRepository != widget.profileRepository) {
      _loadTeacherProfile();
    }
  }

  Future<void> _loadTeacherProfile() async {
    setState(() {
      _isProfileLoading = true;
      _profileErrorMessage = null;
    });

    try {
      final profile = await widget.profileRepository.getTeacherProfile();
      if (!mounted) return;
      setState(() {
        _liveProfile = profile;
        _isProfileLoading = false;
        _profileErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final String cleanMessage;
      if (e is ApiException) {
        cleanMessage = e.message;
      } else {
        cleanMessage = e
            .toString()
            .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
            .replaceFirst(RegExp(r'^Exception:\s*'), '');
      }

      setState(() {
        _isProfileLoading = false;
        _profileErrorMessage = cleanMessage.trim().isNotEmpty
            ? cleanMessage.trim()
            : 'Unable to load teacher profile';
      });
    }
  }

  String get _effectiveTeacherName {
    if (_liveProfile != null && _liveProfile!.fullName.trim().isNotEmpty) {
      return _liveProfile!.fullName.trim();
    }
    if (widget.teacherName.trim().isNotEmpty && widget.teacherName != 'Faculty Member') {
      return widget.teacherName.trim();
    }
    return 'Faculty Member';
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _showSignOutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sign Out', style: AppTypography.cardTitle),
        content: const Text('Are you sure you want to sign out from the Faculty Portal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('teacher_shell_confirm_signout_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onSignOut?.call();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Home Dashboard
          TeacherDashboardScreen(
            key: const Key('teacher_home_tab_dashboard'),
            teacherIdentifier: widget.teacherIdentifier,
            teacherName: _effectiveTeacherName,
            departmentName: _liveProfile?.departmentName.isNotEmpty == true
                ? _liveProfile!.departmentName
                : (_liveProfile?.departmentCode.isNotEmpty == true
                    ? _liveProfile!.departmentCode
                    : null),
            attendanceRepository: widget.attendanceRepository,
            assignmentsRepository: widget.assignmentsRepository,
            onSignOut: widget.onSignOut,
            onScheduleTap: () => _onTabSelected(2),
            onTeachingsTap: () => _onTabSelected(1),
            onProfileTap: () => _onTabSelected(3),
          ),

          // Tab 1: Teachings Placeholder (Course Overview Scope)
          _buildTeachingsTab(),

          // Tab 2: Schedule Placeholder (Timetable Scope)
          _buildScheduleTab(),

          // Tab 3: Profile Tab
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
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
        key: const Key('teacher_bottom_navigation_bar'),
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.cardBg,
        selectedItemColor: AppColors.brandRed,
        unselectedItemColor: AppColors.textMuted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school_rounded),
            label: 'Teachings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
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

  Widget _buildTeachingsTab() {
    return SafeArea(
      key: const Key('teachings_tab_placeholder'),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.brandRedBorder),
                ),
                child: const Icon(Icons.school_outlined, color: AppColors.brandRedDark, size: 32),
              ),
              const SizedBox(height: 16),
              const Text(
                'Teachings & Course Hub',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Text(
                  'Approved Reference Ready • Next Sprint Scope',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E40AF),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Course Overview (MJ-302 UI/UX Design), Unit management,\nand Course Modules will be implemented in Screen 2.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Return to Home'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandRedDark,
                  side: const BorderSide(color: AppColors.brandRedBorder),
                ),
                onPressed: () => _onTabSelected(0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleTab() {
    return SafeArea(
      key: const Key('schedule_tab_placeholder'),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: const Icon(Icons.calendar_today_outlined, color: Color(0xFF16A34A), size: 32),
              ),
              const SizedBox(height: 16),
              const Text(
                'Faculty Schedule & Timetable',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Text(
                  'Batch 3 Scope',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Full calendar schedule and recurring weekly lecture slots\nwill connect here once Timetable endpoints are deployed.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Return to Home'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandRedDark,
                  side: const BorderSide(color: AppColors.brandRedBorder),
                ),
                onPressed: () => _onTabSelected(0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTab() {
    final displayName = _effectiveTeacherName;
    final displayInitial = _liveProfile?.avatarInitial ??
        (displayName.isNotEmpty && displayName != 'Faculty Member'
            ? displayName[0].toUpperCase()
            : (widget.teacherIdentifier.isNotEmpty ? widget.teacherIdentifier[0].toUpperCase() : 'T'));
    final displayId = _liveProfile?.employeeId.isNotEmpty == true
        ? _liveProfile!.employeeId
        : widget.teacherIdentifier;
    final department = _liveProfile?.departmentName.isNotEmpty == true
        ? _liveProfile!.departmentName
        : (_liveProfile?.departmentCode.isNotEmpty == true
            ? _liveProfile!.departmentCode
            : null);
    final qualification = _liveProfile?.qualification.isNotEmpty == true
        ? _liveProfile!.qualification
        : null;
    final email = _liveProfile?.email.isNotEmpty == true ? _liveProfile!.email : null;

    return SafeArea(
      key: const Key('profile_tab_view'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (_isProfileLoading && _liveProfile == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(
                  backgroundColor: AppColors.cardBorder,
                  color: AppColors.brandRed,
                ),
              ),
            if (_profileErrorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: Colors.amber.shade800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _profileErrorMessage!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 18),
                      color: Colors.amber.shade900,
                      onPressed: _loadTeacherProfile,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            // Avatar with Maroon Ring
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.brandRedDark, width: 3),
                color: AppColors.brandRedLight,
              ),
              child: Center(
                child: Text(
                  displayInitial,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandRedDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              displayName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$displayId • Faculty Portal',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            // Profile Info Card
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
                    label: 'Faculty ID',
                    value: displayId,
                  ),
                  if (department != null) ...[
                    const Divider(height: 20, color: AppColors.cardBorder),
                    _buildProfileRow(
                      icon: Icons.domain_outlined,
                      label: 'Department',
                      value: department,
                    ),
                  ],
                  if (qualification != null) ...[
                    const Divider(height: 20, color: AppColors.cardBorder),
                    _buildProfileRow(
                      icon: Icons.school_outlined,
                      label: 'Qualification',
                      value: qualification,
                    ),
                  ],
                  if (email != null) ...[
                    const Divider(height: 20, color: AppColors.cardBorder),
                    _buildProfileRow(
                      icon: Icons.email_outlined,
                      label: 'College Email',
                      value: email,
                    ),
                  ],
                  const Divider(height: 20, color: AppColors.cardBorder),
                  _buildProfileRow(
                    icon: Icons.verified_user_outlined,
                    label: 'System Role',
                    value: 'Faculty Instructor (TEACHER)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Sign Out Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('teacher_profile_signout_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text(
                  'Sign Out from Faculty Portal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onPressed: _showSignOutDialog,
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
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textNavy),
            ),
          ],
        ),
      ],
    );
  }
}
