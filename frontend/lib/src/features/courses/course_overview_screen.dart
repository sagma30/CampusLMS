import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/course_assignments_list_screen.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/unit_view_screen.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';
import 'package:frontend/src/shared/widgets/section_header.dart';

/// Screen displaying in-depth details of a specific course, including units and syllabus.
class CourseOverviewScreen extends StatelessWidget {
  final CourseDetail courseDetail;
  final AssignmentsRepository assignmentsRepository;

  const CourseOverviewScreen({
    super.key,
    required this.courseDetail,
    this.assignmentsRepository = const MockAssignmentsRepository(),
  });

  @override
  Widget build(BuildContext context) {
    final enrollment = courseDetail.enrollment;

    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroCard(enrollment),
              const SizedBox(height: 16),
              _buildMetricsRow(enrollment),
              const SizedBox(height: 20),
              _buildSyllabusOverviewSection(),
              const SizedBox(height: 20),
              _buildUnitsSection(context, enrollment),
              const SizedBox(height: 20),
              _buildContentNavigationPlaceholders(context, enrollment),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(bottom: BorderSide(color: AppColors.cardBorder, width: 1)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('course_overview_back_button'),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textNavy, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Course Overview',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      courseDetail.enrollment.courseCode,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRedDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(CourseEnrollment enrollment) {
    return AppCard(
      leftAccentColor: AppColors.brandRedDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge(
                label: enrollment.courseCode,
                backgroundColor: AppColors.brandRedLight,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
                fontSize: 11,
              ),
              const SizedBox(width: 8),
              PillBadge(
                label: enrollment.termName,
                backgroundColor: const Color(0xFFF1F5F9),
                textColor: AppColors.textNavy,
                fontSize: 11,
              ),
              const Spacer(),
              if (courseDetail.isDemonstrationData)
                const PillBadge(
                  label: 'Demo Fixture',
                  backgroundColor: Color(0xFFFEF3C7),
                  textColor: Color(0xFF92400E),
                  fontSize: 10,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            enrollment.courseTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.brandRedDark, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    enrollment.primaryTeacher.isNotEmpty ? enrollment.primaryTeacher[0] : 'T',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRedDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enrollment.primaryTeacher,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textNavy,
                      ),
                    ),
                    if (enrollment.department != null)
                      Text(
                        enrollment.department!,
                        style: AppTypography.caption,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(CourseEnrollment enrollment) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            label: 'Credits',
            value: '${enrollment.credits}.0',
            icon: Icons.stars_rounded,
            iconColor: const Color(0xFFCA8A04),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            label: 'Units',
            value: '${courseDetail.units.length} Units',
            icon: Icons.layers_rounded,
            iconColor: AppColors.brandRedDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            label: 'Lectures',
            value: enrollment.totalLecturesPlanned != null
                ? '${enrollment.conductedLectures} / ${enrollment.totalLecturesPlanned}'
                : '${enrollment.conductedLectures} Done',
            icon: Icons.schedule_rounded,
            iconColor: AppColors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyllabusOverviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Course Overview'),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Text(
            courseDetail.syllabusOverview,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textBody,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitsSection(BuildContext context, CourseEnrollment enrollment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Syllabus & Units',
          trailing: Text(
            '${courseDetail.units.length} Units',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (courseDetail.units.isEmpty)
          AppCard(
            key: const Key('units_empty_view'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 32,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No Syllabus Units Published',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Curriculum units and syllabus outlines have not been published for this course offering yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: courseDetail.units.map((unit) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  key: Key('unit_card_${unit.unitNumber}'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => UnitViewScreen(
                          unit: unit,
                          courseOfferingId: enrollment.courseOfferingId,
                          courseCode: enrollment.courseCode,
                          courseTitle: enrollment.courseTitle,
                          facultyName: enrollment.primaryTeacher,
                          isDemonstrationData: courseDetail.isDemonstrationData,
                        ),
                      ),
                    );
                  },
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            PillBadge(
                              label: 'Unit ${unit.unitNumber}',
                              backgroundColor: const Color(0xFFF1F5F9),
                              textColor: AppColors.textNavy,
                              fontSize: 10,
                            ),
                            if (unit.topics.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              PillBadge(
                                label: '${unit.topics.length} Topics',
                                backgroundColor: const Color(0xFFEFF6FF),
                                textColor: const Color(0xFF1D4ED8),
                                fontSize: 10,
                              ),
                            ],
                            const Spacer(),
                            if (unit.plannedLectures != null)
                              Text(
                                '${unit.plannedLectures} Lectures',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          unit.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unit.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildContentNavigationPlaceholders(BuildContext context, CourseEnrollment enrollment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Course Resources'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildResourceChip(
                key: const Key('course_resources_study_materials_chip'),
                label: 'Study Materials',
                sprintBadge: 'Available',
                icon: Icons.folder_outlined,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => StudyMaterialsListScreen(
                        courseOfferingId: enrollment.courseOfferingId,
                        courseCode: enrollment.courseCode,
                        courseTitle: enrollment.courseTitle,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildResourceChip(
                key: const Key('course_resources_assignments_chip'),
                label: 'Assignments',
                sprintBadge: 'Available',
                icon: Icons.assignment_outlined,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CourseAssignmentsListScreen(
                        courseOfferingId: enrollment.courseOfferingId,
                        courseCode: enrollment.courseCode,
                        courseTitle: enrollment.courseTitle,
                        repository: assignmentsRepository,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResourceChip({
    Key? key,
    required String label,
    required String sprintBadge,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brandRedLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.brandRedDark),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sprintBadge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
