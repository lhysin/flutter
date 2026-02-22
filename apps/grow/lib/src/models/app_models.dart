import 'package:flutter/material.dart';

typedef JsonMap = Map<String, dynamic>;

class Family {
  const Family({required this.id, required this.name, required this.createdAt});

  final String id;
  final String name;
  final DateTime createdAt;

  factory Family.fromMap(JsonMap map) {
    return Family(
      id: map['id'] as String,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.userId,
    required this.familyId,
    required this.role,
    required this.displayName,
    required this.email,
  });

  final String id;
  final String userId;
  final String familyId;
  final String role;
  final String displayName;
  final String email;

  factory FamilyMember.fromMap(JsonMap map) {
    return FamilyMember(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      familyId: map['family_id'] as String,
      role: map['role'] as String? ?? 'viewer',
      displayName: map['display_name'] as String? ?? 'Unknown',
      email: map['email'] as String? ?? '-',
    );
  }
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.familyId,
    required this.name,
    required this.birthDate,
    required this.gender,
    this.avatarUrl,
    this.notes,
  });

  final String id;
  final String familyId;
  final String name;
  final DateTime birthDate;
  final String gender;
  final String? avatarUrl;
  final String? notes;

  int get ageInMonths {
    final now = DateTime.now();
    final months =
        (now.year - birthDate.year) * 12 + now.month - birthDate.month;
    return months < 0 ? 0 : months;
  }

  factory ChildProfile.fromMap(JsonMap map) {
    return ChildProfile(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      name: map['name'] as String,
      birthDate: DateTime.parse(map['birth_date'] as String),
      gender: map['gender'] as String? ?? 'unspecified',
      avatarUrl: map['avatar_url'] as String?,
      notes: map['notes'] as String?,
    );
  }
}

class RecordModule {
  const RecordModule({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.primaryLabel,
    required this.unitHint,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String primaryLabel;
  final String unitHint;
}

class RecordEntry {
  const RecordEntry({
    required this.id,
    required this.familyId,
    required this.childId,
    required this.recordType,
    required this.occurredAt,
    required this.payload,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String familyId;
  final String childId;
  final String recordType;
  final DateTime occurredAt;
  final JsonMap payload;
  final String? createdBy;
  final DateTime createdAt;

  String get summary {
    final value = payload['value'];
    final unit = payload['unit'];
    final note = payload['note'];
    if (value != null && unit != null) {
      return '$value $unit';
    }
    if (value != null) {
      return '$value';
    }
    if (note is String && note.isNotEmpty) {
      return note;
    }
    return '기록됨';
  }

  factory RecordEntry.fromMap(JsonMap map) {
    return RecordEntry(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      childId: map['child_id'] as String,
      recordType: map['record_type'] as String,
      occurredAt: DateTime.parse(map['occurred_at'] as String),
      payload: Map<String, dynamic>.from(map['payload'] as JsonMap? ?? {}),
      createdBy: map['created_by'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class FeedPost {
  const FeedPost({
    required this.id,
    required this.familyId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.imageUrl,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  final String id;
  final String familyId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;
  final String? imageUrl;
  final int likeCount;
  final int commentCount;

  factory FeedPost.fromMap(JsonMap map) {
    final profile = map['profiles'];
    final authorName = switch (profile) {
      JsonMap _ => (profile['display_name'] as String?) ?? '가족 구성원',
      _ => '가족 구성원',
    };

    return FeedPost(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      authorId: map['author_id'] as String? ?? 'unknown',
      authorName: authorName,
      content: map['content'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      imageUrl: map['image_url'] as String?,
      likeCount: map['like_count'] as int? ?? 0,
      commentCount: map['comment_count'] as int? ?? 0,
    );
  }
}

class SharedFileItem {
  const SharedFileItem({
    required this.id,
    required this.familyId,
    required this.name,
    required this.url,
    required this.mimeType,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  final String id;
  final String familyId;
  final String name;
  final String url;
  final String mimeType;
  final DateTime uploadedAt;
  final String uploadedBy;

  factory SharedFileItem.fromMap(JsonMap map) {
    return SharedFileItem(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      name: map['name'] as String,
      url: map['url'] as String,
      mimeType: map['mime_type'] as String? ?? 'application/octet-stream',
      uploadedAt: DateTime.parse(map['uploaded_at'] as String),
      uploadedBy: map['uploaded_by'] as String? ?? 'unknown',
    );
  }
}

class FamilyTask {
  const FamilyTask({
    required this.id,
    required this.familyId,
    required this.title,
    required this.priority,
    required this.isDone,
    required this.createdAt,
    this.dueAt,
    this.assignee,
  });

  final String id;
  final String familyId;
  final String title;
  final String priority;
  final bool isDone;
  final DateTime createdAt;
  final DateTime? dueAt;
  final String? assignee;

  factory FamilyTask.fromMap(JsonMap map) {
    return FamilyTask(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      title: map['title'] as String,
      priority: map['priority'] as String? ?? 'normal',
      isDone: map['is_done'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      dueAt: map['due_at'] == null
          ? null
          : DateTime.parse(map['due_at'] as String),
      assignee: map['assignee'] as String?,
    );
  }
}

class FamilyEvent {
  const FamilyEvent({
    required this.id,
    required this.familyId,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.location,
    required this.notes,
  });

  final String id;
  final String familyId;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final String? location;
  final String? notes;

  factory FamilyEvent.fromMap(JsonMap map) {
    return FamilyEvent(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      title: map['title'] as String,
      startAt: DateTime.parse(map['start_at'] as String),
      endAt: DateTime.parse(map['end_at'] as String),
      location: map['location'] as String?,
      notes: map['notes'] as String?,
    );
  }
}

class ChatChannel {
  const ChatChannel({
    required this.id,
    required this.familyId,
    required this.name,
    required this.createdAt,
  });

  final String id;
  final String familyId;
  final String name;
  final DateTime createdAt;

  factory ChatChannel.fromMap(JsonMap map) {
    return ChatChannel(
      id: map['id'] as String,
      familyId: map['family_id'] as String,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.channelId,
    required this.familyId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String channelId;
  final String familyId;
  final String? senderId;
  final String senderName;
  final String message;
  final DateTime createdAt;

  factory ChatMessage.fromMap(JsonMap map) {
    final profile = map['profiles'];
    final senderName = switch (profile) {
      JsonMap _ => (profile['display_name'] as String?) ?? '가족 구성원',
      _ => '가족 구성원',
    };

    return ChatMessage(
      id: map['id'] as String,
      channelId: map['channel_id'] as String,
      familyId: map['family_id'] as String,
      senderId: map['sender_id'] as String?,
      senderName: senderName,
      message: map['message'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class ActivityAlert {
  const ActivityAlert({
    required this.id,
    required this.familyId,
    required this.type,
    required this.title,
    required this.body,
    required this.occurredAt,
  });

  final String id;
  final String familyId;
  final String type;
  final String title;
  final String body;
  final DateTime occurredAt;
}

class NotificationPreferences {
  const NotificationPreferences({
    required this.familyId,
    required this.userId,
    required this.recordAlert,
    required this.chatAlert,
    required this.eventAlert,
    required this.taskAlert,
    required this.nightMode,
    required this.quietStartHour,
    required this.quietEndHour,
    required this.updatedAt,
  });

  final String familyId;
  final String userId;
  final bool recordAlert;
  final bool chatAlert;
  final bool eventAlert;
  final bool taskAlert;
  final bool nightMode;
  final int quietStartHour;
  final int quietEndHour;
  final DateTime updatedAt;

  factory NotificationPreferences.defaults({
    required String familyId,
    required String userId,
  }) {
    return NotificationPreferences(
      familyId: familyId,
      userId: userId,
      recordAlert: true,
      chatAlert: true,
      eventAlert: true,
      taskAlert: true,
      nightMode: true,
      quietStartHour: 22,
      quietEndHour: 7,
      updatedAt: DateTime.now(),
    );
  }

  factory NotificationPreferences.fromMap(JsonMap map) {
    return NotificationPreferences(
      familyId: map['family_id'] as String,
      userId: map['user_id'] as String? ?? 'local-user',
      recordAlert: map['record_alert'] as bool? ?? true,
      chatAlert: map['chat_alert'] as bool? ?? true,
      eventAlert: map['event_alert'] as bool? ?? true,
      taskAlert: map['task_alert'] as bool? ?? true,
      nightMode: map['night_mode'] as bool? ?? true,
      quietStartHour: map['quiet_start_hour'] as int? ?? 22,
      quietEndHour: map['quiet_end_hour'] as int? ?? 7,
      updatedAt: map['updated_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['updated_at'] as String),
    );
  }

  JsonMap toMap() {
    return <String, dynamic>{
      'family_id': familyId,
      'user_id': userId,
      'record_alert': recordAlert,
      'chat_alert': chatAlert,
      'event_alert': eventAlert,
      'task_alert': taskAlert,
      'night_mode': nightMode,
      'quiet_start_hour': quietStartHour,
      'quiet_end_hour': quietEndHour,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  NotificationPreferences copyWith({
    bool? recordAlert,
    bool? chatAlert,
    bool? eventAlert,
    bool? taskAlert,
    bool? nightMode,
    int? quietStartHour,
    int? quietEndHour,
    DateTime? updatedAt,
  }) {
    return NotificationPreferences(
      familyId: familyId,
      userId: userId,
      recordAlert: recordAlert ?? this.recordAlert,
      chatAlert: chatAlert ?? this.chatAlert,
      eventAlert: eventAlert ?? this.eventAlert,
      taskAlert: taskAlert ?? this.taskAlert,
      nightMode: nightMode ?? this.nightMode,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class RecordQuery {
  const RecordQuery({required this.childId, required this.recordType});

  final String childId;
  final String recordType;

  @override
  bool operator ==(Object other) {
    return other is RecordQuery &&
        other.childId == childId &&
        other.recordType == recordType;
  }

  @override
  int get hashCode => Object.hash(childId, recordType);
}
