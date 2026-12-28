import 'package:material_ui/material_ui.dart';
import '../models/project_model.dart';
import '../models/social_models.dart';
import '../theme/app_theme.dart';

/// Project Details screen: shows project details, owner info, team members
/// (with Add Member option), tasks (create, assign, set deadline, update status),
/// dynamic progress, and Request to Join.
class ProjectDetailsScreen extends StatefulWidget {
  final ProjectModel project;
  final String currentUserId;
  final bool hasPendingRequest;
  final List<ProjectTaskModel> tasks;
  final VoidCallback onRequestJoin;
  final void Function({
    required String projectId,
    required String title,
    required String assignee,
    required String deadline,
  }) onAddTask;
  final void Function(String taskId, String status) onUpdateTaskStatus;
  final void Function(String projectId, String memberName) onAddLocalMember;

  const ProjectDetailsScreen({
    super.key,
    required this.project,
    required this.currentUserId,
    required this.hasPendingRequest,
    required this.tasks,
    required this.onRequestJoin,
    required this.onAddTask,
    required this.onUpdateTaskStatus,
    required this.onAddLocalMember,
  });

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  final List<String> _addedMembers = [];

  void _openAddTaskDialog() {
    final titleCtrl = TextEditingController();
    final deadlineCtrl = TextEditingController(text: 'Dec 28');
    final allMembers = <String>[
      ...widget.project.members.map((m) => m.name),
      ..._addedMembers,
    ];
    String assignee = allMembers.isNotEmpty ? allMembers.first : 'Alex Morgan';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Task Title'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: assignee,
                decoration: const InputDecoration(labelText: 'Assign To'),
                items: allMembers
                    .toSet()
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => assignee = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: deadlineCtrl,
                decoration: const InputDecoration(
                  labelText: 'Deadline',
                  hintText: 'e.g. Dec 28',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                widget.onAddTask(
                  projectId: widget.project.id,
                  title: titleCtrl.text.trim(),
                  assignee: assignee,
                  deadline: deadlineCtrl.text.trim().isEmpty
                      ? 'TBD'
                      : deadlineCtrl.text.trim(),
                );
                Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddMemberDialog() {
    final nameCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Team Member'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Member Name',
            hintText: 'e.g. Rahul M',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              widget.onAddLocalMember(widget.project.id, name);
              setState(() => _addedMembers.add(name));
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = widget.project.owner.id == widget.currentUserId;
    final isMember = widget.project.members.any((m) => m.id == widget.currentUserId);

    final projectTasks = widget.tasks
        .where((t) => t.projectId == widget.project.id || t.projectId == 'default')
        .toList();
    final doneCount = projectTasks.where((t) => t.status == 'Done').length;
    final computedProgress = projectTasks.isEmpty
        ? widget.project.progress
        : ((doneCount / projectTasks.length) * 100).round();

    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(title: Text(widget.project.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.pinkSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(widget.project.icon,
                          style: const TextStyle(fontSize: 25)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.project.category.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.pinkAccent,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            widget.project.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.project.description.isEmpty
                      ? 'Collaborative project in IdeaSpace.'
                      : widget.project.description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${widget.project.type} · ${widget.project.status}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$computedProgress% complete',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: computedProgress / 100,
                    minHeight: 8,
                    backgroundColor: AppTheme.borderSoft,
                    valueColor: const AlwaysStoppedAnimation(AppTheme.pinkAccent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Team Members
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TEAM MEMBERS (${widget.project.members.length + _addedMembers.length})',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppTheme.pinkAccent,
                      ),
                    ),
                    if (isOwner)
                      TextButton.icon(
                        onPressed: _openAddMemberDialog,
                        icon: const Icon(Icons.person_add_alt_1, size: 16),
                        label: const Text('Add Member'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final member in widget.project.members)
                  _MemberRow(
                    name: member.name,
                    role: member.id == widget.project.owner.id
                        ? 'Owner'
                        : member.role,
                  ),
                for (final extra in _addedMembers)
                  _MemberRow(name: extra, role: 'Collaborator'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tasks Section
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PROJECT TASKS (${projectTasks.length})',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppTheme.pinkAccent,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openAddTaskDialog,
                      icon: const Icon(Icons.add_task, size: 16),
                      label: const Text('Add Task'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (projectTasks.isEmpty)
                  const Text(
                    'No tasks yet. Tap "Add Task" to assign work and deadlines.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  )
                else
                  for (final task in projectTasks)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgPage,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderSoft),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Assignee: ${task.assignee} · Due: ${task.deadline}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DropdownButton<String>(
                            value: task.status,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: 'To Do', child: Text('To Do')),
                              DropdownMenuItem(
                                value: 'In Progress',
                                child: Text('In Progress'),
                              ),
                              DropdownMenuItem(value: 'Done', child: Text('Done')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                widget.onUpdateTaskStatus(task.id, val);
                                setState(() {});
                              }
                            },
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (!isOwner && !isMember)
            SizedBox(
              height: 50,
              child: widget.hasPendingRequest
                  ? OutlinedButton(
                      onPressed: null,
                      child: const Text('Request Pending'),
                    )
                  : ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onRequestJoin();
                      },
                      child: const Text('Request to Join'),
                    ),
            ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  final String name;
  final String role;
  const _MemberRow({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgPage,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
            role,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
