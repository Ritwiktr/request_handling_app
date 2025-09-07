import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling_app/models/request.dart';
import 'package:request_handling_app/models/user.dart';
import 'package:request_handling_app/services/request_service.dart';

final requestServiceProvider = Provider<RequestService>((ref) {
  return RequestService();
});

final requestsProvider =
    StreamProvider.family<List<Request>, UserRole>((ref, role) {
  final requestService = ref.read(requestServiceProvider);
  requestService.startPolling();

  return Stream.periodic(const Duration(seconds: 5)).asyncMap((_) async {
    // Fetch fresh data from the server
    final requests = await requestService.getRequests(role);
    return requests;
  });
});

final createRequestProvider =
    FutureProvider.family<Request, CreateRequestData>((ref, data) async {
  final requestService = ref.read(requestServiceProvider);
  return await requestService.createRequest(
      data.userId, data.userName, data.items);
});

final updateRequestProvider =
    FutureProvider.family<Request, UpdateRequestData>((ref, data) async {
  final requestService = ref.read(requestServiceProvider);
  return await requestService.updateRequestStatus(data.requestId, data.items);
});

final sendReminderProvider =
    FutureProvider.family<void, String>((ref, requestId) async {
  final requestService = ref.read(requestServiceProvider);
  return await requestService.sendReminder(requestId);
});

class CreateRequestData {
  final String userId;
  final String userName;
  final List<RequestItem> items;

  CreateRequestData({
    required this.userId,
    required this.userName,
    required this.items,
  });
}

class UpdateRequestData {
  final String requestId;
  final List<RequestItem> items;

  UpdateRequestData({
    required this.requestId,
    required this.items,
  });
}
