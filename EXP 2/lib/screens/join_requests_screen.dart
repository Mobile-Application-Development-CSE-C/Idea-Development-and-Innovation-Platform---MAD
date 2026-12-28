import 'package:material_ui/material_ui.dart';
import '../models/join_request_model.dart';
import '../theme/app_theme.dart';

/// Screen for project owners to manage received join requests (Accept / Reject)
/// and view sent requests.
class JoinRequestsScreen extends StatefulWidget {
  final List<JoinRequestModel> receivedRequests;
  final List<JoinRequestModel> sentRequests;
  final Future<void> Function() onRefresh;
  final Future<void> Function(String requestId) onAccept;
  final Future<void> Function(String requestId) onReject;
  final Future<void> Function(String requestId) onCancel;

  const JoinRequestsScreen({
    super.key,
    required this.receivedRequests,
    required this.sentRequests,
    required this.onRefresh,
    required this.onAccept,
    required this.onReject,
    required this.onCancel,
  });

  @override
  State<JoinRequestsScreen> createState() => _JoinRequestsScreenState();
}

class _JoinRequestsScreenState extends State<JoinRequestsScreen> {
  int _tab = 0; // 0 = Received (Owner), 1 = Sent (Applicant)
  String? _processingId;

  Future<void> _runAction(String id, Future<void> Function(String) fn) async {
    setState(() => _processingId = id);
    try {
      await fn(id);
    } finally {
      if (mounted) setState(() => _processingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount =
        widget.receivedRequests.where((r) => r.status == 'Pending').length;

    return RefreshIndicator(
      color: AppTheme.pinkAccent,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const Text(
            'OWNER APPROVALS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: AppTheme.pinkAccent,
            ),
          ),
          const Text(
            'Join Requests',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text('Received ($pendingCount pending)'),
                  ),
                  selected: _tab == 0,
                  selectedColor: AppTheme.pinkSoft,
                  onSelected: (_) => setState(() => _tab = 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: Center(
                    child: Text('Sent (${widget.sentRequests.length})'),
                  ),
                  selected: _tab == 1,
                  selectedColor: AppTheme.pinkSoft,
                  onSelected: (_) => setState(() => _tab = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_tab == 0)
            if (widget.receivedRequests.isEmpty)
              const _EmptyNotice('No join requests received for your projects yet.')
            else
              for (final req in widget.receivedRequests) ...[
                _ReceivedRequestCard(
                  request: req,
                  processing: _processingId == req.id,
                  onAccept: () => _runAction(req.id, widget.onAccept),
                  onReject: () => _runAction(req.id, widget.onReject),
                ),
                const SizedBox(height: 12),
              ]
          else if (widget.sentRequests.isEmpty)
            const _EmptyNotice('You have not sent any join requests yet.')
          else
            for (final req in widget.sentRequests) ...[
              _SentItemCard(
                request: req,
                processing: _processingId == req.id,
                onCancel: () => _runAction(req.id, widget.onCancel),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _EmptyNotice extends StatelessWidget {
  final String text;
  const _EmptyNotice(this.text);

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

class _ReceivedRequestCard extends StatelessWidget {
  final JoinRequestModel request;
  final bool processing;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _ReceivedRequestCard({
    required this.request,
    required this.processing,
    required this.onAccept,
    required this.onReject,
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
    final applicantName = request.applicant?.name ?? 'Applicant';
    final applicantRole = request.applicant?.role ?? 'Member';
    final dateStr =
        '${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.pinkSoft,
                foregroundColor: AppTheme.pinkAccent,
                child: Text(
                  applicantName.isNotEmpty ? applicantName[0].toUpperCase() : 'A',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      applicantName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '$applicantRole · ${request.applicant?.email ?? ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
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
          const SizedBox(height: 10),
          Text(
            'Project: ${request.projectTitle} · Role: ${request.role} · $dateStr',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          if (request.skills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: request.skills
                  .map(
                    (skill) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.pinkSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.pinkAccent,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            '"${request.message}"',
            style: const TextStyle(fontSize: 13.5, height: 1.4),
          ),
          if (request.status == 'Pending') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: processing ? null : onAccept,
                    child: Text(processing ? 'Processing...' : 'Accept'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.dangerText,
                      side: const BorderSide(color: Color(0xFFFECDD3)),
                    ),
                    onPressed: processing ? null : onReject,
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SentItemCard extends StatelessWidget {
  final JoinRequestModel request;
  final bool processing;
  final VoidCallback onCancel;

  const _SentItemCard({
    required this.request,
    required this.processing,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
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
              Text(
                request.projectTitle,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              Text(
                request.status,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: AppTheme.pinkAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Role: ${request.role}',
            style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Text('"${request.message}"', style: const TextStyle(fontSize: 13)),
          if (request.status == 'Pending') ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: processing ? null : onCancel,
              child: Text(processing ? 'Cancelling...' : 'Cancel Request'),
            ),
          ],
        ],
      ),
    );
  }
}
