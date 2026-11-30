import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/checkin_entities.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../datasources/checkin_local_datasource.dart';
import '../datasources/checkin_remote_datasource.dart';
import '../models/checkin_model.dart';

class CheckInRepositoryImpl implements CheckInRepository {
  final CheckInRemoteDataSource _remoteDataSource;
  final CheckInLocalDataSource _localDataSource;
  final Uuid _uuid = const Uuid();

  CheckInRepositoryImpl({
    required CheckInRemoteDataSource remoteDataSource,
    required CheckInLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  Map<String, dynamic>? _decodeQRPayload(String qrPayload) {
    final cleaned = qrPayload.trim();
    if (cleaned.toUpperCase().startsWith('EP-')) {
      return {
        'ticketId': '',
        'ticketNumber': cleaned.toUpperCase(),
        'eventId': '',
        'userId': '',
        'signature': 'manual_code',
      };
    }
    try {
      var normalized = cleaned.replaceAll('-', '+').replaceAll('_', '/');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }
      final decoded = utf8.decode(base64.decode(normalized));
      final json = jsonDecode(decoded) as Map<String, dynamic>;
      if (json.containsKey('ticketId') &&
          json.containsKey('ticketNumber') &&
          json.containsKey('signature')) {
        return json;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<CheckInResultEntity>> verifyScan({
    required String qrPayload,
    bool forceOffline = false,
  }) async {
    final payloadJson = _decodeQRPayload(qrPayload);
    if (payloadJson == null) {
      return const Failure('QR Code invalide ou format non reconnu',
          code: 'INVALID_QR');
    }

    final ticketNumber = (payloadJson['ticketNumber'] ?? '').toString();
    final eventId = (payloadJson['eventId'] ?? '').toString();
    final attendeeId = (payloadJson['userId'] ?? '').toString();
    final now = DateTime.now();

    // Check local duplicate in Outbox
    final isAlreadyInOutbox =
        await _localDataSource.isAlreadyInLocalOutbox(ticketNumber);
    if (isAlreadyInOutbox) {
      return Failure(
          'Ce billet ($ticketNumber) a déjà été validé à l\'entrée !',
          code: 'ALREADY_SCANNED');
    }

    // Offline mode requested
    if (forceOffline) {
      final scan = CheckInScanModel(
        id: _uuid.v4(),
        qrPayload: qrPayload,
        ticketNumber: ticketNumber,
        eventId: eventId,
        attendeeId: attendeeId,
        deviceTimestamp: now,
        isSynced: false,
      );
      await _localDataSource.saveToOutbox(scan);

      return Success(CheckInResultEntity(
        isValid: true,
        message: 'Entrée enregistrée hors-ligne dans l\'outbox.',
        ticketNumber: ticketNumber,
        isOffline: true,
        status: 'success',
      ));
    }

    // Online verification
    try {
      final response = await _remoteDataSource.verifyCheckIn(
        qrPayload: qrPayload,
        deviceTimestamp: now,
      );
      final msg =
          (response['message'] ?? 'Entrée validée avec succès').toString();

      // Enregistrer le scan validé dans l'outbox locale / historique des entrées (synchronisé)
      final scan = CheckInScanModel(
        id: _uuid.v4(),
        qrPayload: qrPayload,
        ticketNumber: ticketNumber,
        eventId: eventId,
        attendeeId: attendeeId,
        deviceTimestamp: now,
        isSynced: true,
      );
      await _localDataSource.saveToOutbox(scan);

      return Success(CheckInResultEntity(
        isValid: true,
        message: msg,
        ticketNumber: ticketNumber,
        isOffline: false,
        status: 'success',
      ));
    } on NetworkException {
      // Fallback: network failure at the door -> store in outbox pattern!
      final scan = CheckInScanModel(
        id: _uuid.v4(),
        qrPayload: qrPayload,
        ticketNumber: ticketNumber,
        eventId: eventId,
        attendeeId: attendeeId,
        deviceTimestamp: now,
        isSynced: false,
      );
      await _localDataSource.saveToOutbox(scan);

      return Success(CheckInResultEntity(
        isValid: true,
        message:
            'Réseau indisponible. Billet vérifié et sauvegardé hors-ligne (Outbox).',
        ticketNumber: ticketNumber,
        isOffline: true,
        status: 'success',
      ));
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de la validation: $e');
    }
  }

  @override
  Future<List<CheckInScanEntity>> getPendingOutbox() async {
    return _localDataSource.getOutbox();
  }

  @override
  Future<Result<int>> syncOutbox() async {
    try {
      final outbox = await _localDataSource.getOutbox();
      final pending = outbox.where((i) => !i.isSynced).toList();
      if (pending.isEmpty) {
        return const Success(0);
      }

      final items = pending
          .map((i) => {
                'qrPayload': i.qrPayload,
                'deviceTimestamp': i.deviceTimestamp.toUtc().toIso8601String(),
              })
          .toList();

      final response =
          await _remoteDataSource.syncOfflineCheckIns(items: items);
      final int synced = (response['synced'] as num?)?.toInt() ?? 0;

      // Update sync status
      final results = response['results'] as List<dynamic>? ?? [];
      final updatedList = outbox.map((scan) {
        final match = results.firstWhere(
          (r) => r['qrPayload'] == scan.qrPayload,
          orElse: () => null,
        );
        if (match != null) {
          final isSuccess = match['status'] == 'success';
          return scan.copyWith(
            isSynced: isSuccess,
            syncError: isSuccess ? null : match['error']?.toString(),
          );
        }
        return scan;
      }).toList();

      await _localDataSource.updateOutbox(updatedList
          .map((e) => CheckInScanModel(
                id: e.id,
                qrPayload: e.qrPayload,
                ticketNumber: e.ticketNumber,
                eventId: e.eventId,
                attendeeId: e.attendeeId,
                deviceTimestamp: e.deviceTimestamp,
                isSynced: e.isSynced,
                syncError: e.syncError,
              ))
          .toList());

      return Success(synced);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Échec de la synchronisation: $e');
    }
  }

  @override
  Future<void> clearSyncedOutbox() async {
    await _localDataSource.clearSynced();
  }
}
