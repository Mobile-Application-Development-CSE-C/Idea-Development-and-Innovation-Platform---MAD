class IdeaComment {
  final String id;
  final String author;
  final String text;
  final DateTime createdAt;

  const IdeaComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  factory IdeaComment.fromJson(Map<String, dynamic> json) => IdeaComment(
        id: (json['id'] ?? '').toString(),
        author: (json['author'] ?? 'Member').toString(),
        text: (json['text'] ?? '').toString(),
        createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };
}

/// Represents a community idea in IdeaSpace.
class IdeaModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final String author;
  final int votes;
  final bool hasVoted;
  final String status;
  final String color;
  final String icon;
  final List<String> skills;
  final String? imageBannerLabel;
  final DateTime createdAt;

  const IdeaModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.author,
    required this.votes,
    required this.hasVoted,
    required this.status,
    required this.color,
    required this.icon,
    this.skills = const [],
    this.imageBannerLabel,
    required this.createdAt,
  });

  factory IdeaModel.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'] as List<dynamic>? ?? [];
    return IdeaModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Technology').toString(),
      description: (json['description'] ?? '').toString(),
      author: (json['authorName'] ?? json['author'] ?? 'Member').toString(),
      votes: (json['votes'] is num) ? (json['votes'] as num).toInt() : 0,
      hasVoted: json['hasVoted'] == true,
      status: (json['status'] ?? 'New').toString(),
      color: (json['color'] ?? 'lavender').toString(),
      icon: (json['icon'] ?? '✨').toString(),
      skills: rawSkills.map((e) => e.toString()).toList(),
      imageBannerLabel: json['imageBannerLabel']?.toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'authorName': author,
        'votes': votes,
        'hasVoted': hasVoted,
        'status': status,
        'color': color,
        'icon': icon,
        'skills': skills,
        if (imageBannerLabel != null) 'imageBannerLabel': imageBannerLabel,
        'createdAt': createdAt.toIso8601String(),
      };

  IdeaModel copyWith({
    String? title,
    String? category,
    String? description,
    int? votes,
    bool? hasVoted,
    String? status,
    String? color,
    String? icon,
    List<String>? skills,
    String? imageBannerLabel,
  }) {
    return IdeaModel(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      author: author,
      votes: votes ?? this.votes,
      hasVoted: hasVoted ?? this.hasVoted,
      status: status ?? this.status,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      skills: skills ?? this.skills,
      imageBannerLabel: imageBannerLabel ?? this.imageBannerLabel,
      createdAt: createdAt,
    );
  }
}
