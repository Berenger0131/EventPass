import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/checkin_model.dart';

abstract class CheckInLocalDataSource {
  Future<List<CheckInScanModel>> getOutbox();
  Future<void> saveToOutbox(CheckInScanModel scan);
  Future<void> updateOutbox(List<CheckInScanModel> outbox);
  Future<bool> isAlreadyInLocalOutbox(String ticketNumber);
  Future<void> clearSynced();
}

class CheckInLocalDataSourceImpl implements CheckInLocalDataSource {
  static const String _outboxKey = 'checkin_outbox_queue';

  @override
  Future<List<CheckInScanModel>> getOutbox() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_outboxKey);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CheckInScanModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveToOutbox(CheckInScanModel scan) async {
    final current = await getOutbox();
    current.insert(0, scan);
    await updateOutbox(current);
  }

  @override
  Future<void> updateOutbox(List<CheckInScanModel> outbox) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(outbox.map((e) => e.toJson()).toList());
      await prefs.setString(_outboxKey, raw);
    } catch (_) {}
  }

  @override
  Future<bool> isAlreadyInLocalOutbox(String ticketNumber) async {
    final outbox = await getOutbox();
    return outbox.any((item) => item.ticketNumber == ticketNumber);
  }

  @override
  Future<void> clearSynced() async {
    final outbox = await getOutbox();
    final pending = outbox.where((i) => !i.isSynced).toList();
    await updateOutbox(pending);
  }
}
