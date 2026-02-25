import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/providers.dart';
import 'session_template.dart';
import 'templates_library.dart';
import 'templates_repo.dart';

final templatesRepoProvider = Provider<TemplatesRepository>((ref) {
  return TemplatesRepository();
});

final allTemplatesProvider = FutureProvider<List<SessionTemplate>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return TemplatesLibrary.defaults;

  final repo = ref.watch(templatesRepoProvider);
  return await repo.getAllTemplates(user.uid);
});

final customTemplatesProvider =
    FutureProvider<List<SessionTemplate>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return [];

  final repo = ref.watch(templatesRepoProvider);
  return await repo.getCustomTemplates(user.uid);
});

final recentTemplatesProvider =
    FutureProvider<List<SessionTemplate>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return [];

  final repo = ref.watch(templatesRepoProvider);
  return await repo.getRecentTemplates(user.uid);
});

final templatesByCategoryProvider =
    Provider.family<List<SessionTemplate>, TemplateCategory>((ref, category) {
  if (category == TemplateCategory.custom) {
    return ref.watch(customTemplatesProvider).value ?? [];
  }
  return TemplatesLibrary.getByCategory(category);
});

final quickTemplatesProvider = Provider<List<SessionTemplate>>((ref) {
  return TemplatesLibrary.getByCategory(TemplateCategory.quick);
});

final standardTemplatesProvider = Provider<List<SessionTemplate>>((ref) {
  return TemplatesLibrary.getByCategory(TemplateCategory.standard);
});

final deepWorkTemplatesProvider = Provider<List<SessionTemplate>>((ref) {
  return TemplatesLibrary.getByCategory(TemplateCategory.deep);
});
