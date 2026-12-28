import 'package:material_ui/material_ui.dart';
import '../models/idea_model.dart';
import '../theme/app_theme.dart';

/// Create (or Edit) Idea screen with title, description, category, skills,
/// optional visual image/banner theme, validation, and publish/update actions.
class CreateIdeaScreen extends StatefulWidget {
  final IdeaModel? initialIdea;
  final Future<void> Function({
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    String? bannerLabel,
    required String color,
    required String icon,
  }) onSubmit;

  const CreateIdeaScreen({
    super.key,
    this.initialIdea,
    required this.onSubmit,
  });

  @override
  State<CreateIdeaScreen> createState() => _CreateIdeaScreenState();
}

class _CreateIdeaScreenState extends State<CreateIdeaScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _skillsController;
  late final TextEditingController _bannerController;

  late String _category;
  late String _selectedTheme;
  bool _submitting = false;

  static const _categories = [
    'Technology',
    'AI',
    'Education',
    'Business',
    'Design',
    'Innovation',
  ];

  static const _bannerThemes = [
    (key: 'lavender', label: 'Lavender Card', icon: '🎓', bg: AppTheme.lavenderBg),
    (key: 'mint', label: 'Mint Card', icon: '🌱', bg: AppTheme.mintBg),
    (key: 'peach', label: 'Peach Card', icon: '💡', bg: AppTheme.peachBg),
    (key: 'rose', label: 'Pastel Rose', icon: '🎨', bg: AppTheme.roseBg),
  ];

  @override
  void initState() {
    super.initState();
    final idea = widget.initialIdea;
    _titleController = TextEditingController(text: idea?.title ?? '');
    _descController = TextEditingController(text: idea?.description ?? '');
    _skillsController = TextEditingController(
      text: idea?.skills.join(', ') ?? '',
    );
    _bannerController = TextEditingController(
      text: idea?.imageBannerLabel ?? '',
    );
    _category = _categories.contains(idea?.category)
        ? idea!.category
        : 'Technology';
    _selectedTheme = idea?.color ?? 'lavender';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _skillsController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _handlePublish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final skills = _skillsController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final themeObj = _bannerThemes.firstWhere(
        (t) => t.key == _selectedTheme,
        orElse: () => _bannerThemes.first,
      );

      await widget.onSubmit(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _category,
        skills: skills,
        bannerLabel: _bannerController.text.trim().isEmpty
            ? null
            : _bannerController.text.trim(),
        color: themeObj.key,
        icon: themeObj.icon,
      );

      if (widget.initialIdea == null) {
        _titleController.clear();
        _descController.clear();
        _skillsController.clear();
        _bannerController.clear();
      } else if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialIdea != null;

    final formBody = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.borderSoft),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "LET'S CREATE SOMETHING",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppTheme.pinkAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isEditing ? 'Edit your idea ✨' : 'Share a new idea ✨',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Idea Title *',
                  hintText: 'e.g. AI Study Buddy',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title is required' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category *'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Explain the problem and your solution...',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _skillsController,
                decoration: const InputDecoration(
                  labelText: 'Required Skills (comma separated)',
                  hintText: 'e.g. Flutter, AI, UI/UX',
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bannerController,
                decoration: const InputDecoration(
                  labelText: 'Optional Cover Tag / Image Caption',
                  hintText: 'e.g. Prototype Mockup v1',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Card Visual Style',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _bannerThemes.map((t) {
                  final selected = _selectedTheme == t.key;
                  return ChoiceChip(
                    avatar: Text(t.icon),
                    label: Text(t.label),
                    selected: selected,
                    selectedColor: t.bg,
                    onSelected: (_) => setState(() => _selectedTheme = t.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _handlePublish,
                  child: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'Save Changes ✓' : 'Publish Idea →'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isEditing) {
      return Scaffold(
        backgroundColor: AppTheme.bgPage,
        appBar: AppBar(title: const Text('Edit Idea')),
        body: formBody,
      );
    }

    return formBody;
  }
}
