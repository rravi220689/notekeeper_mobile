import 'dart:convert';

class Note {
  final int? id;
  final String title;
  final String content;
  final bool isPinned;
  final bool isArchived;
  final bool isDeleted;
  final bool isSynced;
  final String category;
  final List<String> tags;
  final String? shareEmail;
  final List<String> attachmentPaths;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    this.id,
    required this.title,
    required this.content,
    this.isPinned = false,
    this.isArchived = false,
    this.isDeleted = false,
    this.isSynced = false,
    this.category = 'General',
    this.tags = const [],
    this.shareEmail,
    this.attachmentPaths = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Note copyWith({
    int? id,
    String? title,
    String? content,
    bool? isPinned,
    bool? isArchived,
    bool? isDeleted,
    bool? isSynced,
    String? category,
    List<String>? tags,
    String? shareEmail,
    List<String>? attachmentPaths,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      isSynced: isSynced ?? this.isSynced,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      shareEmail: shareEmail ?? this.shareEmail,
      attachmentPaths: attachmentPaths ?? this.attachmentPaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'is_pinned': isPinned ? 1 : 0,
      'is_archived': isArchived ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
      'is_synced': isSynced ? 1 : 0,
      'category': category,
      'tags': jsonEncode(tags),
      'share_email': shareEmail,
      'attachment_paths': jsonEncode(attachmentPaths),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toJsonApi() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'is_pinned': isPinned,
      'is_archived': isArchived,
      'category': category,
      'tags': tags,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    List<String> parsedTags = [];
    if (map['tags'] != null && map['tags'].toString().isNotEmpty) {
      try {
        final raw = map['tags'];
        if (raw is List) {
          parsedTags = List<String>.from(raw);
        } else {
          parsedTags = List<String>.from(jsonDecode(raw.toString()));
        }
      } catch (_) {}
    }

    List<String> parsedAttachments = [];
    if (map['attachment_paths'] != null && map['attachment_paths'].toString().isNotEmpty) {
      try {
        final raw = map['attachment_paths'];
        if (raw is List) {
          parsedAttachments = List<String>.from(raw);
        } else {
          parsedAttachments = List<String>.from(jsonDecode(raw.toString()));
        }
      } catch (_) {}
    }

    return Note(
      id: map['id'] as int?,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      isPinned: (map['is_pinned'] == 1 || map['is_pinned'] == true),
      isArchived: (map['is_archived'] == 1 || map['is_archived'] == true),
      isDeleted: (map['is_deleted'] == 1 || map['is_deleted'] == true),
      isSynced: (map['is_synced'] == 1 || map['is_synced'] == true),
      category: map['category'] ?? 'General',
      tags: parsedTags,
      shareEmail: map['share_email'],
      attachmentPaths: parsedAttachments,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at'].toString()) : DateTime.now(),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at'].toString()) : DateTime.now(),
    );
  }
}
