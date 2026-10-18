import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/timetable/models/timetable_models.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Reusable card widget displaying a single scheduled timetable lecture session.
///
/// Follows CampusLMS visual hierarchy with clear typography, time range,
/// duration pill, course badges, faculty, and room location.
class TimetableLectureCard extends StatelessWidget {
  final TimetableLecture lecture;

  const TimetableLectureCard({
    super.key,
    required this.lecture,
  });

  @override
  Widget build(BuildContext context) {
    final isLab = lecture.type == LectureType.lab;
    final accentColor = isLab ? AppColors.amber : AppColors.brandRedDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Accent Bar denoting lecture type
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
              // Card Content Area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Course Code Pill, Type Pill, Duration, and Time Range
                      Row(
                        children: [
                          PillBadge(
                            label: lecture.courseCode,
                            backgroundColor: AppColors.canvasBg,
                            textColor: AppColors.textNavy,
                            borderColor: AppColors.cardBorder,
                            fontSize: 11,
                          ),
                          const SizedBox(width: 6),
                          PillBadge(
                            label: lecture.type.label,
                            backgroundColor: isLab
                                ? AppColors.amberLight
                                : AppColors.brandRedLight,
                            textColor: isLab
                                ? AppColors.amber
                                : AppColors.brandRedDark,
                            borderColor: isLab
                                ? AppColors.amberBorder
                                : AppColors.brandRedBorder,
                            fontSize: 11,
                          ),
                          const Spacer(),
                          // Duration pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.canvasBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Text(
                              '${lecture.durationMinutes}m',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Course Title
                      Text(
                        lecture.courseTitle,
                        style: AppTypography.cardTitle.copyWith(
                          fontSize: 15,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Scheduled Time Range
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            lecture.formattedTimeRange,
                            style: AppTypography.caption.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.divider,
                      ),
                      const SizedBox(height: 8),

                      // Footer Row: Faculty & Room
                      Row(
                        children: [
                          // Teacher Name
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  size: 14,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    lecture.teacherName,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 12,
                                      color: AppColors.textBody,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Room Location
                          Row(
                            children: [
                              const Icon(
                                Icons.meeting_room_outlined,
                                size: 14,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                lecture.room,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textNavy,
                                ),
                              ),
                            ],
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
    );
  }
}
