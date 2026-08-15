import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String title;
  final String content;
  final String author;
  final DateTime publishDate;
  final DateTime? expiryDate;
  final AnnouncementType type;
  final AnnouncementPriority priority;
  final List<String> tags;
  final String? imageUrl;
  final bool isPinned;
  final int viewCount;
  final DateTime? createdAt;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.publishDate,
    this.expiryDate,
    required this.type,
    required this.priority,
    this.tags = const [],
    this.imageUrl,
    this.isPinned = false,
    this.viewCount = 0,
    this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    DateTime? parseCreatedAt(dynamic value) {
      if (value == null) return null;
      try {
        if (value is String) {
          return DateTime.parse(value);
        }
        // Handle Timestamp from Firestore
        if (value is Timestamp) {
          return value.toDate();
        }
        return null;
      } catch (e) {
        return null;
      }
    }

    return Announcement(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      author: json['author'] as String,
      publishDate: DateTime.parse(json['publishDate'] as String),
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'] as String)
          : null,
      type: AnnouncementType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AnnouncementType.general,
      ),
      priority: AnnouncementPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => AnnouncementPriority.normal,
      ),
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      imageUrl: json['imageUrl'] as String?,
      isPinned: json['isPinned'] as bool? ?? false,
      viewCount: json['viewCount'] as int? ?? 0,
      createdAt: parseCreatedAt(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'publishDate': publishDate.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'type': type.name,
      'priority': priority.name,
      'tags': tags,
      'imageUrl': imageUrl,
      'isPinned': isPinned,
      'viewCount': viewCount,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(publishDate);
    return difference.inDays <= 7;
  }

  String get formattedPublishDate {
    final now = DateTime.now();
    final difference = now.difference(publishDate);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${publishDate.day}/${publishDate.month}/${publishDate.year}';
    }
  }
}

enum AnnouncementType {
  general,
  event,
  research,
  maintenance,
  policy,
  urgent,
}

enum AnnouncementPriority {
  low,
  normal,
  high,
  urgent,
}

extension AnnouncementTypeExtension on AnnouncementType {
  String get displayName {
    switch (this) {
      case AnnouncementType.general:
        return 'General';
      case AnnouncementType.event:
        return 'Event';
      case AnnouncementType.research:
        return 'Research';
      case AnnouncementType.maintenance:
        return 'Maintenance';
      case AnnouncementType.policy:
        return 'Policy';
      case AnnouncementType.urgent:
        return 'Urgent';
    }
  }
}

extension AnnouncementPriorityExtension on AnnouncementPriority {
  String get displayName {
    switch (this) {
      case AnnouncementPriority.low:
        return 'Low';
      case AnnouncementPriority.normal:
        return 'Normal';
      case AnnouncementPriority.high:
        return 'High';
      case AnnouncementPriority.urgent:
        return 'Urgent';
    }
  }
}


