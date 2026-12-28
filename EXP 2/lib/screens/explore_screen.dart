import 'package:material_ui/material_ui.dart';
import '../models/idea_model.dart';
import '../models/social_models.dart';
import '../theme/app_theme.dart';

/// Explore screen: Search ideas & users, browse categories
/// (Technology, AI, Education, Business, Design, Innovation),
/// and discover trending ideas & recommended creators.
class ExploreScreen extends StatefulWidget {
  final List<IdeaModel> ideas;
  final List<CollaboratorModel> creators;
  final Set<String> votedIdeaIds;
  final void Function(String ideaId) onLikeIdea;
  final void Function(CollaboratorModel creator) onSendCollabRequest;
  final VoidCallback onOpenAllCollaborators;

  const ExploreScreen({
    super.key,
    required this.ideas,
    required this.creators,
    required this.votedIdeaIds,
    required this.onLikeIdea,
    required this.onSendCollabRequest,
    required this.onOpenAllCollaborators,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _search = '';
  String _selectedCategory = 'All';

  static const _categories = [
    'All',
    'Technology',
    'AI',
    'Education',
    'Business',
    'Design',
    'Innovation',
  ];

  @override
  Widget build(BuildContext context) {
    final matchingIdeas = widget.ideas.where((idea) {
      final matchesSearch = _search.isEmpty ||
          '${idea.title} ${idea.description} ${idea.category} ${idea.author} ${idea.skills.join(' ')}'
              .toLowerCase()
              .contains(_search.toLowerCase());
      final matchesCat =
          _selectedCategory == 'All' || idea.category == _selectedCategory;
      return matchesSearch && matchesCat;
    }).toList()
      ..sort((a, b) => b.votes.compareTo(a.votes));

    final matchingCreators = widget.creators.where((c) {
      if (_search.isEmpty && _selectedCategory == 'All') return true;
      final matchesSearch = _search.isEmpty ||
          '${c.name} ${c.role} ${c.skills.join(' ')} ${c.interests.join(' ')}'
              .toLowerCase()
              .contains(_search.toLowerCase());
      final matchesCat = _selectedCategory == 'All' ||
          c.interests.any(
            (i) => i.toLowerCase() == _selectedCategory.toLowerCase(),
          );
      return matchesSearch && matchesCat;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const Text(
          'DISCOVER & CONNECT',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: AppTheme.pinkAccent,
          ),
        ),
        const Text(
          'Explore IdeaSpace ✳',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: const InputDecoration(
            hintText: 'Search ideas, categories, or creators...',
            prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((cat) {
              final active = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(cat),
                  selected: active,
                  selectedColor: AppTheme.pinkSoft,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active ? AppTheme.pinkAccent : AppTheme.textSecondary,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),

        // Recommended Creators
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recommended Creators',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: widget.onOpenAllCollaborators,
              child: const Text(
                'See all →',
                style: TextStyle(
                  color: AppTheme.pinkAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (matchingCreators.isEmpty)
          const Text(
            'No matching creators found.',
            style: TextStyle(color: AppTheme.textSecondary),
          )
        else
          SizedBox(
            height: 174,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: matchingCreators.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, idx) {
                final c = matchingCreators[idx];
                return Container(
                  width: 170,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppTheme.pinkSoft,
                            foregroundColor: AppTheme.pinkAccent,
                            child: Text(
                              c.name[0],
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.skills.take(2).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.pinkAccent,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: c.status == 'connected'
                            ? OutlinedButton(
                                onPressed: null,
                                child: const Text('Connected ✓'),
                              )
                            : c.status == 'pending_sent'
                                ? OutlinedButton(
                                    onPressed: null,
                                    child: const Text('Pending'),
                                  )
                                : ElevatedButton(
                                    onPressed: () =>
                                        widget.onSendCollabRequest(c),
                                    child: const Text('Connect'),
                                  ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 20),

        // Trending Ideas
        const Text(
          'Trending Ideas',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (matchingIdeas.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: const Text(
              'No trending ideas match this filter.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          )
        else
          for (final idea in matchingIdeas) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderSoft),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.pinkSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(idea.icon, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          idea.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${idea.category} · By ${idea.author}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          idea.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      IconButton(
                        onPressed: widget.votedIdeaIds.contains(idea.id) ||
                                idea.hasVoted
                            ? null
                            : () => widget.onLikeIdea(idea.id),
                        icon: Icon(
                          widget.votedIdeaIds.contains(idea.id) || idea.hasVoted
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: AppTheme.pinkAccent,
                        ),
                      ),
                      Text(
                        '${idea.votes}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}
