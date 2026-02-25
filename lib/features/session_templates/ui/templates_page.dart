import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/data/providers.dart';
import '../data/session_template.dart';
import '../data/templates_library.dart';
import '../data/templates_providers.dart';
import '../widgets/template_card.dart';

class TemplatesPage extends ConsumerWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(recentTemplatesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Templates'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () {
              // TODO: Navigate to create custom template
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Custom templates coming soon!')),
              );
            },
            tooltip: 'Create Custom Template',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Recent Templates
          if (recentAsync.hasValue && recentAsync.value!.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...recentAsync.value!.map((template) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TemplateCard(
                    template: template,
                    onTap: () => _startSession(context, ref, template),
                  ),
                )),
            const SizedBox(height: 24),
          ],

          // Quick Focus
          _buildCategorySection(
            context,
            ref,
            TemplateCategory.quick,
          ),
          const SizedBox(height: 24),

          // Standard
          _buildCategorySection(
            context,
            ref,
            TemplateCategory.standard,
          ),
          const SizedBox(height: 24),

          // Deep Work
          _buildCategorySection(
            context,
            ref,
            TemplateCategory.deep,
          ),
          const SizedBox(height: 24),

          // Custom Templates
          _buildCustomSection(context, ref),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    WidgetRef ref,
    TemplateCategory category,
  ) {
    final templates = ref.watch(templatesByCategoryProvider(category));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              TemplatesLibrary.getCategoryIcon(category),
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TemplatesLibrary.getCategoryName(category),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    TemplatesLibrary.getCategoryDescription(category),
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
        const SizedBox(height: 12),
        ...templates.map((template) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TemplateCard(
                template: template,
                onTap: () => _startSession(context, ref, template),
              ),
            )),
      ],
    );
  }

  Widget _buildCustomSection(BuildContext context, WidgetRef ref) {
    final customAsync = ref.watch(customTemplatesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.edit_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom Templates',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Your personalized templates',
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
        const SizedBox(height: 12),
        customAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (templates) {
            if (templates.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      size: 48,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No custom templates yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Create your own templates with custom durations',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

            return Column(
              children: templates
                  .map((template) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TemplateCard(
                          template: template,
                          onTap: () => _startSession(context, ref, template),
                          showDelete: true,
                          onDelete: () =>
                              _deleteTemplate(context, ref, template),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  void _startSession(
      BuildContext context, WidgetRef ref, SessionTemplate template) async {
    // Add to recent
    final user = ref.read(authStateProvider).value;
    if (user != null) {
      await ref.read(templatesRepoProvider).addToRecent(user.uid, template.id);
      ref.invalidate(recentTemplatesProvider);
    }

    // Navigate to focus session with template data
    if (context.mounted) {
      context.go('/home/focus', extra: {
        'duration': template.durationMinutes,
        'templateName': template.name,
      });
    }
  }

  void _deleteTemplate(
      BuildContext context, WidgetRef ref, SessionTemplate template) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Template'),
        content: Text('Are you sure you want to delete "${template.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final user = ref.read(authStateProvider).value;
      if (user != null) {
        await ref
            .read(templatesRepoProvider)
            .deleteCustomTemplate(user.uid, template.id);
        ref.invalidate(customTemplatesProvider);
        ref.invalidate(allTemplatesProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Template deleted')),
          );
        }
      }
    }
  }
}
