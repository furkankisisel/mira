import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/room_model.dart';
import '../domain/room_member_model.dart';
import '../domain/room_post_model.dart';
import '../domain/room_habit_model.dart';
import '../domain/room_progress_models.dart';

/// Firestore-backed repository for social rooms.
class RoomRepository {
  RoomRepository._();
  static final RoomRepository instance = RoomRepository._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _roomsRef =>
      _db.collection('rooms');

  // ─── Room CRUD ──────────────────────────────────────────

  /// Create a new room and return its Firestore ID.
  Future<String> createRoom(Room room) async {
    final docRef = await _roomsRef.add(room.toJson());
    // Also add the owner as the first member
    await docRef.collection('members').doc(room.ownerId).set({
      'displayName': room.ownerName,
      'joinedAt': Timestamp.fromDate(room.createdAt),
    });
    return docRef.id;
  }

  /// Find a room by invite code. Returns null if not found.
  Future<Room?> findByInviteCode(String code) async {
    final snap = await _roomsRef
        .where('inviteCode', isEqualTo: code.toUpperCase())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return Room.fromFirestore(snap.docs.first);
  }

  /// Add a user to an existing room.
  Future<void> joinRoom({
    required String roomId,
    required String uid,
    required String displayName,
    String? avatarUrl,
  }) async {
    final roomRef = _roomsRef.doc(roomId);
    await roomRef.update({
      'memberIds': FieldValue.arrayUnion([uid]),
    });
    await roomRef.collection('members').doc(uid).set({
      'displayName': displayName,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'joinedAt': Timestamp.now(),
    });
  }

  /// Remove a user from a room.
  Future<void> leaveRoom({
    required String roomId,
    required String uid,
  }) async {
    final roomRef = _roomsRef.doc(roomId);
    await roomRef.update({
      'memberIds': FieldValue.arrayRemove([uid]),
    });
    await roomRef.collection('members').doc(uid).delete();
  }

  /// Delete a room (owner only).
  Future<void> deleteRoom(String roomId) async {
    final roomRef = _roomsRef.doc(roomId);
    final members = await roomRef.collection('members').get();
    for (final doc in members.docs) {
      await doc.reference.delete();
    }
    final habits = await roomRef.collection('habits').get();
    for (final doc in habits.docs) {
      final progress = await doc.reference.collection('progress').get();
      for (final p in progress.docs) {
        await p.reference.delete();
      }
      await doc.reference.delete();
    }
    final posts = await roomRef.collection('posts').get();
    for (final doc in posts.docs) {
      await doc.reference.delete();
    }
    await roomRef.delete();
  }

  // ─── Room Streams ───────────────────────────────────────

  /// Stream of rooms where the user is a member.
  ///
  /// A room being created or joined is left out until the server has saved it:
  /// before that, the security rules refuse reads of the room's habits and posts.
  Stream<List<Room>> streamMyRooms(String uid) {
    return _roomsRef
        .where('memberIds', arrayContains: uid)
        .snapshots(includeMetadataChanges: true)
        .map((snap) {
      final rooms = snap.docs
          .where((doc) => !doc.metadata.hasPendingWrites)
          .map(Room.fromFirestore)
          .toList();
      rooms.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return rooms;
    });
  }

  /// Stream of members in a room.
  Stream<List<RoomMember>> streamRoomMembers(String roomId) {
    return _roomsRef
        .doc(roomId)
        .collection('members')
        .snapshots()
        .map((snap) => snap.docs.map(RoomMember.fromFirestore).toList());
  }

  // ─── Room Habits ────────────────────────────────────────

  /// Add a habit to a room.
  Future<String> addRoomHabit(String roomId, RoomHabit habit) async {
    final docRef = await _roomsRef
        .doc(roomId)
        .collection('habits')
        .add(habit.toJson());
    return docRef.id;
  }

  /// Delete a habit from a room.
  Future<void> deleteRoomHabit(String roomId, String habitId) async {
    final habitRef =
        _roomsRef.doc(roomId).collection('habits').doc(habitId);
    // Delete all progress sub-docs
    final progress = await habitRef.collection('progress').get();
    for (final doc in progress.docs) {
      await doc.reference.delete();
    }
    await habitRef.delete();
  }

  /// Update the title of a room habit.
  Future<void> updateRoomHabitTitle(
      String roomId, String habitId, String newTitle) async {
    await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .update({'title': newTitle});
  }

  /// Get a single room habit by ID.
  Future<RoomHabit?> getRoomHabit(String roomId, String habitId) async {
    final doc = await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .get();
    if (doc.exists && doc.data() != null) {
      return RoomHabit.fromFirestore(doc);
    }
    return null;
  }

  /// Update full details of a room habit.
  Future<void> updateRoomHabit(String roomId, String habitId, Map<String, dynamic> data) async {
    await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .update(data);
  }

  // ─── Room Habit Streams ───────────────────────────────────

  // ─── Room Habit Streams ───────────────────────────────────

  /// Stream all habits for a room.
  Stream<List<RoomHabit>> streamRoomHabits(String roomId) {
    return _roomsRef
        .doc(roomId)
        .collection('habits')
        .snapshots()
        .map((snap) {
      final habits = snap.docs.map(RoomHabit.fromFirestore).toList();
      habits.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return habits;
    });
  }

  /// Get a specific member's progress for a habit.
  Future<MemberProgress?> getMemberProgress(
    String roomId,
    String habitId,
    String uid,
  ) async {
    final doc = await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progress')
        .doc(uid)
        .get();
    if (doc.exists && doc.data() != null) {
      return MemberProgress.fromFirestore(doc);
    }
    return null;
  }

  /// Stream all member progress for a specific room habit.
  Stream<List<MemberProgress>> streamHabitProgress(
    String roomId,
    String habitId,
  ) {
    return _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progress')
        .snapshots()
        .map((snap) =>
            snap.docs.map(MemberProgress.fromFirestore).toList());
  }

  /// Stream a single member's progress for a specific habit.
  Stream<MemberProgress?> streamMemberProgress(
    String roomId,
    String habitId,
    String uid,
  ) {
    return _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progress')
        .doc(uid)
        .snapshots()
        .map((snap) => snap.exists && snap.data() != null
            ? MemberProgress.fromFirestore(snap)
            : null);
  }

  /// Update a member's progress on a room habit.
  Future<void> updateMemberProgress({
    required String roomId,
    required String habitId,
    required String uid,
    required MemberProgress progress,
  }) async {
    await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progress')
        .doc(uid)
        .set(progress.toJson());
  }

  // ─── Notes (Posts) ──────────────────────────────────────

  /// Stream note posts in a room, newest first.
  Stream<List<RoomPost>> streamRoomPosts(String roomId) {
    return _roomsRef
        .doc(roomId)
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => RoomPost.fromFirestore(d, roomId)).toList());
  }

  /// Add a note post to a room.
  Future<void> addPost(String roomId, RoomPost post) async {
    await _roomsRef.doc(roomId).collection('posts').add(post.toJson());
  }

  /// Delete a note post.
  Future<void> deletePost(String roomId, String postId) async {
    await _roomsRef.doc(roomId).collection('posts').doc(postId).delete();
  }

  /// Get a single room by ID.
  Future<Room?> getRoom(String roomId) async {
    final doc = await _roomsRef.doc(roomId).get();
    if (!doc.exists) return null;
    return Room.fromFirestore(doc);
  }

  /// Fetch all room IDs the user is a member of (one-shot).
  Future<List<String>> getMyRoomIds(String uid) async {
    final snap = await _roomsRef
        .where('memberIds', arrayContains: uid)
        .get();
    return snap.docs.map((d) => d.id).toList();
  }

  /// Fetch all habits for a room (one-shot).
  Future<List<RoomHabit>> getRoomHabits(String roomId) async {
    final snap = await _roomsRef.doc(roomId).collection('habits').get();
    return snap.docs.map(RoomHabit.fromFirestore).toList();
  }

  // ─── Progress History ──────────────────────────────────

  /// Save a daily progress snapshot for a member.
  /// Doc ID = "{date}_{uid}" for upsert.
  Future<void> saveProgressHistory({
    required String roomId,
    required String habitId,
    required ProgressHistoryEntry entry,
  }) async {
    final docId = '${entry.date}_${entry.uid}';
    await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progressHistory')
        .doc(docId)
        .set(entry.toJson());
  }

  /// Get progress history for a specific member on a habit.
  /// Returns sorted by date ascending.
  Future<List<ProgressHistoryEntry>> getProgressHistory({
    required String roomId,
    required String habitId,
    required String uid,
    int limit = 365,
  }) async {
    final snap = await _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progressHistory')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    final entries = snap.docs
        .map((d) => ProgressHistoryEntry.fromMap(d.data()))
        .toList();
    entries.sort((a, b) => a.date.compareTo(b.date));
    return entries;
  }

  /// Stream of progress history for a specific member on a habit.
  Stream<List<ProgressHistoryEntry>> streamProgressHistory({
    required String roomId,
    required String habitId,
    required String uid,
    int limit = 365,
  }) {
    return _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progressHistory')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) {
      final entries = snap.docs
          .map((d) => ProgressHistoryEntry.fromMap(d.data()))
          .toList();
      entries.sort((a, b) => a.date.compareTo(b.date));
      return entries;
    });
  }

  /// Stream of progress history for all members on a habit for a specific date.
  Stream<List<ProgressHistoryEntry>> streamHabitProgressHistoryForDate({
    required String roomId,
    required String habitId,
    required String date,
  }) {
    return _roomsRef
        .doc(roomId)
        .collection('habits')
        .doc(habitId)
        .collection('progressHistory')
        .where('date', isEqualTo: date)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((d) => ProgressHistoryEntry.fromMap(d.data()))
          .toList();
    });
  }

  // ─── Nudges (Dürtme) ───────────────────────────────────

  /// Send a nudge to another room member.
  Future<void> sendNudge(String roomId, RoomNudge nudge) async {
    await _roomsRef.doc(roomId).collection('nudges').add(nudge.toJson());
  }

  /// Stream nudges sent TO the current user in a specific room.
  Stream<List<RoomNudge>> streamMyNudges(String roomId, String uid) {
    return _roomsRef
        .doc(roomId)
        .collection('nudges')
        .where('toUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(RoomNudge.fromFirestore).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list.where((n) => !n.isRead).take(20).toList();
    });
  }

  /// Mark a nudge as read.
  Future<void> markNudgeRead(String roomId, String nudgeId) async {
    await _roomsRef
        .doc(roomId)
        .collection('nudges')
        .doc(nudgeId)
        .update({'isRead': true});
  }
}
