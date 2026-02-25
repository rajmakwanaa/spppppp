import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import 'study_together_repo.dart';

final studyTogetherRepoProvider = Provider<StudyTogetherRepo>((ref) {
  return StudyTogetherRepo(
    FirebaseFirestore.instance,
    ref.watch(analyticsServiceProvider),
    ref.watch(notificationServiceProvider),
  );
});

final activeRoomsProvider = StreamProvider((ref) {
  return ref.watch(studyTogetherRepoProvider).watchActiveRooms();
});

final userRoomsProvider = StreamProvider.family<List, String>((ref, userId) {
  return ref.watch(studyTogetherRepoProvider).watchUserRooms(userId);
});

final currentRoomProvider = StreamProvider.family((ref, String roomId) {
  return ref.watch(studyTogetherRepoProvider).watchRoom(roomId);
});
