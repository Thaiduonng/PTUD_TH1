import 'package:flutter/material.dart';

import 'models/task.dart';
import 'widgets/todo_item_widget.dart';
import 'widgets/dialogs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString('theme_mode');
    if (s == 'dark') {
      setState(() => _themeMode = ThemeMode.dark);
    } else if (s == 'light') {
      setState(() => _themeMode = ThemeMode.light);
    }
  }

  Future<void> _toggleTheme() async {
    setState(() => _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', _themeMode == ThemeMode.dark ? 'dark' : 'light');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _themeMode,
      home: TodoPage(themeMode: _themeMode, onToggleTheme: _toggleTheme),
    );
  }
}

enum TaskFilter { all, pending, completed }

class TodoPage extends StatefulWidget {
  const TodoPage({super.key, required this.themeMode, required this.onToggleTheme});

  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Task> _tasks = [];
  final List<Category> _categories = [
    Category(id: '1', name: 'Công việc', color: '#6750A4'),
    Category(id: '2', name: 'Cá nhân', color: '#B5270E'),
    Category(id: '3', name: 'Mua sắm', color: '#146C2E'),
  ];
  bool _completedFirst = false;
  TaskFilter _filter = TaskFilter.all;
  String _searchQuery = '';
  bool _showUrgentOnly = false;
  int _selectedTab = 0;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCompleted(Task task) {
    setState(() => task.completed = !task.completed);
  }

  void _deleteTask(Task task) {
    setState(() => _tasks.remove(task));
  }

  Future<bool> _confirmDelete(Task task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_rounded),
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa công việc này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _showErrorDialog(String message) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.error_outline_rounded),
        title: const Text('Lỗi'),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _editTask(Task task) {
    showDialog<void>(
      context: context,
      builder: (context) => EditTaskDialog(
        categories: _categories,
        task: task,
        onSave: (title, desc, schedule, priority, category, tags) async {
          if (title.isEmpty) {
            await _showErrorDialog('Nội dung không được để trống');
            return;
          }
          setState(() {
            task.title = title;
            task.description = desc;
            task.scheduledAt = schedule;
            task.priority = priority;
            task.category = category;
            task.tags = tags;
          });
        },
      ),
    );
  }

  void _showTaskDetails(Task task) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: task.getPriorityColor().withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    task.getPriorityText(),
                    style: TextStyle(
                      color: task.getPriorityColor(),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (task.description != null && task.description!.isNotEmpty) ...[
              Text('Mô tả', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.primary)),
              const SizedBox(height: 6),
              Card(
                elevation: 0,
                color: cs.surfaceContainerHighest,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(task.description!),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (task.scheduledAt != null) ...[
              _detailRow(
                context,
                Icons.schedule_rounded,
                'Thời gian',
                _formatDateTime(task.scheduledAt!),
              ),
              const SizedBox(height: 12),
            ],
            if (task.category != null) ...[
              _detailRow(
                context,
                Icons.label_rounded,
                'Hạng mục',
                _getCategoryName(task.category!),
              ),
              const SizedBox(height: 12),
            ],
            _detailRow(
              context,
              task.completed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              'Trạng thái',
              task.completed ? 'Đã hoàn thành' : 'Chưa hoàn thành',
              valueColor: task.completed ? Colors.green : cs.onSurface,
            ),
            if (task.tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Tags', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.primary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: task.tags
                    .map((tag) => Chip(
                          label: Text(tag),
                          side: BorderSide.none,
                          backgroundColor: cs.secondaryContainer,
                          labelStyle: TextStyle(color: cs.onSecondaryContainer),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Đóng'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _editTask(task);
                    },
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Chỉnh sửa'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context, IconData icon, String label, String value, {Color? valueColor}) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: cs.primary),
        const SizedBox(width: 10),
        Text('$label: ', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
          ),
        ),
      ],
    );
  }

  String _getCategoryName(String categoryId) {
    try {
      return _categories.firstWhere((c) => c.id == categoryId).name;
    } catch (e) {
      return 'Unknown';
    }
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  List<Task> get _sortedTasks {
    final list = List<Task>.from(_tasks);
    list.sort((a, b) {
      final aPriority = a.getPrioritySortOrder();
      final bPriority = b.getPrioritySortOrder();
      if (aPriority != bPriority) return aPriority.compareTo(bPriority);
      final aSched = a.scheduledAt?.millisecondsSinceEpoch ?? 9223372036854775807;
      final bSched = b.scheduledAt?.millisecondsSinceEpoch ?? 9223372036854775807;
      if (aSched != bSched) return aSched.compareTo(bSched);
      if (a.completed == b.completed) return 0;
      return _completedFirst ? (a.completed ? -1 : 1) : (a.completed ? 1 : -1);
    });
    return list;
  }

  List<Task> get _filteredTasks {
    var list = _sortedTasks;
    if (_searchQuery.isNotEmpty) {
      list = list.where((t) =>
        t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (t.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
        t.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()))
      ).toList();
    }
    switch (_filter) {
      case TaskFilter.pending:
        list = list.where((t) => !t.completed).toList();
        break;
      case TaskFilter.completed:
        list = list.where((t) => t.completed).toList();
        break;
      case TaskFilter.all:
        break;
    }
    if (_showUrgentOnly) {
      list = list.where((t) => t.priority == Priority.urgent).toList();
    }
    return list;
  }

  List<Task> get _displayTasks => _filteredTasks;
  int get _pendingCount => _tasks.where((t) => !t.completed).length;
  int get _completedCount => _tasks.where((t) => t.completed).length;

  Map<String, List<Task>> get _groupedByDate {
    final Map<String, List<Task>> map = {};
    for (final t in _tasks) {
      if (t.scheduledAt == null) continue;
      final d = t.scheduledAt!;
      final key = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      map.putIfAbsent(key, () => []).add(t);
    }
    final sortedKeys = map.keys.toList()..sort();
    final sortedMap = <String, List<Task>>{};
    for (final k in sortedKeys) {
      final list = map[k]!;
      list.sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
      sortedMap[k] = list;
    }
    return sortedMap;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 4,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Tìm công việc...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: cs.onSurfaceVariant),
                ),
                style: Theme.of(context).textTheme.titleLarge,
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : const Text('Công việc'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: _isSearching ? 'Đóng tìm kiếm' : 'Tìm kiếm',
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            tooltip: widget.themeMode == ThemeMode.dark ? 'Chế độ sáng' : 'Chế độ tối',
            icon: Icon(widget.themeMode == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: widget.onToggleTheme,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Bộ lọc',
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: 'completedFirst',
                checked: _completedFirst,
                child: const Text('Hiển thị đã xong trước'),
              ),
              CheckedPopupMenuItem(
                value: 'urgentOnly',
                checked: _showUrgentOnly,
                child: const Text('Chỉ xem Rất cao'),
              ),
            ],
            onSelected: (val) {
              setState(() {
                if (val == 'completedFirst') _completedFirst = !_completedFirst;
                if (val == 'urgentOnly') _showUrgentOnly = !_showUrgentOnly;
              });
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildTasksTab(cs),
          _buildCalendarTab(cs),
        ],
      ),
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton.extended(
              onPressed: _showAddTaskSheet,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Thêm việc'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _pendingCount > 0,
              label: Text('$_pendingCount'),
              child: const Icon(Icons.check_box_outline_blank_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: _pendingCount > 0,
              label: Text('$_pendingCount'),
              child: const Icon(Icons.check_box_rounded),
            ),
            label: 'Công việc',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Lịch',
          ),
        ],
      ),
    );
  }

  Widget _buildTasksTab(ColorScheme cs) {
    return Column(
      children: [
        // Filter chips row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text('Tất cả (${_tasks.length})'),
                  selected: _filter == TaskFilter.all,
                  onSelected: (_) => setState(() => _filter = TaskFilter.all),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text('Chưa xong ($_pendingCount)'),
                  selected: _filter == TaskFilter.pending,
                  onSelected: (_) => setState(() => _filter = TaskFilter.pending),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text('Đã xong ($_completedCount)'),
                  selected: _filter == TaskFilter.completed,
                  onSelected: (_) => setState(() => _filter = TaskFilter.completed),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _displayTasks.isEmpty
              ? _buildEmptyState(
                  icon: Icons.inbox_rounded,
                  message: _searchQuery.isNotEmpty
                      ? 'Không tìm thấy công việc nào'
                      : 'Chưa có công việc nào\nNhấn + để thêm mới',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 88),
                  itemCount: _displayTasks.length,
                  itemBuilder: (context, index) {
                    final task = _displayTasks[index];
                    return Dismissible(
                      key: Key(task.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (direction) async {
                        final ok = await _confirmDelete(task);
                        if (ok) setState(() => _tasks.remove(task));
                        return ok;
                      },
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Icon(
                          Icons.delete_rounded,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      child: TodoItemWidget(
                        key: Key(task.id),
                        task: task,
                        onToggle: () => _toggleCompleted(task),
                        onTap: () => _showTaskDetails(task),
                        onEdit: () => _editTask(task),
                        onDelete: () async {
                          if (await _confirmDelete(task)) _deleteTask(task);
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCalendarTab(ColorScheme cs) {
    if (_groupedByDate.isEmpty) {
      return _buildEmptyState(
        icon: Icons.event_note_rounded,
        message: 'Không có công việc nào được lên lịch',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
      children: _groupedByDate.entries.map((entry) {
        final dateLabel = entry.key;
        final items = entry.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  Icon(Icons.today_rounded, size: 18, color: cs.primary),
                  const SizedBox(width: 8),
                  Text(
                    dateLabel,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            ...items.map((t) => TodoItemWidget(
                  task: t,
                  onToggle: () => _toggleCompleted(t),
                  onTap: () => _showTaskDetails(t),
                  onEdit: () => _editTask(t),
                  onDelete: () async {
                    if (await _confirmDelete(t)) _deleteTask(t);
                  },
                )),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 80, color: cs.onSurfaceVariant.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return AddTaskSheet(
          categories: _categories,
          onAdd: (title, desc, schedule, priority, category, tags) {
            if (title.isEmpty) {
              _showErrorDialog('Nội dung không được để trống');
              return;
            }
            setState(() {
              _tasks.add(Task(
                id: DateTime.now().toIso8601String(),
                title: title,
                description: desc,
                scheduledAt: schedule,
                priority: priority,
                category: category,
                tags: tags,
              ));
            });
          },
        );
      },
    );
  }
}
