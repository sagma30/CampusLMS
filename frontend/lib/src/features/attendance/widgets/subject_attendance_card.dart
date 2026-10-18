import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Reusable card displaying attendance status and percentage for a single subject module.
///
/// Follows Figma reference `docs/ui-references/attendance-overview.png`.
class SubjectAttendanceCard extends StatelessWidget {
  final SubjectAttendance subject;
  final VoidCallback? onTap;

  const SubjectAttendanceCard({
    super.key,
    required this.subject,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final standing = subject.standing;

    final (Color accentColor, Color badgeBg, Color badgeBorder, Color badgeText) =
        switch (standing) {
      AttendanceStanding.good => (
          AppColors.brandRedDark,
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.green,
        ),
      AttendanceStanding.nearCutoff => (
          AppColors.amber,
          AppColors.amberLight,
          AppColors.amberBorder,
          AppColors.amber,
        ),
      AttendanceStanding.attention => (
          AppColors.red,
          AppColors.redLight,
          AppColors.redBorder,
          AppColors.red,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          key: Key('subject_attendance_card_${subject.courseOfferingId}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left accent bar
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),
                // Main card content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Course Code, Standing Pill, and Trailing Chevron
                        Row(
                          children: [
                            Text(
                              subject.courseCode,
                              style: AppTypography.caption.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            PillBadge(
                              label: standing.label,
                              backgroundColor: badgeBg,
                              borderColor: badgeBorder,
                              textColor: badgeText,
                              fontSize: 11,
                              leading: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: badgeText,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.canvasBg,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textMuted,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Row 2: Course Title
                        Text(
                          subject.courseTitle,
                          style: AppTypography.cardTitle.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Row 3: Percentage and Attendance Counts
                        Row(
                          children: [
                            Text(
                              '${subject.percentage.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: standing == AttendanceStanding.attention
                                    ? AppColors.red
                                    : AppColors.textDark,
                              ),
                            ),
                            Text(
                              ' · ',
                              style: AppTypography.caption.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${subject.attendedSessions} / ${subject.totalSessions} attended',
                              style: AppTypography.caption.copyWith(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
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
}
