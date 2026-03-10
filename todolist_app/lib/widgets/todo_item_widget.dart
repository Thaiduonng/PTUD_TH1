import 'package:flutter/material.dart';
import '../models/task.dart';

typedef TaskCallback = void Function();

class TodoItemWidget extends StatelessWidget {
  final Task task;
  final TaskCallback onToggle;
  final TaskCallback onTap;
  final TaskCallback onEdit;
  final TaskCallback onDelete;

  const TodoItemWidget({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: task.completed
              ? cs.outlineVariant
              : task.getPriorityColor().withValues(alpha: 0.6),
          width: task.completed ? 1 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Checkbox MD3
              Checkbox(
                value: task.completed,
                onChanged: (_) => onToggle(),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              // Content
              Expanded(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity: task.completed ? 0.55 : 1.0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: task.completed
                            ? tt.bodyLarge!.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: cs.onSurfaceVariant,
                              )
                            : tt.bodyLarge!.copyWith(
                                fontWeight: FontWeight.w500,
                                color: cs.onSurface,
                              ),
                        child: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      // Description
                      if (task.description != null && task.description!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            task.description!,
                            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      // Tags
                      if (task.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            children: task.tags.map((tag) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: cs.secondaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                tag,
                                style: tt.labelSmall?.copyWith(color: cs.onSecondaryContainer),
                              ),
                            )).toList(),
                          ),
                        ),
                      // Schedule + badges
                      if (task.scheduledAt != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Icon(Icons.schedule_rounded, size: 13, color: cs.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(
                                _formatDateTime(task.scheduledAt!),
                                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              const SizedBox(width: 8),
                              _buildDeadlineBadge(context, cs, tt),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Priority indicator + actions
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: task.getPriorityColor(),
                      shape: BoxShape.circle,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_rounded, size: 20, color: cs.primary),
                    tooltip: 'Sửa',
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, size: 20, color: cs.error),
                    tooltip: 'Xóa',
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeadlineBadge(BuildContext context, ColorScheme cs, TextTheme tt) {
    if (task.completed) return const SizedBox.shrink();
    final now = DateTime.now();
    final scheduled = task.scheduledAt!.toLocal();
    if (scheduled.isBefore(now)) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Quá hạn',
          style: tt.labelSmall?.copyWith(color: cs.onErrorContainer, fontWeight: FontWeight.bold),
        ),
      );
    }
    final diff = scheduled.difference(now);
    if (diff <= const Duration(hours: 24)) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: cs.tertiaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Sắp đến hạn',
          style: tt.labelSmall?.copyWith(color: cs.onTertiaryContainer, fontWeight: FontWeight.bold),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
