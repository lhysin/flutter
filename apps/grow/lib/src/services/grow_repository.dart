import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../config/record_modules.dart';
import '../models/app_models.dart';

class GrowRepository {
  GrowRepository() : _client = _safeClient() {
    _seedLocalData();
  }

  final SupabaseClient? _client;
  final _uuid = const Uuid();

  final List<Family> _mockFamilies = <Family>[];
  final Map<String, List<ChildProfile>> _mockChildrenByFamily =
      <String, List<ChildProfile>>{};
  final List<RecordEntry> _mockRecords = <RecordEntry>[];
  final List<FeedPost> _mockPosts = <FeedPost>[];
  final List<FamilyTask> _mockTasks = <FamilyTask>[];
  final List<SharedFileItem> _mockFiles = <SharedFileItem>[];
  final List<FamilyEvent> _mockEvents = <FamilyEvent>[];
  final List<ChatChannel> _mockChannels = <ChatChannel>[];
  final List<ChatMessage> _mockMessages = <ChatMessage>[];
  final Map<String, NotificationPreferences> _mockNotificationPreferences =
      <String, NotificationPreferences>{};

  bool get isSupabaseEnabled => _client != null;

  static SupabaseClient? _safeClient() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  void _seedLocalData() {
    if (_mockFamilies.isNotEmpty) {
      return;
    }

    final family = Family(
      id: _uuid.v4(),
      name: '우리집 성장기록',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    );
    final childA = ChildProfile(
      id: _uuid.v4(),
      familyId: family.id,
      name: '민준',
      birthDate: DateTime.now().subtract(const Duration(days: 420)),
      gender: 'male',
      notes: '낮잠이 길면 밤잠이 짧아짐',
    );
    final childB = ChildProfile(
      id: _uuid.v4(),
      familyId: family.id,
      name: '서연',
      birthDate: DateTime.now().subtract(const Duration(days: 220)),
      gender: 'female',
      notes: '분유량 변동 큼',
    );

    _mockFamilies.add(family);
    _mockChildrenByFamily[family.id] = <ChildProfile>[childA, childB];

    for (final module in recordModules.take(9)) {
      _mockRecords.add(
        RecordEntry(
          id: _uuid.v4(),
          familyId: family.id,
          childId: childA.id,
          recordType: module.id,
          occurredAt: DateTime.now().subtract(
            Duration(hours: 3 + recordModules.indexOf(module) * 2),
          ),
          payload: <String, dynamic>{
            'value': (recordModules.indexOf(module) + 1) * 10,
            'unit': module.unitHint,
            'note': '${module.title} 데모 기록',
          },
          createdBy: 'local-user',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
    }

    _mockTasks.addAll(<FamilyTask>[
      FamilyTask(
        id: _uuid.v4(),
        familyId: family.id,
        title: '예방접종 예약 확인',
        priority: 'high',
        isDone: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        dueAt: DateTime.now().add(const Duration(days: 2)),
        assignee: '엄마',
      ),
      FamilyTask(
        id: _uuid.v4(),
        familyId: family.id,
        title: '기저귀 재고 확인',
        priority: 'normal',
        isDone: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        dueAt: DateTime.now().add(const Duration(days: 1)),
        assignee: '아빠',
      ),
    ]);

    _mockPosts.add(
      FeedPost(
        id: _uuid.v4(),
        familyId: family.id,
        authorId: 'local-user',
        authorName: '부모 계정',
        content: '오늘 낮잠 패턴이 안정적이었어요. 밤잠도 기대해봅니다.',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    );

    _mockEvents.add(
      FamilyEvent(
        id: _uuid.v4(),
        familyId: family.id,
        title: '소아과 정기검진',
        startAt: DateTime.now().add(const Duration(days: 3, hours: 10)),
        endAt: DateTime.now().add(const Duration(days: 3, hours: 11)),
        location: 'OO소아청소년과',
        notes: '지난 검사 결과지 지참',
      ),
    );

    final channel = ChatChannel(
      id: _uuid.v4(),
      familyId: family.id,
      name: '가족 공지',
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    );
    _mockChannels.add(channel);
    _mockMessages.addAll(<ChatMessage>[
      ChatMessage(
        id: _uuid.v4(),
        channelId: channel.id,
        familyId: family.id,
        senderId: 'local-user',
        senderName: '엄마',
        message: '이번 주 예방접종 일정 확인해주세요.',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
      ChatMessage(
        id: _uuid.v4(),
        channelId: channel.id,
        familyId: family.id,
        senderId: 'local-user',
        senderName: '아빠',
        message: '확인했어요. 진료기록 파일도 자료실에 올릴게요.',
        createdAt: DateTime.now().subtract(const Duration(hours: 7)),
      ),
    ]);

    _mockNotificationPreferences[family.id] = NotificationPreferences.defaults(
      familyId: family.id,
      userId: 'local-user',
    );
  }

  Future<bool> signIn(String email, String password) async {
    if (_client == null) {
      return true;
    }
    await _client.auth.signInWithPassword(email: email, password: password);
    return true;
  }

  Future<bool> signUp(String email, String password, String displayName) async {
    if (_client == null) {
      return true;
    }
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );
    final userId = response.user?.id;
    if (userId != null) {
      await _client.from('profiles').upsert(<String, dynamic>{
        'id': userId,
        'email': email,
        'display_name': displayName,
      });
    }
    return true;
  }

  Future<void> resetPassword(String email) async {
    if (_client == null) {
      return;
    }
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<void> signOut() async {
    if (_client == null) {
      return;
    }
    await _client.auth.signOut();
  }

  String? get currentUserId => _client?.auth.currentUser?.id ?? 'local-user';

  Future<List<Family>> fetchFamilies() async {
    if (_client == null) {
      return List<Family>.from(_mockFamilies);
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      return <Family>[];
    }

    try {
      final raw = await _client
          .from('family_members')
          .select('families(id,name,created_at)')
          .eq('user_id', user.id);
      final rows = raw as List<dynamic>;
      return rows
          .map(
            (dynamic row) => Family.fromMap(
              Map<String, dynamic>.from(row['families'] as Map),
            ),
          )
          .toList();
    } catch (_) {
      return List<Family>.from(_mockFamilies);
    }
  }

  Future<Family> createFamily(String name) async {
    if (_client == null) {
      final family = Family(
        id: _uuid.v4(),
        name: name,
        createdAt: DateTime.now(),
      );
      _mockFamilies.insert(0, family);
      _mockChildrenByFamily[family.id] = <ChildProfile>[];
      return family;
    }

    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('로그인이 필요합니다.');
    }

    final familyRow = await _client
        .from('families')
        .insert(<String, dynamic>{'name': name})
        .select()
        .single();

    await _client.from('family_members').insert(<String, dynamic>{
      'family_id': familyRow['id'],
      'user_id': userId,
      'role': 'owner',
    });

    return Family.fromMap(Map<String, dynamic>.from(familyRow));
  }

  Future<List<FamilyMember>> fetchMembers(String familyId) async {
    if (_client == null) {
      return <FamilyMember>[
        FamilyMember(
          id: _uuid.v4(),
          userId: 'local-user',
          familyId: familyId,
          role: 'owner',
          displayName: '로컬 관리자',
          email: 'local@example.com',
        ),
      ];
    }

    final raw = await _client
        .from('family_members')
        .select('id,user_id,family_id,role,profiles(display_name,email)')
        .eq('family_id', familyId);

    final rows = raw as List<dynamic>;
    return rows.map((dynamic row) {
      final json = Map<String, dynamic>.from(row as Map);
      final profile = json['profiles'] as Map<String, dynamic>?;
      return FamilyMember(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        familyId: json['family_id'] as String,
        role: json['role'] as String? ?? 'viewer',
        displayName: profile?['display_name'] as String? ?? '가족 구성원',
        email: profile?['email'] as String? ?? '-',
      );
    }).toList();
  }

  Future<void> inviteMember({
    required String familyId,
    required String email,
    required String role,
  }) async {
    if (_client == null) {
      return;
    }

    await _client.from('family_invites').insert(<String, dynamic>{
      'family_id': familyId,
      'email': email,
      'role': role,
    });
  }

  Future<List<ChildProfile>> fetchChildren(String familyId) async {
    if (_client == null) {
      return List<ChildProfile>.from(
        _mockChildrenByFamily[familyId] ?? <ChildProfile>[],
      );
    }

    try {
      final raw = await _client
          .from('children')
          .select()
          .eq('family_id', familyId)
          .order('birth_date');
      final rows = raw as List<dynamic>;
      return rows
          .map(
            (dynamic row) =>
                ChildProfile.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList();
    } catch (_) {
      return List<ChildProfile>.from(
        _mockChildrenByFamily[familyId] ?? <ChildProfile>[],
      );
    }
  }

  Future<ChildProfile> addChild({
    required String familyId,
    required String name,
    required DateTime birthDate,
    required String gender,
    String? notes,
  }) async {
    if (_client == null) {
      final child = ChildProfile(
        id: _uuid.v4(),
        familyId: familyId,
        name: name,
        birthDate: birthDate,
        gender: gender,
        notes: notes,
      );
      _mockChildrenByFamily
          .putIfAbsent(familyId, () => <ChildProfile>[])
          .add(child);
      return child;
    }

    final row = await _client
        .from('children')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'name': name,
          'birth_date': birthDate.toIso8601String(),
          'gender': gender,
          'notes': notes,
        })
        .select()
        .single();

    return ChildProfile.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<RecordEntry>> fetchRecords({
    required String childId,
    required String recordType,
    int limit = 100,
  }) async {
    if (_client == null) {
      return _mockRecords
          .where(
            (record) =>
                record.childId == childId && record.recordType == recordType,
          )
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    }

    final raw = await _client
        .from('records')
        .select()
        .eq('child_id', childId)
        .eq('record_type', recordType)
        .order('occurred_at', ascending: false)
        .limit(limit);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              RecordEntry.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<RecordEntry> addRecord({
    required String familyId,
    required String childId,
    required String recordType,
    required DateTime occurredAt,
    required JsonMap payload,
  }) async {
    if (_client == null) {
      final record = RecordEntry(
        id: _uuid.v4(),
        familyId: familyId,
        childId: childId,
        recordType: recordType,
        occurredAt: occurredAt,
        payload: payload,
        createdBy: currentUserId,
        createdAt: DateTime.now(),
      );
      _mockRecords.insert(0, record);
      return record;
    }

    final row = await _client
        .from('records')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'child_id': childId,
          'record_type': recordType,
          'occurred_at': occurredAt.toIso8601String(),
          'payload': payload,
          'created_by': _client.auth.currentUser?.id,
        })
        .select()
        .single();

    return RecordEntry.fromMap(Map<String, dynamic>.from(row));
  }

  Future<Map<String, int>> fetchRecordSummary(String childId) async {
    if (_client == null) {
      final result = <String, int>{};
      for (final record in _mockRecords.where(
        (item) => item.childId == childId,
      )) {
        result.update(
          record.recordType,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      }
      return result;
    }

    final raw = await _client
        .from('records')
        .select('record_type')
        .eq('child_id', childId)
        .limit(1000);

    final rows = raw as List<dynamic>;
    final result = <String, int>{};
    for (final dynamic row in rows) {
      final type = (row as Map)['record_type'] as String;
      result.update(type, (value) => value + 1, ifAbsent: () => 1);
    }
    return result;
  }

  Future<List<RecordEntry>> fetchTimeline(String familyId) async {
    if (_client == null) {
      return _mockRecords
          .where((record) => record.familyId == familyId)
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    }

    final raw = await _client
        .from('records')
        .select()
        .eq('family_id', familyId)
        .order('occurred_at', ascending: false)
        .limit(150);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              RecordEntry.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<List<FeedPost>> fetchPosts(String familyId) async {
    if (_client == null) {
      return _mockPosts.where((post) => post.familyId == familyId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final raw = await _client
        .from('posts')
        .select(
          'id,family_id,author_id,content,image_url,created_at,like_count,comment_count,profiles(display_name)',
        )
        .eq('family_id', familyId)
        .order('created_at', ascending: false);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              FeedPost.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<FeedPost> createPost({
    required String familyId,
    required String content,
    String? imagePath,
  }) async {
    if (_client == null) {
      final post = FeedPost(
        id: _uuid.v4(),
        familyId: familyId,
        authorId: currentUserId ?? 'local-user',
        authorName: '가족 구성원',
        content: content,
        createdAt: DateTime.now(),
        imageUrl: imagePath,
      );
      _mockPosts.insert(0, post);
      return post;
    }

    String? imageUrl;
    if (imagePath != null) {
      imageUrl = await uploadImageForFeed(familyId: familyId, path: imagePath);
    }

    final row = await _client
        .from('posts')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'author_id': _client.auth.currentUser?.id,
          'content': content,
          'image_url': imageUrl,
        })
        .select(
          'id,family_id,author_id,content,image_url,created_at,like_count,comment_count,profiles(display_name)',
        )
        .single();

    return FeedPost.fromMap(Map<String, dynamic>.from(row));
  }

  Future<String?> uploadImageForFeed({
    required String familyId,
    required String path,
  }) async {
    if (_client == null) {
      return path;
    }

    final bytes = await File(path).readAsBytes();
    final ext = path.split('.').last.toLowerCase();
    final objectPath =
        '$familyId/feed/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage
        .from('family_media')
        .uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(upsert: true),
        );

    return _client.storage.from('family_media').getPublicUrl(objectPath);
  }

  Future<List<SharedFileItem>> fetchSharedFiles(String familyId) async {
    if (_client == null) {
      return _mockFiles.where((file) => file.familyId == familyId).toList()
        ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    }

    final raw = await _client
        .from('shared_files')
        .select()
        .eq('family_id', familyId)
        .order('uploaded_at', ascending: false);
    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              SharedFileItem.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<SharedFileItem> uploadSharedFile({
    required String familyId,
    required String name,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    if (_client == null) {
      final file = SharedFileItem(
        id: _uuid.v4(),
        familyId: familyId,
        name: name,
        url: 'local://$name',
        mimeType: mimeType,
        uploadedAt: DateTime.now(),
        uploadedBy: currentUserId ?? 'local-user',
      );
      _mockFiles.insert(0, file);
      return file;
    }

    final objectPath =
        '$familyId/files/${DateTime.now().millisecondsSinceEpoch}_$name';
    await _client.storage
        .from('family_files')
        .uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(upsert: true),
        );

    final url = _client.storage.from('family_files').getPublicUrl(objectPath);

    final row = await _client
        .from('shared_files')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'name': name,
          'url': url,
          'mime_type': mimeType,
          'uploaded_by': _client.auth.currentUser?.id,
        })
        .select()
        .single();

    return SharedFileItem.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<FamilyTask>> fetchTasks(String familyId) async {
    if (_client == null) {
      return _mockTasks.where((task) => task.familyId == familyId).toList()
        ..sort((a, b) {
          final dueA = a.dueAt ?? a.createdAt;
          final dueB = b.dueAt ?? b.createdAt;
          return dueA.compareTo(dueB);
        });
    }

    final raw = await _client
        .from('tasks')
        .select()
        .eq('family_id', familyId)
        .order('due_at', ascending: true, nullsFirst: false)
        .order('created_at', ascending: false);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              FamilyTask.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<FamilyTask> addTask({
    required String familyId,
    required String title,
    required String priority,
    DateTime? dueAt,
    String? assignee,
  }) async {
    if (_client == null) {
      final task = FamilyTask(
        id: _uuid.v4(),
        familyId: familyId,
        title: title,
        priority: priority,
        isDone: false,
        createdAt: DateTime.now(),
        dueAt: dueAt,
        assignee: assignee,
      );
      _mockTasks.insert(0, task);
      return task;
    }

    final row = await _client
        .from('tasks')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'title': title,
          'priority': priority,
          'due_at': dueAt?.toIso8601String(),
          'assignee': assignee,
          'is_done': false,
        })
        .select()
        .single();

    return FamilyTask.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> toggleTask(String taskId, bool isDone) async {
    if (_client == null) {
      final index = _mockTasks.indexWhere((task) => task.id == taskId);
      if (index == -1) {
        return;
      }
      final task = _mockTasks[index];
      _mockTasks[index] = FamilyTask(
        id: task.id,
        familyId: task.familyId,
        title: task.title,
        priority: task.priority,
        isDone: isDone,
        createdAt: task.createdAt,
        dueAt: task.dueAt,
        assignee: task.assignee,
      );
      return;
    }

    await _client
        .from('tasks')
        .update(<String, dynamic>{'is_done': isDone})
        .eq('id', taskId);
  }

  Future<List<FamilyEvent>> fetchEvents(String familyId) async {
    if (_client == null) {
      return _mockEvents.where((event) => event.familyId == familyId).toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt));
    }

    final raw = await _client
        .from('events')
        .select()
        .eq('family_id', familyId)
        .order('start_at', ascending: true);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              FamilyEvent.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<FamilyEvent> addEvent({
    required String familyId,
    required String title,
    required DateTime startAt,
    required DateTime endAt,
    String? location,
    String? notes,
  }) async {
    if (_client == null) {
      final event = FamilyEvent(
        id: _uuid.v4(),
        familyId: familyId,
        title: title,
        startAt: startAt,
        endAt: endAt,
        location: location,
        notes: notes,
      );
      _mockEvents.add(event);
      return event;
    }

    final row = await _client
        .from('events')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'title': title,
          'start_at': startAt.toIso8601String(),
          'end_at': endAt.toIso8601String(),
          'location': location,
          'notes': notes,
        })
        .select()
        .single();

    return FamilyEvent.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<ChatChannel>> fetchChatChannels(String familyId) async {
    if (_client == null) {
      return _mockChannels
          .where((channel) => channel.familyId == familyId)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    final raw = await _client
        .from('chat_channels')
        .select()
        .eq('family_id', familyId)
        .order('created_at', ascending: true);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              ChatChannel.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<ChatChannel> createChatChannel({
    required String familyId,
    required String name,
  }) async {
    if (_client == null) {
      final channel = ChatChannel(
        id: _uuid.v4(),
        familyId: familyId,
        name: name,
        createdAt: DateTime.now(),
      );
      _mockChannels.add(channel);
      return channel;
    }

    final row = await _client
        .from('chat_channels')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'name': name,
          'created_by': _client.auth.currentUser?.id,
        })
        .select()
        .single();

    return ChatChannel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<ChatMessage>> fetchChatMessages({
    required String familyId,
    required String channelId,
    int limit = 150,
  }) async {
    if (_client == null) {
      return _mockMessages
          .where(
            (message) =>
                message.familyId == familyId && message.channelId == channelId,
          )
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    final raw = await _client
        .from('chat_messages')
        .select('id,channel_id,family_id,sender_id,message,created_at')
        .eq('family_id', familyId)
        .eq('channel_id', channelId)
        .order('created_at', ascending: true)
        .limit(limit);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              ChatMessage.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Stream<List<ChatMessage>> watchChatMessages({
    required String familyId,
    required String channelId,
    int limit = 150,
    Duration refreshInterval = const Duration(seconds: 2),
  }) {
    if (_client == null) {
      return Stream<List<ChatMessage>>.multi((controller) async {
        while (!controller.isClosed) {
          final messages = await fetchChatMessages(
            familyId: familyId,
            channelId: channelId,
            limit: limit,
          );
          if (!controller.isClosed) {
            controller.add(messages);
          }
          await Future<void>.delayed(refreshInterval);
        }
      });
    }

    return _client
        .from('chat_messages')
        .stream(primaryKey: <String>['id'])
        .order('created_at', ascending: true)
        .map((rows) {
          final filtered =
              rows.where((row) {
                return row['family_id'] == familyId &&
                    row['channel_id'] == channelId;
              }).toList()..sort((a, b) {
                final aTime = DateTime.parse(a['created_at'] as String);
                final bTime = DateTime.parse(b['created_at'] as String);
                return aTime.compareTo(bTime);
              });

          final sliced = filtered.length > limit
              ? filtered.sublist(filtered.length - limit)
              : filtered;

          return sliced
              .map((row) => ChatMessage.fromMap(Map<String, dynamic>.from(row)))
              .toList();
        });
  }

  Stream<List<ChatMessage>> watchChatMessagesRealtime({
    required String familyId,
    required String channelId,
    int limit = 150,
  }) {
    if (_client == null) {
      return watchChatMessages(
        familyId: familyId,
        channelId: channelId,
        limit: limit,
      );
    }

    final controller = StreamController<List<ChatMessage>>();
    RealtimeChannel? realtimeChannel;

    Future<void> publishLatestSnapshot() async {
      final latest = await fetchChatMessages(
        familyId: familyId,
        channelId: channelId,
        limit: limit,
      );
      if (!controller.isClosed) {
        controller.add(latest);
      }
    }

    controller.onListen = () async {
      await publishLatestSnapshot();

      final channelName =
          'chat-room:$familyId:$channelId:${DateTime.now().millisecondsSinceEpoch}';

      realtimeChannel = _client
          .channel(channelName)
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'chat_messages',
            callback: (payload) async {
              final record = payload.newRecord.isNotEmpty
                  ? payload.newRecord
                  : payload.oldRecord;
              final sameFamily = record['family_id'] == familyId;
              final sameChannel = record['channel_id'] == channelId;
              if (sameFamily && sameChannel) {
                await publishLatestSnapshot();
              }
            },
          )
          .subscribe();
    };

    controller.onCancel = () async {
      final channel = realtimeChannel;
      if (channel != null) {
        await _client.removeChannel(channel);
      }
      await controller.close();
    };

    return controller.stream;
  }

  Future<List<ActivityAlert>> fetchRecentAlerts(
    String familyId, {
    int limit = 40,
  }) async {
    final alerts = <ActivityAlert>[];

    if (_client == null) {
      final recordAlerts = _mockRecords
          .where((record) => record.familyId == familyId)
          .map((record) {
            final module = moduleById(record.recordType);
            return ActivityAlert(
              id: 'record-${record.id}',
              familyId: familyId,
              type: 'record',
              title: '${module.title} 기록',
              body: record.summary,
              occurredAt: record.occurredAt,
            );
          });

      final chatAlerts = _mockMessages
          .where((message) => message.familyId == familyId)
          .map(
            (message) => ActivityAlert(
              id: 'chat-${message.id}',
              familyId: familyId,
              type: 'chat',
              title: '${message.senderName} 메시지',
              body: message.message,
              occurredAt: message.createdAt,
            ),
          );

      alerts
        ..addAll(recordAlerts)
        ..addAll(chatAlerts);
    } else {
      final recordsRaw = await _client
          .from('records')
          .select('id,family_id,record_type,occurred_at,payload')
          .eq('family_id', familyId)
          .order('occurred_at', ascending: false)
          .limit(limit);
      final recordRows = recordsRaw as List<dynamic>;
      alerts.addAll(
        recordRows.map((row) {
          final map = Map<String, dynamic>.from(row as Map);
          final type = map['record_type'] as String? ?? 'note';
          final module = moduleById(type);
          final payload = map['payload'] is Map
              ? Map<String, dynamic>.from(map['payload'] as Map)
              : const <String, dynamic>{};
          final summary = payload['note']?.toString().trim().isNotEmpty == true
              ? payload['note'].toString()
              : '${payload['value'] ?? ''} ${payload['unit'] ?? ''}'.trim();
          return ActivityAlert(
            id: 'record-${map['id']}',
            familyId: map['family_id'] as String,
            type: 'record',
            title: '${module.title} 기록',
            body: summary.isEmpty ? '새 기록이 등록되었습니다.' : summary,
            occurredAt: DateTime.parse(map['occurred_at'] as String),
          );
        }),
      );

      final chatRaw = await _client
          .from('chat_messages')
          .select('id,family_id,message,created_at,sender_id')
          .eq('family_id', familyId)
          .order('created_at', ascending: false)
          .limit(limit);
      final chatRows = chatRaw as List<dynamic>;
      alerts.addAll(
        chatRows.map((row) {
          final map = Map<String, dynamic>.from(row as Map);
          return ActivityAlert(
            id: 'chat-${map['id']}',
            familyId: map['family_id'] as String,
            type: 'chat',
            title: '가족 채팅 새 메시지',
            body: map['message'] as String? ?? '',
            occurredAt: DateTime.parse(map['created_at'] as String),
          );
        }),
      );
    }

    alerts.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    if (alerts.length <= limit) {
      return alerts;
    }
    return alerts.take(limit).toList();
  }

  Stream<List<ActivityAlert>> watchRecentAlertsRealtime(
    String familyId, {
    int limit = 40,
    Duration demoRefreshInterval = const Duration(seconds: 2),
  }) {
    if (_client == null) {
      return Stream<List<ActivityAlert>>.multi((controller) async {
        while (!controller.isClosed) {
          final alerts = await fetchRecentAlerts(familyId, limit: limit);
          if (!controller.isClosed) {
            controller.add(alerts);
          }
          await Future<void>.delayed(demoRefreshInterval);
        }
      });
    }

    final controller = StreamController<List<ActivityAlert>>();
    RealtimeChannel? recordsChannel;
    RealtimeChannel? chatChannel;

    Future<void> publish() async {
      final alerts = await fetchRecentAlerts(familyId, limit: limit);
      if (!controller.isClosed) {
        controller.add(alerts);
      }
    }

    controller.onListen = () async {
      await publish();

      recordsChannel = _client
          .channel(
            'alerts-records:$familyId:${DateTime.now().millisecondsSinceEpoch}',
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'records',
            callback: (payload) async {
              final record = payload.newRecord.isNotEmpty
                  ? payload.newRecord
                  : payload.oldRecord;
              if (record['family_id'] == familyId) {
                await publish();
              }
            },
          )
          .subscribe();

      chatChannel = _client
          .channel(
            'alerts-chat:$familyId:${DateTime.now().millisecondsSinceEpoch}',
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'chat_messages',
            callback: (payload) async {
              final record = payload.newRecord.isNotEmpty
                  ? payload.newRecord
                  : payload.oldRecord;
              if (record['family_id'] == familyId) {
                await publish();
              }
            },
          )
          .subscribe();
    };

    controller.onCancel = () async {
      final r = recordsChannel;
      final c = chatChannel;
      if (r != null) {
        await _client.removeChannel(r);
      }
      if (c != null) {
        await _client.removeChannel(c);
      }
      await controller.close();
    };

    return controller.stream;
  }

  NotificationPreferences _defaultNotificationPreferences(String familyId) {
    return NotificationPreferences.defaults(
      familyId: familyId,
      userId: currentUserId ?? 'local-user',
    );
  }

  Future<NotificationPreferences> fetchNotificationPreferences(
    String familyId,
  ) async {
    if (_client == null) {
      return _mockNotificationPreferences[familyId] ??
          _defaultNotificationPreferences(familyId);
    }

    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return _defaultNotificationPreferences(familyId);
    }

    try {
      final raw = await _client
          .from('notification_preferences')
          .select(
            'family_id,user_id,record_alert,chat_alert,event_alert,task_alert,night_mode,quiet_start_hour,quiet_end_hour,updated_at',
          )
          .eq('family_id', familyId)
          .eq('user_id', userId)
          .maybeSingle();

      if (raw == null) {
        return NotificationPreferences.defaults(
          familyId: familyId,
          userId: userId,
        );
      }
      return NotificationPreferences.fromMap(Map<String, dynamic>.from(raw));
    } catch (_) {
      return NotificationPreferences.defaults(
        familyId: familyId,
        userId: userId,
      );
    }
  }

  Future<NotificationPreferences> upsertNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    final normalized = preferences.copyWith(updatedAt: DateTime.now());

    if (_client == null) {
      _mockNotificationPreferences[normalized.familyId] = normalized;
      return normalized;
    }

    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return normalized;
    }

    final payload = normalized.toMap()..['user_id'] = userId;

    try {
      final raw = await _client
          .from('notification_preferences')
          .upsert(payload, onConflict: 'family_id,user_id')
          .select(
            'family_id,user_id,record_alert,chat_alert,event_alert,task_alert,night_mode,quiet_start_hour,quiet_end_hour,updated_at',
          )
          .single();

      return NotificationPreferences.fromMap(Map<String, dynamic>.from(raw));
    } catch (_) {
      return normalized.copyWith(updatedAt: DateTime.now());
    }
  }

  Future<ChatMessage> sendChatMessage({
    required String familyId,
    required String channelId,
    required String message,
  }) async {
    if (_client == null) {
      final chat = ChatMessage(
        id: _uuid.v4(),
        channelId: channelId,
        familyId: familyId,
        senderId: currentUserId,
        senderName: '가족 구성원',
        message: message,
        createdAt: DateTime.now(),
      );
      _mockMessages.add(chat);
      return chat;
    }

    final row = await _client
        .from('chat_messages')
        .insert(<String, dynamic>{
          'family_id': familyId,
          'channel_id': channelId,
          'sender_id': _client.auth.currentUser?.id,
          'message': message,
        })
        .select('id,channel_id,family_id,sender_id,message,created_at')
        .single();

    return ChatMessage.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<RecordEntry>> searchRecords({
    required String familyId,
    required String query,
  }) async {
    if (query.trim().isEmpty) {
      return <RecordEntry>[];
    }
    final normalized = query.trim().toLowerCase();

    if (_client == null) {
      return _mockRecords.where((record) {
        if (record.familyId != familyId) {
          return false;
        }
        return record.recordType.toLowerCase().contains(normalized) ||
            record.summary.toLowerCase().contains(normalized) ||
            (record.payload['note'] as String? ?? '').toLowerCase().contains(
              normalized,
            );
      }).toList()..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    }

    final raw = await _client
        .from('records')
        .select()
        .eq('family_id', familyId)
        .or(
          'record_type.ilike.%$normalized%,payload->>note.ilike.%$normalized%',
        )
        .order('occurred_at', ascending: false)
        .limit(120);

    final rows = raw as List<dynamic>;
    return rows
        .map(
          (dynamic row) =>
              RecordEntry.fromMap(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }
}
