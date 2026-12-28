class CollaboratorModel {
  final String id;
  final String name;
  final String role;
  final String bio;
  final List<String> skills;
  final List<String> interests;
  final String status; // 'none', 'pending_sent', 'pending_received', 'connected'

  const CollaboratorModel({
    required this.id,
    required this.name,
    required this.role,
    required this.bio,
    required this.skills,
    required this.interests,
    this.status = 'none',
  });

  factory CollaboratorModel.fromJson(Map<String, dynamic> json) =>
      CollaboratorModel(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        role: (json['role'] ?? '').toString(),
        bio: (json['bio'] ?? '').toString(),
        skills: (json['skills'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        interests: (json['interests'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        status: (json['status'] ?? 'none').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'bio': bio,
        'skills': skills,
        'interests': interests,
        'status': status,
      };

  CollaboratorModel copyWith({String? status}) => CollaboratorModel(
        id: id,
        name: name,
        role: role,
        bio: bio,
        skills: skills,
        interests: interests,
        status: status ?? this.status,
      );
}

class ProjectTaskModel {
  final String id;
  final String projectId;
  final String title;
  final String assignee;
  final String deadline;
  final String status; // 'To Do', 'In Progress', 'Done'

  const ProjectTaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.assignee,
    required this.deadline,
    this.status = 'To Do',
  });

  factory ProjectTaskModel.fromJson(Map<String, dynamic> json) =>
      ProjectTaskModel(
        id: (json['id'] ?? '').toString(),
        projectId: (json['projectId'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        assignee: (json['assignee'] ?? 'Unassigned').toString(),
        deadline: (json['deadline'] ?? 'TBD').toString(),
        status: (json['status'] ?? 'To Do').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'assignee': assignee,
        'deadline': deadline,
        'status': status,
      };

  ProjectTaskModel copyWith({String? status}) => ProjectTaskModel(
        id: id,
        projectId: projectId,
        title: title,
        assignee: assignee,
        deadline: deadline,
        status: status ?? this.status,
      );
}

class ChatMessageModel {
  final String id;
  final String peerName;
  final String sender;
  final String text;
  final DateTime timestamp;

  const ChatMessageModel({
    required this.id,
    required this.peerName,
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: (json['id'] ?? '').toString(),
        peerName: (json['peerName'] ?? '').toString(),
        sender: (json['sender'] ?? '').toString(),
        text: (json['text'] ?? '').toString(),
        timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'peerName': peerName,
        'sender': sender,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };
}

class NotificationModel {
  final String id;
  final String type; // 'like', 'comment', 'request', 'project'
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: (json['id'] ?? '').toString(),
        type: (json['type'] ?? 'project').toString(),
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
        isRead: json['isRead'] == true,
        createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'body': body,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        type: type,
        title: title,
        body: body,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );
}
