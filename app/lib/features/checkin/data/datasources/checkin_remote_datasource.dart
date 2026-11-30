import '../../../../core/network/api_client.dart';

abstract class CheckInRemoteDataSource {
  Future<Map<String, dynamic>> verifyCheckIn({
    required String qrPayload,
    required DateTime deviceTimestamp,
  });

  Future<Map<String, dynamic>> syncOfflineCheckIns({
    required List<Map<String, String>> items,
  });
}

class CheckInRemoteDataSourceImpl implements CheckInRemoteDataSource {
  final ApiClient _apiClient;

  CheckInRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<Map<String, dynamic>> verifyCheckIn({
    required String qrPayload,
    required DateTime deviceTimestamp,
  }) async {
    final response = await _apiClient.post(
      '/checkin/verify',
      data: {
        'qrPayload': qrPayload,
        'deviceTimestamp': deviceTimestamp.toUtc().toIso8601String(),
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> syncOfflineCheckIns({
    required List<Map<String, String>> items,
  }) async {
    final response = await _apiClient.post(
      '/checkin/sync',
      data: {'items': items},
    );
    return response.data as Map<String, dynamic>;
  }
}
