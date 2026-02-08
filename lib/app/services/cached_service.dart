import 'dart:convert';
import 'package:hive/hive.dart';

class CacheService {
  final Box box;
  CacheService(this.box);

  // simple keys
  static const _postsKey = 'posts_cache_v1';
  static const _tsKey = 'posts_cache_ts_v1';

  // optional TTL
  static const Duration ttl = Duration(minutes: 30);

  Future<void> cachePostsJson(List<Map<String, dynamic>> jsonList) async {
    final raw = jsonEncode(jsonList);
    await box.put(_postsKey, raw);
    await box.put(_tsKey, DateTime.now().toIso8601String());
  }

  List<dynamic>? getCachedPostsJsonIfFresh() {
    final raw = box.get(_postsKey) as String?;
    final ts = box.get(_tsKey) as String?;
    if (raw == null || ts == null) return null;

    final cachedAt = DateTime.tryParse(ts);
    if (cachedAt == null) return null;

    if (DateTime.now().difference(cachedAt) > ttl) return null;

    final decoded = jsonDecode(raw);
    return decoded is List ? decoded : null;
  }
}
