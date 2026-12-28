import 'package:material_ui/material_ui.dart';
import '../../services/sqlite_db_service.dart';
import '../../theme/app_theme.dart';

/// Experiment 3: Local SQLite Database (Create, Read, Update, Delete Ideas).
/// Uses the existing [SqliteDbService] backed by `ideasphere_exp3.db`.
class Exp3SqliteIdeasScreen extends StatefulWidget {
  const Exp3SqliteIdeasScreen({super.key});

  @override
  State<Exp3SqliteIdeasScreen> createState() => _Exp3SqliteIdeasScreenState();
}

class _Exp3SqliteIdeasScreenState extends State<Exp3SqliteIdeasScreen> {
  List<SqliteIdea> _ideas = [];
  bool _loading = true;
  String? _loadError;
  String _selectedFilter = 'All';

  static const _categories = [
    'Technology',
    'AI',
    'Education',
    'Business',
    'Design',
    'Innovation',
  ];

  @override
  void initState() {
    super.initState();
    _loadIdeas();
  }

  Future<void> _loadIdeas() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final list = await SqliteDbService.getIdeas();
      if (mounted) {
        setState(() {
          _ideas = list;
          if (_selectedFilter != 'All' &&
              !_ideas.any((idea) => idea.category == _selectedFilter)) {
            _selectedFilter = 'All';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadError = 'Database error: $e');
        _showSnack('Failed to load ideas from SQLite: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(msg)),
            ],
          ),
          backgroundColor: isError ? AppTheme.dangerText : AppTheme.mintText,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  List<SqliteIdea> get _filteredIdeas {
    if (_selectedFilter == 'All') return _ideas;
    return _ideas.where((idea) => idea.category == _selectedFilter).toList();
  }

  int get _uniqueCategoryCount =>
      _ideas.map((idea) => idea.category).toSet().length;

  _CategoryStyle _styleForCategory(String category) {
    switch (category) {
      case 'AI':
        return const _CategoryStyle(
          icon: Icons.auto_awesome_outlined,
          bg: AppTheme.lavenderBg,
          fg: AppTheme.lavenderText,
        );
      case 'Education':
        return const _CategoryStyle(
          icon: Icons.school_outlined,
          bg: AppTheme.mintBg,
          fg: AppTheme.mintText,
        );
      case 'Business':
        return const _CategoryStyle(
          icon: Icons.trending_up_outlined,
          bg: AppTheme.peachBg,
          fg: AppTheme.peachText,
        );
      case 'Design':
        return const _CategoryStyle(
          icon: Icons.palette_outlined,
          bg: AppTheme.roseBg,
          fg: AppTheme.roseText,
        );
      case 'Innovation':
        return const _CategoryStyle(
          icon: Icons.lightbulb_outline,
          bg: AppTheme.yellowBg,
          fg: AppTheme.yellowText,
        );
      case 'Technology':
      default:
        return const _CategoryStyle(
          icon: Icons.memory_outlined,
          bg: AppTheme.softLavender,
          fg: AppTheme.deepIndigo,
        );
    }
  }

  String _formatDate(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso.isEmpty ? 'Saved locally' : iso;
    final local = parsed.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[local.month - 1];
    final day = local.day.toString().padLeft(2, '0');
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$day $month ${local.year} · $hour12:$minute $period';
  }

  Future<void> _openIdeaForm({SqliteIdea? existing}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _IdeaFormSheet(
        existing: existing,
        categories: _categories,
        onError: (msg) => _showSnack(msg, isError: true),
      ),
    );

    if (result == true && mounted) {
      _showSnack(
        existing == null
            ? 'Idea saved to SQLite database.'
            : 'Idea updated in SQLite database.',
      );
      await _loadIdeas();
    }
  }

  Future<void> _confirmAndDelete(SqliteIdea idea) async {
    if (idea.id == null) {
      _showSnack('Cannot delete an idea without a valid ID.', isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline, color: AppTheme.dangerText),
            SizedBox(width: 8),
            Text(
              'Delete Idea?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to permanently remove "${idea.title}" from the SQLite database?',
          style: const TextStyle(color: AppTheme.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerText,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await SqliteDbService.deleteIdea(idea.id!);
      _showSnack('Idea deleted from SQLite database.');
      await _loadIdeas();
    } catch (e) {
      _showSnack('Failed to delete idea: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleIdeas = _filteredIdeas;
    final availableCategories = [
      'All',
      ..._categories.where((c) => _ideas.any((idea) => idea.category == c)),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(
        title: const Text('Exp 3: SQLite Ideas'),
        actions: [
          IconButton(
            tooltip: 'Refresh from SQLite',
            onPressed: _loadIdeas,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openIdeaForm(),
        backgroundColor: AppTheme.electricViolet,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Idea',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: RefreshIndicator(
        color: AppTheme.electricViolet,
        onRefresh: _loadIdeas,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 16),
            if (_ideas.isNotEmpty && availableCategories.length > 2) ...[
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: availableCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = availableCategories[index];
                    final selected = _selectedFilter == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppTheme.softLavender,
                      side: BorderSide(
                        color: selected
                            ? AppTheme.electricViolet
                            : AppTheme.borderSoft,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppTheme.electricViolet
                            : AppTheme.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _selectedFilter = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                Text(
                  _selectedFilter == 'All'
                      ? 'Stored Ideas (${visibleIdeas.length})'
                      : '$_selectedFilter Ideas (${visibleIdeas.length})',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepIndigo,
                  ),
                ),
                const Spacer(),
                Text(
                  'Table: ideas',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.electricViolet,
                  ),
                ),
              )
            else if (_loadError != null)
              _buildErrorState(_loadError!)
            else if (_ideas.isEmpty)
              _buildEmptyState()
            else if (visibleIdeas.isEmpty)
              _buildFilteredEmptyState()
            else
              for (final idea in visibleIdeas) _buildIdeaCard(idea),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.electricViolet.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.storage_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SQLite Ideas Database',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Offline-first CRUD · ideasphere_exp3.db',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final stats = [
                _HeaderStat(
                  label: 'Saved Ideas',
                  value: '${_ideas.length}',
                  icon: Icons.lightbulb_outline,
                ),
                _HeaderStat(
                  label: 'Categories',
                  value: '$_uniqueCategoryCount',
                  icon: Icons.category_outlined,
                ),
                const _HeaderStat(
                  label: 'Persistence',
                  value: 'SQLite',
                  icon: Icons.verified_outlined,
                ),
              ];
              if (constraints.maxWidth < 300) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: stats,
                );
              }
              return Row(
                children: [
                  Expanded(child: stats[0]),
                  const SizedBox(width: 8),
                  Expanded(child: stats[1]),
                  const SizedBox(width: 8),
                  Expanded(child: stats[2]),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIdeaCard(SqliteIdea idea) {
    final style = _styleForCategory(idea.category);
    return Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: style.bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(style.icon, color: style.fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      idea.title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: style.bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            idea.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: style.fg,
                            ),
                          ),
                        ),
                        if (idea.id != null)
                          Text(
                            '#${idea.id}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
          const SizedBox(height: 12),
          const Divider(color: AppTheme.borderSoft, height: 1),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppTheme.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(idea.createdAt),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _openIdeaForm(existing: idea),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
                  const SizedBox(width: 4),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.dangerText,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _confirmAndDelete(idea),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.softLavender,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppTheme.electricViolet,
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No Ideas Stored Yet',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepIndigo,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ideas you create here are persisted locally in SQLite and stay available even after restarting the app.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => _openIdeaForm(),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Your First Idea'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilteredEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        children: [
          const Text(
            'No ideas in this category yet.',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => setState(() => _selectedFilter = 'All'),
            child: const Text('Show All Ideas'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.dangerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.dangerText.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppTheme.dangerText,
            size: 32,
          ),
          const SizedBox(height: 10),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.dangerText, fontSize: 13),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _loadIdeas,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeaderStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 16),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryStyle {
  final IconData icon;
  final Color bg;
  final Color fg;

  const _CategoryStyle({
    required this.icon,
    required this.bg,
    required this.fg,
  });
}

class _IdeaFormSheet extends StatefulWidget {
  final SqliteIdea? existing;
  final List<String> categories;
  final void Function(String message) onError;

  const _IdeaFormSheet({
    required this.existing,
    required this.categories,
    required this.onError,
  });

  @override
  State<_IdeaFormSheet> createState() => _IdeaFormSheetState();
}

class _IdeaFormSheetState extends State<_IdeaFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late String _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    final existingCat = widget.existing?.category;
    _category = (existingCat != null && widget.categories.contains(existingCat))
        ? existingCat
        : widget.categories.first;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        await SqliteDbService.insertIdea(
          SqliteIdea(
            title: _titleCtrl.text.trim(),
            category: _category,
            description: _descCtrl.text.trim(),
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      } else {
        await SqliteDbService.updateIdea(
          SqliteIdea(
            id: widget.existing!.id,
            title: _titleCtrl.text.trim(),
            category: _category,
            description: _descCtrl.text.trim(),
            createdAt: widget.existing!.createdAt,
          ),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        widget.onError('Failed to save idea: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.borderSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.softLavender,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit_outlined : Icons.add_box_outlined,
                      color: AppTheme.electricViolet,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Saved Idea' : 'Add New Idea',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepIndigo,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Idea Title *',
                  hintText: 'e.g. Smart Library Seat Finder',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter an idea title';
                  }
                  if (v.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: widget.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: _saving
                    ? null
                    : (v) {
                        if (v != null) setState(() => _category = v);
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Describe the problem, solution, and impact...',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  if (v.trim().length < 8) {
                    return 'Description should be at least 8 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isEditing
                                  ? Icons.check_rounded
                                  : Icons.save_outlined,
                              size: 18,
                            ),
                      label: Text(
                        _saving
                            ? 'Saving...'
                            : (isEditing ? 'Update Idea' : 'Save Idea'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
