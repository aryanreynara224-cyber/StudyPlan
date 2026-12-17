import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/schedule_item.dart';

/// Matches Image 2 Left ("Academic Planner" vertical hourly timeline).
class HourlyTimelineView extends StatelessWidget {
  const HourlyTimelineView({
    super.key,
    required this.items,
    required this.selectedDateKey,
    required this.use24Hour,
    required this.onToggleStatus,
    required this.onEdit,
    required this.onDelete,
  });

  final List<ScheduleItem> items;
  final String selectedDateKey;
  final bool use24Hour;
  final ValueChanged<ScheduleItem> onToggleStatus;
  final ValueChanged<ScheduleItem> onEdit;
  final ValueChanged<ScheduleItem> onDelete;

  static const int _startHour = 6;
  static const int _endHour = 22;
  static const double _hourHeight = 70.0;

  @override
  Widget build(BuildContext context) {
    final totalHours = _endHour - _startHour + 1;
    final totalHeight = totalHours * _hourHeight;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 14, 14, 90),
      child: SizedBox(
        height: totalHeight,
        child: Stack(
          children: [
            // Hour tick labels and subtle lines
            Column(
              children: List.generate(totalHours, (index) {
                final hour = _startHour + index;
                final label = use24Hour
                    ? '${hour.toString().padLeft(2, '0')}:00'
                    : '${hour % 12 == 0 ? 12 : hour % 12}:00 ${hour >= 12 ? 'PM' : 'AM'}';
                return SizedBox(
                  height: _hourHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 58,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.white54
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(top: 7),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : AppColors.primaryGreen
                                        .withValues(alpha: 0.1),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),

            // Positioned Schedule Cards + Right Status Circles
            ...items.map((item) {
              final clampedStart = item.startMinutes.clamp(_startHour * 60, _endHour * 60);
              final clampedEnd = item.endMinutes.clamp(clampedStart + 30, (_endHour + 1) * 60);
              final top = ((clampedStart - _startHour * 60) / 60.0) * _hourHeight;
              final height = ((clampedEnd - clampedStart) / 60.0) * _hourHeight;
              final status = item.statusForDate(selectedDateKey);

              return Positioned(
                top: top + 2,
                left: 64,
                right: 0,
                height: height.clamp(48.0, 420.0),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onEdit(item),
                        onLongPress: () => onDelete(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Color(item.colorHex),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Color(item.colorHex).withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item.subjectName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              if (height >= 58)
                                Text(
                                  [
                                    '${DateTimeUtils.formatTime(item.startMinutes, use24Hour: use24Hour)} - ${DateTimeUtils.formatTime(item.endMinutes, use24Hour: use24Hour)}',
                                    if (item.room.isNotEmpty) item.room,
                                    if (item.instructorName.isNotEmpty)
                                      item.instructorName,
                                  ].join(' • '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 11.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => onToggleStatus(item),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (status) {
                            ScheduleDayStatus.attended =>
                              AppColors.lightGreen,
                            ScheduleDayStatus.missed =>
                              AppColors.terracotta,
                            ScheduleDayStatus.pending =>
                              Colors.grey.withValues(alpha: 0.25),
                          },
                          border: Border.all(
                            color: switch (status) {
                              ScheduleDayStatus.attended =>
                                AppColors.primaryGreen,
                              ScheduleDayStatus.missed => Colors.white,
                              ScheduleDayStatus.pending => Colors.transparent,
                            },
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          switch (status) {
                            ScheduleDayStatus.attended => LucideIcons.check,
                            ScheduleDayStatus.missed => LucideIcons.x,
                            ScheduleDayStatus.pending => LucideIcons.circle,
                          },
                          size: 14,
                          color: switch (status) {
                            ScheduleDayStatus.attended =>
                              AppColors.primaryGreen,
                            ScheduleDayStatus.missed => Colors.white,
                            ScheduleDayStatus.pending => Colors.transparent,
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
