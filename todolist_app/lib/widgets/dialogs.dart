import 'package:flutter/material.dart';
import '../models/task.dart';

class AddTaskSheet extends StatefulWidget {
  final Function(String, String?, DateTime?, Priority, String?, List<String>) onAdd;
  final List<Category> categories;

  const AddTaskSheet({super.key, required this.onAdd, required this.categories});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();
  DateTime? _scheduledAt;
  String? _titleError;
  Priority _priority = Priority.medium;
  String? _selectedCategory;
  final List<String> _tags = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _tagController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickSchedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (!mounted) return;
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (!mounted) return;
    if (time == null) return;
    setState(() => _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _addTag(String tag) {
    tag = tag.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Nội dung không được để trống');
      return;
    }
    widget.onAdd(title, desc.isEmpty ? null : desc, _scheduledAt, _priority, _selectedCategory, _tags);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Thêm công việc', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  TextField(
                    controller: _titleController,
                    focusNode: _titleFocusNode,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Tên công việc',
                      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                      prefixIcon: const Icon(Icons.task_alt_rounded),
                      errorText: _titleError,
                    ),
                    onChanged: (_) {
                      if (_titleError != null) setState(() => _titleError = null);
                    },
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 12),
                  // Description
                  TextField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả (tùy chọn)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Priority
                  Text('Độ ưu tiên', style: tt.labelLarge?.copyWith(color: cs.primary)),
                  const SizedBox(height: 8),
                  SegmentedButton<Priority>(
                    segments: Priority.values.map((p) {
                      const labels = {'low': 'Thấp', 'medium': 'Vừa', 'high': 'Cao', 'urgent': 'Khẩn'};
                      return ButtonSegment(
                        value: p,
                        label: Text(labels[p.toString().split('.')[1]] ?? ''),
                        icon: Icon(_priorityIcon(p), size: 16),
                      );
                    }).toList(),
                    selected: {_priority},
                    onSelectionChanged: (s) => setState(() => _priority = s.first),
                  ),
                  const SizedBox(height: 16),
                  // Category
                  if (widget.categories.isNotEmpty) ...[
                    Text('Hạng mục', style: tt.labelLarge?.copyWith(color: cs.primary)),
                    const SizedBox(height: 8),
                    DropdownMenu<String?>(
                      initialSelection: _selectedCategory,
                      width: double.infinity,
                      inputDecorationTheme: InputDecorationTheme(
                        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      leadingIcon: const Icon(Icons.label_rounded),
                      hintText: 'Chọn hạng mục',
                      onSelected: (val) => setState(() => _selectedCategory = val),
                      dropdownMenuEntries: [
                        const DropdownMenuEntry(value: null, label: 'Không có hạng mục'),
                        ...widget.categories.map((cat) => DropdownMenuEntry(
                              value: cat.id,
                              label: cat.name,
                              leadingIcon: Icon(Icons.circle, size: 12, color: cat.getColor()),
                            )),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Tags
                  Text('Tags', style: tt.labelLarge?.copyWith(color: cs.primary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tagController,
                    decoration: InputDecoration(
                      hintText: 'Nhập tag rồi nhấn Enter',
                      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                      prefixIcon: const Icon(Icons.tag_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add_circle_rounded),
                        onPressed: () => _addTag(_tagController.text),
                      ),
                    ),
                    onSubmitted: _addTag,
                  ),
                  if (_tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 8,
                        children: _tags.map((tag) => Chip(
                          label: Text(tag),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => setState(() => _tags.remove(tag)),
                          side: BorderSide.none,
                          backgroundColor: cs.secondaryContainer,
                          labelStyle: TextStyle(color: cs.onSecondaryContainer),
                        )).toList(),
                      ),
                    ),
                  const SizedBox(height: 16),
                  // Schedule
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickSchedule,
                          icon: const Icon(Icons.calendar_month_rounded),
                          label: Text(_scheduledAt == null ? 'Chọn thời gian' : _formatDateTime(_scheduledAt!)),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      if (_scheduledAt != null) ...[
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          onPressed: () => setState(() => _scheduledAt = null),
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Xóa lịch',
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Hủy'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Thêm công việc'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  IconData _priorityIcon(Priority p) {
    switch (p) {
      case Priority.low: return Icons.arrow_downward_rounded;
      case Priority.medium: return Icons.remove_rounded;
      case Priority.high: return Icons.arrow_upward_rounded;
      case Priority.urgent: return Icons.priority_high_rounded;
    }
  }
}

// ─────────────────────────────────────────────
class EditTaskDialog extends StatefulWidget {
  final Task task;
  final Function(String, String?, DateTime?, Priority, String?, List<String>) onSave;
  final List<Category> categories;

  const EditTaskDialog({super.key, required this.task, required this.onSave, required this.categories});

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _tagController;
  DateTime? _scheduledAt;
  String? _titleError;
  late Priority _priority;
  String? _selectedCategory;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description ?? '');
    _tagController = TextEditingController();
    _scheduledAt = widget.task.scheduledAt;
    _priority = widget.task.priority;
    _selectedCategory = widget.task.category;
    _tags = List.from(widget.task.tags);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickSchedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (!mounted) return;
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? now));
    if (!mounted) return;
    if (time == null) return;
    setState(() => _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _addTag(String tag) {
    tag = tag.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  IconData _priorityIcon(Priority p) {
    switch (p) {
      case Priority.low: return Icons.arrow_downward_rounded;
      case Priority.medium: return Icons.remove_rounded;
      case Priority.high: return Icons.arrow_upward_rounded;
      case Priority.urgent: return Icons.priority_high_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit_rounded, color: cs.primary),
                  const SizedBox(width: 12),
                  Text('Sửa công việc', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      TextField(
                        controller: _titleController,
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: 'Tên công việc',
                          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                          prefixIcon: const Icon(Icons.task_alt_rounded),
                          errorText: _titleError,
                        ),
                        onChanged: (_) {
                          if (_titleError != null) setState(() => _titleError = null);
                        },
                      ),
                      const SizedBox(height: 12),
                      // Description
                      TextField(
                        controller: _descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Mô tả',
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Priority
                      Text('Độ ưu tiên', style: tt.labelLarge?.copyWith(color: cs.primary)),
                      const SizedBox(height: 8),
                      SegmentedButton<Priority>(
                        segments: Priority.values.map((p) {
                          const labels = {'low': 'Thấp', 'medium': 'Vừa', 'high': 'Cao', 'urgent': 'Khẩn'};
                          return ButtonSegment(
                            value: p,
                            label: Text(labels[p.toString().split('.')[1]] ?? ''),
                            icon: Icon(_priorityIcon(p), size: 16),
                          );
                        }).toList(),
                        selected: {_priority},
                        onSelectionChanged: (s) => setState(() => _priority = s.first),
                      ),
                      const SizedBox(height: 16),
                      // Category
                      if (widget.categories.isNotEmpty) ...[
                        Text('Hạng mục', style: tt.labelLarge?.copyWith(color: cs.primary)),
                        const SizedBox(height: 8),
                        DropdownMenu<String?>(
                          initialSelection: _selectedCategory,
                          width: double.infinity,
                          inputDecorationTheme: const InputDecorationTheme(
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          leadingIcon: const Icon(Icons.label_rounded),
                          hintText: 'Chọn hạng mục',
                          onSelected: (val) => setState(() => _selectedCategory = val),
                          dropdownMenuEntries: [
                            const DropdownMenuEntry(value: null, label: 'Không có hạng mục'),
                            ...widget.categories.map((cat) => DropdownMenuEntry(
                                  value: cat.id,
                                  label: cat.name,
                                  leadingIcon: Icon(Icons.circle, size: 12, color: cat.getColor()),
                                )),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Tags
                      Text('Tags', style: tt.labelLarge?.copyWith(color: cs.primary)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _tagController,
                        decoration: InputDecoration(
                          hintText: 'Nhập tag rồi nhấn Enter',
                          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                          prefixIcon: const Icon(Icons.tag_rounded),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.add_circle_rounded),
                            onPressed: () => _addTag(_tagController.text),
                          ),
                        ),
                        onSubmitted: _addTag,
                      ),
                      if (_tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 8,
                            children: _tags.map((tag) => Chip(
                              label: Text(tag),
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: () => setState(() => _tags.remove(tag)),
                              side: BorderSide.none,
                              backgroundColor: cs.secondaryContainer,
                              labelStyle: TextStyle(color: cs.onSecondaryContainer),
                            )).toList(),
                          ),
                        ),
                      const SizedBox(height: 16),
                      // Schedule
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickSchedule,
                              icon: const Icon(Icons.calendar_month_rounded),
                              label: Text(_scheduledAt == null ? 'Chọn thời gian' : _formatDateTime(_scheduledAt!)),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          if (_scheduledAt != null) ...[
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              onPressed: () => setState(() => _scheduledAt = null),
                              icon: const Icon(Icons.close_rounded),
                              tooltip: 'Xóa lịch',
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Hủy'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () {
                      final title = _titleController.text.trim();
                      if (title.isEmpty) {
                        setState(() => _titleError = 'Nội dung không được để trống');
                        return;
                      }
                      widget.onSave(
                        title,
                        _descController.text.trim().isEmpty ? null : _descController.text.trim(),
                        _scheduledAt,
                        _priority,
                        _selectedCategory,
                        _tags,
                      );
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Lưu'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
