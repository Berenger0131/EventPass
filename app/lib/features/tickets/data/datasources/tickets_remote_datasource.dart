import '../../../../core/network/api_client.dart';
import '../models/ticket_model.dart';

abstract class TicketsRemoteDataSource {
  Future<List<TicketModel>> getMyTickets({String? status});
  Future<TicketModel> getTicketById(String id);
  Future<TicketModel> bookTicket(String eventId,
      {String? paymentMethod, String? paymentReference});
  Future<void> cancelTicket(String ticketId);
  Future<void> joinWaitlist(String eventId);
}

class TicketsRemoteDataSourceImpl implements TicketsRemoteDataSource {
  final ApiClient _apiClient;

  TicketsRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<List<TicketModel>> getMyTickets({String? status}) async {
    final query = <String, dynamic>{};
    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }
    final response =
        await _apiClient.get('/tickets/my', queryParameters: query);
    final data = response.data as Map<String, dynamic>;
    final list = data['tickets'] as List<dynamic>? ?? [];
    return list
        .map((t) => TicketModel.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TicketModel> getTicketById(String id) async {
    final response = await _apiClient.get('/tickets/$id');
    final data = response.data as Map<String, dynamic>;
    final ticketObj = data['ticket'] as Map<String, dynamic>;
    return TicketModel.fromJson(ticketObj);
  }

  @override
  Future<TicketModel> bookTicket(String eventId,
      {String? paymentMethod, String? paymentReference}) async {
    final response = await _apiClient.post(
      '/events/$eventId/register',
      data: {
        if (paymentMethod != null) 'paymentMethod': paymentMethod,
        if (paymentReference != null && paymentReference.isNotEmpty)
          'paymentReference': paymentReference,
      },
    );
    final data = response.data as Map<String, dynamic>;
    final ticketObj = data['ticket'] as Map<String, dynamic>;
    return TicketModel.fromJson(ticketObj);
  }

  @override
  Future<void> cancelTicket(String ticketId) async {
    await _apiClient.delete('/tickets/$ticketId');
  }

  @override
  Future<void> joinWaitlist(String eventId) async {
    await _apiClient.post('/events/$eventId/waitlist');
  }
}
