import 'package:material_ui/material_ui.dart';
import '../models/project_model.dart';
import '../theme/app_theme.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final String currentUserId;
  final bool hasPendingRequest;
  final VoidCallback onViewDetails;
  final VoidCallback? onRequestJoin;

  const ProjectCard({
    super.key,
    required this.project,
    required this.currentUserId,
    required this.hasPendingRequest,
    required this.onViewDetails,
    this.onRequestJoin,
  });

  Color get _symbolBg {
    switch (project.theme) {
      case 'purple':
        return AppTheme.lavenderBg;
      case 'mint':
        return AppTheme.mintBg;
      default:
        return AppTheme.pinkSoft;
    }
  }

  Color get _progressColor {
    switch (project.theme) {
      case 'purple':
        return AppTheme.lavenderText;
      case 'mint':
        return AppTheme.mintText;
      default:
        return AppTheme.pinkAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = project.owner.id == currentUserId;
    final isMember = project.members.any((m) => m.id == currentUserId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12D692AE),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _symbolBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(project.icon, style: const TextStyle(fontSize: 20)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.pinkSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  project.status,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.pinkAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            project.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            project.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Owner: ${project.owner.name}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${project.type} · ${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '${project.progress}%',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: project.progress / 100,
              minHeight: 7,
              backgroundColor: const Color(0xFFF5EBF0),
              valueColor: AlwaysStoppedAnimation(_progressColor),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewDetails,
                  child: const Text('View Details'),
                ),
              ),
              if (!isOwner && !isMember) ...[
                const SizedBox(width: 10),
                if (hasPendingRequest)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.yellowBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF3D19E)),
                    ),
                    child: const Text(
                      'Request Pending',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.yellowText,
                      ),
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: onRequestJoin,
                    child: const Text('Request to Join'),
                  ),
              ],
              if (!isOwner && isMember) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.mintBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Member ✓',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.mintText,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
