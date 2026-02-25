import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'session_template.dart';
import 'templates_library.dart';

class TemplatesRepository {
  static const _customTemplatesKey = 'custom_templates';
  static const _recentTemplatesKey = 'recent_templates';

  Future<List<SessionTemplate>> getCustomTemplates(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_customTemplatesKey}_$userId';
    final jsonString = prefs.getString(key);

    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((json) => SessionTemplate.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveCustomTemplate(
      String userId, SessionTemplate template) async {
    final templates = await getCustomTemplates(userId);
    templates.add(template);
    await _saveCustomTemplates(userId, templates);
  }

  Future<void> updateCustomTemplate(
      String userId, SessionTemplate template) async {
    final templates = await getCustomTemplates(userId);
    final index = templates.indexWhere((t) => t.id == template.id);
    if (index != -1) {
      templates[index] = template;
      await _saveCustomTemplates(userId, templates);
    }
  }

  Future<void> deleteCustomTemplate(String userId, String templateId) async {
    final templates = await getCustomTemplates(userId);
    templates.removeWhere((t) => t.id == templateId);
    await _saveCustomTemplates(userId, templates);
  }

  Future<void> _saveCustomTemplates(
      String userId, List<SessionTemplate> templates) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_customTemplatesKey}_$userId';
    final jsonList = templates.map((t) => t.toJson()).toList();
    await prefs.setString(key, json.encode(jsonList));
  }

  Future<List<SessionTemplate>> getAllTemplates(String userId) async {
    final custom = await getCustomTemplates(userId);
    return [...TemplatesLibrary.defaults, ...custom];
  }

  Future<void> addToRecent(String userId, String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_recentTemplatesKey}_$userId';
    final recent = prefs.getStringList(key) ?? [];

    // Remove if already exists
    recent.remove(templateId);
    // Add to front
    recent.insert(0, templateId);
    // Keep only last 5
    if (recent.length > 5) {
      recent.removeRange(5, recent.length);
    }

    await prefs.setStringList(key, recent);
  }

  Future<List<SessionTemplate>> getRecentTemplates(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_recentTemplatesKey}_$userId';
    final recentIds = prefs.getStringList(key) ?? [];

    final allTemplates = await getAllTemplates(userId);
    return recentIds
        .map((id) => allTemplates.firstWhere(
              (t) => t.id == id,
              orElse: () => allTemplates.first,
            ))
        .toList();
  }
}
