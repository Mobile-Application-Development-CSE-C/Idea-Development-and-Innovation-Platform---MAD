import 'package:material_ui/material_ui.dart';
import '../models/social_models.dart';
import '../theme/app_theme.dart';

/// Collaborators screen: Search & filter users by skills/interests,
/// and send, accept, or reject collaboration requests.
class CollaboratorsScreen extends StatefulWidget {
  final List<CollaboratorModel> collaborators;
  final void Function(CollaboratorModel c) onSendRequest;
  final void Function(CollaboratorModel c) onAcceptRequest;
  final void Function(CollaboratorModel c) onRejectRequest;
  final void Function(CollaboratorModel c) onMessageUser;

  const CollaboratorsScreen({
    super.key,
    required this.collaborators,
    required this.onSendRequest,
    required this.onAcceptRequest,
    required this.onRejectRequest,
    required this.onMessageUser,
  });

  @override
  State<CollaboratorsScreen> createState() => _CollaboratorsScreenState();
}

class _CollaboratorsScreenState extends State<CollaboratorsScreen> {
  String _search = '';
  String _filter = 'All';

  static const _filters = [
    'All',
    'AI',
    'Technology',
    'Design',
    'Education',
    'Innovation',
    'Connected',
  ];

  @override
  Widget build(BuildContext context) {
    final list = widget.collaborators.where((c) {
      final matchesSearch = _search.isEmpty ||
          '${c.name} ${c.role} ${c.skills.join(' ')} ${c.interests.join(' ')}'
              .toLowerCase()
              .contains(_search.toLowerCase());
      final matchesFilter = _filter == 'All' ||
          (_filter == 'Connected' && c.status == 'connected') ||
          c.interests.any((i) => i.toLowerCase() == _filter.toLowerCase());
      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(title: const Text('Collaborators')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search by name, skill, or interest...',
              prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((f) {
                final active = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: active,
                    selectedColor: AppTheme.pinkSoft,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: active ? AppTheme.pinkAccent : AppTheme.textSecondary,
                    ),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No collaborators match your filter.'),
              ),
            )
          else
            for (final c in list) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                          radius: 22,
                          backgroundColor: AppTheme.pinkSoft,
                          foregroundColor: AppTheme.pinkAccent,
                          child: Text(
                            c.name[0],
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                ),
                              ),
                              Text(
                                c.role,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Message ${c.name}',
                          icon: const Icon(
                            Icons.chat_bubble_outline,
                            color: AppTheme.pinkAccent,
                          ),
                          onPressed: () => widget.onMessageUser(c),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.bio,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final s in c.skills)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.pinkSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              s,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.pinkAccent,
                              ),
                            ),
                          ),
                        for (final i in c.interests)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.mintBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              i,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.mintText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (c.status == 'pending_received')
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => widget.onAcceptRequest(c),
                              child: const Text('Accept Request'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => widget.onRejectRequest(c),
                              child: const Text('Reject'),
                            ),
                          ),
                        ],
                      )
                    else if (c.status == 'pending_sent')
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: null,
                          child: const Text('Collaboration Request Sent'),
                        ),
                      )
                    else if (c.status == 'connected')
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => widget.onMessageUser(c),
                          icon: const Icon(Icons.check_circle_outline, size: 17),
                          label: const Text('Connected · Message'),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => widget.onSendRequest(c),
                          icon: const Icon(Icons.person_add_alt_1, size: 17),
                          label: const Text('Send Collaboration Request'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}
