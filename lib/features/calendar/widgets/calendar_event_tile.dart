import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/academic_event.dart';

class CalendarEventTile extends StatelessWidget {
  const CalendarEventTile({
    super.key,
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  final AcademicEvent event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _typeLabel(AcademicEventType type) {
    switch (type) {
      case AcademicEventType.exam:
        return 'Ujian';
      case AcademicEventType.academic:
        return 'Acara Akademik';
      case AcademicEventType.personal:
        return 'Kegiatan Pribadi';
      case AcademicEventType.seminar:
        return 'Seminar / Workshop';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Color(event.colorHex).withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 44,
            decoration: BoxDecoration(
              color: Color(event.colorHex),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _typeLabel(event.eventType),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(event.colorHex),
                        ),
                      ),
                      if (event.isImportant) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          LucideIcons.star,
                          size: 13,
                          color: AppColors.accentOrange,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (event.description.isNotEmpty)
                    Text(
                      event.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2, size: 17),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
