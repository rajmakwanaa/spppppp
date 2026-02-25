import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/study_together_providers.dart';
import '../../auth/data/providers.dart';

class StudyRoomPage extends ConsumerStatefulWidget {
  final String roomId;

  const StudyRoomPage({super.key, required this.roomId});

  @override
  ConsumerState<StudyRoomPage> createState() => _StudyRoomPageState();
}

class _StudyRoomPageState extends ConsumerState<StudyRoomPage> {
  bool _isMicOn = true;
  bool _isCameraOn = true;
  bool _isScreenSharing = false;
  bool _showChat = false;
  bool _showParticipants = false;
  final _chatController = TextEditingController();

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(currentRoomProvider(widget.roomId));
    final user = ref.watch(authStateProvider).value;

    return roomAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (room) {
        if (room == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64),
                  const SizedBox(height: 16),
                  const Text('Room not found'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          );
        }

        final isHost = room.hostId == user?.uid;

        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                // Main Video Grid
                Column(
                  children: [
                    // Top Bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => _showLeaveDialog(context, isHost),
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  room.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Room ID: ${room.id}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (room.isRecording)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.fiber_manual_record,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'REC',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          IconButton(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: room.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Room ID copied to clipboard'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy, color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    // Video Grid
                    Expanded(
                      child: _buildVideoGrid(room.participants.length),
                    ),

                    // Bottom Controls
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.9),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ControlButton(
                            icon: _isMicOn ? Icons.mic : Icons.mic_off,
                            label: 'Mic',
                            isActive: _isMicOn,
                            onPressed: () =>
                                setState(() => _isMicOn = !_isMicOn),
                          ),
                          _ControlButton(
                            icon: _isCameraOn
                                ? Icons.videocam
                                : Icons.videocam_off,
                            label: 'Camera',
                            isActive: _isCameraOn,
                            onPressed: () =>
                                setState(() => _isCameraOn = !_isCameraOn),
                          ),
                          if (room.allowScreenShare)
                            _ControlButton(
                              icon: _isScreenSharing
                                  ? Icons.stop_screen_share
                                  : Icons.screen_share,
                              label: 'Share',
                              isActive: _isScreenSharing,
                              onPressed: () => setState(
                                  () => _isScreenSharing = !_isScreenSharing),
                            ),
                          _ControlButton(
                            icon: Icons.chat_rounded,
                            label: 'Chat',
                            isActive: _showChat,
                            onPressed: () => setState(() {
                              _showChat = !_showChat;
                              _showParticipants = false;
                            }),
                          ),
                          _ControlButton(
                            icon: Icons.people_rounded,
                            label: 'People',
                            badge: room.participants.length.toString(),
                            isActive: _showParticipants,
                            onPressed: () => setState(() {
                              _showParticipants = !_showParticipants;
                              _showChat = false;
                            }),
                          ),
                          if (isHost && room.allowRecording)
                            _ControlButton(
                              icon: room.isRecording
                                  ? Icons.stop_circle
                                  : Icons.fiber_manual_record,
                              label: 'Record',
                              isActive: room.isRecording,
                              color: Colors.red,
                              onPressed: () =>
                                  _toggleRecording(room.isRecording),
                            ),
                          _ControlButton(
                            icon: Icons.call_end,
                            label: 'Leave',
                            color: Colors.red,
                            onPressed: () => _showLeaveDialog(context, isHost),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Chat Panel
                if (_showChat)
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 300,
                    child: _ChatPanel(
                      controller: _chatController,
                      onClose: () => setState(() => _showChat = false),
                    ),
                  ),

                // Participants Panel
                if (_showParticipants)
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 300,
                    child: _ParticipantsPanel(
                      participants: room.participants,
                      hostId: room.hostId,
                      onClose: () => setState(() => _showParticipants = false),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoGrid(int participantCount) {
    // Simulated video tiles
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: participantCount <= 2 ? 1 : 2,
        childAspectRatio: 16 / 9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: participantCount,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.blue,
                      child: Text(
                        'P${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Participant ${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        index == 0 ? Icons.mic : Icons.mic_off,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'User ${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleRecording(bool isCurrentlyRecording) {
    if (isCurrentlyRecording) {
      ref.read(studyTogetherRepoProvider).stopRecording(
            widget.roomId,
            'https://example.com/recording.mp4',
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording stopped')),
      );
    } else {
      ref.read(studyTogetherRepoProvider).startRecording(widget.roomId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording started')),
      );
    }
  }

  void _showLeaveDialog(BuildContext context, bool isHost) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isHost ? 'End Session?' : 'Leave Room?'),
        content: Text(
          isHost
              ? 'This will end the session for all participants.'
              : 'Are you sure you want to leave this room?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (isHost) {
                await ref
                    .read(studyTogetherRepoProvider)
                    .endRoom(widget.roomId);
              } else {
                await ref.read(studyTogetherRepoProvider).leaveRoom(
                      widget.roomId,
                      ref.read(authStateProvider).value!.uid,
                    );
              }
              if (context.mounted) {
                Navigator.pop(context);
                context.pop();
              }
            },
            child: Text(isHost ? 'End Session' : 'Leave'),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final bool isActive;
  final Color? color;
  final VoidCallback onPressed;

  const _ControlButton({
    required this.icon,
    required this.label,
    this.badge,
    this.isActive = false,
    this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isActive
                    ? (color ?? Colors.blue)
                    : Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: onPressed,
                icon: Icon(icon, color: Colors.white),
                iconSize: 28,
              ),
            ),
            if (badge != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ChatPanel extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClose;

  const _ChatPanel({
    required this.controller,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[900],
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[850],
            ),
            child: Row(
              children: [
                const Text(
                  'Chat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                _ChatMessage(
                  sender: 'You',
                  message: 'Hello everyone!',
                  time: '10:30 AM',
                  isMe: true,
                ),
                _ChatMessage(
                  sender: 'John',
                  message: 'Hi! Ready to study?',
                  time: '10:31 AM',
                  isMe: false,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[850],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[800],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    // Send message
                    controller.clear();
                  },
                  icon: const Icon(Icons.send, color: Colors.blue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage extends StatelessWidget {
  final String sender;
  final String message;
  final String time;
  final bool isMe;

  const _ChatMessage({
    required this.sender,
    required this.message,
    required this.time,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            sender,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMe ? Colors.blue : Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantsPanel extends StatelessWidget {
  final List<String> participants;
  final String hostId;
  final VoidCallback onClose;

  const _ParticipantsPanel({
    required this.participants,
    required this.hostId,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[900],
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[850],
            ),
            child: Row(
              children: [
                Text(
                  'Participants (${participants.length})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: participants.length,
              itemBuilder: (context, index) {
                final isHost = participants[index] == hostId;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Text(
                      'P${index + 1}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    'Participant ${index + 1}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: isHost
                      ? const Text(
                          'Host',
                          style: TextStyle(color: Colors.amber),
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        index == 0 ? Icons.mic : Icons.mic_off,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        index == 0 ? Icons.videocam : Icons.videocam_off,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
