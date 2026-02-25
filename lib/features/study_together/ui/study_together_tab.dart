import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../auth/data/providers.dart';
import '../data/study_together_providers.dart';

class StudyTogetherTab extends ConsumerStatefulWidget {
  const StudyTogetherTab({super.key});

  @override
  ConsumerState<StudyTogetherTab> createState() => _StudyTogetherTabState();
}

class _StudyTogetherTabState extends ConsumerState<StudyTogetherTab> {
  final _roomIdController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _roomIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final activeRoomsAsync = ref.watch(activeRoomsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero Section
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Icon(
                Icons.groups_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Study Together',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Connect with friends, share screens, and study together in real-time',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimaryContainer
                          .withValues(alpha: 0.8),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Quick Actions
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.add_circle_outline,
                title: 'Create Room',
                subtitle: 'Start a new session',
                color: Colors.blue,
                onTap: () => _showCreateRoomDialog(context, user),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.login_rounded,
                title: 'Join Room',
                subtitle: 'Enter room ID',
                color: Colors.green,
                onTap: () => _showJoinRoomDialog(context, user),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Active Rooms Section
        Row(
          children: [
            Icon(
              Icons.public_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Active Study Rooms',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        activeRoomsAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (e, _) => Center(
            child: Text('Error: $e'),
          ),
          data: (rooms) {
            if (rooms.isEmpty) {
              return GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline_rounded,
                        size: 64,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No active rooms',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create a room to start studying together',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: rooms.map((room) {
                final isHost = room.hostId == user?.uid;
                final isFull = room.participants.length >= room.maxParticipants;

                return GlassCard(
                  child: InkWell(
                    onTap: isFull && !room.participants.contains(user?.uid)
                        ? null
                        : () =>
                            _joinRoom(context, room.id, room.password != null),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.video_call_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      room.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Host: ${room.hostName}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.6),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isHost)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'HOST',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _InfoChip(
                                icon: Icons.people_rounded,
                                label:
                                    '${room.participants.length}/${room.maxParticipants}',
                                color: isFull ? Colors.red : Colors.green,
                              ),
                              const SizedBox(width: 8),
                              if (room.password != null)
                                const _InfoChip(
                                  icon: Icons.lock_rounded,
                                  label: 'Protected',
                                  color: Colors.orange,
                                ),
                              const SizedBox(width: 8),
                              if (room.isRecording)
                                const _InfoChip(
                                  icon: Icons.fiber_manual_record_rounded,
                                  label: 'Recording',
                                  color: Colors.red,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 24),

        // Features Section
        Text(
          'Features',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        const _FeatureCard(
          icon: Icons.screen_share_rounded,
          title: 'Screen Sharing',
          description: 'Share your screen to explain concepts',
          color: Colors.purple,
        ),
        const SizedBox(height: 8),
        const _FeatureCard(
          icon: Icons.videocam_rounded,
          title: 'Video & Audio',
          description: 'See and hear your study partners',
          color: Colors.blue,
        ),
        const SizedBox(height: 8),
        const _FeatureCard(
          icon: Icons.fiber_manual_record_rounded,
          title: 'Session Recording',
          description: 'Record sessions for later review',
          color: Colors.red,
        ),
        const SizedBox(height: 8),
        const _FeatureCard(
          icon: Icons.chat_rounded,
          title: 'Live Chat',
          description: 'Text chat during study sessions',
          color: Colors.green,
        ),
      ],
    );
  }

  void _showCreateRoomDialog(BuildContext context, user) {
    final titleController = TextEditingController();
    final passwordController = TextEditingController();
    bool requirePassword = false;
    bool allowRecording = true;
    bool allowScreenShare = true;
    int maxParticipants = 10;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Study Room'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Room Title',
                    hintText: 'e.g., Math Study Group',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: requirePassword,
                  onChanged: (v) => setState(() => requirePassword = v),
                  title: const Text('Require Password'),
                  subtitle: const Text('Protect your room'),
                ),
                if (requirePassword) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter password',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: () {
                          passwordController.text = ref
                              .read(studyTogetherRepoProvider)
                              .generatePassword();
                        },
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Max Participants: $maxParticipants',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Slider(
                  value: maxParticipants.toDouble(),
                  min: 2,
                  max: 20,
                  divisions: 18,
                  label: maxParticipants.toString(),
                  onChanged: (v) => setState(() => maxParticipants = v.toInt()),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: allowScreenShare,
                  onChanged: (v) => setState(() => allowScreenShare = v),
                  title: const Text('Allow Screen Sharing'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: allowRecording,
                  onChanged: (v) => setState(() => allowRecording = v),
                  title: const Text('Allow Recording'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a room title')),
                  );
                  return;
                }

                try {
                  final room =
                      await ref.read(studyTogetherRepoProvider).createRoom(
                            hostId: user!.uid,
                            hostName: user.displayName ?? 'User',
                            title: titleController.text.trim(),
                            password: requirePassword
                                ? passwordController.text
                                : null,
                            maxParticipants: maxParticipants,
                            allowScreenShare: allowScreenShare,
                            allowRecording: allowRecording,
                          );

                  if (context.mounted) {
                    Navigator.pop(context);
                    context.push('/home/study-room/${room.id}');
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinRoomDialog(BuildContext context, user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join Study Room'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _roomIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Room ID',
                hintText: 'Enter 9-digit room ID',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
              maxLength: 9,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password (if required)',
                hintText: 'Enter password',
                prefixIcon: Icon(Icons.lock_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final roomId = _roomIdController.text.trim();
              final password = _passwordController.text.trim();

              if (roomId.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter room ID')),
                );
                return;
              }

              try {
                final room = await ref.read(studyTogetherRepoProvider).joinRoom(
                      roomId,
                      user!.uid,
                      password.isEmpty ? null : password,
                    );

                if (room == null) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Room not found or incorrect password'),
                      ),
                    );
                  }
                  return;
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  _roomIdController.clear();
                  _passwordController.clear();
                  context.push('/home/study-room/$roomId');
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  void _joinRoom(BuildContext context, String roomId, bool hasPassword) {
    if (hasPassword) {
      _roomIdController.text = roomId;
      _showJoinRoomDialog(context, ref.watch(authStateProvider).value);
    } else {
      context.push('/home/study-room/$roomId');
    }
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
