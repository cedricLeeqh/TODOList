import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task_item.dart';
import '../../state/todo_app_state.dart';

class TodoHomeScreen extends StatelessWidget {
  const TodoHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoAppState>(
      builder: (context, state, child) {
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final isCompact = width < 900;
                        final showSidebar = !state.isSidebarCollapsed || !isCompact;
                        final showDetailsInline = width >= 1180;
                        final selectedTask = state.selectedTask;

                        return Row(
                          children: [
                            if (showSidebar)
                              SizedBox(
                                width: state.isSidebarCollapsed && !isCompact ? 90 : 260,
                                child: _SidebarPane(compact: state.isSidebarCollapsed),
                              ),
                            if (showSidebar) const SizedBox(width: 16),
                            Expanded(
                              flex: showDetailsInline ? 6 : 7,
                              child: _TaskListPane(
                                isCompact: isCompact,
                                showInlineDetails: showDetailsInline,
                                showSidebar: showSidebar,
                              ),
                            ),
                            if (showDetailsInline) const SizedBox(width: 16),
                            if (showDetailsInline)
                              Expanded(
                                flex: 5,
                                child: _TaskDetailPane(task: selectedTask),
                              ),
                          ],
                        );
                      },
                    ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: context.read<TodoAppState>().createTask,
            backgroundColor: const Color(0xFF007AFF),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('New Task'),
          ),
        );
      },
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE3E9F2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: child,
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
                  child: Text(
                    'Projects',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
              IconButton(
                tooltip: compact ? 'Expand sidebar' : 'Collapse sidebar',
                onPressed: state.toggleSidebar,
                icon: Icon(compact ? Icons.chevron_right : Icons.chevron_left),
              ),
            ],
          ),
          if (!compact) const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: state.projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final project = state.projects[index];
                final selected = project.id == state.currentProjectId;
                return InkWell(
                  onTap: () => state.selectProject(project.id),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: selected
                          ? project.color.withValues(alpha: 0.12)
                          : const Color(0xFFF7F9FC),
                      border: Border.all(
                        color: selected
                            ? project.color.withValues(alpha: 0.35)
                            : const Color(0xFFE8EDF5),
                      ),
                    ),
                    child: compact
                        ? Center(
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: project.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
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
                                    fontWeight: FontWeight.w600,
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
  });

  final bool isCompact;
  final bool showInlineDetails;
  final bool showSidebar;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TodoAppState>();
    final currentProject = state.currentProject;

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isCompact)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton.filledTonal(
                    onPressed: state.toggleSidebar,
                    icon: Icon(showSidebar ? Icons.menu_open : Icons.menu),
                    tooltip: showSidebar ? 'Hide projects' : 'Show projects',
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentProject?.name ?? 'Tasks',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${state.tasks.length} item${state.tasks.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: state.createTask,
                icon: const Icon(Icons.add),
                label: Text(isCompact ? 'Add' : 'Add Task'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: state.tasks.isEmpty
                ? const _EmptyState()
                : ListView.separated(
                    itemCount: state.tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final task = state.tasks[index];
                      final selected = task.id == state.selectedTaskId;
                      return _TaskListTile(
                        task: task,
                        selected: selected,
                        onTap: () async {
                          state.selectTask(task.id);
                          if (!showInlineDetails) {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => Consumer<TodoAppState>(
                                  builder: (context, state, child) => Scaffold(
                                    backgroundColor: const Color(0xFFF4F7FB),
                                    appBar: AppBar(
                                      backgroundColor: Colors.transparent,
                                      elevation: 0,
                                    ),
                                    body: Padding(
                                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                                      child: _TaskDetailPane(task: state.selectedTask),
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
}

class _TaskListTile extends StatelessWidget {
  const _TaskListTile({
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
    final dueLabel = task.dueAt == null
        ? 'No due date'
        : '${task.dueAt!.year}-${task.dueAt!.month.toString().padLeft(2, '0')}-${task.dueAt!.day.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: selected ? const Color(0xFFEAF3FF) : const Color(0xFFF9FBFD),
          border: Border.all(
            color: selected ? const Color(0xFF8ABAFD) : const Color(0xFFE6ECF3),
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
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      decoration: task.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    task.notes.isEmpty ? 'No notes yet' : task.notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              dueLabel,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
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

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _notesController = TextEditingController();
    _syncFromWidget();
  }

  @override
  void didUpdateWidget(covariant _TaskDetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task?.id != widget.task?.id) {
      _syncFromWidget();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _syncFromWidget() {
    _titleController.text = widget.task?.title ?? '';
    _notesController.text = widget.task?.notes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    if (task == null) {
      return const _GlassCard(
        child: Center(
          child: Text(
            'Select a task to view its details.',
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
              'Task Details',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesController,
              minLines: 6,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ReadonlyField(
                    label: 'Due Date',
                    value: task.dueAt == null
                        ? 'Not scheduled'
                        : '${task.dueAt!.year}-${task.dueAt!.month.toString().padLeft(2, '0')}-${task.dueAt!.day.toString().padLeft(2, '0')}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Completed'),
                    value: task.isDone,
                    onChanged: (value) => state.toggleTaskDone(task, value),
                  ),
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
                            ? 'Untitled Task'
                            : _titleController.text.trim(),
                        notes: _notesController.text.trim(),
                      ),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Task saved')),
                      );
                    }
                  },
                  child: const Text('Save Changes'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete task?'),
                        content: const Text(
                          'This permanently removes the selected task from local storage.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await state.deleteSelectedTask();
                      if (context.mounted && Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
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
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.inbox_rounded, size: 52, color: Color(0xFF94A3B8)),
          SizedBox(height: 12),
          Text(
            'No tasks yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6),
          Text(
            'Create a task to start filling this project.',
            style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
