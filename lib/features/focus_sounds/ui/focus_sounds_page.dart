import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/focus_sound.dart';
import '../data/focus_sounds_providers.dart';
import '../data/sounds_library.dart';
import '../widgets/sound_card.dart';
import '../widgets/now_playing_bar.dart';

class FocusSoundsPage extends ConsumerStatefulWidget {
  const FocusSoundsPage({super.key});

  @override
  ConsumerState<FocusSoundsPage> createState() => _FocusSoundsPageState();
}

class _FocusSoundsPageState extends ConsumerState<FocusSoundsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: SoundsLibrary.categories.length + 1,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSound = ref.watch(currentSoundProvider);
    final isPlayingAsync = ref.watch(isPlayingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Sounds'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            const Tab(text: 'Favorites'),
            ...SoundsLibrary.categories.map((category) => Tab(
                  text: SoundsLibrary.getCategoryName(category),
                )),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFavoritesTab(),
                ...SoundsLibrary.categories
                    .map((category) => _buildCategoryTab(category)),
              ],
            ),
          ),
          if (currentSound != null)
            NowPlayingBar(
              sound: currentSound,
              isPlaying: isPlayingAsync.value ?? false,
            ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    final favorites = ref.watch(favoriteSoundsListProvider);

    if (favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 64,
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No favorites yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the heart icon on sounds to add them here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.0,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        return SoundCard(sound: favorites[index]);
      },
    );
  }

  Widget _buildCategoryTab(SoundCategory category) {
    final sounds = ref.watch(soundsByCategoryProvider(category));

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.0,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: sounds.length,
      itemBuilder: (context, index) {
        return SoundCard(sound: sounds[index]);
      },
    );
  }
}
