import 'package:material_ui/material_ui.dart';
import '../models/idea_model.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';

/// Home screen: Social media-style idea feed with Like, Comment, Bookmark,
/// Share, Trending/Latest filters, Search, and quick access to Collaborators/Messages.
class DashboardScreen extends StatefulWidget {
  final UserModel currentUser;
  final List<IdeaModel> ideas;
  final Set<String> votedIdeaIds;
  final Set<String> bookmarkedIdeaIds;
  final Map<String, List<IdeaComment>> commentsByIdea;
  final bool loading;
  final Future<void> Function() onRefresh;
  final void Function(String ideaId) onLikeIdea;
  final void Function(String ideaId) onToggleBookmark;
  final void Function(String ideaId, String text) onAddComment;
  final void Function(IdeaModel idea) onShareIdea;
  final void Function(IdeaModel idea) onEditIdea;
  final void Function(IdeaModel idea) onDeleteIdea;
  final void Function(IdeaModel idea) onOpenIdeaDetails;
  final void Function() onOpenCreateIdea;
  final VoidCallback onOpenCollaborators;
  final VoidCallback onOpenMessages;

  const DashboardScreen({
    super.key,
    required this.currentUser,
    required this.ideas,
    required this.votedIdeaIds,
    required this.bookmarkedIdeaIds,
    required this.commentsByIdea,
    required this.loading,
    required this.onRefresh,
    required this.onLikeIdea,
    required this.onToggleBookmark,
    required this.onAddComment,
    required this.onShareIdea,
    required this.onEditIdea,
    required this.onDeleteIdea,
    required this.onOpenIdeaDetails,
    required this.onOpenCreateIdea,
    required this.onOpenCollaborators,
    required this.onOpenMessages,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _search = '';
  bool _trendingFilter = true;

  void _openCommentsSheet(IdeaModel idea) {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final comments = widget.commentsByIdea[idea.id] ?? [];
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 18,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Comments on ${idea.title}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        'No comments yet. Start the conversation!',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final c = comments[idx];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.bgPage,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.borderSoft),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.author,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  c.text,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          decoration: const InputDecoration(
                            hintText: 'Write a comment...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final text = controller.text.trim();
                          if (text.isEmpty) return;
                          widget.onAddComment(idea.id, text);
                          controller.clear();
                          setSheetState(() {});
                        },
                        child: const Text('Post'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.ideas.where((idea) {
      if (_search.isEmpty) return true;
      return '${idea.title} ${idea.category} ${idea.description} ${idea.author} ${idea.skills.join(' ')}'
          .toLowerCase()
          .contains(_search.toLowerCase());
    }).toList();

    if (_trendingFilter) {
      filtered.sort((a, b) => b.votes.compareTo(a.votes));
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return RefreshIndicator(
      color: AppTheme.pinkAccent,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // Personalized IdeaForge Welcome + Quick Publish CTA
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x261E1B4B),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.coralAccent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'IDEAFORGE COMMUNITY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.auto_awesome, color: Colors.white70, size: 18),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Welcome back, ${widget.currentUser.name.split(' ').first}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Share bold concepts, team up with builders, and turn ideas into real projects.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: widget.onOpenCreateIdea,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.deepIndigo,
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Publish Idea'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: widget.onOpenCollaborators,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                      ),
                      icon: const Icon(Icons.group_outlined, size: 17),
                      label: const Text('Find Builders'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Search Bar
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search ideas, skills, or creators...',
              prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
            ),
          ),
          const SizedBox(height: 12),

          // Quick Access Chips (Collaborators & Messages)
          Row(
            children: [
              Expanded(
                child: _QuickAccessPill(
                  icon: Icons.group_outlined,
                  label: 'Collaborators',
                  onTap: widget.onOpenCollaborators,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAccessPill(
                  icon: Icons.chat_bubble_outline,
                  label: 'Messages',
                  onTap: widget.onOpenMessages,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Feed Header + Trending / Latest Filters
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Idea Feed',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              Row(
                children: [
                  _FilterButton(
                    label: 'Trending',
                    active: _trendingFilter,
                    onTap: () => setState(() => _trendingFilter = true),
                  ),
                  const SizedBox(width: 8),
                  _FilterButton(
                    label: 'Latest',
                    active: !_trendingFilter,
                    onTap: () => setState(() => _trendingFilter = false),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (widget.loading && filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderSoft),
              ),
              child: const Column(
                children: [
                  Icon(Icons.lightbulb_outline,
                      size: 38, color: AppTheme.pinkAccent),
                  SizedBox(height: 8),
                  Text(
                    'No ideas match your search.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            )
          else
            for (final idea in filtered) ...[
              GestureDetector(
                onTap: () => widget.onOpenIdeaDetails(idea),
                child: _IdeaFeedCard(
                  idea: idea,
                  isOwner: idea.author == widget.currentUser.name,
                  hasLiked: idea.hasVoted || widget.votedIdeaIds.contains(idea.id),
                  isBookmarked: widget.bookmarkedIdeaIds.contains(idea.id),
                  commentCount: (widget.commentsByIdea[idea.id] ?? []).length,
                  onLike: () => widget.onLikeIdea(idea.id),
                  onComment: () => _openCommentsSheet(idea),
                  onBookmark: () => widget.onToggleBookmark(idea.id),
                  onShare: () => widget.onShareIdea(idea),
                  onEdit: () => widget.onEditIdea(idea),
                  onDelete: () => widget.onDeleteIdea(idea),
                ),
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _QuickAccessPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAccessPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
        decoration: BoxDecoration(
          color: AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderSoft),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: AppTheme.pinkAccent),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: active ? AppTheme.primaryGradient : null,
          color: active ? null : AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(999),
          border: active ? null : Border.all(color: AppTheme.borderSoft),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _IdeaFeedCard extends StatelessWidget {
  final IdeaModel idea;
  final bool isOwner;
  final bool hasLiked;
  final bool isBookmarked;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onBookmark;
  final VoidCallback onShare;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _IdeaFeedCard({
    required this.idea,
    required this.isOwner,
    required this.hasLiked,
    required this.isBookmarked,
    required this.commentCount,
    required this.onLike,
    required this.onComment,
    required this.onBookmark,
    required this.onShare,
    required this.onEdit,
    required this.onDelete,
  });

  List<Color> get _bannerColors {
    switch (idea.color) {
      case 'mint':
        return const [Color(0xFFE3F9EE), Color(0xFFCFF3E1)];
      case 'peach':
        return const [Color(0xFFFFEFE3), Color(0xFFFFDFC7)];
      case 'rose':
        return const [Color(0xFFFFECF4), Color(0xFFFFD8E9)];
      default:
        return const [Color(0xFFF1ECFF), Color(0xFFE3D8FF)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final handle = '@${idea.author.toLowerCase().replaceAll(' ', '')}';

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
                radius: 19,
                backgroundColor: AppTheme.pinkSoft,
                foregroundColor: AppTheme.pinkAccent,
                child: Text(
                  idea.author.isNotEmpty ? idea.author[0].toUpperCase() : 'I',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      idea.author,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      handle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isOwner)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz, color: AppTheme.textMuted),
                  onSelected: (val) {
                    if (val == 'edit') onEdit();
                    if (val == 'delete') onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit Idea')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete Idea',
                        style: TextStyle(color: AppTheme.dangerText),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Visual Image / Banner Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _bannerColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Text(idea.icon, style: const TextStyle(fontSize: 34)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (idea.imageBannerLabel != null &&
                          idea.imageBannerLabel!.isNotEmpty)
                        Text(
                          idea.imageBannerLabel!.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: AppTheme.pinkAccent,
                          ),
                        ),
                      Text(
                        idea.title,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${idea.category} · ${idea.status}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            idea.description,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppTheme.textSecondary,
              height: 1.45,
            ),
          ),
          if (idea.skills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: idea.skills
                  .map(
                    (s) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.pinkSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '#$s',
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
          const SizedBox(height: 12),

          // Like, Comment, Share, Bookmark row
          Row(
            children: [
              _ActionBtn(
                icon: hasLiked ? Icons.favorite : Icons.favorite_border,
                label: '${idea.votes}',
                active: hasLiked,
                onTap: onLike,
              ),
              const SizedBox(width: 16),
              _ActionBtn(
                icon: Icons.chat_bubble_outline,
                label: '$commentCount',
                active: false,
                onTap: onComment,
              ),
              const SizedBox(width: 16),
              _ActionBtn(
                icon: Icons.share_outlined,
                label: 'Share',
                active: false,
                onTap: onShare,
              ),
              const Spacer(),
              IconButton(
                onPressed: onBookmark,
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? AppTheme.pinkAccent : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? AppTheme.pinkAccent : AppTheme.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: active ? AppTheme.pinkAccent : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
