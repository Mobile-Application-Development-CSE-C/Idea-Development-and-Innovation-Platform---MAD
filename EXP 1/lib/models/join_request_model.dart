import 'user_model.dart';

/// Represents a project join request stored in MongoDB.
class JoinRequestModel {
  final String id;
  final String projectId;
  final String projectTitle;
  final String projectOwnerName;
  final UserModel? applicant;
  final String role;
  final List<String> skills;
  final String message;
  final String status;
  final DateTime createdAt;

  const JoinRequestModel({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.projectOwnerName,
    required this.applicant,
    required this.role,
    required this.skills,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory JoinRequestModel.fromJson(Map<String, dynamic> json) {
    final rawProject = json['project'];
    String projectId = '';
    String projectTitle = 'Project';
    String projectOwnerName = 'Owner';

    if (rawProject is Map<String, dynamic>) {
      projectId = (rawProject['_id'] ?? rawProject['id'] ?? '').toString();
      projectTitle = (rawProject['title'] ?? 'Project').toString();
      final rawOwner = rawProject['owner'];
      if (rawOwner is Map<String, dynamic>) {
        projectOwnerName = (rawOwner['name'] ?? 'Owner').toString();
      }
    } else if (rawProject != null) {
      projectId = rawProject.toString();
    }

    final rawApplicant = json['applicant'];
    final applicant = rawApplicant is Map<String, dynamic>
        ? UserModel.fromJson(rawApplicant)
        : null;

    final rawSkills = json['skills'] as List<dynamic>? ?? [];
    final skills = rawSkills.map((s) => s.toString()).toList();

    return JoinRequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      projectId: projectId,
      projectTitle: projectTitle,
      projectOwnerName: projectOwnerName,
      applicant: applicant,
      role: (json['role'] ?? 'Other').toString(),
      skills: skills,
      message: (json['message'] ?? '').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
