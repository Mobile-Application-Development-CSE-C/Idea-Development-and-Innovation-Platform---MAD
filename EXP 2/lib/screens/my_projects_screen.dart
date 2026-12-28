import 'package:material_ui/material_ui.dart';
import '../models/join_request_model.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';
import '../widgets/project_card.dart';

/// Displays Created Projects, Joined Projects, and My Join Requests with status & Cancel.
class MyProjectsScreen extends StatefulWidget {
  final String currentUserId;
  final List<ProjectModel> projects;
  final List<JoinRequestModel> sentRequests;
  final Set<String> pendingProjectIds;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenCreateProject;
  final void Function(ProjectModel project) onOpenProjectDetails;
  final void Function(ProjectModel project) onRequestJoin;
  final Future<void> Function(String requestId) onCancelRequest;

  const MyProjectsScreen({
    super.key,
    required this.currentUserId,
    required this.projects,
    required this.sentRequests,
    required this.pendingProjectIds,
    required this.onRefresh,
    required this.onOpenCreateProject,
    required this.onOpenProjectDetails,
    required this.onRequestJoin,
    required this.onCancelRequest,
  });

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  int _tabIndex = 0; // 0 = Created, 1 = Joined, 2 = My Requests
  String? _cancellingId;

  @override
  Widget build(BuildContext context) {
    final created = widget.projects
        .where((p) => p.owner.id == widget.currentUserId)
        .toList();
    final joined = widget.projects
        .where(
          (p) =>
              p.owner.id != widget.currentUserId &&
              p.members.any((m) => m.id == widget.currentUserId),
        )
        .toList();
    final explore = widget.projects
        .where((p) => p.owner.id != widget.currentUserId)
        .toList();

    return RefreshIndicator(
      color: AppTheme.pinkAccent,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR WORKSPACE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: AppTheme.pinkAccent,
                    ),
                  ),
                  Text(
                    'My Projects',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: widget.onOpenCreateProject,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Project'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _TabChip(
                  label: 'Created (${created.length})',
                  active: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                const SizedBox(width: 8),
                _TabChip(
                  label: 'Joined (${joined.length})',
                  active: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                const SizedBox(width: 8),
                _TabChip(
                  label: 'Discover (${explore.length})',
                  active: _tabIndex == 2,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
                const SizedBox(width: 8),
                _TabChip(
                  label: 'My Requests (${widget.sentRequests.length})',
                  active: _tabIndex == 3,
                  onTap: () => setState(() => _tabIndex = 3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_tabIndex == 0)
            if (created.isEmpty)
              const _EmptyBox(
                text: 'You have not created any projects yet. Tap "New Project" to start one!',
              )
            else
              for (final p in created) ...[
                ProjectCard(
                  project: p,
                  currentUserId: widget.currentUserId,
                  hasPendingRequest: false,
                  onViewDetails: () => widget.onOpenProjectDetails(p),
                ),
                const SizedBox(height: 14),
              ],
          if (_tabIndex == 1)
            if (joined.isEmpty)
              const _EmptyBox(
                text: 'Projects where your join request is accepted will appear here.',
              )
            else
              for (final p in joined) ...[
                ProjectCard(
                  project: p,
                  currentUserId: widget.currentUserId,
                  hasPendingRequest: false,
                  onViewDetails: () => widget.onOpenProjectDetails(p),
                ),
                const SizedBox(height: 14),
              ],
          if (_tabIndex == 2)
            if (explore.isEmpty)
              const _EmptyBox(text: 'No projects from other creators yet.')
            else
              for (final p in explore) ...[
                ProjectCard(
                  project: p,
                  currentUserId: widget.currentUserId,
                  hasPendingRequest: widget.pendingProjectIds.contains(p.id),
                  onViewDetails: () => widget.onOpenProjectDetails(p),
                  onRequestJoin: () => widget.onRequestJoin(p),
                ),
                const SizedBox(height: 14),
              ],
          if (_tabIndex == 3)
            if (widget.sentRequests.isEmpty)
              const _EmptyBox(text: 'You have not sent any join requests yet.')
            else
              for (final req in widget.sentRequests) ...[
                _SentRequestCard(
                  request: req,
                  cancelling: _cancellingId == req.id,
                  onCancel: () async {
                    setState(() => _cancellingId = req.id);
                    try {
                      await widget.onCancelRequest(req.id);
                    } finally {
                      if (mounted) setState(() => _cancellingId = null);
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: AppTheme.pinkSoft,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: active ? AppTheme.pinkAccent : AppTheme.textSecondary,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final String text;
  const _EmptyBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
      ),
    );
  }
}

class _SentRequestCard extends StatelessWidget {
  final JoinRequestModel request;
  final bool cancelling;
  final VoidCallback onCancel;

  const _SentRequestCard({
    required this.request,
    required this.cancelling,
    required this.onCancel,
  });

  (Color bg, Color fg) get _statusColors {
    switch (request.status) {
      case 'Accepted':
        return (AppTheme.mintBg, AppTheme.mintText);
      case 'Rejected':
        return (AppTheme.dangerBg, AppTheme.dangerText);
      default:
        return (AppTheme.yellowBg, AppTheme.yellowText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _statusColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  request.projectTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  request.status,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Role: ${request.role} · Owner: ${request.projectOwnerName}',
            style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            '"${request.message}"',
            style: const TextStyle(fontSize: 13.5, color: AppTheme.textPrimary),
          ),
          if (request.status == 'Pending') ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: cancelling ? null : onCancel,
              child: Text(cancelling ? 'Cancelling...' : 'Cancel Request'),
            ),
          ],
        ],
      ),
    );
  }
}
