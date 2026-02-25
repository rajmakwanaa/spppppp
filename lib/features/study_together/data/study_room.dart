import 'package:cloud_firestore/cloud_firestore.dart';

class StudyRoom {
  final String id;
  final String hostId;
  final String hostName;
  final String title;
  final String? password;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final bool isActive;
  final List<String> participants;
  final int maxParticipants;
  final bool allowScreenShare;
  final bool allowRecording;
  final bool isRecording;
  final String? recordingUrl;

  StudyRoom({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.title,
    this.password,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
    required this.isActive,
    required this.participants,
    this.maxParticipants = 10,
    this.allowScreenShare = true,
    this.allowRecording = true,
    this.isRecording = false,
    this.recordingUrl,
  });

  factory StudyRoom.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudyRoom(
      id: doc.id,
      hostId: data['hostId'] ?? '',
      hostName: data['hostName'] ?? '',
      title: data['title'] ?? '',
      password: data['password'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      startedAt: data['startedAt'] != null
          ? (data['startedAt'] as Timestamp).toDate()
          : null,
      endedAt: data['endedAt'] != null
          ? (data['endedAt'] as Timestamp).toDate()
          : null,
      isActive: data['isActive'] ?? false,
      participants: List<String>.from(data['participants'] ?? []),
      maxParticipants: data['maxParticipants'] ?? 10,
      allowScreenShare: data['allowScreenShare'] ?? true,
      allowRecording: data['allowRecording'] ?? true,
      isRecording: data['isRecording'] ?? false,
      recordingUrl: data['recordingUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'hostId': hostId,
      'hostName': hostName,
      'title': title,
      'password': password,
      'createdAt': Timestamp.fromDate(createdAt),
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'endedAt': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      'isActive': isActive,
      'participants': participants,
      'maxParticipants': maxParticipants,
      'allowScreenShare': allowScreenShare,
      'allowRecording': allowRecording,
      'isRecording': isRecording,
      'recordingUrl': recordingUrl,
    };
  }

  StudyRoom copyWith({
    String? id,
    String? hostId,
    String? hostName,
    String? title,
    String? password,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
    bool? isActive,
    List<String>? participants,
    int? maxParticipants,
    bool? allowScreenShare,
    bool? allowRecording,
    bool? isRecording,
    String? recordingUrl,
  }) {
    return StudyRoom(
      id: id ?? this.id,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      title: title ?? this.title,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      isActive: isActive ?? this.isActive,
      participants: participants ?? this.participants,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      allowScreenShare: allowScreenShare ?? this.allowScreenShare,
      allowRecording: allowRecording ?? this.allowRecording,
      isRecording: isRecording ?? this.isRecording,
      recordingUrl: recordingUrl ?? this.recordingUrl,
    );
  }
}
