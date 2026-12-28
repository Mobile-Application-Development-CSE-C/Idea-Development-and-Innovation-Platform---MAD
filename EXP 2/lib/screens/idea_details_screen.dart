import 'package:material_ui/material_ui.dart';
import '../models/idea_model.dart';
import '../theme/app_theme.dart';

/// Complete innovation concept view for a selected idea:
/// Title, description, creator info, category & tags, voting,
/// comments & suggestions, collaboration request, and related ideas.
class IdeaDetailsScreen extends StatefulWidget {
  final IdeaModel idea;
  final List<IdeaModel> relatedIdeas;
  final bool hasVoted;
  final List<IdeaComment> comments;
  final VoidCallback onVote;
  final void Function(String text) onAddComment;
  final VoidCallback onRequestCollaboration;
  final void Function(IdeaModel related) onOpenRelated;

  const IdeaDetailsScreen({
    super.key,
    required this.idea,
    required this.relatedIdeas,
    required this.hasVoted,
    required this.comments,
    required this.onVote,
    required this.onAddComment,
    required this.onRequestCollaboration,
    required this.onOpenRelated,
  });

  @override
  State<IdeaDetailsScreen> createState() => _IdeaDetailsScreenState();
}

class _IdeaDetailsScreenState extends State<IdeaDetailsScreen> {
  final _commentCtrl = TextEditingController();
  late bool _voted;
  late int _votes;
  late List<IdeaComment> _comments;
  bool _collabRequested = false;

  @override
  void initState() {
    super.initState();
    _voted = widget.hasVoted;
    _votes = widget.idea.votes;
    _comments = List.of(widget.comments);
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _handleVote() {
    if (_voted) return;
    widget.onVote();
    setState(() {
      _voted = true;
      _votes += 1;
    });
  }

  void _postComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    widget.onAddComment(text);
    setState(() {
      _comments.add(
        IdeaComment(
          id: 'local_${DateTime.now().millisecondsSinceEpoch}',
          author: 'You',
          text: text,
          createdAt: DateTime.now(),
        ),
      );
    });
    _commentCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final idea = widget.idea;
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(title: const Text('Innovation Concept')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero Concept Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x281E1B4B),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(idea.icon, style: const TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.coralAccent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${idea.category} · ${idea.status}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            idea.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  idea.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                if (idea.skills.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: idea.skills
                        .map(
                          (s) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '#$s',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _voted ? null : _handleVote,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _voted ? AppTheme.coralAccent : Colors.white,
                        foregroundColor:
                            _voted ? Colors.white : AppTheme.deepIndigo,
                      ),
                      icon: Icon(
                        _voted ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                      ),
                      label: Text(_voted ? 'Voted ($_votes)' : 'Vote ($_votes)'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _collabRequested
                            ? null
                            : () {
                                widget.onRequestCollaboration();
                                setState(() => _collabRequested = true);
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                        ),
                        icon: const Icon(Icons.handshake_outlined, size: 18),
                        label: Text(
                          _collabRequested
                              ? 'Request Sent ✓'
                              : 'Collaborate',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Creator Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppTheme.softLavender,
                  foregroundColor: AppTheme.electricViolet,
                  child: Text(
                    idea.author.isNotEmpty ? idea.author[0].toUpperCase() : 'I',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        idea.author,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const Text(
                        'Idea Creator · Open to collaboration',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Comments & Suggestions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comments & Suggestions (${_comments.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepIndigo,
                  ),
                ),
                const SizedBox(height: 10),
                if (_comments.isEmpty)
                  const Text(
                    'No suggestions yet. Share your feedback below!',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  )
                else
                  for (final c in _comments)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.softLavender.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.author,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: AppTheme.deepIndigo,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.text,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Add a suggestion...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _postComment,
                      child: const Text('Post'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (widget.relatedIdeas.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'Related Ideas',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepIndigo,
              ),
            ),
            const SizedBox(height: 10),
            for (final rel in widget.relatedIdeas.take(3))
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSoft),
                ),
                child: ListTile(
                  leading: Text(rel.icon, style: const TextStyle(fontSize: 24)),
                  title: Text(
                    rel.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${rel.category} · ${rel.votes} votes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onOpenRelated(rel),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
