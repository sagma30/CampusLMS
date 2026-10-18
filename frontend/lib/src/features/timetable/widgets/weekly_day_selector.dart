import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/features/timetable/models/timetable_models.dart';

/// Horizontal 7-day selector strip displaying short day names, lecture count indicators,
/// and highlighted active state.
class WeeklyDaySelector extends StatelessWidget {
  final TimetableDay selectedDay;
  final ValueChanged<TimetableDay> onDaySelected;
  final Map<TimetableDay, int> lectureCounts;

  const WeeklyDaySelector({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
    this.lectureCounts = const {},
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: TimetableDay.values.map((day) {
          final isSelected = day == selectedDay;
          final count = lectureCounts[day] ?? 0;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: Key('day_selector_${day.name}'),
                onTap: () => onDaySelected(day),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.brandRedDark : AppColors.cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppColors.brandRedDark : AppColors.cardBorder,
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.brandRedDark.withValues(alpha: 0.18),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        day.shortLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textNavy,
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Lecture count pill indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.2)
                              : (count > 0
                                  ? AppColors.brandRedLight
                                  : AppColors.canvasBg),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : (count > 0
                                    ? AppColors.brandRedDark
                                    : AppColors.textMuted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
