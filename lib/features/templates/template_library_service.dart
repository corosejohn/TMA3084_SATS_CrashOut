import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef TemplateMap = Map<String, dynamic>;
typedef TemplateList = List<TemplateMap>;

class TemplateLibraryResult {
  final TemplateList templates;
  final bool fromCache;
  final DateTime? cachedAt;
  final String? errorMessage;

  const TemplateLibraryResult({
    required this.templates,
    required this.fromCache,
    this.cachedAt,
    this.errorMessage,
  });
}

class TemplateLibraryService {
  static const _cacheDataKey = 'fr02_templates_json_v1';
  static const _cacheTimeKey = 'fr02_templates_cached_at_ms_v1';
  static const Duration ttl = Duration(hours: 24);

  final FirebaseFirestore _firestore;

  TemplateLibraryService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<TemplateLibraryResult> loadTemplates({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedRaw = prefs.getString(_cacheDataKey);
    final cachedMs = prefs.getInt(_cacheTimeKey);
    final cachedAt =
        cachedMs != null ? DateTime.fromMillisecondsSinceEpoch(cachedMs) : null;

    final isFresh = cachedRaw != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < ttl;

    if (!forceRefresh && isFresh) {
      return TemplateLibraryResult(
        templates: _decodeTemplates(cachedRaw),
        fromCache: true,
        cachedAt: cachedAt,
      );
    }

    try {
      final snapshot = await _firestore.collection('templates').get();
      final items = snapshot.docs.map((doc) {
        final data = doc.data();
        return <String, dynamic>{'id': doc.id, ...data};
      }).toList();

      final now = DateTime.now();
      await prefs.setString(_cacheDataKey, jsonEncode(items));
      await prefs.setInt(_cacheTimeKey, now.millisecondsSinceEpoch);

      return TemplateLibraryResult(
        templates: items,
        fromCache: false,
        cachedAt: now,
      );
    } catch (_) {
      if (cachedRaw != null) {
        return TemplateLibraryResult(
          templates: _decodeTemplates(cachedRaw),
          fromCache: true,
          cachedAt: cachedAt,
          errorMessage: 'Offline or sync failed; showing saved templates.',
        );
      }
      return TemplateLibraryResult(
        templates: const [],
        fromCache: false,
        cachedAt: cachedAt,
        errorMessage: 'Could not load templates. Tap Retry.',
      );
    }
  }

  Future<TemplateLibraryResult> retryFetch() => loadTemplates(forceRefresh: true);

  TemplateList _decodeTemplates(String raw) {
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((e) => TemplateMap.from(e as Map))
        .toList();
  }
}