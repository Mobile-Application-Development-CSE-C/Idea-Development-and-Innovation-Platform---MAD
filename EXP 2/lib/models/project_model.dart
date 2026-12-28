import 'user_model.dart';

/// Represents a collaborative project stored in MongoDB.
class ProjectModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String type;
  final String icon;
  final String theme;
  final String status;
  final int progress;
  final UserModel owner;
  final List<UserModel> members;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.icon,
    required this.theme,
    required this.status,
    required this.progress,
    required this.owner,
    required this.members,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final rawOwner = json['owner'];
    final owner = rawOwner is Map<String, dynamic>
        ? UserModel.fromJson(rawOwner)
        : UserModel(
            id: (rawOwner ?? '').toString(),
            name: 'Member',
            email: '',
            role: 'Creator',
          );

    final rawMembers = json['members'] as List<dynamic>? ?? [];
    final members = rawMembers.map((m) {
      if (m is Map<String, dynamic>) {
        return UserModel.fromJson(m);
      }
      return UserModel(
        id: m.toString(),
        name: 'Member',
        email: '',
        role: 'Contributor',
      );
    }).toList();

    return ProjectModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'Technology').toString(),
      type: (json['type'] ?? 'Team project').toString(),
      icon: (json['icon'] ?? '✨').toString(),
      theme: (json['theme'] ?? 'pink').toString(),
      status: (json['status'] ?? 'Active').toString(),
      progress: (json['progress'] is num) ? (json['progress'] as num).toInt() : 25,
      owner: owner,
      members: members,
    );
  }
}
