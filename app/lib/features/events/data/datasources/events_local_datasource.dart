import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';

abstract class EventsLocalDataSource {
  Future<List<EventModel>> getCachedEvents();
  Future<void> cacheEvents(List<EventModel> events);
}

class EventsLocalDataSourceImpl implements EventsLocalDataSource {
  static const String _cacheKey = 'cached_events_feed';

  @override
  Future<List<EventModel>> getCachedEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> cacheEvents(List<EventModel> events) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(events.map((e) => e.toJson()).toList());
      await prefs.setString(_cacheKey, raw);
    } catch (_) {}
  }
}
