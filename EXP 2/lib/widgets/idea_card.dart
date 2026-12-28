import 'package:material_ui/material_ui.dart';
import '../models/idea_model.dart';
import '../theme/app_theme.dart';

class IdeaCard extends StatelessWidget {
  final IdeaModel idea;
  final bool hasVoted;
  final VoidCallback onVote;

  const IdeaCard({
    super.key,
    required this.idea,
    required this.hasVoted,
    required this.onVote,
  });

  Color get _artBg {
    switch (idea.color) {
      case 'lavender':
        return AppTheme.lavenderBg;
      case 'mint':
        return AppTheme.mintBg;
      case 'peach':
        return AppTheme.peachBg;
      default:
        return AppTheme.pinkSoft;
    }
  }

  (Color bg, Color fg) get _statusStyle {
    switch (idea.status) {
      case 'Popular':
        return (AppTheme.mintBg, AppTheme.mintText);
      case 'New':
        return (AppTheme.lavenderBg, AppTheme.lavenderText);
      default:
        return (AppTheme.pinkSoft, AppTheme.pinkAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusBg, statusFg) = _statusStyle;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDFD),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _artBg,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(idea.icon, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      idea.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        idea.status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  idea.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  idea.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'By ${idea.author}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    InkWell(
                      onTap: hasVoted ? null : onVote,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: hasVoted ? AppTheme.pinkSoft : AppTheme.bgSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: hasVoted
                                ? AppTheme.pinkAccent.withValues(alpha: 0.45)
                                : AppTheme.borderSoft,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasVoted ? Icons.favorite : Icons.favorite_border,
                              size: 14,
                              color: hasVoted
                                  ? AppTheme.pinkAccent
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${idea.votes} votes${hasVoted ? ' · Voted' : ''}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: hasVoted
                                    ? AppTheme.pinkAccent
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
