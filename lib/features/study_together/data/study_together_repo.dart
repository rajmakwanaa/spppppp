import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import 'study_room.dart';

class StudyTogetherRepo {
  final FirebaseFirestore _firestore;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  StudyTogetherRepo(
    this._firestore,
    this._analytics,
    this._notifications,
  );

  /// Generate a random 9-digit room ID
  String generateRoomId() {
    final random = Random();
    final id = random.nextInt(900000000) + 100000000;
    return id.toString();
  }

  /// Generate a random 6-character password
  String generatePassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)])
        .join();
  }

  /// Create a new study room
  Future<StudyRoom> createRoom({
    required String hostId,
    required String hostName,
    required String title,
    String? password,
    int maxParticipants = 10,
    bool allowScreenShare = true,
    bool allowRecording = true,
  }) async {
    final roomId = generateRoomId();
    final room = StudyRoom(
      id: roomId,
      hostId: hostId,
      hostName: hostName,
      title: title,
      password: password,
      createdAt: DateTime.now(),
      isActive: true,
      participants: [hostId],
      maxParticipants: maxParticipants,
      allowScreenShare: allowScreenShare,
      allowRecording: allowRecording,
    );

    await _firestore
        .collection('studyRooms')
        .doc(roomId)
        .set(room.toFirestore());

    // 🔥 Log room creation
    await _analytics.logStudyRoomCreated(
      roomId: roomId,
      maxParticipants: maxParticipants,
      hasPassword: password != null,
    );

    return room;
  }

  /// Join a room with ID and optional password
  Future<StudyRoom?> joinRoom(
      String roomId, String userId, String? password) async {
    final doc = await _firestore.collection('studyRooms').doc(roomId).get();

    if (!doc.exists) return null;

    final room = StudyRoom.fromFirestore(doc);

    // Check if room is active
    if (!room.isActive) return null;

    // Check password if required
    if (room.password != null && room.password != password) return null;

    // Check if room is full
    if (room.participants.length >= room.maxParticipants) return null;

    // Add user to participants if not already there
    if (!room.participants.contains(userId)) {
      await _firestore.collection('studyRooms').doc(roomId).update({
        'participants': FieldValue.arrayUnion([userId]),
      });

      // 🔥 Log room join
      await _analytics.logStudyRoomJoined(
        roomId: roomId,
        isHost: false,
      );
    }

    return room;
  }

  /// Leave a room
  Future<void> leaveRoom(String roomId, String userId) async {
    await _firestore.collection('studyRooms').doc(roomId).update({
      'participants': FieldValue.arrayRemove([userId]),
    });
  }

  /// End a room (host only)
  Future<void> endRoom(String roomId) async {
    final doc = await _firestore.collection('studyRooms').doc(roomId).get();
    if (doc.exists) {
      final room = StudyRoom.fromFirestore(doc);
      final duration = DateTime.now().difference(room.createdAt).inMinutes;

      await _firestore.collection('studyRooms').doc(roomId).update({
        'isActive': false,
        'endedAt': Timestamp.now(),
      });

      // 🔥 Log session duration
      await _analytics.logStudySessionDuration(
        roomId: roomId,
        durationMinutes: duration,
      );
    }
  }

  /// Start recording
  Future<void> startRecording(String roomId) async {
    await _firestore.collection('studyRooms').doc(roomId).update({
      'isRecording': true,
      'startedAt': Timestamp.now(),
    });
  }

  /// Stop recording and save URL
  Future<void> stopRecording(String roomId, String recordingUrl) async {
    await _firestore.collection('studyRooms').doc(roomId).update({
      'isRecording': false,
      'recordingUrl': recordingUrl,
    });
  }

  /// Invite user to room
  Future<void> inviteToRoom({
    required String roomId,
    required String roomTitle,
    required String hostName,
  }) async {
    // 🔔 Show invitation notification
    await _notifications.showStudyRoomInvite(
      roomTitle: roomTitle,
      hostName: hostName,
      roomId: roomId,
    );
  }

  /// Watch a specific room
  Stream<StudyRoom?> watchRoom(String roomId) {
    return _firestore
        .collection('studyRooms')
        .doc(roomId)
        .snapshots()
        .map((doc) => doc.exists ? StudyRoom.fromFirestore(doc) : null);
  }

  /// Get active rooms
  Stream<List<StudyRoom>> watchActiveRooms() {
    return _firestore
        .collection('studyRooms')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => StudyRoom.fromFirestore(doc)).toList());
  }

  /// Get user's room history
  Stream<List<StudyRoom>> watchUserRooms(String userId) {
    return _firestore
        .collection('studyRooms')
        .where('participants', arrayContains: userId)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => StudyRoom.fromFirestore(doc)).toList());
  }
}
