import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalHealthTipsStore {
  LocalHealthTipsStore._();

  static const _key = 'hc_admin_health_tips_v1';
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static IconData _iconForCategory(int categoryId) => switch (categoryId) {
        1 => Icons.favorite_border_rounded,
        2 => Icons.water_drop_outlined,
        3 => Icons.restaurant_outlined,
        _ => Icons.directions_walk_rounded,
      };

  static Future<List<Map<String, dynamic>>> _loadRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> _saveRaw(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items));
    revision.value++;
  }

  static Future<List<HealthTipModel>> loadTips(S s) async {
    final raw = await _loadRaw();
    if (raw.isEmpty) return getDemoHealthTips(s);
    return raw.map((m) {
      final catId = m['categoryId'] as int? ?? 1;
      return HealthTipModel(
        id: m['id'] as String? ?? '',
        categoryId: catId,
        icon: _iconForCategory(catId),
        category: m['category'] as String? ?? '',
        title: m['title'] as String? ?? '',
        description: m['description'] as String? ?? '',
      );
    }).toList();
  }

  static Future<void> saveTip(
    S s, {
    String? id,
    required int categoryId,
    required String category,
    required String title,
    required String description,
  }) async {
    var raw = await _loadRaw();
    if (raw.isEmpty) {
      raw = getDemoHealthTips(s)
          .asMap()
          .entries
          .map((e) => {
                'id': 'seed_${e.key}',
                'categoryId': e.value.categoryId,
                'category': e.value.category,
                'title': e.value.title,
                'description': e.value.description,
              })
          .toList();
    }
    final entry = {
      'id': id ?? 'tip_${DateTime.now().millisecondsSinceEpoch}',
      'categoryId': categoryId,
      'category': category,
      'title': title.trim(),
      'description': description.trim(),
    };
    final idx = id == null ? -1 : raw.indexWhere((m) => m['id'] == id);
    if (idx != -1) {
      raw[idx] = entry;
    } else {
      raw.insert(0, entry);
    }
    await _saveRaw(raw);
  }

  static Future<void> deleteTip(S s, String id) async {
    var raw = await _loadRaw();
    if (raw.isEmpty) {
      raw = getDemoHealthTips(s)
          .asMap()
          .entries
          .map((e) => {
                'id': e.value.id.isNotEmpty ? e.value.id : 'seed_${e.key}',
                'categoryId': e.value.categoryId,
                'category': e.value.category,
                'title': e.value.title,
                'description': e.value.description,
              })
          .toList();
    }
    raw.removeWhere((m) => m['id'] == id);
    await _saveRaw(raw);
  }
}
