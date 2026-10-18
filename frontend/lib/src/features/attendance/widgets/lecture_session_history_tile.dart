import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Reusable card displaying an individual conducted lecture session in the attendance history.
///
/// Follows Figma reference `docs/ui-references/attendance-history.png`.
class LectureSessionHistoryTile extends StatelessWidget {
  final LectureSessionRecord session;
  final VoidCallback? onTap;

  const LectureSessionHistoryTile({
    super.key,
    required this.session,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPresent = session.isPresent;

    final formattedDate =
        '${session.sessionDate.day} ${_monthName(session.sessionDate.month)} ${session.sessionDate.year}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: InkWell(
          key: Key('session_tile_${session.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Date, Time range, and Status pill
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$formattedDate · ${session.timeRange}',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textNavy,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PillBadge(
                    label: session.status.label,
                    backgroundColor:
                        isPresent ? AppColors.greenLight : AppColors.redLight,
                    borderColor:
                        isPresent ? AppColors.greenBorder : AppColors.redBorder,
                    textColor: isPresent ? AppColors.green : AppColors.red,
                    fontSize: 11,
                    leading: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isPresent ? AppColors.green : AppColors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Middle: Topic Title
              Text(
                session.topicTitle,
                style: AppTypography.cardTitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),

              // Bottom Metadata: Room & Teacher
              Row(
                children: [
                  Icon(
                    session.sessionType.toLowerCase().contains('lab')
                        ? Icons.science_outlined
                        : Icons.menu_book_outlined,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.sessionType,
                    style: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.room_outlined,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.room,
                    style: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _monthName(int month) => switch (month) {
        1 => 'Jan',
        2 => 'Feb',
        3 => 'Mar',
        4 => 'Apr',
        5 => 'May',
        6 => 'Jun',
        7 => 'Jul',
        8 => 'Aug',
        9 => 'Sep',
        10 => 'Oct',
        11 => 'Nov',
        12 => 'Dec',
        _ => '',
      };
}
