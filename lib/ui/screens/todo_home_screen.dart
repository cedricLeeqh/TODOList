import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/task_item.dart';
import '../../state/todo_app_state.dart';

class TodoHomeScreen extends StatefulWidget {
  const TodoHomeScreen({super.key});

  @override
  State<TodoHomeScreen> createState() => _TodoHomeScreenState();
}

class _TodoHomeScreenState extends State<TodoHomeScreen> {
  late final TextEditingController _quickAddController;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  TaskPriority _quickAddPriority = TaskPriority.normal;

  @override
  void initState() {
    super.initState();
    _quickAddController = TextEditingController();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _quickAddController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitQuickAdd(TodoAppState state) async {
    final title = _quickAddController.text.trim();
    if (title.isEmpty) {
      return;
    }
    _quickAddController.clear();
    await state.createTask(title: title, priority: _quickAddPriority);
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
    _searchController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _searchController.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoAppState>(
      builder: (context, state, child) {
        final shortcuts = <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.keyN, control: true):
              const _CreateTaskIntent(),
          const SingleActivator(LogicalKeyboardKey.keyF, control: true):
              const _FocusSearchIntent(),
          const SingleActivator(LogicalKeyboardKey.space):
              const _ToggleSelectedTaskIntent(),
        };

        final actions = <Type, Action<Intent>>{
          _CreateTaskIntent: CallbackAction<_CreateTaskIntent>(
            onInvoke: (intent) => state.createTask(),
          ),
          _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
            onInvoke: (intent) => _focusSearch(),
          ),
          _ToggleSelectedTaskIntent: CallbackAction<_ToggleSelectedTaskIntent>(
            onInvoke: (intent) => state.toggleSelectedTaskDone(),
          ),
        };

        return Shortcuts(
          shortcuts: shortcuts,
          child: Actions(
            actions: actions,
            child: Focus(
              autofocus: true,
              child: Scaffold(
                backgroundColor: const Color(0xFFE7EEF8),
                body: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFF8FBFF),
                        Color(0xFFE6EEF8),
                        Color(0xFFD7E7FB),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Positioned(
                        top: -120,
                        right: -80,
                        child: _Aura(
                          size: 320,
                          colors: [Color(0x33007AFF), Color(0x00FFFFFF)],
                        ),
                      ),
                      const Positioned(
                        left: -100,
                        bottom: -140,
                        child: _Aura(
                          size: 280,
                          colors: [Color(0x33FF8A65), Color(0x00FFFFFF)],
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            18,
                            state.activeReminder == null ? 18 : 92,
                            18,
                            18,
                          ),
                          child: state.isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final width = constraints.maxWidth;
                                    final isCompact = width < 980;
                                    final showSidebar =
                                        !state.isSidebarCollapsed || !isCompact;
                                    final showDetailsInline = width >= 1260;

                                    if (_searchController.text !=
                                        state.searchQuery) {
                                      _searchController.value =
                                          TextEditingValue(
                                        text: state.searchQuery,
                                        selection: TextSelection.collapsed(
                                          offset: state.searchQuery.length,
                                        ),
                                      );
                                    }

                                    return Row(
                                      children: [
                                        if (showSidebar)
                                          SizedBox(
                                            width: state.isSidebarCollapsed &&
                                                    !isCompact
                                                ? 92
                                                : 280,
                                            child: _SidebarPane(
                                              compact: state.isSidebarCollapsed,
                                            ),
                                          ),
                                        if (showSidebar)
                                          const SizedBox(width: 16),
                                        Expanded(
                                          flex: showDetailsInline ? 6 : 7,
                                          child: _TaskListPane(
                                            isCompact: isCompact,
                                            showInlineDetails:
                                                showDetailsInline,
                                            showSidebar: showSidebar,
                                            quickAddController:
                                                _quickAddController,
                                            searchController: _searchController,
                                            searchFocusNode: _searchFocusNode,
                                            quickAddPriority: _quickAddPriority,
                                            onQuickAddPriorityChanged:
                                                (priority) {
                                              setState(() {
                                                _quickAddPriority = priority;
                                              });
                                            },
                                            onQuickAdd: () =>
                                                _submitQuickAdd(state),
                                          ),
                                        ),
                                        if (showDetailsInline)
                                          const SizedBox(width: 16),
                                        if (showDetailsInline)
                                          Expanded(
                                            flex: 5,
                                            child: _TaskDetailPane(
                                              task: state.selectedTask,
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                        ),
                      ),
                      if (state.activeReminder != null)
                        Positioned(
                          top: 18,
                          left: 18,
                          right: 18,
                          child: _ReminderBanner(task: state.activeReminder!),
                        ),
                    ],
                  ),
                ),
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => state.createTask(),
                  backgroundColor: const Color(0xFF007AFF),
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: const Text('新建任务'),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReminderBanner extends StatelessWidget {
  const _ReminderBanner({required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final state = context.read<TodoAppState>();
    return _GlassCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1D6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Color(0xFFB45309),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '任务已到期',
                  style: TextStyle(fontSize: 13, color: Color(0xFF92400E)),
                ),
                const SizedBox(height: 2),
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              if (task.id != null) {
                state.activateTaskById(task.id!);
              }
            },
            child: const Text('打开'),
          ),
          IconButton(
            tooltip: '关闭提醒',
            onPressed: state.dismissActiveReminder,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

class _Aura extends StatelessWidget {
  const _Aura({
    required this.size,
    required this.colors,
  });

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.74),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x150F172A),
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SidebarPane extends StatelessWidget {
  const _SidebarPane({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TodoAppState>();
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!compact)
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '项目',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '管理今天的任务空间',
                        style:
                            TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
              IconButton(
                tooltip: compact ? '展开侧栏' : '折叠侧栏',
                onPressed: state.toggleSidebar,
                icon: Icon(compact ? Icons.chevron_right : Icons.chevron_left),
              ),
            ],
          ),
          if (!compact) const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              itemCount: state.projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final project = state.projects[index];
                final selected = project.id == state.currentProjectId;
                return InkWell(
                  onTap: () => state.selectProject(project.id),
                  borderRadius: BorderRadius.circular(22),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 16,
                      vertical: compact ? 14 : 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: selected
                          ? LinearGradient(
                              colors: [
                                project.color.withValues(alpha: 0.18),
                                Colors.white,
                              ],
                            )
                          : null,
                      color: selected ? null : const Color(0xFFF7FAFD),
                      border: Border.all(
                        color: selected
                            ? project.color.withValues(alpha: 0.45)
                            : const Color(0xFFE4EBF4),
                      ),
                    ),
                    child: compact
                        ? Center(
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: project.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: project.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  project.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskListPane extends StatelessWidget {
  const _TaskListPane({
    required this.isCompact,
    required this.showInlineDetails,
    required this.showSidebar,
    required this.quickAddController,
    required this.searchController,
    required this.searchFocusNode,
    required this.quickAddPriority,
    required this.onQuickAddPriorityChanged,
    required this.onQuickAdd,
  });

  final bool isCompact;
  final bool showInlineDetails;
  final bool showSidebar;
  final TextEditingController quickAddController;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final TaskPriority quickAddPriority;
  final ValueChanged<TaskPriority> onQuickAddPriorityChanged;
  final Future<void> Function() onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TodoAppState>();
    final currentProject = state.currentProject;
    final tasks = state.visibleTasks;

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isCompact)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 6),
                  child: IconButton.filledTonal(
                    onPressed: state.toggleSidebar,
                    icon: Icon(showSidebar ? Icons.menu_open : Icons.menu),
                    tooltip: showSidebar ? '隐藏项目' : '显示项目',
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentProject?.name ?? '任务',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _InfoPill(
                          label: '显示 ${tasks.length} 项',
                          icon: Icons.visibility_outlined,
                        ),
                        _InfoPill(
                          label: '${state.openTaskCount} 项未完成',
                          icon: Icons.circle_outlined,
                        ),
                        const _InfoPill(
                          label: '按优先级排序',
                          icon: Icons.keyboard_command_key,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => state.createTask(),
                icon: const Icon(Icons.add),
                label: Text(isCompact ? '添加' : '添加任务'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD9E5F2)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    controller: quickAddController,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: '快速添加任务，按 Enter 保存',
                      prefixIcon: const Icon(Icons.bolt_rounded),
                      suffixIcon: IconButton(
                        onPressed: onQuickAdd,
                        icon: const Icon(Icons.arrow_upward_rounded),
                        tooltip: '添加任务',
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.88),
                      border: _fieldBorder,
                      enabledBorder: _fieldBorder,
                      focusedBorder: _focusedFieldBorder,
                    ),
                    onSubmitted: (_) => onQuickAdd(),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          '快速优先级',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ...TaskPriority.values.map((priority) {
                          final selected = priority == quickAddPriority;
                          return ChoiceChip(
                            label: Text(priority.label),
                            selected: selected,
                            avatar: Icon(
                              Icons.flag_rounded,
                              size: 16,
                              color: selected
                                  ? _priorityTextColor(priority)
                                  : const Color(0xFF64748B),
                            ),
                            onSelected: (_) =>
                                onQuickAddPriorityChanged(priority),
                            selectedColor: _priorityBackgroundColor(priority),
                            side: BorderSide(
                              color: selected
                                  ? _priorityTextColor(priority)
                                  : const Color(0xFFD8E2EF),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          focusNode: searchFocusNode,
                          decoration: InputDecoration(
                            hintText: '搜索任务、备注、提醒',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: state.searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      searchController.clear();
                                      state.setSearchQuery('');
                                    },
                                    icon: const Icon(Icons.close),
                                    tooltip: '清空搜索',
                                  ),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.88),
                            border: _fieldBorder,
                            enabledBorder: _fieldBorder,
                            focusedBorder: _focusedFieldBorder,
                          ),
                          onChanged: state.setSearchQuery,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TaskListFilter.values.map((filter) {
                      final selected = filter == state.activeFilter;
                      return ChoiceChip(
                        label: Text(filter.label),
                        selected: selected,
                        onSelected: (_) => state.setFilter(filter),
                        selectedColor: const Color(0x33007AFF),
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFF6BA8FF)
                              : const Color(0xFFD8E2EF),
                        ),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFF0056C7)
                              : const Color(0xFF475569),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: tasks.isEmpty
                ? _EmptyState(hasFilters: state.searchQuery.isNotEmpty)
                : ListView.separated(
                    itemCount: tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final selected = task.id == state.selectedTaskId;
                      return _TaskListTile(
                        key: ValueKey(task.id),
                        task: task,
                        selected: selected,
                        onTap: () async {
                          state.selectTask(task.id);
                          if (!showInlineDetails) {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => Consumer<TodoAppState>(
                                  builder: (context, state, child) => Scaffold(
                                    backgroundColor: const Color(0xFFE7EEF8),
                                    appBar: AppBar(
                                      backgroundColor: Colors.transparent,
                                      elevation: 0,
                                    ),
                                    body: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        18,
                                        0,
                                        18,
                                        18,
                                      ),
                                      child: _TaskDetailPane(
                                        task: state.selectedTask,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  static final OutlineInputBorder _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFFD7E2EE)),
  );

  static final OutlineInputBorder _focusedFieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFF80B6FF), width: 1.4),
  );
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.66),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFDDE6F1)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF64748B)),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF475569),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskListTile extends StatelessWidget {
  const _TaskListTile({
    required super.key,
    required this.task,
    required this.selected,
    required this.onTap,
  });

  final TaskItem task;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = context.read<TodoAppState>();
    final dueLabel = _formatDueDate(task.dueAt);
    final isOverdue = task.dueAt != null &&
        task.dueAt!.isBefore(DateTime.now()) &&
        !task.isDone;

    return Dismissible(
      key: key!,
      background: _SwipeActionBackground(
        alignment: Alignment.centerLeft,
        color: const Color(0xFF0FA968),
        icon: task.isDone ? Icons.radio_button_unchecked : Icons.check_circle,
        label: task.isDone ? '重开' : '完成',
      ),
      secondaryBackground: const _SwipeActionBackground(
        alignment: Alignment.centerRight,
        color: Color(0xFFCC3D2E),
        icon: Icons.delete_outline,
        label: '删除',
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await state.toggleTaskDone(task, !task.isDone);
          return false;
        }

        await state.deleteTask(task);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('已删除“${task.title}”'),
                action: SnackBarAction(
                  label: '撤销',
                  onPressed: () => state.restoreDeletedTask(task),
                ),
              ),
            );
        }
        return true;
      },
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFFEAF4FF), Color(0xFFFDFEFF)],
                  )
                : null,
            color: selected ? null : const Color(0xFFF8FBFE),
            border: Border.all(
              color:
                  selected ? const Color(0xFF8CBEFF) : const Color(0xFFE0E8F2),
            ),
          ),
          child: Row(
            children: [
              Checkbox(
                value: task.isDone,
                onChanged: (value) =>
                    state.toggleTaskDone(task, value ?? false),
                activeColor: const Color(0xFF007AFF),
                shape: const CircleBorder(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        if (task.isDone)
                          const _MiniStatusBadge(
                            label: '已完成',
                            color: Color(0xFFDBF5E7),
                            textColor: Color(0xFF117A48),
                          )
                        else
                          _MiniStatusBadge(
                            label: task.priority.label,
                            color: _priorityBackgroundColor(task.priority),
                            textColor: _priorityTextColor(task.priority),
                          ),
                        const SizedBox(width: 6),
                        if (!task.isDone && isOverdue)
                          const _MiniStatusBadge(
                            label: '已过期',
                            color: Color(0xFFFEE2E2),
                            textColor: Color(0xFFB42318),
                          )
                        else if (!task.isDone && task.dueAt != null)
                          const _MiniStatusBadge(
                            label: '截止',
                            color: Color(0xFFE0F2FE),
                            textColor: Color(0xFF075985),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      task.notes.isEmpty ? '暂无备注' : task.notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dueLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue
                          ? const Color(0xFFB42318)
                          : const Color(0xFF64748B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDurationHours(task.plannedMinutes),
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF94A3B8),
                    ),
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

class _SwipeActionBackground extends StatelessWidget {
  const _SwipeActionBackground({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isStart = alignment == Alignment.centerLeft;
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.only(left: isStart ? 22 : 0, right: isStart ? 0 : 22),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isStart) Text(label, style: _swipeTextStyle),
          if (!isStart) const SizedBox(width: 8),
          Icon(icon, color: Colors.white),
          if (isStart) const SizedBox(width: 8),
          if (isStart) Text(label, style: _swipeTextStyle),
        ],
      ),
    );
  }

  static const TextStyle _swipeTextStyle = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w800,
  );
}

class _MiniStatusBadge extends StatelessWidget {
  const _MiniStatusBadge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _TaskDetailPane extends StatefulWidget {
  const _TaskDetailPane({required this.task});

  final TaskItem? task;

  @override
  State<_TaskDetailPane> createState() => _TaskDetailPaneState();
}

class _TaskDetailPaneState extends State<_TaskDetailPane> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _durationValueController;
  DateTime? _draftDueAt;
  TaskPriority _draftPriority = TaskPriority.normal;
  TaskDurationUnit _draftDurationUnit = TaskDurationUnit.hour;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _notesController = TextEditingController();
    _durationValueController = TextEditingController();
    _syncFromWidget();
  }

  @override
  void didUpdateWidget(covariant _TaskDetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task?.id != widget.task?.id ||
        oldWidget.task?.updatedAt != widget.task?.updatedAt) {
      _syncFromWidget();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _durationValueController.dispose();
    super.dispose();
  }

  void _syncFromWidget() {
    _titleController.text = widget.task?.title ?? '';
    _notesController.text = widget.task?.notes ?? '';
    _draftDueAt = widget.task?.dueAt;
    _draftPriority = widget.task?.priority ?? TaskPriority.normal;
    final plannedMinutes = widget.task?.plannedMinutes ?? 60;
    _draftDurationUnit = TaskDurationUnit.bestFitForMinutes(plannedMinutes);
    _durationValueController.text =
        _durationValueText(plannedMinutes, _draftDurationUnit);
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initial = _draftDueAt ?? now.add(const Duration(hours: 1));
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (pickedDate == null || !mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (pickedTime == null) {
      return;
    }

    setState(() {
      _draftDueAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    if (task == null) {
      return const _GlassCard(
        child: Center(
          child: Text(
            '选择一个任务查看详情。',
            style: TextStyle(fontSize: 16, color: Color(0xFF64748B)),
          ),
        ),
      );
    }

    final state = context.read<TodoAppState>();

    return _GlassCard(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '任务详情',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              '编辑优先级、截止时间和计划时长。高优先级任务插队时会自动后延低优先级任务。',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: '标题',
                border: _fieldBorder,
                enabledBorder: _fieldBorder,
                focusedBorder: _focusedFieldBorder,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesController,
              minLines: 6,
              maxLines: 10,
              decoration: InputDecoration(
                labelText: '备注',
                alignLabelWithHint: true,
                border: _fieldBorder,
                enabledBorder: _fieldBorder,
                focusedBorder: _focusedFieldBorder,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '优先级',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<TaskPriority>(
              segments: TaskPriority.values
                  .map(
                    (priority) => ButtonSegment<TaskPriority>(
                      value: priority,
                      label: Text(priority.label),
                      icon: Icon(
                        Icons.flag_rounded,
                        color: _priorityTextColor(priority),
                      ),
                    ),
                  )
                  .toList(growable: false),
              selected: {_draftPriority},
              onSelectionChanged: (selection) {
                setState(() {
                  _draftPriority = selection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ReadonlyField(
                    label: '截止时间',
                    value: _draftDueAt == null
                        ? '未设置'
                        : _formatDueDate(_draftDueAt, includeTime: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DurationInput(
                    controller: _durationValueController,
                    unit: _draftDurationUnit,
                    labelText: '计划时长',
                    helperText: '小时/天/周/月，用于排程后延',
                    onUnitChanged: (unit) {
                      setState(() {
                        _draftDurationUnit = unit;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('已完成'),
                    subtitle: const Text('按 Space 切换当前任务状态'),
                    value: task.isDone,
                    onChanged: (value) => state.toggleTaskDone(task, value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _pickDueDate,
                  icon: const Icon(Icons.schedule),
                  label: const Text('设置截止时间'),
                ),
                OutlinedButton.icon(
                  onPressed: _draftDueAt == null
                      ? null
                      : () {
                          setState(() {
                            _draftDueAt = null;
                          });
                        },
                  icon: const Icon(Icons.event_busy),
                  label: const Text('清除截止时间'),
                ),
                FilledButton.tonalIcon(
                  onPressed: task.dueAt == null
                      ? null
                      : () => _showDelayDialog(context, state, task),
                  icon: const Icon(Icons.more_time_rounded),
                  label: const Text('延期'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                FilledButton(
                  onPressed: () async {
                    await state.saveTask(
                      task.copyWith(
                        title: _titleController.text.trim().isEmpty
                            ? '未命名任务'
                            : _titleController.text.trim(),
                        notes: _notesController.text.trim(),
                        dueAt: _draftDueAt,
                        clearDueAt: _draftDueAt == null,
                        priority: _draftPriority,
                        plannedMinutes: _parsePlannedMinutes(),
                      ),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('任务已保存')),
                      );
                    }
                  },
                  child: const Text('保存修改'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('删除任务？'),
                        content: const Text(
                          '这会从本地存储中删除当前任务。',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('取消'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('删除'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      final deletedTask = task;
                      await state.deleteTask(deletedTask);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('已删除“${deletedTask.title}”'),
                            action: SnackBarAction(
                              label: '撤销',
                              onPressed: () =>
                                  state.restoreDeletedTask(deletedTask),
                            ),
                          ),
                        );
                      }
                      if (context.mounted && Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                  ),
                  child: const Text('删除'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _parsePlannedMinutes() {
    final parsed = int.tryParse(_durationValueController.text.trim()) ?? 1;
    return parsed.clamp(1, 999) * _draftDurationUnit.minutes;
  }

  Future<void> _showDelayDialog(
    BuildContext context,
    TodoAppState state,
    TaskItem task,
  ) async {
    final result = await showDialog<_DurationSelection>(
      context: context,
      builder: (context) => const _DelayTaskDialog(),
    );
    if (result == null || !context.mounted) {
      return;
    }

    await state.delayTask(
      task,
      value: result.value,
      unit: result.unit,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已延期 ${result.value} ${result.unit.label}')),
      );
    }
  }

  static final OutlineInputBorder _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFFD7E2EE)),
  );

  static final OutlineInputBorder _focusedFieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFF80B6FF), width: 1.4),
  );
}

class _DurationInput extends StatelessWidget {
  const _DurationInput({
    required this.controller,
    required this.unit,
    required this.labelText,
    required this.helperText,
    required this.onUnitChanged,
  });

  final TextEditingController controller;
  final TaskDurationUnit unit;
  final String labelText;
  final String helperText;
  final ValueChanged<TaskDurationUnit> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: labelText,
        helperText: helperText,
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<TaskDurationUnit>(
              value: unit,
              items: TaskDurationUnit.values
                  .map(
                    (unit) => DropdownMenuItem<TaskDurationUnit>(
                      value: unit,
                      child: Text(unit.label),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (unit) {
                if (unit != null) {
                  onUnitChanged(unit);
                }
              },
            ),
          ),
        ),
        border: _fieldBorder,
        enabledBorder: _fieldBorder,
        focusedBorder: _focusedFieldBorder,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.9),
      ),
    );
  }

  static final OutlineInputBorder _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFFD7E2EE)),
  );

  static final OutlineInputBorder _focusedFieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFF80B6FF), width: 1.4),
  );
}

class _DurationSelection {
  const _DurationSelection({
    required this.value,
    required this.unit,
  });

  final int value;
  final TaskDurationUnit unit;
}

class _DelayTaskDialog extends StatefulWidget {
  const _DelayTaskDialog();

  @override
  State<_DelayTaskDialog> createState() => _DelayTaskDialogState();
}

class _DelayTaskDialogState extends State<_DelayTaskDialog> {
  late final TextEditingController _valueController;
  TaskDurationUnit _unit = TaskDurationUnit.day;

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('延期任务'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('选择要后延的时间。月按 30 天计算。'),
          const SizedBox(height: 16),
          _DurationInput(
            controller: _valueController,
            unit: _unit,
            labelText: '延期时长',
            helperText: '支持小时、天、周、月',
            onUnitChanged: (unit) {
              setState(() {
                _unit = unit;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final value = int.tryParse(_valueController.text.trim()) ?? 1;
            Navigator.of(context).pop(
              _DurationSelection(
                value: value.clamp(1, 999),
                unit: _unit,
              ),
            );
          },
          child: const Text('确认延期'),
        ),
      ],
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  const _ReadonlyField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFD),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE6F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilters});

  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_rounded,
              size: 42,
              color: Color(0xFF78A6E5),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? '没有匹配的任务' : '暂无任务',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters ? '换一个筛选条件，或清空搜索关键词。' : '创建一个任务，开始规划这个项目。',
            style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

String _formatDueDate(DateTime? dateTime, {bool includeTime = false}) {
  if (dateTime == null) {
    return '无截止时间';
  }

  final today = DateTime.now();
  final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final todayOnly = DateTime(today.year, today.month, today.day);
  final difference = dateOnly.difference(todayOnly).inDays;

  String label;
  if (difference == 0) {
    label = '今天';
  } else if (difference == 1) {
    label = '明天';
  } else if (difference == -1) {
    label = '昨天';
  } else {
    label =
        '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }

  if (!includeTime) {
    return label;
  }

  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$label $hour:$minute';
}

String _durationValueText(int plannedMinutes, TaskDurationUnit unit) {
  return (plannedMinutes / unit.minutes).ceil().clamp(1, 999).toString();
}

String _formatDurationHours(int plannedMinutes) {
  final unit = TaskDurationUnit.bestFitForMinutes(plannedMinutes);
  final value = (plannedMinutes / unit.minutes).ceil().clamp(1, 999);
  return '$value ${unit.label}';
}

Color _priorityBackgroundColor(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.urgent => const Color(0xFFFFE4E6),
    TaskPriority.high => const Color(0xFFFFF1D6),
    TaskPriority.normal => const Color(0xFFE0F2FE),
  };
}

Color _priorityTextColor(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.urgent => const Color(0xFFBE123C),
    TaskPriority.high => const Color(0xFFB45309),
    TaskPriority.normal => const Color(0xFF075985),
  };
}

class _CreateTaskIntent extends Intent {
  const _CreateTaskIntent();
}

class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

class _ToggleSelectedTaskIntent extends Intent {
  const _ToggleSelectedTaskIntent();
}
